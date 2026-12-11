#!/usr/bin/env bash
set -euo pipefail

HW_STEP="5%"
GAMMA_STEP=10
GAMMA_MIN=20
GAMMA_DIM_PRESET=60
TEMP_DAY=6500
TEMP_WARM=4200
WAYBAR_SIGNAL=11

get_hw() {
    local line raw pct max
    line="$(brightnessctl -e4 -m 2>/dev/null || true)"
    IFS=, read -r _ _ raw pct max <<< "$line"
    HW_RAW="${raw:-0}"
    HW_PCT="${pct%%%}"
    HW_PCT="${HW_PCT:-0}"
    HW_MAX="${max:-19200}"
}

hyprsunset_ipc_ok() {
    pgrep -x hyprsunset >/dev/null 2>&1 && hyprctl hyprsunset gamma >/dev/null 2>&1
}

ensure_hyprsunset() {
    if ! hyprsunset_ipc_ok; then
        pkill -x hyprsunset >/dev/null 2>&1 || true
        sleep 0.1
        nohup hyprsunset --temperature "$TEMP_DAY" --gamma 100 >/dev/null 2>&1 &
        for _ in 1 2 3 4 5 6 7 8 9 10; do
            if hyprctl hyprsunset gamma >/dev/null 2>&1; then
                break
            fi
            sleep 0.05
        done
    fi
}

get_gamma() {
    local val=""
    if hyprsunset_ipc_ok; then
        val="$(hyprctl hyprsunset gamma 2>/dev/null || true)"
        val="${val%%.*}"
    fi
    if [[ "$val" =~ ^[0-9]+$ ]]; then
        echo "$val"
    else
        echo "100"
    fi
}

get_temp() {
    local val=""
    if hyprsunset_ipc_ok; then
        val="$(hyprctl hyprsunset temperature 2>/dev/null || true)"
        val="${val%%.*}"
    fi
    if [[ "$val" =~ ^[0-9]+$ ]]; then
        echo "$val"
    else
        echo "$TEMP_DAY"
    fi
}

notify_waybar() {
    pkill -RTMIN+"$WAYBAR_SIGNAL" waybar 2>/dev/null || true
}

print_status() {
    get_hw
    local gamma temp icon text tooltip
    local -a classes=()

    gamma="$(get_gamma)"
    temp="$(get_temp)"

    if (( gamma < 100 )); then
        icon="󰃞"
        text="${icon}  ${gamma}%"
        classes+=("dimmed")
    else
        if (( HW_PCT >= 65 )); then
            icon="󰃠"
        elif (( HW_PCT >= 30 )); then
            icon="󰃟"
        else
            icon="󰃞"
        fi
        text="${icon}  ${HW_PCT}%"
    fi

    if (( temp <= 4500 )); then
        text+=" 󰖔"
        classes+=("warm")
    fi

    tooltip="Hardware backlight: ${HW_PCT}% (${HW_RAW}/${HW_MAX})\\nSoftware gamma: ${gamma}% · Temp: ${temp}K\\nScroll: Brightness (auto-dims below min)\\nClick: Extra dim (${GAMMA_DIM_PRESET}%) · Right: Night light (${TEMP_WARM}K) · Middle: Reset"

    local class_json=""
    if (( ${#classes[@]} > 0 )); then
        local IFS=" "
        class_json="${classes[*]}"
    fi

    printf '{"text":"%s","tooltip":"%s","class":"%s"}\n' "$text" "$tooltip" "$class_json"
}

step_up() {
    local gamma
    gamma="$(get_gamma)"
    if (( gamma < 100 )); then
        ensure_hyprsunset
        local next=$(( gamma + GAMMA_STEP ))
        if (( next > 100 )); then
            next=100
        fi
        hyprctl hyprsunset gamma "$next" >/dev/null
    else
        brightnessctl -e4 -n1 set "${HW_STEP}+" >/dev/null
    fi
    notify_waybar
}

step_down() {
    get_hw
    if (( HW_RAW > 1 )); then
        brightnessctl -e4 -n1 set "${HW_STEP}-" >/dev/null
    else
        ensure_hyprsunset
        local gamma next
        gamma="$(get_gamma)"
        next=$(( gamma - GAMMA_STEP ))
        if (( next < GAMMA_MIN )); then
            next="$GAMMA_MIN"
        fi
        hyprctl hyprsunset gamma "$next" >/dev/null
    fi
    notify_waybar
}

toggle_dim() {
    ensure_hyprsunset
    local gamma
    gamma="$(get_gamma)"
    if (( gamma < 100 )); then
        hyprctl hyprsunset gamma 100 >/dev/null
    else
        hyprctl hyprsunset gamma "$GAMMA_DIM_PRESET" >/dev/null
    fi
    notify_waybar
}

toggle_warm() {
    ensure_hyprsunset
    local temp
    temp="$(get_temp)"
    if (( temp <= 4500 )); then
        hyprctl hyprsunset temperature "$TEMP_DAY" >/dev/null
    else
        hyprctl hyprsunset temperature "$TEMP_WARM" >/dev/null
    fi
    notify_waybar
}

reset_sunset() {
    ensure_hyprsunset
    hyprctl hyprsunset gamma 100 >/dev/null
    hyprctl hyprsunset temperature "$TEMP_DAY" >/dev/null
    notify_waybar
}

case "${1:---status}" in
    --status|status)
        print_status
        ;;
    up)
        step_up
        ;;
    down)
        step_down
        ;;
    toggle-dim)
        toggle_dim
        ;;
    toggle-warm)
        toggle_warm
        ;;
    reset)
        reset_sunset
        ;;
    *)
        echo "Usage: $0 {--status|up|down|toggle-dim|toggle-warm|reset}" >&2
        exit 1
        ;;
esac
