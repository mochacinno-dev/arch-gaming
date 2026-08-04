#!/bin/bash

set -e

clear

echo "============================================"
echo "   Arch Linux Gaming & Workstation Setup"
echo "============================================"
echo
echo "This script will:"
echo " - Enable multilib"
echo " - Update the system"
echo " - Install yay (if needed)"
echo " - Detect your GPU(s) automatically"
echo " - Install gaming packages"
echo " - Install workstation applications"
echo " - Install selected AUR packages"
echo
read -rp "Continue? [y/n] " ans

if [[ "$ans" != "y" ]]; then
    echo "Bye!"
    exit 0
fi

echo
echo "==> Enabling multilib..."

sudo cp /etc/pacman.conf /etc/pacman.conf.bak

sudo sed -i '/^\#\[multilib\]/,/^\#Include/s/^#//' /etc/pacman.conf

echo
echo "==> Updating package databases..."
sudo pacman -Syyu --noconfirm

echo
echo "==> Installing required build tools..."
sudo pacman -S --needed --noconfirm \
    base-devel \
    git

echo
echo "==> Installing yay..."

if ! command -v yay >/dev/null 2>&1; then
    TEMP_DIR=$(mktemp -d)

    git clone https://aur.archlinux.org/yay.git "$TEMP_DIR/yay"

    pushd "$TEMP_DIR/yay" >/dev/null
    makepkg -si --noconfirm
    popd >/dev/null

    rm -rf "$TEMP_DIR"
else
    echo "yay is already installed."
fi

echo
echo "==> Detecting GPU(s)..."

GPU_INFO=$(lspci)

AMD_FOUND=false
NVIDIA_FOUND=false
INTEL_FOUND=false

if echo "$GPU_INFO" | grep -Ei "VGA|3D|Display" | grep -qiE "AMD|ATI"; then
    AMD_FOUND=true
fi

if echo "$GPU_INFO" | grep -Ei "VGA|3D|Display" | grep -qi "NVIDIA"; then
    NVIDIA_FOUND=true
fi

if echo "$GPU_INFO" | grep -Ei "VGA|3D|Display" | grep -qi "Intel"; then
    INTEL_FOUND=true
fi

GPU_PACKAGES=(
    mesa
    lib32-mesa
    vulkan-icd-loader
    lib32-vulkan-icd-loader
)

if $AMD_FOUND; then
    echo "AMD GPU detected."
    GPU_PACKAGES+=(
        vulkan-radeon
        lib32-vulkan-radeon
    )
fi

if $INTEL_FOUND; then
    echo "Intel GPU detected."
    GPU_PACKAGES+=(
        vulkan-intel
        lib32-vulkan-intel
    )
fi

if $NVIDIA_FOUND; then
    echo "NVIDIA GPU detected."
    GPU_PACKAGES+=(
        nvidia
        nvidia-utils
        lib32-nvidia-utils
    )
fi

echo
echo "==> Installing GPU drivers..."

sudo pacman -S --needed --noconfirm "${GPU_PACKAGES[@]}"

echo
echo "==> Installing repository packages..."

sudo pacman -S --needed --noconfirm \
    gamemode \
    lib32-gamemode \
    steam \
    blender \
    libreoffice-still \
    audacity \
    vlc \
    vlc-plugins \
    neovim \
    kitty \
    zed

echo
echo "==> Installing AUR packages..."

yay -S --needed --noconfirm \
    xpadneo-dkms \
    github-desktop \
    pince \
    vesktop-bin

echo
echo "============================================"
echo "Installation complete!"
echo "============================================"
echo
echo "Installed:"
echo " - yay"
echo " - gamemode"
echo " - steam"
echo " - blender"
echo " - libreoffice-still"
echo " - audacity"
echo " - vlc + plugins"
echo " - neovim"
echo " - kitty"
echo " - zed"
echo " - github-desktop"
echo " - pince"
echo " - vesktop-bin"
echo " - xpadneo-dkms"
echo
echo "Reboot is recommended."
