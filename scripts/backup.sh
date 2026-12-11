#!/usr/bin/env bash
set -Eeuo pipefail

die() {
    printf 'Error: %s\n' "$*" >&2
    exit 1
}

[[ -n "${HOME:-}" && -d "$HOME" ]] || die 'HOME must point to an existing directory.'
config_home="${XDG_CONFIG_HOME:-$HOME/.config}"
[[ "$config_home" == /* && -d "$config_home" && ! -L "$config_home" ]] \
    || die "Configuration directory must be an existing absolute, non-symlink directory: $config_home"

backup_root="$HOME/.local/share/arch-desktop-backups"
[[ ! -L "$backup_root" ]] || die "Backup location must not be a symlink: $backup_root"

folders=(
    hypr waybar mako wofi quickshell gtk-3.0 gtk-4.0 dconf menus
    dolphin-ubuntu keyd kitty
)
found=0
for name in "${folders[@]}"; do
    source="$config_home/$name"
    if [[ -e "$source" || -L "$source" ]]; then
        [[ -d "$source" && ! -L "$source" ]] || die "Expected a configuration directory: $source"
        found=1
    fi
done
(( found == 1 )) || die "No selected desktop configuration directories were found in $config_home."

mkdir -p -- "$backup_root" || die "Could not create backup location: $backup_root"
backup_dir="$backup_root/arch-desktop-$(date +%Y%m%d-%H%M%S)"
[[ ! -e "$backup_dir" ]] || die "Backup already exists; refusing to overwrite it: $backup_dir"
umask 077
mkdir -- "$backup_dir" || die "Could not create backup directory: $backup_dir"

for name in "${folders[@]}"; do
    source="$config_home/$name"
    if [[ -d "$source" ]]; then
        printf 'Copying %s\n' "$source"
        cp -a -- "$source" "$backup_dir/" || die "Could not back up $source"
    fi
done

if command -v dconf >/dev/null 2>&1; then
    mkdir -p -- "$backup_dir/dconf"
    printf 'Exporting desktop interface dconf settings\n'
    dconf dump /org/gnome/desktop/interface/ > "$backup_dir/dconf/desktop-interface.ini" \
        || die 'Could not export desktop interface dconf settings.'
else
    printf 'Notice: dconf is unavailable; the dconf database directory was copied as-is, if present.\n' >&2
fi

printf 'Backup complete: %s\n' "$backup_dir"
