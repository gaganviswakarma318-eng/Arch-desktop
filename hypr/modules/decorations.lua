-- ============================================================================
-- Window Decorations (Rounding, Opacity, Shadows, Acrylic Blur)
-- ============================================================================

hl.config({
    decoration = {
        rounding = 11,
        rounding_power = 2,

        active_opacity = 1.0,
        inactive_opacity = 0.94,

        shadow = {
            enabled = true,
            range = 14,
            render_power = 3,
            color = "rgba(05070bcc)",
        },

        blur = {
            enabled = true,
            size = 6,
            passes = 3,
            vibrancy = 0.16,
            variant = "acrylic",
        },
    },
})
