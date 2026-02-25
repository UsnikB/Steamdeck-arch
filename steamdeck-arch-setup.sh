#!/usr/bin/env bash

# Steam Deck Arch Linux Complete Setup Script
# Author: Usnik Steam Deck Setup
# Purpose: Convert Arch → SteamOS-like system with full persistence + homelab support

set -e

echo "============================================="
echo "Steam Deck Arch Setup Script Starting"
echo "============================================="

# --------------------------------------------------
# Update system
# --------------------------------------------------

echo "[1/10] Updating system..."
sudo pacman -Syu --noconfirm

# --------------------------------------------------
# Install core packages
# --------------------------------------------------

echo "[2/10] Installing core gaming packages..."

sudo pacman -S --needed --noconfirm \
    steam \
    gamescope \
    mangohud \
    gamemode \
    mesa \
    lib32-mesa \
    vulkan-radeon \
    lib32-vulkan-radeon \
    vulkan-tools \
    networkmanager \
    pipewire \
    wireplumber \
    power-profiles-daemon \
    bluez \
    bluez-utils \
    docker \
    docker-compose \
    git \
    curl \
    wget \
    nano \
    htop \
    fastfetch \
    btop

# --------------------------------------------------
# Enable essential services
# --------------------------------------------------

echo "[3/10] Enabling system services..."

sudo systemctl enable NetworkManager
sudo systemctl enable bluetooth
sudo systemctl enable power-profiles-daemon
sudo systemctl enable docker

# --------------------------------------------------
# Configure suspend on power button
# --------------------------------------------------

echo "[4/10] Configuring power button suspend..."

sudo mkdir -p /etc/systemd/logind.conf.d/

sudo tee /etc/systemd/logind.conf.d/steamdeck.conf > /dev/null <<EOF
[Login]
HandlePowerKey=suspend
HandlePowerKeyLongPress=poweroff
HandleLidSwitch=suspend
EOF

sudo systemctl restart systemd-logind

# --------------------------------------------------
# Install Steam Deck specific tools (optional)
# --------------------------------------------------

echo "[5/10] Installing Steam Deck specific optimizations..."

sudo pacman -S --needed --noconfirm \
    acpid \
    brightnessctl

sudo systemctl enable acpid

# --------------------------------------------------
# Create Gaming Mode launcher
# --------------------------------------------------

echo "[6/10] Creating Steam Gaming Mode launcher..."

mkdir -p ~/.local/bin

cat > ~/.local/bin/steam-gaming-mode <<EOF
#!/bin/bash
export ENABLE_GAMESCOPE_WSI=1
export STEAM_USE_DYNAMIC_VRS=1

gamescope -f -e \
    --steam \
    -- steam -gamepadui
EOF

chmod +x ~/.local/bin/steam-gaming-mode

# --------------------------------------------------
# Create desktop entry for Gaming Mode
# --------------------------------------------------

echo "[7/10] Creating desktop shortcut..."

mkdir -p ~/.local/share/applications

cat > ~/.local/share/applications/steam-gaming-mode.desktop <<EOF
[Desktop Entry]
Name=Steam Gaming Mode
Exec=$HOME/.local/bin/steam-gaming-mode
Type=Application
Comment=Launch Steam in Gaming Mode
EOF

# --------------------------------------------------
# Docker permissions
# --------------------------------------------------

echo "[8/10] Configuring Docker permissions..."

sudo usermod -aG docker $USER

# --------------------------------------------------
# Enable SSH (for homelab)
# --------------------------------------------------

echo "[9/10] Enabling SSH server..."

sudo pacman -S --needed --noconfirm openssh
sudo systemctl enable sshd

# --------------------------------------------------
# Final optimizations
# --------------------------------------------------

echo "[10/10] Final optimizations..."

sudo systemctl enable fstrim.timer

# --------------------------------------------------

echo "============================================="
echo "Setup Complete!"
echo "============================================="

echo ""
echo "IMPORTANT:"
echo "Reboot your system now:"
echo ""
echo "sudo reboot"
echo ""
echo "After reboot, launch gaming mode with:"
echo ""
echo "steam-gaming-mode"
echo ""
echo "Or from application menu: Steam Gaming Mode"
echo ""
echo "Your Steam Deck is now:"
echo "• Fully persistent Arch system"
echo "• SteamOS-like gaming capable"
echo "• Homelab ready (Docker, SSH)"
echo ""
