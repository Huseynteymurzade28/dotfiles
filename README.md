# dotfiles

Arch Linux + [niri](https://github.com/YaLTeR/niri) + iNiR (quickshell) masaüstü ayarlarım.

| | |
|---|---|
| **Compositor** | niri (`.config/niri`) |
| **Shell/bar** | iNiR (`.config/inir/config.json`) |
| **Masaüstü widget'ları** | eww (`.config/eww`) |
| **Terminal** | kitty, foot |
| **Kabuk** | fish (+ bash/zsh), starship |
| **Başlatıcı** | rofi |
| **Renkler** | matugen (Material You, wallpaper'dan) |
| **Diğer** | btop, cava, fastfetch, yazi, zed, GTK/Qt temaları |

## Kurulum

```sh
git clone https://github.com/Huseynteymurzade28/dotfiles ~/dotfiles
cd ~/dotfiles
./install.sh                      # hepsi
./install.sh .config/niri .config/kitty   # ya da sadece istediklerin
```

`install.sh` üzerine yazdığı dosyaların yedeğini `~/.dotfiles-backup/` altına alır.

Notlar:
- Git kimliği repoda yok; `~/.gitconfig.local` içine `[user]` bölümünü kendin ekle.
- Hava durumu konumu boş bırakıldı; iNiR ayarlarından ya da `eww.yuck` içinden şehrini gir.
- Wallpaper yolları senin sistemine göre değişmeli.

## Güncelleme (kendim için)

```sh
./sync.sh && git add -A && git commit -m "güncelleme" && git push
```

`sync.sh` dosyaları `$HOME`'dan kopyalar, kişisel verileri (şifreler, konum, e-posta, özel sunucular) maskeler
ve repo dışındaki `~/.config/dotfiles-private-patterns` listesine göre sızıntı kontrolü yapar;
bir şey bulursa hata verir.
