-- ============================================================================
-- General Settings, Scrolling Layout & Miscellaneous Options
-- ============================================================================

hl.config({
    general = {
        gaps_in = 6,
        gaps_out = 8,
        border_size = 2,

        col = {
            active_border = {
                colors = {
                    "rgba(96a8c6cc)",
                    "rgba(55637dcc)",
                },
                angle = 45,
            },
            inactive_border = "rgba(2a303daa)",
        },

        resize_on_border = true,
        allow_tearing = false,
        layout = "scrolling",
    },

    scrolling = {
        fullscreen_on_one_column = true,
        column_width = 0.95,
        direction = "right",
        follow_focus = 1,
    },

    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo = true,
        background_color = "0x080d18",
    },
})
