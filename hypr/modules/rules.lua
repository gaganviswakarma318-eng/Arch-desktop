-- ============================================================================
-- Layer & Window Rules
-- ============================================================================

-- Acrylic blur on shell layers (Waybar, Wofi, Mako notifications)
hl.layer_rule({
    name = "glass-layers",
    match = {
        namespace = "^(waybar|wofi|notifications)$",
    },
    blur = true,
    ignore_alpha = 0.2,
})

-- Acrylic blur behind the floating Quickshell dock pill (QML handles slide/fade animations)
hl.layer_rule({
    name = "dock-glass",
    match = {
        namespace = "^quickshell-dock$",
    },
    blur = true,
    ignore_alpha = 0.35,
    no_anim = true,
})

-- Float common settings/portal dialogs
hl.window_rule({
    name = "float-utility-dialogs",
    match = {
        class = "^(pavucontrol|org\\.pulseaudio\\.pavucontrol|nm-connection-editor|xdg-desktop-portal-gtk)$",
    },
    float = true,
})

-- Keep GTK file-picker dialogs fully inside the monitor
hl.window_rule({
    name = "fit-gtk-file-dialogs",
    match = {
        class = "^xdg-desktop-portal-gtk$",
    },
    float = true,
    center = true,
    max_size = {
        "monitor_w * 0.9",
        "monitor_h * 0.85",
    },
})

-- Ignore app-initiated maximize requests
hl.window_rule({
    name = "suppress-maximize-events",
    match = {
        class = ".*",
    },
    suppress_event = "maximize",
})

-- Fix XWayland drag-and-drop ghost windows stealing focus
hl.window_rule({
    name = "fix-xwayland-drags",
    match = {
        class = "^$",
        title = "^$",
        xwayland = true,
        float = true,
        fullscreen = false,
        pin = false,
    },
    no_focus = true,
})
