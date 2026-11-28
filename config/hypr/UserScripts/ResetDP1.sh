#!/usr/bin/env bash
# Workaround for the USB-C portable monitor on DP-1 (NVIDIA + Hyprland).
#
# Right after Hyprland starts, the NVIDIA driver accepts the first frame on
# DP-1 and then rejects every following commit (EINVAL). The panel stays
# frozen on that early frame, which looks flipped/zoomed. A clean DPMS
# off -> on of the output recovers it.
#
# This watches DP-1 for a while, resets it only when it is actually stuck
# (commits being rejected), re-checks, and retries if needed.
# Log: ~/.cache/hypr/ResetDP1.log
#
# Usage: ResetDP1.sh [output] [watch-seconds]
#   Started from lua/startup.lua at login and whenever a monitor is plugged
#   in. Run it by hand if the monitor ever freezes again.

OUTPUT="${1:-DP-1}"
WATCH="${2:-60}"
MAX_RESETS=5

LOG="$HOME/.cache/hypr/ResetDP1.log"
HLOG="$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/hyprland.log"
mkdir -p "${LOG%/*}"

log() { printf '%s [%s] %s\n' "$(date '+%F %T')" "$$" "$*" >> "$LOG"; }

# One instance at a time (login and monitor.added can both start it).
exec 9>"$XDG_RUNTIME_DIR/ResetDP1.lock"
flock -n 9 || exit 0

connected() { hyprctl monitors all -j 2>/dev/null | grep -q "\"name\": \"$OUTPUT\""; }

# Stuck = within one second, Hyprland keeps re-trying a modeset of $OUTPUT
# and the driver keeps rejecting it.
stuck() {
    local start new fails modesets
    start=$(stat -c %s "$HLOG")
    sleep 1
    new=$(tail -c +"$((start + 1))" "$HLOG" 2>/dev/null)
    fails=$(grep -c 'failed to commit' <<<"$new")
    modesets=$(grep -c "Modesetting $OUTPUT " <<<"$new")
    (( fails >= 10 && modesets >= 5 ))
}

reset_output() {
    hyprctl eval "hl.dispatch(hl.dsp.dpms({ action = 'off', monitor = '$OUTPUT' }))" >>"$LOG" 2>&1
    sleep 1
    hyprctl eval "hl.dispatch(hl.dsp.dpms({ action = 'on', monitor = '$OUTPUT' }))" >>"$LOG" 2>&1
    sleep 2
}

# Stronger recovery for when DPMS off/on is not enough (seen 2026-11-28 after
# a re-plug: commits kept failing even while DPMS was off). Disabling the
# output and enabling it again, with HDR/wide colour off, cleared it. The
# other fields (mode, position, transform) are kept from monitors.lua.
reenable_output() {
    hyprctl eval "hl.monitor({ output = '$OUTPUT', disabled = true })" >>"$LOG" 2>&1
    sleep 2
    hyprctl eval "hl.monitor({ output = '$OUTPUT', disabled = false, supports_hdr = -1, supports_wide_color = -1, cm = 'srgb', bitdepth = 8 })" >>"$LOG" 2>&1
    sleep 4
}

log "started: output=$OUTPUT watch=${WATCH}s"

if [[ ! -r "$HLOG" ]]; then
    log "Hyprland log not readable ($HLOG); doing one blind reset"
    connected && reset_output
    exit 0
fi

deadline=$((SECONDS + WATCH))
until connected; do
    (( SECONDS >= deadline )) && { log "$OUTPUT not connected; nothing to do"; exit 0; }
    sleep 1
done

resets=0
while (( SECONDS < deadline )); do
    stuck || continue
    if (( resets >= MAX_RESETS )); then
        log "$OUTPUT still stuck after $resets resets; giving up"
        exit 1
    fi
    resets=$((resets + 1))
    if (( resets <= 2 )); then
        log "$OUTPUT stuck (driver rejecting commits) -> DPMS off/on, attempt $resets"
        reset_output
    else
        log "$OUTPUT still stuck -> disable/enable output, attempt $resets"
        reenable_output
    fi
done

if stuck; then
    log "finished: $OUTPUT STILL STUCK after $resets reset(s)"
    exit 1
fi
log "finished: $OUTPUT healthy ($resets reset(s))"
