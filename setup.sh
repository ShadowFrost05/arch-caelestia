#!/usr/bin/env bash
set -e

echo "==> [1/6] Создаём контрольный снимок Snapper..."
sudo snapper -c root create -d "Before sincore-post-install" 2>/dev/null || true

echo "==> [2/6] Меняем временный ly на SDDM (Wayland) + тему Caelestia..."
sudo systemctl disable ly@tty2.service 2>/dev/null || sudo systemctl disable ly.service 2>/dev/null || true
sudo pacman -Rns --noconfirm ly 2>/dev/null || true
sudo pacman -S --needed --noconfirm sddm weston qt6-svg qt6-virtualkeyboard qt6-multimedia-ffmpeg
yay -S --needed --noconfirm caelestia-sddm-locklike-git

sudo mkdir -p /etc/sddm.conf.d
printf "[Theme]
Current=caelestia
" | sudo tee /etc/sddm.conf.d/theme.conf > /dev/null
printf "[General]
DisplayServer=wayland
GreeterEnvironment=QT_WAYLAND_SHELL_INTEGRATION=layer-shell

[Wayland]
CompositorCommand=weston --shell=kiosk
" | sudo tee /etc/sddm.conf.d/10-wayland.conf > /dev/null
sudo systemctl enable sddm.service

echo "==> [3/6] Ставим софт, курсор и службы печати..."
sudo pacman -S --needed --noconfirm \
    zed \
    loupe \
    clapper \
    libreoffice-fresh \
    libreoffice-fresh-ru \
    cups \
    avahi \
    nss-mdns

yay -S --needed --noconfirm \
    vesktop-bin \
    pear-desktop-bin \
    bibata-cursor-theme-bin

sudo systemctl enable --now cups.service avahi-daemon.service
sudo usermod -aG lp,sys "$USER"

echo "==> [4/6] Записываем конфиги Caelestia (165Hz, Alt+Shift, Bibata, Zen, Zed, кэш шейдеров)..."
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
mkdir -p ~/.config/caelestia

cp "$SCRIPT_DIR/hypr-user.lua" ~/.config/caelestia/hypr-user.lua
cp "$SCRIPT_DIR/hypr-vars.lua" ~/.config/caelestia/hypr-vars.lua

gsettings set org.gnome.desktop.interface cursor-theme "Bibata-Modern-Classic" 2>/dev/null || true
gsettings set org.gnome.desktop.interface cursor-size 24 2>/dev/null || true

echo "==> [5/6] Привязываем Snapper к Limine..."
if sudo test -f /boot/limine.conf || sudo test -d /boot/EFI/arch-limine; then
    sudo pacman -S --needed --noconfirm inotify-tools
    yay -S --needed --noconfirm limine-mkinitcpio-hook limine-snapper-sync
    sudo test -f /boot/EFI/arch-limine/limine.conf && sudo mv /boot/EFI/arch-limine/limine.conf /boot/limine.conf
    echo 'ESP_PATH="/boot"' | sudo tee /etc/default/limine > /dev/null
sudo systemctl enable --now limine-snapper-sync.service
sudo limine-snapper-sync
fi

echo "==> [6/6] Готово! Перезагрузи систему (reboot)."
