#!/usr/bin/env bash
# Bu repodaki config'leri $HOME'a kopyalar; üzerine yazılan dosyaların yedeğini alır.
# Kullanım: ./install.sh            (hepsi)
#           ./install.sh .config/niri .config/kitty   (sadece seçilenler)
set -euo pipefail
REPO="$(cd "$(dirname "$0")" && pwd)"
BACKUP="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
cd "$REPO"

if (( $# )); then targets=("$@"); else
  mapfile -t targets < <(find . -mindepth 1 -maxdepth 1 ! -name .git ! -name '*.sh' ! -name README.md ! -name .gitignore -printf '%P\n')
fi

for t in "${targets[@]}"; do
  while IFS= read -r f; do
    dest="$HOME/$f"
    if [[ -e "$dest" ]] && ! cmp -s "$f" "$dest"; then
      mkdir -p "$BACKUP/$(dirname "$f")"; cp -a "$dest" "$BACKUP/$f"
    fi
    mkdir -p "$(dirname "$dest")"; cp -a "$f" "$dest"
  done < <(find "$t" -type f)
done

[[ -d "$BACKUP" ]] && echo "Eski dosyalar yedeklendi: $BACKUP"
[[ -f "$HOME/.gitconfig.local" ]] || echo "Not: git kimliğin için ~/.gitconfig.local oluştur ([user] name/email)."
echo "Tamam."
