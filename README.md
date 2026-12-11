# Arch Desktop

A version-controlled backup of desktop and window-management configuration for
Arch Linux with Hyprland. The repository contains copies of the live settings;
it does not replace `~/.config` with symlinks and does not change a running
session by itself.

## What is included

| Directory | Contents |
| --- | --- |
| `hypr/` | Hyprland Lua configuration, modules for input, monitors, keybindings, rules and animations, plus brightness, idle-lock, microphone and launcher helpers. |
| `waybar/` | Waybar module configuration and stylesheet. |
| `mako/` | Notification daemon settings. |
| `wofi/` | Launcher settings and stylesheet. |
| `quickshell/` | Quickshell dock UI, its model, and portable dock settings. |
| `gtk-3.0/`, `gtk-4.0/` | GTK appearance preferences. |
| `dconf/` | A text export of the GNOME desktop-interface settings relevant to theme and cursor appearance. The machine-specific binary dconf database is not tracked. |
| `dolphin-ubuntu/` | Custom Qt stylesheet for Dolphin. |
| `keyd/` | Source keymap for the optional system-wide keyd remapping. |
| `kitty/` | Kitty terminal appearance and behavior settings. |
| `scripts/` | Safe backup, restore, and status helpers for this repository. |

```text
arch-desktop/
├── hypr/
├── waybar/
├── mako/
├── wofi/
├── quickshell/
├── gtk-3.0/
├── gtk-4.0/
├── dconf/
├── dolphin-ubuntu/
├── keyd/
├── kitty/
├── scripts/
├── README.md
├── .gitignore
└── LICENSE
```

Generated menu entries, local GTK bookmarks, package-install scripts, and
runtime/cache files are intentionally not included. The repository's `dconf/`
file is a portable settings export, not a copy of the binary database.

## Requirements

The desktop configuration expects a working Hyprland session. Install only the
applications you plan to use; these scripts do not install packages.

- Core desktop: Hyprland, Waybar, Mako, Wofi, Quickshell, Kitty, Hyprlock,
  Hypridle, Hyprpaper, and Dolphin.
- Helpers used by bindings and status modules: `brightnessctl`, `hyprsunset`,
  PipeWire's `wpctl`, `playerctl`, `grim`, `slurp`, `wl-copy`, `notify-send`,
  `nm-applet`, `gsettings`, `pgrep`/`pkill`, and Python 3 with PyGObject/GTK 3
  for the application launcher.
- Optional: `dconf` to restore the saved desktop-interface appearance settings;
  `keyd` to use the remapping in `keyd/default.conf`.
- Appearance: the selected cursor, icon and font themes should be installed
  separately if you want the same look. The Hyprpaper configuration expects
  the wallpaper at `~/Pictures/wallpaper/rolling-hills.jpg`.

Names and package availability can vary between Arch Linux installations.
Review the configuration and install the required packages yourself using your
preferred package manager.

## First-time setup or recovery

1. Install Git and the desktop applications you need. Do not copy the repository
   over an existing configuration without reviewing it.
2. Clone the repository:

   ```bash
   git clone https://github.com/gaganviswakarma318-eng/Arch-desktop.git ~/arch-desktop
   cd ~/arch-desktop
   ```

3. Review the files and any machine-specific values, especially monitors,
   wallpaper, application names, keybindings, and optional keyd settings.
4. Run the restore helper:

   ```bash
   ./scripts/restore.sh
   ```

   It lists the scope, asks before changing anything, makes a complete backup
   of existing selected configuration folders, and then copies repository files
   into `~/.config`. Existing files may be overwritten after confirmation, but
   files that are not in the repository are not deleted. If the dconf export is
   present, the helper also asks (as part of the same confirmation) to load
   those desktop-interface settings.
5. Reload or restart the relevant applications when convenient. Hyprland may
   require a session restart for environment changes. No running session is
   reloaded automatically.

The restore helper will not install packages, enable services, or deploy
`keyd/default.conf` to `/etc/keyd`. Applying a system-wide keyd configuration
requires a separate, deliberate administrative step after installing keyd.

## Back up and compare

Create a complete local backup of the selected live configuration directories:

```bash
./scripts/backup.sh
```

Backups are stored under
`~/.local/share/arch-desktop-backups/arch-desktop-<timestamp>/`, outside this
repository. They include all selected folders that exist, including the full
local dconf database and local-only files. Backups are private to your user.

Compare repository files with the current `~/.config` settings:

```bash
./scripts/status.sh
```

The status helper displays Git changes and file-level differences. Some
differences are intentional: local bookmarks and generated menu entries are
not tracked, and the launcher path in the repository is made portable.

## Updating and pushing changes

The repository is a separate copy, not a symlink to the active configuration.
For a new change, either edit the repository copy first and restore it after
review, or compare the live file with `./scripts/status.sh` and carefully copy
only the specific change you want to keep. Preserve portable paths and do not
copy local bookmarks, binary state, credentials, or personal paths into Git.

### Git identity for this repository

Git records a name and email address on each commit. Configure them from inside
this repository; `--local` keeps these values here and does not change your
identity for other repositories:

```bash
cd ~/arch-desktop
git config --local user.name "Gagan"
git config --local user.email "gaganviswakarma318@gmail.com"
```

You can confirm the saved repository-local values with:

```bash
git config --local --get user.name
git config --local --get user.email
```

Use the name and email address you want shown in commit history. If you prefer
not to publish your personal email, use a GitHub-provided private `noreply`
address instead.

### Save and publish an update

1. Go to the repository and inspect which files changed:

   ```bash
   cd ~/arch-desktop
   ./scripts/status.sh
   git status --short
   git diff
   ```

2. Check the changes for sensitive data before staging anything. Stage only
   files you intend to publish; for example:

   ```bash
   git add hypr/modules/keybinds.lua
   ```

   To stage all changes after reviewing them, use `git add .` instead.

3. Review exactly what is staged:

   ```bash
   git diff --cached
   git status --short
   ```

4. Create a commit with a short description, then push it to GitHub:

   ```bash
   git commit -m "Update desktop configuration"
   git push origin main
   ```

GitHub authentication may be requested if it is not already set up. Never put
an access token or password directly in a Git command or commit.

This repository currently has no reuse license. All rights remain with the
respective copyright holders.
