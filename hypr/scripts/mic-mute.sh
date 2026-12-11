#!/usr/bin/env bash
set -euo pipefail

is_muted() {
    local status
    status="$(wpctl get-volume @DEFAULT_AUDIO_SOURCE@ 2>/dev/null || true)"
    [[ "$status" == *"[MUTED]"* ]]
}

if [[ "${1:-}" == "--status" ]]; then
    if is_muted; then
        printf '{"text":"󰍭  Mic Muted","tooltip":"Microphone is muted (click to unmute)","class":"muted"}\n'
    else
        printf '{"text":"󰍬","tooltip":"Microphone active (click to mute)","class":"unmuted"}\n'
    fi
    exit 0
fi

if [[ "${1:-}" != "--sync" ]]; then
    wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle
fi

if is_muted; then
    brightnessctl -d platform::micmute set 1 >/dev/null
else
    brightnessctl -d platform::micmute set 0 >/dev/null
fi

pkill -RTMIN+10 waybar 2>/dev/null || true
