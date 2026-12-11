#!/usr/bin/env bash
set -euo pipefail

RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
STATE_FILE="$RUNTIME_DIR/hypridle-brightness.saved"
PID_FILE="$RUNTIME_DIR/hypridle-dim.pid"

STEPS=50
STEP_DELAY="0.16"   # ~8 seconds smooth perceptual fade

restore_brightness() {
    if [[ -f "$PID_FILE" ]]; then
        local old_pid
        old_pid="$(cat "$PID_FILE" 2>/dev/null || true)"
        if [[ -n "$old_pid" && "$old_pid" != "$$" ]] && kill -0 "$old_pid" 2>/dev/null; then
            kill -TERM "$old_pid" 2>/dev/null || true
            for _ in 1 2 3 4 5; do
                kill -0 "$old_pid" 2>/dev/null || break
                sleep 0.02
            done
        fi
        rm -f "$PID_FILE"
    fi

    if [[ -f "$STATE_FILE" ]]; then
        local saved
        saved="$(cat "$STATE_FILE" 2>/dev/null || true)"
        rm -f "$STATE_FILE"
        if [[ "$saved" =~ ^[0-9]+$ ]]; then
            brightnessctl -q set "$saved"
        fi
    fi
}

dim_and_lock() {
    if pidof hyprlock >/dev/null 2>&1; then
        exit 0
    fi

    if [[ -f "$PID_FILE" ]]; then
        local old_pid
        old_pid="$(cat "$PID_FILE" 2>/dev/null || true)"
        if [[ -n "$old_pid" && "$old_pid" != "$$" ]] && kill -0 "$old_pid" 2>/dev/null; then
            kill -TERM "$old_pid" 2>/dev/null || true
        fi
    fi

    echo "$$" > "$PID_FILE"
    local sleep_pid=""
    cleanup() {
        [[ -n "$sleep_pid" ]] && kill "$sleep_pid" 2>/dev/null || true
        rm -f "$PID_FILE"
        exit 0
    }
    trap cleanup TERM INT

    local current max target
    current="$(brightnessctl get)"
    max="$(brightnessctl max)"

    if [[ ! -f "$STATE_FILE" ]]; then
        echo "$current" > "$STATE_FILE"
    fi

    target=$(( max / 100 ))
    if (( target < 1 )); then
        target=1
    fi
    if (( current <= target )); then
        target=1
    fi

    if (( current > target )); then
        local levels
        levels="$(awk -v start="$current" -v end="$target" -v steps="$STEPS" '
            BEGIN {
                s_lin = start ^ (1.0 / 2.2)
                e_lin = end   ^ (1.0 / 2.2)
                for (i = 1; i <= steps; i++) {
                    t = i / steps
                    val = int(((s_lin + (e_lin - s_lin) * t) ^ 2.2) + 0.5)
                    if (val < end) val = end
                    print val
                }
            }
        ')"

        local lvl prev="$current"
        while IFS= read -r lvl; do
            if (( lvl != prev )); then
                brightnessctl -q set "$lvl"
                prev="$lvl"
            fi
            sleep "$STEP_DELAY" &
            sleep_pid=$!
            wait "$sleep_pid" 2>/dev/null || true
            sleep_pid=""
        done <<< "$levels"
    fi

    rm -f "$PID_FILE"
    trap - TERM INT

    if ! pidof hyprlock >/dev/null 2>&1; then
        hyprlock &
    fi
}

case "${1:-lock}" in
    lock)
        dim_and_lock
        ;;
    restore)
        restore_brightness
        ;;
    *)
        echo "Usage: $0 {lock|restore}" >&2
        exit 1
        ;;
esac
