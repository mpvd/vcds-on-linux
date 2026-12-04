#!/bin/bash
# Turn a Wine +hid log into one line per 64-byte HID report: "<time> OUT|IN <64 bytes hex>".
# Usage: hid-log-to-text.sh LOGFILE [FROM_TIME [TO_TIME]]   (times as in the log, e.g. 7474.0 7480.0)
# OUT = PC -> adapter (report ID 01), IN = adapter -> PC (report ID 02). A login packet shows up as three OUT
# reports "01 3c 01 03 04 86 80 80 …", "01 3c 02 03 …", "01 0e 03 03 …" (Wine <= 11.12: "01 10 03 03 …").
set -u
LOG="$1"; FROM="${2:-0}"; TO="${3:-999999999}"
LC_ALL=C awk -F: -v a="$FROM" -v b="$TO" '$1+0>=a && $1+0<=b' "$LOG" |
LC_ALL=C awk '/hid_internal_dispatch write output report/ {d="OUT"; split($1,t,":"); n=0; next}
  /deliver_next_report device .* input report/ {d="IN "; split($1,t,":"); n=0; next}
  (/hid_internal_dispatch [0-9a-f]{8} /||/deliver_next_report [0-9a-f]{8} /) && d!="" {
    sub(/^.*(dispatch|report) [0-9a-f]{8}  /,""); b=b" "$0; n++
    if (n==4) {printf "%s %s%s\n", t[1], d, b; b=""; d=""} }'
