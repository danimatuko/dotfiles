#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export HOME="$tmp/home" XDG_RUNTIME_DIR="$tmp/run" PATH="$tmp/bin:/usr/bin"
unset XDG_CONFIG_HOME XDG_DATA_HOME XDG_STATE_HOME XDG_CACHE_HOME HYPRLAND_INSTANCE_SIGNATURE
mkdir -p "$HOME/.config" "$tmp/bin" "$XDG_RUNTIME_DIR"
chmod 700 "$XDG_RUNTIME_DIR"
printf '#!/bin/bash\nexit 99\n' > "$tmp/bin/sudo"
chmod +x "$tmp/bin/sudo"
echo personal > "$HOME/.bashrc"
mkdir -p "$HOME/.config/opencode"
echo local > "$HOME/.config/opencode/service.json"
./install.sh <<< 5
./install.sh <<< $'2\nn'
[[ ! -e $HOME/.config/fish ]]
./install.sh --core <<< n
grep -q personal "$HOME/.bashrc"
./install.sh --core <<< y
grep -q personal "$HOME"/dotfiles_backup_*/.bashrc
./install.sh --core </dev/null
[[ $HOME/.bashrc -ef config/.bashrc && $HOME/.config/wezterm -ef config/wezterm ]]
grep -qx local "$HOME/.config/opencode/service.json"
for file in AGENTS.md cli.json opencode.jsonc commands skills; do
	[[ -L $HOME/.config/opencode/$file ]]
	[[ $HOME/.config/opencode/$file -ef config/opencode/$file ]]
done
[[ -f $HOME/.config/opencode/skills/commit/SKILL.md ]]
for path in .tmux.conf .zshrc .config/{zsh,ghostty,kitty,zellij}; do
	[[ ! -e $HOME/$path && ! -L $HOME/$path ]]
done
[[ $HOME/.config/git/hooks/conventional-commits -ef config/git/hooks/conventional-commits ]]
[[ -x $HOME/.config/git/hooks/conventional-commits ]]
[[ ! -e $HOME/.config/hypr && ! -e $HOME/.config/ambxst ]]

entry="$HOME/.config/hypr/hyprland.lua"
mkdir -p "${entry%/*}"
echo '-- other shell' > "$entry"
echo 'dofile(os.getenv("HOME") .. "/.config/personal-hypr/init.lua")' >> "$entry"
echo '-- custom input' > "${entry%/*}/input.lua"
./install.sh --hyprland <<< n
grep -q 'custom input' "${entry%/*}/input.lua"
if grep -q 'require' "$entry"; then exit 1; fi
./install.sh --hyprland <<< $'y\ny'
for file in environment.lua autostart.lua binds.lua input.lua monitors.lua decoration.lua; do
	[[ ${entry%/*}/$file -ef config/hypr/$file ]]
done
grep -q 'custom input' "$HOME"/dotfiles_backup_*/.config/hypr/input.lua
./install.sh --hyprland </dev/null
[[ $(grep -c 'require("binds")' "$entry") == 1 ]]
[[ $(grep -c 'require("environment")' "$entry") == 1 ]]
grep -q 'other shell' "$entry"

echo 'invalid lua!' > "$entry"
if ./install.sh --hyprland <<< y &>/dev/null; then exit 1; fi
[[ $(<"$entry") == 'invalid lua!' ]]

# Upgrade the old Ambxst directory link without touching other desktops.
export HOME="$tmp/upgrade"
mkdir -p "$HOME/.config"
dir="$HOME/.config/hypr"
old="$PWD/desktop/ambxst/config/hypr"
ln -s "$tmp/unmanaged" "$dir"
if ./install.sh --hyprland <<< y &>/dev/null; then exit 1; fi
[[ $(readlink "$dir") == "$tmp/unmanaged" ]]
ln -sfnT "$old" "$dir"
Hyprland --verify-config -c "$dir/hyprland.lua"
./install.sh --hyprland <<< n
[[ $(readlink "$dir") == "$old" ]]
./install.sh --hyprland <<< y
[[ $dir -ef config/hypr ]]
[[ $(readlink "$HOME"/dotfiles_backup_*/.config/hypr) == "$old" ]]
./install.sh --hyprland </dev/null

# Exercise the Arch flow without privilege, network or real service changes.
export HOME="$tmp/arch"
mkdir -p "$HOME/Pictures/Wallpapers" "$HOME/.local/src/ambxst/.git"
source desktop/ambxst/version.conf
printf '#!/bin/bash\necho %s\n' "$revision" > "$tmp/bin/git"
printf '#!/bin/bash\necho "$*" >> "$HOME/operations"\n' > "$tmp/bin/sudo"
printf '#!/bin/bash\necho "OpenMono Nerd"\n' > "$tmp/bin/fc-match"
printf '#!/bin/bash\nexit 1\n' > "$tmp/bin/pgrep"
printf '#!/bin/bash\nexit 99\n' > "$tmp/bin/curl"
printf '#!/bin/bash\nexit 0\n' > "$tmp/bin/ambxst"
cp "$tmp/bin/ambxst" "$tmp/bin/qs"
printf '#!/bin/bash\nread -r checksum file\n[[ $1 == -c && $2 == --status && $file == */ambxst ]]\n' > "$tmp/bin/sha256sum"
chmod +x "$tmp/bin/"*
./install.sh --desktop <<< y
grep -q 'pacman .*libcanberra .*sound-theme-freedesktop' "$HOME/operations"
[[ $HOME/.config/hypr/hyprland.lua -ef config/hypr/hyprland.lua ]]
./install.sh --hyprland </dev/null
[[ ! -e $HOME/.config/fish && -s $HOME/.config/ambxst/binds.json ]]
./install.sh --all <<< y > "$tmp/all.log"
grep -Fq '[6/6]' "$tmp/all.log"
./install.sh <<< $'1\ny' > "$tmp/menu.log"
grep -Fq '[6/6] Linking personal configurations' "$tmp/menu.log"
grep -q 'Setup complete' "$tmp/menu.log"
[[ $HOME/.config/fish -ef config/fish && $HOME/.config/hypr -ef config/hypr ]]
grep -q 'systemctl enable NetworkManager bluetooth' "$HOME/operations"
grep -q 'pacman .*neovim' "$HOME/operations"
echo 'Installer checks passed'
