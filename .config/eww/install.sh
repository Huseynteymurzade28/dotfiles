#!/usr/bin/env bash
# eww config'ini ~/.config/eww'e bağlar ve KDE oturum açılışında başlatır.
set -e
DIR="$(cd "$(dirname "$0")" && pwd)"

if [[ -e ~/.config/eww && ! -L ~/.config/eww ]]; then
    mv ~/.config/eww ~/.config/eww.bak.$(date +%s)
fi
ln -sfn "$DIR" ~/.config/eww

# İlk renk paletini mevcut wallpaper'dan üret
python3 "$DIR/scripts/theme.py" || true

mkdir -p ~/.config/autostart
cat > ~/.config/autostart/eww-desk.desktop <<DESKTOP
[Desktop Entry]
Type=Application
Name=eww desk
Exec=sh -c "eww daemon && sleep 1 && eww open desk"
X-KDE-autostart-phase=2
DESKTOP

echo "Kuruldu. Başlatmak için: eww daemon && eww open desk"
