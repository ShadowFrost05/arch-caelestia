# 1. Записываем обновлённый setup.sh в твой локальный репозиторий
printf '#!/usr/bin/env bash
set -e

echo "==> [1/5] Создаём контрольный снимок Snapper..."
sudo snapper -c root create -d "Before sincore-post-install" 2>/dev/null || true

echo "==> [2/5] Меняем временный ly на SDDM + тему Caelestia..."
sudo systemctl disable ly@tty2.service 2>/dev/null || sudo systemctl disable ly.service 2>/dev/null || true
sudo pacman -Rns --noconfirm ly 2>/dev/null || true
sudo pacman -S --needed --noconfirm sddm qt6-svg qt6-virtualkeyboard qt6-multimedia-ffmpeg
yay -S --needed --noconfirm caelestia-sddm-locklike-git

sudo mkdir -p /etc/sddm.conf.d
printf "[Theme]\\nCurrent=caelestia\\n" | sudo tee /etc/sddm.conf.d/theme.conf > /dev/null
sudo systemctl enable sddm.service

echo "==> [3/5] Ставим твой софт и курсор..."
sudo pacman -S --needed --noconfirm \
    zed \
    loupe \
    clapper \
    libreoffice-fresh \
    libreoffice-fresh-ru

yay -S --needed --noconfirm \
    vesktop-bin \
    pear-desktop-bin \
    bibata-cursor-theme-bin

echo "==> [4/5] Записываем конфиги Caelestia (165Hz, Alt+Shift, Bibata, Zen, Zed, хоткеи)..."
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
mkdir -p ~/.config/caelestia

cp "$SCRIPT_DIR/hypr-user.lua" ~/.config/caelestia/hypr-user.lua
cp "$SCRIPT_DIR/hypr-vars.lua" ~/.config/caelestia/hypr-vars.lua

gsettings set org.gnome.desktop.interface cursor-theme "Bibata-Modern-Classic" 2>/dev/null || true
gsettings set org.gnome.desktop.interface cursor-size 24 2>/dev/null || true

echo "==> [5/5] Привязываем Snapper к Limine..."
if sudo test -f /boot/limine.conf || sudo test -d /boot/EFI/arch-limine; then
    sudo pacman -S --needed --noconfirm inotify-tools
    yay -S --needed --noconfirm limine-mkinitcpio-hook limine-snapper-sync
    sudo test -f /boot/EFI/arch-limine/limine.conf && sudo mv /boot/EFI/arch-limine/limine.conf /boot/limine.conf
    echo '\''ESP_PATH="/boot"'\'' | sudo tee /etc/default/limine > /dev/null
    sudo systemctl enable --now limine-snapper-sync.service
    sudo limine-snapper-sync
fi

echo "==> Готово! Перезагрузи систему (reboot)."
' > ~/arch-caelestia/setup.sh

chmod +x ~/arch-caelestia/setup.sh

# 2. Доустанавливаем loupe, clapper и libreoffice прямо сейчас на текущую систему
sudo pacman -S --needed loupe clapper libreoffice-fresh libreoffice-fresh-ru

# 3. Пушим обновлённый скрипт в твой репозиторий на GitHub
cd ~/arch-caelestia
git add setup.sh
git commit -m "Add loupe, clapper and libreoffice-fresh to setup.sh"
git push
