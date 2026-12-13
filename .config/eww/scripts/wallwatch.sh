#!/usr/bin/env bash
# KDE wallpaper ayarını izler; değişince theme.py ile colors.scss'i yeniden üretir.
# (inotifywait kurulu olmadığı için mtime'ı 2 saniyede bir kontrol eder.)
DIR="$(dirname "$(realpath "$0")")"
RC="$HOME/.config/plasma-org.kde.plasma.desktop-appletsrc"
last=""
while true; do
    m=$(stat -c %Y "$RC" 2>/dev/null)
    if [[ "$m" != "$last" ]]; then
        last="$m"
        # Tema değiştiyse eww'yi yeniden yükle (bu script de yeniden başlar ama
        # yeni örnekte tema aynı olduğu için döngüye girmez)
        [[ -n "$(python3 "$DIR/theme.py" 2>/dev/null)" ]] && eww reload
        echo "$m"
    fi
    sleep 2
done
