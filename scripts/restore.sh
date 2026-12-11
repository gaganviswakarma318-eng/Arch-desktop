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
[[ "$config_home" == /* && "$config_home" != / ]] \
    || die "Configuration directory must be an absolute path other than /: $config_home"
[[ ! -L "$config_home" ]] || die "Configuration directory must not be a symlink: $config_home"
config_home="$(realpath -m -- "$config_home")"
case "$repo_root/" in
    "$config_home/"*) die 'Keep this repository outside the configuration directory.' ;;
esac

folders=(
    hypr waybar mako wofi quickshell gtk-3.0 gtk-4.0
    dolphin-ubuntu keyd kitty
)
found=0
existing_configs=0
for name in "${folders[@]}"; do
    source="$repo_root/$name"
    if [[ -e "$source" || -L "$source" ]]; then
        [[ -d "$source" && ! -L "$source" ]] || die "Invalid repository configuration directory: $source"
        [[ -z "$(find "$source" -type l -print -quit)" ]] \
            || die "Refusing to restore a configuration tree containing symlinks: $source"
        found=1
    fi
done
(( found == 1 )) || die "No supported configuration directories were found in $repo_root."

dconf_file="$repo_root/dconf/desktop-interface.ini"
if [[ -e "$dconf_file" ]]; then
    [[ -f "$dconf_file" && ! -L "$dconf_file" ]] || die "Invalid dconf export: $dconf_file"
    command -v dconf >/dev/null 2>&1 || die 'The dconf export is present, but dconf is not installed.'
fi

if [[ -e "$config_home" ]]; then
    [[ -d "$config_home" ]] || die "Configuration path is not a directory: $config_home"
fi
for name in "${folders[@]}"; do
    target="$config_home/$name"
    if [[ -e "$target" || -L "$target" ]]; then
        existing_configs=1
        [[ -d "$target" && ! -L "$target" ]] || die "Refusing to write through a non-directory or symlink: $target"
        [[ -z "$(find "$target" -type l -print -quit)" ]] \
            || die "Refusing to overwrite a configuration tree containing symlinks: $target"
    fi
done

printf 'This restore copies repository files into %s.\n' "$config_home"
printf 'Existing files can be overwritten, but files absent from the repository will not be deleted.\n'
[[ -f "$dconf_file" ]] && printf 'The desktop-interface dconf settings will also be loaded.\n'
[[ -t 0 ]] || die 'Run restore.sh interactively so you can confirm overwriting.'
read -r -p 'Continue? [y/N] ' answer
[[ "$answer" == [yY] ]] || { printf 'Restore cancelled; no configurations were changed.\n'; exit 0; }

if (( existing_configs )); then
    printf 'Creating a complete backup before restore.\n'
    bash "$script_dir/backup.sh"
else
    printf 'No existing selected configuration directories; skipping the backup step.\n'
fi

for name in "${folders[@]}"; do
    source="$repo_root/$name"
    [[ -d "$source" ]] || continue
    target="$config_home/$name"
    if [[ ! -e "$target" ]]; then
        printf 'Creating %s\n' "$target"
        mkdir -p -- "$target" || die "Could not create $target"
    fi
    printf 'Restoring %s\n' "$name"
    cp -a -- "$source/." "$target/" || die "Could not restore $name"
done

if [[ -f "$dconf_file" ]]; then
    printf 'Loading desktop interface dconf settings\n'
    dconf load /org/gnome/desktop/interface/ < "$dconf_file" \
        || die 'Could not load desktop interface dconf settings.'
fi

printf 'Restore complete. Restart or reload affected applications as needed.\n'
