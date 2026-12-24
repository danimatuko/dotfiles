#!/usr/bin/env bash
# Dispatch one installation mode, chosen by flag or interactive menu.
set -euo pipefail

root=$(dirname "$(realpath "$0")")
use_gum=false
if [[ -t 0 && -t 1 && ${TERM:-dumb} != dumb ]] && command -v gum >/dev/null; then
	use_gum=true
fi

heading() {
	if $use_gum; then
		gum style --bold --foreground 81 -- "$*"
	else
		printf '\n%s\n' "$*"
	fi
}

stage=0
step() {
	stage=$((stage + 1))
	heading "[$stage/$total] $*"
}

die() { echo "Error: $*" >&2; exit 1; }
exists() { [[ -e $1 || -L $1 ]]; }
confirm() {
	local reply
	if $use_gum; then
		gum confirm --default=false "$1"
		return
	fi
	read -rp "$1 [y/N] " reply && [[ $reply =~ ^[yY]$ ]]
}

choose_mode() {
	local choice i
	local options=("Complete environment" "Personal configurations" "Hyprland preferences" "Ambxst desktop" "Exit")
	local flags=(--all --core --hyprland --desktop)
	if $use_gum; then
		choice=$(gum choose --header "Select installation mode" "${options[@]}") || exit 0
	else
		for i in "${!options[@]}"; do printf '  %d. %s\n' "$((i+1))" "${options[i]}"; done
		while read -rp "Choose [1-5]: " i; do
			if [[ $i =~ ^[1-5]$ ]]; then choice=${options[i-1]}; break; fi
			echo "Enter a number from 1 to 5."
		done
	fi
	for i in "${!flags[@]}"; do
		if [[ ${choice:-} == "${options[i]}" ]]; then mode=${flags[i]}; return; fi
	done
	exit 0
}

source "$root/setup/links.sh"
source "$root/setup/desktop.sh"

(( EUID != 0 )) || die "Run as your regular user."
(( $# <= 1 )) || die "Choose one installation mode."
mode=${1:-}
heading "Dani's dotfiles  ·  Arch Linux / Hyprland"
if [[ -z $mode ]]; then choose_mode; fi

total=1
trap 'rc=$?; if (( rc != 0 && stage > 0 )); then echo "Installation stopped at step $stage/$total. See the error above." >&2; fi' EXIT
case $mode in
	--core|--hyprland)
		if [[ $mode == --core ]]; then
			echo "Link app settings and personal commands. Existing files prompt before replacement."
		else
			echo "Link personal Hyprland overrides and offer to load them in your Lua config."
		fi
		if (( $# == 0 )); then confirm "Continue?" || exit 0; fi
		if [[ $mode == --core ]]; then
			step "Linking personal configurations"
			link_core
		else
			step "Setting up Hyprland preferences"
			link_hyprland
		fi
		;;
	--desktop|--all)
		command -v pacman >/dev/null || die "Desktop installation requires Arch or an Arch-based distro."
		if pgrep -u "$UID" -x Hyprland >/dev/null; then die "Log out of Hyprland first."; fi
		total=5
		if [[ $mode == --all ]]; then total=6; fi
		install_desktop
		if [[ $mode == --all ]]; then
			step "Linking personal configurations"
			link_core
		fi
		;;
	*) die "Usage: ./install.sh [--core|--hyprland|--desktop|--all]" ;;
esac
heading "Setup complete"
if [[ $mode == --desktop || $mode == --all ]]; then
	echo "Reboot into Hyprland. Reload with Super+Shift+R after Ambxst starts."
fi
