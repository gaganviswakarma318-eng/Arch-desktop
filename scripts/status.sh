#!/usr/bin/env bash
set -Eeuo pipefail

die() {
    printf 'Error: %s\n' "$*" >&2
    exit 1
}

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
repo_root="$(cd -- "$script_dir/.." && pwd -P)"
[[ -n "${HOME:-}" && -d "$HOME" ]] || die 'HOME must point to an existing directory.'
config_home="${XDG_CONFIG_HOME:-$HOME/.config}"
[[ "$config_home" == /* && -d "$config_home" && ! -L "$config_home" ]] \
    || die "Configuration directory must be an existing absolute, non-symlink directory: $config_home"
config_home="$(cd -- "$config_home" && pwd -P)"
git -C "$repo_root" rev-parse --show-toplevel >/dev/null 2>&1 \
    || die "This directory is not a Git repository: $repo_root"

printf '%s\n' '--- Git status ---'
git -C "$repo_root" status --short

printf '\n%s\n' '--- Differences from live configuration ---'
folders=(
    hypr waybar mako wofi quickshell gtk-3.0 gtk-4.0
    dolphin-ubuntu keyd kitty
)
for name in "${folders[@]}"; do
    tracked="$repo_root/$name"
    live="$config_home/$name"
    [[ -d "$tracked" ]] || continue
    if [[ ! -d "$live" ]]; then
        printf 'Missing from live configuration: %s\n' "$live"
        continue
    fi
    printf '\n[%s]\n' "$name"
    if diff -qr --exclude=README.md --exclude=install.sh --exclude=bookmarks \
        "$tracked" "$live"; then
        printf 'No differences.\n'
    else
        result=$?
        (( result == 1 )) || die "Could not compare $name."
    fi
done

dconf_file="$repo_root/dconf/desktop-interface.ini"
if [[ -f "$dconf_file" ]]; then
    command -v dconf >/dev/null 2>&1 || die 'Cannot compare dconf settings: dconf is not installed.'
    printf '\n[dconf /org/gnome/desktop/interface/]\n'
    live_dconf="$(dconf dump /org/gnome/desktop/interface/)" \
        || die 'Could not read desktop interface dconf settings.'
    if diff -u "$dconf_file" <(printf '%s\n' "$live_dconf"); then
        printf 'No differences.\n'
    else
        result=$?
        (( result == 1 )) || die 'Could not compare dconf settings.'
    fi
fi
