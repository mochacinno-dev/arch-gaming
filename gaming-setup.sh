#!/bin/bash

clear
echo "Welcome! This is a small gaming setup for Arch."
echo "Do you allow doing the following actions?:"
echo "1. Installing gamemode"
echo "2. Installing xpadneo-dkms"
echo "3. Installing lib32-gamemode"
echo "4. Installing mesa, lib32-mesa, vulkan-radeon, lib32-vulkan-radeon"
echo "[y/n] "
read -r ans

if [[ "$ans" == "y" ]]; then
    sudo pacman -S gamemode lib32-gamemode mesa lib32-mesa vulkan-radeon lib32-vulkan-radeon && yay -S xpadneo-dkms
else
    echo "Bye!"
fi
