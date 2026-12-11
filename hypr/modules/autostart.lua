-- ============================================================================
-- Autostart Applications & Session Initialization
-- ============================================================================

hl.on("hyprland.start", function()
    -- Load Xresources if present (for legacy XWayland apps)
    hl.exec_cmd("[ -f ~/.Xresources ] && xrdb -merge ~/.Xresources")

    -- Wallpaper, panel, notifications, and network tray
    -- hl.exec_cmd("mpvpaper -f -p -o \"no-audio loop panscan=1\" eDP-1 ~/Pictures/liveW/Jinx.mp4")
    -- pkill -x mpvpaper for removing wallpaper

    hl.exec_cmd("pgrep -x hyprpaper >/dev/null || hyprpaper -c ~/.config/hypr/hyprpaper.conf")

    hl.exec_cmd("pkill -x waybar; waybar")
    hl.exec_cmd("pkill -x mako; mako")
    hl.exec_cmd("pgrep -x nm-applet >/dev/null || nm-applet --indicator")
    hl.exec_cmd("pgrep -x hyprsunset >/dev/null || hyprsunset --temperature 6500 --gamma 100")
    hl.exec_cmd("pgrep -x quickshell >/dev/null || quickshell -p ~/.config/quickshell/dock")

    -- Sync GTK/GNOME portal dark mode & cursor settings
    hl.exec_cmd("systemctl --user import-environment GTK_THEME")
    hl.exec_cmd("systemctl --user restart xdg-desktop-portal-gtk.service")
    hl.exec_cmd("gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'")
    hl.exec_cmd("gsettings set org.gnome.desktop.interface cursor-theme 'Bibata-Modern-Ice'")
    hl.exec_cmd("gsettings set org.gnome.desktop.interface cursor-size 24")

    -- Sync hardware mic-mute LED and Waybar status indicator
    hl.exec_cmd("bash ~/.config/hypr/scripts/mic-mute.sh --sync")
end)
