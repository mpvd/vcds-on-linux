#!/bin/bash
# Start VCDS with Wine debug channels and write the output to a log file.
# Bottles does not pass WINEDEBUG to Wine, so this starts the runner directly on the bottle's prefix.
# Usage: vcds-wine-debug.sh [CHANNELS]      default CHANNELS: +timestamp,+hid  (USB HID reports, ~1 MB/min)
set -u
. "$(dirname "$0")/common.sh"
CHANNELS="${1:-+timestamp,+hid}"
check_idle
LOG="$LOGDIR/vcds-debug_$(date +%Y%m%d_%H%M%S).log"
echo "Log: $LOG"
in_bottles "cd '$PREFIX/drive_c/Ross-Tech/VCDS' && export WINEPREFIX='$PREFIX' WINEDLLOVERRIDES='mscoree,mshtml=' WINEDEBUG='$CHANNELS'
  '$RUNNER/bin/wine' VCDS.EXE; '$RUNNER/bin/wineserver' -w" >"$LOG" 2>&1
echo "VCDS closed. Log: $LOG ($(du -h "$LOG" | cut -f1))"
