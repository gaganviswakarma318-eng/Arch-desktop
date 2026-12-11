-- ============================================================================
-- Autostart Applications & Session Initialization
-- ============================================================================

hl.on("hyprland.start", function()
    -- Load Xresources if present (for legacy XWayland apps)
    hl.exec_cmd("[ -f ~/.Xresources ] && xrdb -merge ~/.Xresources")

    -- Wallpaper, panel, notifications, and network tray
    -- pkill -x mpvpaper for removing wallpaper

    hl.exec_cmd("pkill -x waybar; waybar")
    hl.exec_cmd("pkill -x mako; mako")
    hl.exec_cmd("pgrep -x nm-applet >/dev/null || nm-applet --indicator")
    hl.exec_cmd("pgrep -x hyprsunset >/dev/null || hyprsunset --temperature 6500 --gamma 100")
    hl.exec_cmd("pgrep -x quickshell >/dev/null || quickshell -p ~/.config/quickshell/dock")

    -- Sync GTK/GNOME portal dark mode & cursor settings
    hl.exec_cmd("gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'")
    hl.exec_cmd("gsettings set org.gnome.desktop.interface cursor-theme 'Bibata-Modern-Ice'")
    hl.exec_cmd("gsettings set org.gnome.desktop.interface cursor-size 24")

    -- Sync hardware mic-mute LED and Waybar status indicator
    hl.exec_cmd("bash ~/.config/hypr/scripts/mic-mute.sh --sync")
end)
