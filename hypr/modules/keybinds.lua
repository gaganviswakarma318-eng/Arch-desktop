-- ============================================================================
-- Keybindings: Apps, Session, Windows, Screenshots & Hardware Keys
-- ============================================================================

local vars = require("modules.variables")
local mainMod = vars.mods.main
local secondMod = vars.mods.secondary
local apps = vars.apps

-- ----------------------------------------------------------------------------
-- Applications & Session
-- ----------------------------------------------------------------------------

hl.bind(mainMod .. " + T", hl.dsp.exec_cmd(apps.terminal))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(apps.fileManager))
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd(apps.browser))
hl.bind(mainMod .. " + C", hl.dsp.exec_cmd(apps.editor))
hl.bind(mainMod .. " + M", hl.dsp.exec_cmd(apps.music))


-- Toggle Wofi launcher (unmatched search text opens in Google Chrome)
hl.bind(
    mainMod .. " + SPACE",
    hl.dsp.exec_cmd("pgrep -x wofi >/dev/null && pkill -x wofi || " .. apps.launcher),
    { release = true }
)


-- Toggle Waybar visibility (starts hidden at login; SIGUSR1 toggles show/hide)
hl.bind(
    mainMod .. " + I",
    hl.dsp.exec_cmd("pgrep -x waybar >/dev/null && pkill -SIGUSR1 -x waybar || waybar")
)

-- Toggle Quickshell dock visibility
hl.bind(
    mainMod .. " + U",
    hl.dsp.exec_cmd("quickshell ipc -c dock call dock toggle || quickshell -n -d -p ~/.config/quickshell/dock")
)

hl.bind(mainMod .. " + BackSpace", hl.dsp.window.close())
hl.bind(mainMod .. " + L", hl.dsp.exec_cmd("hyprlock"))
hl.bind(mainMod .. " + " .. secondMod .. " + BackSpace", hl.dsp.exit())



-- ----------------------------------------------------------------------------
-- Layout, Fullscreen & Window States
-- ----------------------------------------------------------------------------

hl.bind(
    mainMod .. " + O",
    hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" })
)

hl.bind(
    mainMod .. " + P",
    hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" })
)
-- ----------------------------------------------------------------------------
-- Window Focus, Swap & Resize
-- ----------------------------------------------------------------------------

hl.bind(mainMod .. " + COMMA", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + PERIOD", hl.dsp.focus({ direction = "right" }))

hl.bind(mainMod .. " + " .. secondMod .. " + COMMA", hl.dsp.window.swap({ direction = "left" }))
hl.bind(mainMod .. " + " .. secondMod .. " + PERIOD", hl.dsp.window.swap({ direction = "right" }))

hl.bind(mainMod .. " + MINUS", hl.dsp.layout("colresize -0.05"), { repeating = true })
hl.bind(mainMod .. " + EQUAL", hl.dsp.layout("colresize +0.05"), { repeating = true })


-- ----------------------------------------------------------------------------
-- Screenshots (grim + slurp + wl-copy)
-- ----------------------------------------------------------------------------

hl.bind(
    "Print",
    hl.dsp.exec_cmd("grim -g \"$(slurp)\" - | wl-copy && notify-send 'Screenshot' 'Selection copied to clipboard'")
)

hl.bind(
    "SHIFT + Print",
    hl.dsp.exec_cmd("grim - | wl-copy && notify-send 'Screenshot' 'Full screen copied to clipboard'")
)


-- ----------------------------------------------------------------------------
-- Functions Keys : Multimedia, Brightness & Media Controls
-- ----------------------------------------------------------------------------

local touchpadName = "asue1213:00-04f3:3283-touchpad"
_G.touchpadEnabled = true
hl.device({ name = touchpadName, enabled = _G.touchpadEnabled })
hl.bind(
    "XF86TouchpadToggle",
    hl.dsp.exec_cmd(
        "hyprctl eval '_G.touchpadEnabled = not _G.touchpadEnabled; " ..
        "hl.device({ name = \"" .. touchpadName .. "\", enabled = _G.touchpadEnabled })'"
    ),
    { locked = true }
)

hl.bind(
    "XF86AudioRaiseVolume",
    hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"),
    { locked = true, repeating = true }
)

hl.bind(
    "XF86AudioLowerVolume",
    hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),
    { locked = true, repeating = true }
)

hl.bind(
    "XF86AudioMute",
    hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),
    { locked = true }
)

hl.bind(
    "XF86AudioMicMute",
    hl.dsp.exec_cmd("bash ~/.config/hypr/scripts/mic-mute.sh"),
    { locked = true }
)

hl.bind(
    "XF86MonBrightnessUp",
    hl.dsp.exec_cmd("bash ~/.config/hypr/scripts/brightness.sh up"),
    { locked = true, repeating = true }
)

hl.bind(
    "XF86MonBrightnessDown",
    hl.dsp.exec_cmd("bash ~/.config/hypr/scripts/brightness.sh down"),
    { locked = true, repeating = true }
)

hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })
