#!/usr/bin/env bash
# Punkt dotfiles installer for Arch Linux.
#
#   git clone https://github.com/mostefa-laoumir/punkt-dots.git ~/punkt-dots && cd ~/punkt-dots && ./install.sh
#
# Options:
#   --no-packages   do not install packages (only put the files in place)
#   --no-sddm       do not touch the login screen (the only step besides packages that needs sudo)
#   --no-icons      do not download the Papirus icon set (~35 MB)
#
# Anything it replaces in ~/.config is first moved to ~/.config/pre-punkt-backup-<date>/.
# Run it as your normal user, not as root.

set -euo pipefail
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OLD_HOME="/home/moosty"                      # the home path the files were saved with
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP="$HOME/.config/pre-punkt-backup-$STAMP"
PKGS=1; SDDM=1; ICONS=1
for a in "$@"; do
    case "$a" in
        --no-packages) PKGS=0 ;;
        --no-sddm)     SDDM=0 ;;
        --no-icons)    ICONS=0 ;;
        -h|--help)     sed -n '2,13p' "$0"; exit 0 ;;
        *) echo "unknown option: $a"; exit 1 ;;
    esac
done
say()  { printf '\n\033[1m● %s\033[0m\n' "$*"; }
warn() { printf '\033[31m! %s\033[0m\n' "$*"; }
[[ $EUID -eq 0 ]] && { warn "run this as your normal user, not root"; exit 1; }
command -v pacman >/dev/null || { warn "this installer is for Arch Linux (pacman not found)"; exit 1; }

# ---------------------------------------------------------------- packages
if (( PKGS )); then
    say "Installing packages from the official repos"
    sudo pacman -Sy --needed --noconfirm git base-devel rsync curl
    mapfile -t avail < <(comm -12 <(sort -u "$REPO/packages/pacman.txt") <(pacman -Slq | sort -u))
    mapfile -t gone  < <(comm -23 <(sort -u "$REPO/packages/pacman.txt") <(pacman -Slq | sort -u))
    (( ${#gone[@]} )) && warn "not in the repos any more, skipped: ${gone[*]}"
    (( ${#avail[@]} )) && sudo pacman -S --needed --noconfirm "${avail[@]}"

    say "Installing AUR packages"
    if ! command -v yay >/dev/null; then
        tmp="$(mktemp -d)"; git clone --depth 1 https://aur.archlinux.org/yay-bin.git "$tmp/yay-bin"
        (cd "$tmp/yay-bin" && makepkg -si --noconfirm); rm -rf "$tmp"
    fi
    failed=()
    while read -r p; do
        [[ -z $p || $p == *-debug || $p == yay-bin ]] && continue
        pacman -Qq "$p" >/dev/null 2>&1 && continue
        yay -S --needed --noconfirm "$p" || failed+=("$p")
    done < "$REPO/packages/aur.txt"
    (( ${#failed[@]} )) && warn "could not install from the AUR (install by hand if you need them): ${failed[*]}"
fi

# ---------------------------------------------------------------- config files
say "Placing config files (old ones go to $BACKUP)"
mkdir -p "$HOME/.config" "$BACKUP"
for src in "$REPO"/config/*; do
    name="$(basename "$src")"
    [[ -e $HOME/.config/$name ]] && mv "$HOME/.config/$name" "$BACKUP/"
    cp -a "$src" "$HOME/.config/$name"
done
ln -sfn "$HOME/.config/waybar/configs/[TOP] Punkt" "$HOME/.config/waybar/config"
ln -sfn "$HOME/.config/waybar/style/Punkt.css"     "$HOME/.config/waybar/style.css"
chmod +x "$HOME"/.config/punkt/scripts/* "$HOME/.config/punkt/restore-old-look.sh" \
         "$HOME"/.config/hypr/scripts/* "$HOME"/.config/hypr/UserScripts/* "$HOME/.config/hypr/initial-boot.sh" 2>/dev/null || true
touch "$HOME/.config/hypr/.initial_startup_done"      # keeps the stock first-boot script from re-theming

if [[ $HOME != "$OLD_HOME" ]]; then
    say "Rewriting $OLD_HOME -> $HOME inside the config files"
    for name in "$REPO"/config/*; do
        grep -rIlZ -- "$OLD_HOME" "$HOME/.config/$(basename "$name")" 2>/dev/null | xargs -0 -r sed -i "s|$OLD_HOME|$HOME|g"
    done
fi

# ---------------------------------------------------------------- fonts, wallpapers
say "Fonts and wallpapers"
mkdir -p "$HOME/.local/share/fonts" "$HOME/Pictures/wallpapers/punkt"
cp -a "$REPO/fonts/Doto" "$HOME/.local/share/fonts/"
fc-cache -f "$HOME/.local/share/fonts" || true
cp -a "$REPO"/wallpapers/*.png "$HOME/Pictures/wallpapers/punkt/"
mkdir -p "$HOME/Pictures/wallpapers/punkt/light"
cp -a "$REPO"/wallpapers/light/*.png "$HOME/Pictures/wallpapers/punkt/light/"
ln -sfn . "$HOME/Pictures/wallpapers/punkt/current"     # theme.sh points this at the dark or light set

# ---------------------------------------------------------------- shell
say "zsh prompt"
if [[ ! -d $HOME/.oh-my-zsh ]]; then
    git clone --depth 1 https://github.com/ohmyzsh/ohmyzsh.git "$HOME/.oh-my-zsh" || warn "could not fetch oh-my-zsh"
fi
ZC="$HOME/.oh-my-zsh/custom"
mkdir -p "$ZC/themes" "$ZC/plugins"
cp "$REPO/home/punkt.zsh-theme" "$ZC/themes/"
[[ -d $ZC/plugins/zsh-autosuggestions ]]     || git clone --depth 1 https://github.com/zsh-users/zsh-autosuggestions "$ZC/plugins/zsh-autosuggestions" || true
[[ -d $ZC/plugins/zsh-syntax-highlighting ]] || git clone --depth 1 https://github.com/zsh-users/zsh-syntax-highlighting "$ZC/plugins/zsh-syntax-highlighting" || true
[[ -e $HOME/.zshrc ]] && cp -a "$HOME/.zshrc" "$BACKUP/zshrc"
sed "s|$OLD_HOME|$HOME|g" "$REPO/home/zshrc" > "$HOME/.zshrc"
[[ $SHELL == */zsh ]] || warn "your login shell is not zsh; run: chsh -s /usr/bin/zsh"

# ---------------------------------------------------------------- icons
if (( ICONS )); then
    say "Papirus icons with grey folders (into ~/.local/share/icons)"
    I="$HOME/.local/share/icons"; mkdir -p "$I"
    if [[ ! -d $I/Papirus-Dark ]]; then
        tmp="$(mktemp -d)"
        if curl -fsSL -o "$tmp/p.tar.gz" https://github.com/PapirusDevelopmentTeam/papirus-icon-theme/archive/refs/heads/master.tar.gz; then
            tar -xzf "$tmp/p.tar.gz" -C "$tmp" --strip-components=1 papirus-icon-theme-master/Papirus papirus-icon-theme-master/Papirus-Dark
            mv "$tmp/Papirus" "$tmp/Papirus-Dark" "$I/"
        else
            warn "could not download Papirus; icons left as they are"
        fi
        rm -rf "$tmp"
    fi
    if [[ -d $I/Papirus ]]; then
        while IFS= read -r l; do
            t="$(readlink "$l")"
            [[ $t == *-blue* ]] || continue
            nt="${t/-blue/-grey}"
            [[ -e "$(dirname "$l")/$nt" ]] && ln -sfn "$nt" "$l"
        done < <(find "$I/Papirus" -path '*/places/*' -type l)
        gtk-update-icon-cache -q -f "$I/Papirus" 2>/dev/null || true
        gtk-update-icon-cache -q -f "$I/Papirus-Dark" 2>/dev/null || true
    fi
fi

# ---------------------------------------------------------------- look settings
say "GTK settings"
if command -v gsettings >/dev/null; then
    gsettings set org.gnome.desktop.interface gtk-theme 'adw-gtk3-dark' || true
    gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark' || true
    gsettings set org.gnome.desktop.interface font-name 'Space Grotesk 11' || true
    gsettings set org.gnome.desktop.interface monospace-font-name 'JetBrains Mono 11' || true
    [[ -d $HOME/.local/share/icons/Papirus-Dark ]] && gsettings set org.gnome.desktop.interface icon-theme 'Papirus-Dark' || true
fi

# ---------------------------------------------------------------- login screen
if (( SDDM )); then
    say "Login screen (needs sudo)"
    T=/usr/share/sddm/themes/simple_sddm_2
    sudo mkdir -p /usr/share/sddm/themes /etc/sddm.conf.d
    [[ -d $T ]] && sudo mv "$T" "$T.pre-punkt-$STAMP"
    sudo cp -a "$REPO/sddm/simple_sddm_2" "$T"
    sudo chown -R "$USER:$USER" "$T"
    printf '[Theme]\nCurrent=simple_sddm_2\n' | sudo tee /etc/sddm.conf.d/zz-punkt.conf >/dev/null
    if [[ -f /etc/sddm.conf ]] && grep -q '^Current=' /etc/sddm.conf; then
        sudo sed -i 's|^Current=.*|Current=simple_sddm_2|' /etc/sddm.conf
    fi
    systemctl is-enabled sddm >/dev/null 2>&1 || sudo systemctl enable sddm || warn "could not enable sddm"
fi

echo on > "$HOME/.config/punkt/desk-clock"
say "Done."
cat <<MSG
Log out and back in (or reboot) to get the full look.

Switch between dark and light with Super+T (or: ~/.config/punkt/scripts/theme.sh toggle).

Things to check on a new machine:
  - Monitors: ~/.config/hypr/monitors.lua describes the old three-screen layout.
    Open "Monitor layout" (nwg-displays) to redo it. lua/monitor_fixes.lua only
    affects an output named DP-1.
  - Battery / backlight names (BAT1, nvidia_0) are in the Waybar and swaync configs.
  - Undo: your previous files are in $BACKUP
MSG
