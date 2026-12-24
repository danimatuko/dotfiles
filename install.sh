#!/usr/bin/env bash
# Dispatch one installation mode, chosen by flag or interactive menu.
set -euo pipefail

root=$(dirname "$(realpath "$0")")

die() { echo "Error: $*" >&2; exit 1; }
exists() { [[ -e $1 || -L $1 ]]; }
confirm() {
	local reply
	read -rp "$1 [y/N] " reply && [[ $reply =~ ^[yY]$ ]]
}

choose_mode() {
	echo "Core: personal configs | Hyprland: personal overrides | Desktop: Ambxst | All: complete Arch setup"
	select mode in --core --hyprland --desktop --all Cancel; do
		[[ $mode == Cancel ]] && exit 0
		[[ -n $mode ]] && break
	done
}

source "$root/setup/links.sh"
source "$root/setup/desktop.sh"

(( EUID != 0 )) || die "Run as your regular user."
(( $# <= 1 )) || die "Choose one installation mode."
mode=${1:-}
if [[ -z $mode ]]; then choose_mode; fi

case $mode in
	--core) link_core ;;
	--hyprland) link_hyprland ;;
	--desktop|--all)
		command -v pacman >/dev/null || die "Desktop installation requires Arch or an Arch-based distro."
		if pgrep -u "$UID" -x Hyprland >/dev/null; then die "Log out of Hyprland first."; fi
		install_desktop
		if [[ $mode == --all ]]; then link_core; fi
		;;
	*) die "Usage: ./install.sh [--core|--hyprland|--desktop|--all]" ;;
esac
