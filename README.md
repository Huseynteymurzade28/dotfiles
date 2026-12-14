# dotfiles

My Arch Linux + [niri](https://github.com/YaLTeR/niri) + iNiR (quickshell) desktop setup.

| | |
|---|---|
| **Compositor** | niri (`.config/niri`) |
| **Shell/bar** | iNiR (`.config/inir/config.json`) |
| **Desktop widgets** | eww (`.config/eww`) |
| **Terminal** | kitty, foot |
| **Shell** | fish (+ bash/zsh), starship |
| **Launcher** | rofi |
| **Colors** | matugen (Material You, generated from the wallpaper) |
| **Other** | btop, cava, fastfetch, yazi, zed, GTK/Qt themes |

## Installation

```sh
git clone https://github.com/Huseynteymurzade28/dotfiles ~/dotfiles
cd ~/dotfiles
./install.sh                      # everything
./install.sh .config/niri .config/kitty   # or only the ones you want
```

`install.sh` backs up any files it overwrites to `~/.dotfiles-backup/`.

Notes:
- Git identity is not in the repo; add your own `[user]` section to `~/.gitconfig.local`.
- The weather location is left empty; set your city in the iNiR settings or in `eww.yuck`.
- Wallpaper paths need to be adjusted for your system.

## Updating (for myself)

```sh
./sync.sh && git add -A && git commit -m "update" && git push
```

`sync.sh` copies the files from `$HOME`, masks personal data (passwords, location, email, private servers),
and runs a leak check against the `~/.config/dotfiles-private-patterns` list kept outside the repo;
it exits with an error if anything is found.
