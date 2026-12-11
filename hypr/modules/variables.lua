-- ============================================================================
-- Shared Variables: Applications & Modifier Keys
-- Edit this file to swap your default terminal, file manager, browser, or mods.
-- ============================================================================

return {
    mods = {
        main = "SUPER",
        secondary = "ALT",
    },

    apps = {
        terminal = "kitty",
        fileManager = "dolphin -style fusion -stylesheet ~/.config/dolphin-ubuntu/ubuntu-files.qss",
        browser = "google-chrome-stable",
        editor = "code",
        launcher = "~/.config/hypr/scripts/wofi-launcher.py",
        music = "google-chrome-stable --profile-directory=Default --app-id=blgdilankhbcpipclgpdndahbehalgkh"
    },
}
