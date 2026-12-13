#!/usr/bin/env bash
# Açık kalma süresini kısa biçimde basar: "3d 4h", "2h 15m", "12m".
s=$(cut -d. -f1 /proc/uptime)
d=$((s / 86400)) h=$((s % 86400 / 3600)) m=$((s % 3600 / 60))
if   (( d > 0 )); then echo "${d}d ${h}h"
elif (( h > 0 )); then echo "${h}h ${m}m"
else                   echo "${m}m"
fi
