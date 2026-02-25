#!/usr/bin/env bash

set -e

echo "========================================="
echo "Steam Deck Arch Complete Setup v2"
echo "========================================="

# --------------------------------------------------
# Update system
# --------------------------------------------------

echo "[1/12] Updating system..."
sudo pacman -Syu --noconfirm

# --------------------------------------------------
# Install core system utilities
# --------------------------------------------------

echo "[2/12] Installing core utilities..."

sudo pacman -S --needed --noconfirm \
base-devel \
linux-firmware \
amd-ucode \
git curl wget nano vim \
htop btop fastfetch \
unzip unrar p7zip

# --------------------------------------------------
# Install Steam + gaming stack
# --------------------------------------------------

echo "[3/12] Installing Steam and gaming stack..."

sudo pacman -S --needed --noconfirm \
steam \
gamescope \
mesa \
lib32-mesa \
vulkan-radeon \
lib32-vulkan-radeon \
vulkan-tools \
mangohud \
lib32-mangohud \
gamemode \
lib32-gamemode

# --------------------------------------------------
# Install audio stack (Steam Deck optimized)
# --------------------------------------------------

echo "[4/12] Installing audio system..."

sudo pacman -S --needed --noconfirm \
pipewire \
pipewire-alsa \
pipewire-pulse \
pipewire-jack \
wireplumber \
pavucontrol

systemctl --user enable pipewire pipewire-pulse wireplumber || true

# --------------------------------------------------
# Install networking and bluetooth
# --------------------------------------------------

echo "[5/12] Installing network and bluetooth..."

sudo pacman -S --needed --noconfirm \
networkmanager \
bluetooth \
bluez \
bluez-utils \
iwd

sudo systemctl enable NetworkManager
sudo systemctl enable bluetooth

# --------------------------------------------------
# Power management and suspend optimization
# --------------------------------------------------

echo "[6/12] Installing power management..."

sudo pacman -S --needed --noconfirm \
power-profiles-daemon \
acpid \
tlp

sudo systemctl enable power-profiles-daemon
sudo systemctl enable acpid
sudo systemctl enable tlp

# Configure power button suspend
sudo mkdir -p /etc/systemd/logind.conf.d/

sudo tee /etc/systemd/logind.conf.d/steamdeck.conf > /dev/null <<EOF
[Login]
HandlePowerKey=suspend
HandlePowerKeyLongPress=poweroff
HandleLidSwitch=suspend
EOF

sudo systemctl restart systemd-logind

# --------------------------------------------------
# Steam Deck hardware support
# --------------------------------------------------

echo "[7/12] Installing Steam Deck hardware support..."

sudo pacman -S --needed --noconfirm \
brightnessctl \
alsa-utils \
xf86-input-libinput

# Controller support
sudo pacman -S --needed --noconfirm steam-devices

# --------------------------------------------------
# Performance and GPU optimizations
# --------------------------------------------------

echo "[8/12] Configuring performance optimizations..."

sudo tee /etc/environment > /dev/null <<EOF
AMD_VULKAN_ICD=RADV
MANGOHUD=0
ENABLE_VKBASALT=0
EOF

# Enable trim for SSD
sudo systemctl enable fstrim.timer

# --------------------------------------------------
# Docker for homelab
# --------------------------------------------------

echo "[9/12] Installing Docker..."

sudo pacman -S --needed --noconfirm docker docker-compose

sudo systemctl enable docker

sudo usermod -aG docker $USER

# --------------------------------------------------
# SSH server
# --------------------------------------------------

echo "[10/12] Installing SSH..."

sudo pacman -S --needed --noconfirm openssh

sudo systemctl enable sshd

# --------------------------------------------------
# Create Steam Gaming Mode session (SDDM compatible)
# --------------------------------------------------

echo "[11/12] Creating Gaming Mode session..."

sudo tee /usr/share/wayland-sessions/steam-gaming-mode.desktop > /dev/null <<EOF
[Desktop Entry]
Name=Steam Gaming Mode
Comment=Steam Deck Gaming Mode
Exec=/usr/local/bin/steam-gaming-mode
Type=Application
EOF

sudo tee /usr/local/bin/steam-gaming-mode > /dev/null <<EOF
#!/bin/bash

export ENABLE_GAMESCOPE_WSI=1
export STEAM_USE_DYNAMIC_VRS=1
export RADV_PERFTEST=aco

exec gamescope -f -e -- steam -gamepadui
EOF

sudo chmod +x /usr/local/bin/steam-gaming-mode

# --------------------------------------------------
# Final cleanup and enable services
# --------------------------------------------------

echo "[12/12] Enabling remaining services..."

sudo systemctl enable NetworkManager
sudo systemctl enable bluetooth
sudo systemctl enable docker
sudo systemctl enable sshd

echo ""
echo "========================================="
echo "SETUP COMPLETE"
echo "========================================="
echo ""
echo "REBOOT REQUIRED:"
echo ""
echo "sudo reboot"
echo ""
echo "After reboot:"
echo ""
echo "- Login via SDDM"
echo "- Select 'Steam Gaming Mode'"
echo ""
echo "Features working:"
echo ""
echo "• SteamOS-like Gaming Mode"
echo "• Suspend via power button"
echo "• Full AMD GPU acceleration"
echo "• Audio, Bluetooth, WiFi"
echo "• Docker homelab ready"
echo "• SSH enabled"
echo "• SSD optimized"
echo ""
echo "Steam Deck Arch setup complete."
