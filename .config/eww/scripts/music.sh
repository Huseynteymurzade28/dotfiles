#!/usr/bin/env bash
# playerctl metadata değişikliklerini izler, kapak resmini önbelleğe indirir ve eww için JSON basar.
CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/eww"
mkdir -p "$CACHE"
FALLBACK="$(dirname "$(realpath "$0")")/../images/no-cover.svg"

esc() { python3 -c 'import json,sys; print(json.dumps(sys.stdin.read().rstrip("\n")))'; }

emit() {
    local status title artist art cover
    status=$(playerctl -p spotify,%any status 2>/dev/null || echo "Stopped")
    title=$(playerctl -p spotify,%any metadata title 2>/dev/null)
    artist=$(playerctl -p spotify,%any metadata artist 2>/dev/null)
    art=$(playerctl -p spotify,%any metadata mpris:artUrl 2>/dev/null)
    cover="$FALLBACK"
    if [[ -n "$art" ]]; then
        if [[ "$art" == file://* ]]; then
            cover="${art#file://}"
        else
            local f="$CACHE/cover-$(printf '%s' "$art" | md5sum | cut -c1-12).jpg"
            [[ -s "$f" ]] || curl -sfL --max-time 5 "$art" -o "$f"
            [[ -s "$f" ]] && cover="$f"
        fi
    fi
    local active=true
    [[ -z "$title" || "$status" == "Stopped" ]] && active=false
    printf '{"active":%s,"status":"%s","title":%s,"artist":%s,"cover":%s}\n' \
        "$active" "$status" "$(printf '%s' "$title" | esc)" "$(printf '%s' "$artist" | esc)" \
        "$(printf '%s' "$cover" | esc)"
}

emit
playerctl -p spotify,%any --follow metadata --format '{{status}}{{title}}{{mpris:artUrl}}' 2>/dev/null |
    while read -r _; do emit; done
