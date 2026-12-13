#!/usr/bin/env bash
# Çalan şarkının ilerlemesini basar: {"perc":42,"pos":"1:23","len":"3:45"}
out=$(playerctl -p spotify,%any metadata --format '{{position}} {{mpris:length}} {{duration(position)}} {{duration(mpris:length)}}' 2>/dev/null)
read -r p l ph lh <<< "$out"
if [[ -n "$l" && "$l" -gt 0 ]]; then
    printf '{"perc":%d,"pos":"%s","len":"%s"}\n' "$((p * 100 / l))" "$ph" "$lh"
else
    echo '{"perc":0,"pos":"0:00","len":"0:00"}'
fi
