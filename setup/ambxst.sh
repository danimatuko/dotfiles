#!/usr/bin/env bash
# Standalone desktop profile for a fresh Arch installation.
set -euo pipefail
cd "$(dirname "$0")/.."
profile="$PWD/config/ambxst-desktop"
walls="$HOME/Pictures/Wallpapers"
repo="$HOME/.local/src/ambxst"
state="$HOME/.cache/ambxst/wallpapers.json"

if (( EUID == 0 )); then
	echo "Run as your desktop user with sudo access." >&2
	exit 1
fi
for path in "$HOME/.config/"{hypr,ambxst,wezterm} "$walls" "$repo" "$state" /etc/systemd/system/display-manager.service; do
	if [[ -e $path || -L $path ]]; then
		echo "Fresh installs only: $path already exists. Stopping before making changes." >&2
		exit 1
	fi
done

echo "Install Hyprland, COSMIC Greeter, Ambxst (including AUR dependencies) and desktop apps?"
echo "Ambxst configures NetworkManager and Bluetooth and may stop iwd."
read -rp "Continue? [y/N] " answer
[[ $answer =~ ^[Yy]$ ]] || exit 0
sudo pacman -S --needed base-devel git curl wget unzip jq fontconfig \
	hyprland cosmic-greeter networkmanager bluez bluez-utils pipewire-pulse \
	wezterm dolphin obsidian vivaldi xdg-desktop-portal-hyprland xdg-desktop-portal-gtk

mkdir -p "$HOME/.config" "$HOME/.local/src" "$HOME/Pictures" "$(dirname "$state")"
git clone https://github.com/shell-ninja/Wallpapers.git "$walls"
git -C "$walls" checkout --detach 74b2e52abc242c19a5c3125906623deb12fd9981
test -r "$walls/retro-truck.png"

# Use the same shell sources and release binary as the captured desktop.
git clone https://github.com/Axenide/Ambxst.git "$repo"
git -C "$repo" checkout --detach bbef2ed289b60f5730f3c3e04d6c72a610efae69
(
	cd "$repo"
	sed -e 's|Ambxst/releases/latest/download|Ambxst/releases/download/1.4.2|' \
		-e 's| get.axeni.de/axctl| https://get.axeni.de/axctl|' install.sh | bash
)
command -v ambxst
command -v qs

if ! fc-match -f '%{family}' 'OpenMono Nerd' | grep -q 'OpenMono Nerd'; then
	(
		dir=$(mktemp -d)
		trap 'rm -rf "$dir"' EXIT
		url=https://github.com/anomalyco/openmono/releases
		version=$(curl -fsSL https://api.github.com/repos/anomalyco/openmono/releases/latest | jq -er '.tag_name | ltrimstr("v")')
		name="OpenMonoNerd-$version"
		curl -fsSL "$url/download/v$version/$name.zip" -o "$dir/font.zip"
		unzip -q "$dir/font.zip" "$name/*.ttf" -d "$dir"
		mkdir -p "$HOME/.local/share/fonts"
		cp -r "$dir/$name" "$HOME/.local/share/fonts/"
		fc-cache "$HOME/.local/share/fonts"
	)
fi

for app in hypr ambxst wezterm; do
	ln -sT "$profile/$app" "$HOME/.config/$app"
done
jq -n --arg dir "$walls" '{wallPath:$dir, currentWall:($dir+"/retro-truck.png"),
	matugenScheme:"scheme-tonal-spot", activeColorPreset:"", tintEnabled:false,
	perScreenWallpapers:{}}' > "$state"
sudo systemctl enable NetworkManager bluetooth cosmic-greeter
sudo systemctl set-default graphical.target
echo "Reboot and select Hyprland. Press Super+Shift+R after Ambxst starts on first login."
