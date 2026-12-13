#!/usr/bin/env python3
# Wallpaper'dan renk paleti çıkarıp colors.scss yazar; değiştiyse stdout'a bir satır basar.
# Kullanım: theme.py [resim]   — resim verilmezse KDE'nin mevcut wallpaper'ı kullanılır.
import colorsys, configparser, os, sys
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "colors.scss"
APPLETSRC = Path.home() / ".config/plasma-org.kde.plasma.desktop-appletsrc"


def kde_wallpaper():
    # Containment'lar arasından org.kde.image eklentisinin Image= değerini al
    for line in APPLETSRC.read_text(errors="ignore").splitlines():
        if line.startswith("Image="):
            p = line[6:].strip().removeprefix("file://")
            if os.path.isfile(p):
                return p
    return None


def hls(h, l, s):
    r, g, b = colorsys.hls_to_rgb(h % 1.0, max(0, min(1, l)), max(0, min(1, s)))
    return "#%02x%02x%02x" % (round(r * 255), round(g * 255), round(b * 255))


def hue_dist(a, b):
    d = abs(a - b) % 1.0
    return min(d, 1 - d)


def palette(path):
    im = Image.open(path).convert("RGB")
    im.thumbnail((200, 200))
    q = im.quantize(colors=20, method=Image.Quantize.MEDIANCUT)
    pal = q.getpalette()
    total = im.width * im.height
    out = []
    for count, idx in q.getcolors():
        r, g, b = (c / 255 for c in pal[idx * 3: idx * 3 + 3])
        h, l, s = colorsys.rgb_to_hls(r, g, b)
        out.append({"pop": count / total, "h": h, "l": l, "s": s,
                    "chroma": max(r, g, b) - min(r, g, b)})
    return out


def build(path):
    cols = palette(path)

    # Vurgu renkleri: canlı + yaygın renkler, birbirinden farklı tonlarda
    vivid = sorted((c for c in cols if c["chroma"] > 0.12),
                   key=lambda c: c["chroma"] * c["pop"] ** 0.5, reverse=True)
    accents = []
    for c in vivid:
        if all(hue_dist(c["h"], a["h"]) > 0.1 for a in accents):
            accents.append(c)
        if len(accents) == 4:
            break
    if not accents:  # tamamen gri bir wallpaper
        accents = [{"h": 0.6, "s": 0.5}]
    step = 0
    while len(accents) < 4:  # eksikleri ana vurgunun tonunu döndürerek tamamla
        step += 1
        a = accents[0]
        accents.append({"h": a["h"] + 0.09 * (step if step % 2 else -step), "s": a["s"]})

    def bright(c):  # koyu zemin üzerinde okunur pastel tona çek
        return hls(c["h"], 0.72, min(max(c["s"], 0.45), 0.85))

    # Sıcak renk (güneş ikonu, tarih noktası): sarı/turuncuya en yakın aday
    warm_src = [c for c in vivid if 0.03 < c["h"] < 0.18]
    warm = (hls(warm_src[0]["h"], 0.78, max(warm_src[0]["s"], 0.6)) if warm_src
            else hls(0.11, 0.78, 0.7))

    # Zemin: baskın rengin tonunda, düşük doygunlukta koyu bir renk
    dom = max(cols, key=lambda c: c["pop"] * (1 if c["chroma"] > 0.08 else 0.3))
    bh, bs = dom["h"], min(max(dom["s"], 0.15), 0.3)

    # Bulut rengi: yeterince yaygın en açık renk, neredeyse beyaza çekilmiş
    light = max((c for c in cols if c["pop"] > 0.02), key=lambda c: c["l"])

    v = {
        "base":     hls(bh, 0.15, bs),
        "surface0": hls(bh, 0.22, bs),
        "surface1": hls(bh, 0.29, bs),
        "overlay":  hls(bh, 0.50, bs * 0.6),
        "subtext":  hls(bh, 0.74, bs * 0.8),
        "text":     hls(bh, 0.87, bs * 1.2),
        "cloud":    hls(light["h"], 0.94, min(light["s"], 0.4)),
        "shade":    hls(bh, 0.10, 0.6),
        "accent":   bright(accents[0]),
        "accent2":  bright(accents[1]),
        "accent3":  bright(accents[2]),
        "accent4":  bright(accents[3]),
        "warm":     warm,
    }
    lines = [f"// {path} dosyasından scripts/theme.py ile üretildi — elle düzenleme"]
    lines += [f"${k}: {val};" for k, val in v.items()]
    return "\n".join(lines) + "\n"


def main():
    path = sys.argv[1] if len(sys.argv) > 1 else kde_wallpaper()
    if not path:
        sys.exit("wallpaper bulunamadı")
    scss = build(path)
    # Sadece değiştiyse yaz, yoksa eww boşuna yeniden yüklenir
    if not OUT.exists() or OUT.read_text() != scss:
        OUT.write_text(scss)
        print(f"tema güncellendi: {path}")


if __name__ == "__main__":
    main()
