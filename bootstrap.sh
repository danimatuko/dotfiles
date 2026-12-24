#!/usr/bin/env bash
set -euo pipefail

main() {
	local dest="$HOME/dotfiles" answer
	if (( EUID == 0 )) || [[ ! -f /etc/arch-release ]] || ! command -v sudo >/dev/null; then
		echo "Run on Arch Linux as a regular user with sudo access." >&2
		return 1
	fi
	if [[ -e $dest || -L $dest ]]; then
		echo "$dest already exists. Review it before running bash ~/dotfiles/install.sh --ambxst." >&2
		return 1
	fi
	read -rp "Install Git if needed and clone danimatuko/dotfiles into $dest? [y/N] " answer
	[[ $answer =~ ^[Yy]$ ]] || return 0
	if ! command -v git >/dev/null; then
		sudo pacman -S --needed git
	fi
	git clone --depth=1 --branch main https://github.com/danimatuko/dotfiles.git "$dest"
	exec bash "$dest/install.sh" --ambxst
}

# Keep the script stream separate from installer and package manager prompts.
main </dev/tty
