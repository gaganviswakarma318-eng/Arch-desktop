-- ============================================================================
-- Input Devices: Keyboard, Mouse & Touchpad
-- ============================================================================

hl.config({
    input = {
        kb_layout = "us",

        repeat_rate = 25,
        repeat_delay = 300,

        follow_mouse = 1,
        sensitivity = 0, -- -1.0 to 1.0

        touchpad = {
            natural_scroll = true,
            disable_while_typing = true,
            tap_to_click = true,
        },
    },
})
