#!/usr/bin/env bash
# Clone the repository and hand off to the local installer.
set -euo pipefail

main() {
	local dest="$HOME/dotfiles" answer
	if (( EUID == 0 )) || ! command -v pacman >/dev/null; then
		echo "Run on Arch or an Arch-based distro as a regular user." >&2
		return 1
	fi
	if [[ -e $dest || -L $dest ]]; then
		echo "$dest already exists. Review it before running bash ~/dotfiles/install.sh." >&2
		return 1
	fi
	read -rp "Install Git if needed and clone danimatuko/dotfiles into $dest? [y/N] " answer
	[[ $answer =~ ^[Yy]$ ]] || return 0
	if ! command -v git >/dev/null; then
		sudo pacman -S --needed git
	fi
	git clone --branch main https://github.com/danimatuko/dotfiles.git "$dest"
	exec bash "$dest/install.sh"
}

# Keep the script stream separate from installer and package manager prompts.
main </dev/tty
