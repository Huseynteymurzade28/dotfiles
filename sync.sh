#!/usr/bin/env bash
# Gerçek config'leri $HOME'dan bu repoya kopyalar, kişisel verileri maskeler
# ve sızıntı kontrolü yapar. Değişiklikten sonra: ./sync.sh && git add -A && git commit
set -euo pipefail

REPO="$(cd "$(dirname "$0")" && pwd)"
PATTERNS="${DOTFILES_PRIVATE_PATTERNS:-$HOME/.config/dotfiles-private-patterns}"

# Paylaşılan dosya/klasörler ($HOME'a göre)
PATHS=(
  .zshrc .bashrc .bash_profile .profile .gitconfig
  .config/fish/config.fish .config/fish/auto-Niri.fish .config/fish/conf.d
  .config/niri
  .config/inir/config.json .config/inir/plugins
  .config/kitty/kitty.conf .config/kitty/current-theme.conf .config/kitty/theme.conf
  .config/foot .config/starship .config/oh-my-posh
  .config/fastfetch/config.jsonc
  .config/btop/btop.conf .config/btop/themes
  .config/cava/config .config/cava/shaders .config/cava/themes
  .config/yazi .config/mpv .config/matugen
  .config/gtk-3.0/settings.ini .config/gtk-3.0/gtk.css .config/gtk-3.0/colors.css .config/gtk-3.0/assets
  .config/gtk-4.0/settings.ini .config/gtk-4.0/gtk.css .config/gtk-4.0/colors.css
  .config/qt5ct .config/qt6ct .config/Kvantum .config/fontconfig
  .config/zed/settings.json .config/zed/themes
  .config/rofi/config.rasi .config/rofi/themes
  .config/systemd/user/inir.service
  .config/systemd/user/obsidian-steam-sync.service .config/systemd/user/obsidian-steam-sync.timer
  .config/xdg-desktop-portal
  .config/eww
)

# Eski kopyaları temizle (repo araçlarını koru)
find "$REPO" -mindepth 1 -maxdepth 1 \
  ! -name .git ! -name sync.sh ! -name install.sh ! -name README.md ! -name .gitignore \
  -exec rm -rf {} +

cd "$HOME"
for p in "${PATHS[@]}"; do
  [[ -e "$p" ]] || { echo "atlandı (yok): $p"; continue; }
  rsync -aR --copy-links \
    --exclude='*.bak*' --exclude='*.old' --exclude='*.before-*' --exclude='*.lock' \
    --exclude='.git' --exclude='__pycache__' \
    "$p" "$REPO/"
done

cd "$REPO"

# ── Maskeleme ────────────────────────────────────────────────────────────────
# Kabuk dosyaları: ev dizinini $HOME yap
for f in .zshrc .bashrc .bash_profile .profile .config/fish/config.fish .config/fish/conf.d/*.fish; do
  [[ -f $f ]] && sed -i "s#$HOME#\$HOME#g" "$f"
done
# systemd: %h = ev dizini
sed -i "s#$HOME#%h#g" .config/systemd/user/*.service 2>/dev/null || true
# Diğer her şey: ~ ile değiştir
grep -rlF "$HOME" . --exclude-dir=.git --exclude=sync.sh | xargs -r sed -i "s#$HOME#~#g"

# .gitconfig: kimlik ve özel sunucu bilgileri çıkarılır
python3 - .gitconfig <<'PY'
import re, sys
p = sys.argv[1]
s = open(p).read()
sections = re.split(r'(?m)^(?=\[)', s)
keep = [x for x in sections if not x.startswith('[user]') and 'ts.net' not in x]
out = ''.join(keep).rstrip() + '\n\n# Kimlik bilgilerin ~/.gitconfig.local içinde:\n#   [user]\n#       name = ...\n#       email = ...\n[include]\n\tpath = ~/.gitconfig.local\n'
open(p, 'w').write(out)
PY

# inir: hotspot şifresi, konum, API anahtarları, wallpaper yolu
python3 - .config/inir/config.json <<'PY'
import json, sys
p = sys.argv[1]
d = json.load(open(p))
def scrub(o):
    if isinstance(o, dict):
        for k, v in o.items():
            kl = k.lower()
            if kl in ("password", "apikey", "api_key", "token", "userid", "username") and isinstance(v, str) and v not in ("", "[unset]"):
                o[k] = ""
            elif kl in ("manuallat", "manuallon", "lat", "lon", "latitude", "longitude") and isinstance(v, (int, float)):
                o[k] = 0
            elif kl == "city" and isinstance(v, str):
                o[k] = ""
            else:
                scrub(v)
    elif isinstance(o, list):
        for v in o: scrub(v)
scrub(d)
json.dump(d, open(p, 'w'), indent=4, ensure_ascii=False)
open(p, 'a').write('\n')
PY

# eww: sabit şehir yerine IP'den otomatik konum; kullanıcı adı genel
sed -i -E '/To pin a city/s#weather\.py [A-Za-z]+#weather.py <City>#; /To pin a city/!s#scripts/weather\.py [A-Za-z]+"#scripts/weather.py"#; s#(defvar user )"[^"]*"#\1"user"#' .config/eww/eww.yuck
sed -i -E '1s#^// .* dosyasından#// <wallpaper> dosyasından#' .config/eww/colors.scss
sed -i "s#── $(whoami) ─#── kişisel ─#" .config/niri/config.d/90-user-extra.kdl

# ── Sızıntı kontrolü ─────────────────────────────────────────────────────────
fail=0
check() { # $1 = kalıp (sabit metin)
  if grep -rniF --exclude-dir=.git -- "$1" . >/dev/null; then
    echo "SIZINTI: '$1' şu dosyalarda bulundu:"; grep -rlniF --exclude-dir=.git -- "$1" . | sed 's/^/   /'
    fail=1
  fi
}
if [[ -f "$PATTERNS" ]]; then
  while IFS= read -r pat; do
    [[ -z "$pat" || "$pat" == \#* ]] && continue
    check "$pat"
  done < "$PATTERNS"
else
  echo "UYARI: $PATTERNS yok, kişisel kalıp kontrolü yapılmadı."
fi
# Genel gizli anahtar biçimleri
if grep -rnIE --exclude-dir=.git --exclude=sync.sh \
  'gh[pousr]_[A-Za-z0-9]{30,}|github_pat_|sk-[A-Za-z0-9_-]{20,}|AIza[0-9A-Za-z_-]{30,}|xox[abpr]-|-----BEGIN [A-Z ]*PRIVATE KEY|AKIA[0-9A-Z]{16}|"(password|apiKey|token)": *"[^"]+"' . ; then
  echo "SIZINTI: anahtar/şifre benzeri değer bulundu (yukarıda)."; fail=1
fi
# E-posta adresleri
if grep -rnIoE --exclude-dir=.git '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}' . | grep -vE 'noreply|example\.(com|org)|with\.rezky@gmail\.com'; then
  echo "UYARI: e-posta adresi bulundu (yukarıda), kontrol et."; fail=1
fi

if (( fail )); then echo "❌ Sızıntı kontrolü başarısız — commit etme."; exit 1; fi
echo "✅ Senkronize edildi, sızıntı bulunmadı."
