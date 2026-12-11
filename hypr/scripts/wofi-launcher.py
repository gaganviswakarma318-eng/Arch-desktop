#!/usr/bin/env python3
"""Launch desktop apps via wofi, falling back to Google Chrome for non-app queries."""

import os
import re
import shlex
import subprocess
import sys
import urllib.parse

import gi

gi.require_version("Gio", "2.0")
gi.require_version("Gtk", "3.0")
from gi.repository import Gio, Gtk  # noqa: E402

CHROME_BIN = "google-chrome-stable"
TERMINAL_BIN = "kitty"
DESKTOP_FIELD_CODES = re.compile(r"\s+%[fFuUdDnNickvm]")
LOCAL_URL_RE = re.compile(r"^(localhost|127\.0\.0\.1)(:\d+)?(/.*)?$", re.IGNORECASE)


def resolve_icon_path(icon: Gio.Icon | None, icon_theme: Gtk.IconTheme | None) -> str | None:
    """Resolve a Gio.Icon to an absolute file path for wofi."""
    if not icon:
        return None
    if isinstance(icon, Gio.FileIcon):
        file_obj = icon.get_file()
        return file_obj.get_path() if file_obj else None
    if icon_theme is None:
        return None
    info = icon_theme.lookup_by_gicon(icon, 24, 0)
    return info.get_filename() if info else None


def load_apps() -> tuple[dict[str, Gio.AppInfo], list[str]]:
    """Collect visible desktop applications and format wofi dmenu entries."""
    has_display, _ = Gtk.init_check([])
    icon_theme = Gtk.IconTheme.get_default() if has_display else None

    apps: dict[str, Gio.AppInfo] = {}
    entries: list[str] = []

    for app in Gio.AppInfo.get_all():
        if not app.should_show():
            continue

        raw_name = app.get_name() or ""
        label = " ".join(raw_name.split())
        if not label:
            continue

        if label in apps:
            app_id = (app.get_id() or "").removesuffix(".desktop")
            label = f"{label} ({app_id})" if app_id else label
            if label in apps:
                continue

        apps[label] = app
        icon_path = resolve_icon_path(app.get_icon(), icon_theme)
        if icon_path and os.path.isfile(icon_path) and ":text:" not in icon_path:
            entries.append(f"img:{icon_path}:text:{label}")
        else:
            entries.append(label)

    return apps, entries


def launch_app(app: Gio.AppInfo) -> None:
    """Launch a selected desktop application."""
    if isinstance(app, Gio.DesktopAppInfo) and app.get_boolean("Terminal"):
        cmdline = DESKTOP_FIELD_CODES.sub("", app.get_commandline() or "").strip()
        if cmdline:
            subprocess.Popen(
                [TERMINAL_BIN, "-e", *shlex.split(cmdline)],
                start_new_session=True,
                stdout=subprocess.DEVNULL,
                stderr=subprocess.DEVNULL,
            )
            return

    app.launch([], None)


def open_in_chrome(query: str) -> None:
    """Open a URL directly or search the query on Google in Chrome."""
    if query.lower().startswith(("http://", "https://", "file://")):
        target = query
    elif LOCAL_URL_RE.match(query):
        target = f"http://{query}"
    else:
        target = f"https://www.google.com/search?q={urllib.parse.quote_plus(query)}"

    subprocess.Popen(
        [CHROME_BIN, target],
        start_new_session=True,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )


def main() -> int:
    apps, entries = load_apps()

    proc = subprocess.run(
        [
            "wofi",
            "--dmenu",
            "--parse-search",
            "-D",
            "dmenu-parse_action=true",
            "--prompt",
            "Search apps or web...",
        ],
        input="\n".join(entries),
        text=True,
        capture_output=True,
    )

    if proc.returncode != 0:
        return 0

    selection = proc.stdout.strip()
    if not selection:
        return 0

    app = apps.get(selection)
    if app is not None:
        launch_app(app)
    else:
        open_in_chrome(selection)

    return 0


if __name__ == "__main__":
    sys.exit(main())
