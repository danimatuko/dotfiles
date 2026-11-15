#!/bin/bash
set -e

echo "[INFO] Installing compositor and portal stack via yay..."

yay -S --noconfirm --needed \
  hyprland \
  hyprpm \
  xdg-desktop-portal-hyprland \
  xdg-desktop-portal-gtk

echo "[OK] Desktop stack installed successfully."
