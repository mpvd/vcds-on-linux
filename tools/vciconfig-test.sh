#!/bin/bash
# Start only VCIConfig.exe (VCDS Options -> Config) for a few seconds with +syslink and report whether it hangs.
# Wine >= 11.21 hangs in SYSLINK_Render (100 % CPU, no window); 11.13-11.18 opens normally.
# Usage: vciconfig-test.sh [SECONDS]   (default 20; the HEX-V2 may stay plugged in, nothing is written to it)
set -u
. "$(dirname "$0")/common.sh"
SECS="${1:-20}"
check_idle
LOG="$LOGDIR/vciconfig_$(basename "$RUNNER")_$(date +%H%M%S).log"
# Start, wait and stop inside ONE Flatpak instance: each instance has its own wineserver.
in_bottles "cd '$PREFIX/drive_c/Ross-Tech/VCDS' && export WINEPREFIX='$PREFIX' WINEDLLOVERRIDES='mscoree,mshtml='
  WINEDEBUG='+timestamp,+syslink' '$RUNNER/bin/wine' 'VCIConfig\\VCIConfig.exe' &
  sleep $SECS; '$RUNNER/bin/wineserver' -k; wait" >"$LOG" 2>&1 &
sleep $(( SECS / 2 ))
CPU=$(ps -eo pcpu,comm | awk '/VCIConfig/ {print int($1); exit}')
wait
LAST=$(grep -a 'trace:syslink' "$LOG" | tail -1 | sed 's/.*trace:syslink://' | cut -c1-90)
echo "VCIConfig CPU after $(( SECS / 2 )) s: ${CPU:-?} %"
echo "Last SysLink trace: $LAST"
if [ "${CPU:-0}" -ge 80 ] && echo "$LAST" | grep -q SYSLINK_ParseText; then echo "=> HANGS (SysLink regression)"; else echo "=> looks OK (window should have appeared)"; fi
echo "Log: $LOG"
