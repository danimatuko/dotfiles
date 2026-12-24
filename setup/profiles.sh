#!/usr/bin/env bash
# Sourced by bin/dotfiles. Profile scripts supply package lists and preparation.

check_link() {
	if exists "$2" && [[ ! $2 -ef $1 ]]; then
		die "Keeping existing $2. Resolve this conflict before installing."
	fi
}

link_once() {
	local src=$1 dest=$2
	[[ -e $src ]] || die "Missing link source: $src"
	check_link "$src" "$dest"
	if exists "$dest"; then return; fi
	ln -sT "$src" "$dest"
	printf '%s\t%s\n' "$dest" "$src" >> "$state/links"
}

default_link() {
	if exists "$2"; then
		echo "Keeping existing $2"
	else
		link_once "$1" "$2"
	fi
}

checkout_pin() {
	local repo=$1 remote=$2 sha=$3
	if ! exists "$repo"; then
		mkdir -p "$(dirname "$repo")"
		git clone --no-checkout "$remote" "$repo"
		git -C "$repo" checkout --detach "$sha"
	fi
	[[ -d $repo/.git && $(git -C "$repo" rev-parse HEAD) == "$sha" ]] ||
		die "$repo does not match pin $sha. Preserve your edits and review the version."
}

install_font() (
	if fc-match -f '%{family}' 'OpenMono Nerd' | grep -q 'OpenMono Nerd'; then return; fi
	local fonts="$HOME/.local/share/fonts" dir
	dir=$(mktemp -d)
	trap 'rm -rf "$dir"' EXIT
	curl -fsSL https://github.com/anomalyco/openmono/releases/download/v1.002/OpenMonoNerd-1.002.zip -o "$dir/font.zip"
	echo "77ecbe3fa29248543b679f8a9dbb16707074343dfe06fb42bd233fb5d11549ea  $dir/font.zip" | sha256sum -c -
	unzip -q "$dir/font.zip" 'OpenMonoNerd-1.002/*.ttf' -d "$dir"
	mkdir -p "$fonts"
	cp -r "$dir/OpenMonoNerd-1.002" "$fonts/"
	fc-cache "$fonts"
)

install_profile() {
	[[ -f /etc/arch-release ]] || die "Arch Linux required."
	[[ $active != unmanaged ]] || die "Use 'bash install.sh adopt' for your existing Ambxst desktop. Other unmanaged desktops are protected."
	local data="$state/$name" display=/etc/systemd/system/display-manager.service
	local -a packages=() common=(
		base-devel git curl wget unzip jq fontconfig hyprland quickshell
		networkmanager bluez bluez-utils blueman pipewire pipewire-pulse wireplumber
		wezterm dolphin obsidian vivaldi playerctl wtype wl-clipboard
		xdg-desktop-portal-hyprland xdg-desktop-portal-gtk
	)
	local development=no
	source "$profile/install.sh"
	if [[ -f $data/revision && $(<"$data/revision") != "$revision" ]]; then
		die "Existing $name has a different revision or was adopted. Use switch to keep it."
	fi
	preflight
	if ! exists "$display"; then common+=(cosmic-greeter); fi
	echo "Install $name $version ($revision), shared desktop apps and services."
	echo "Existing login manager and wallpaper library will be kept."
	if [[ $name == ambxst ]]; then echo "Includes the upstream Ambxst installer and AUR packages."; fi
	if [[ -f $state/development ]] || confirm "Include Fish, Zsh, Neovim, tmux, Zellij and development tools?"; then
		development=yes
		common+=(fish zsh neovim starship zoxide eza fd bat fzf lazygit tmux zellij
			opencode nodejs npm ripgrep)
	fi
	confirm "Continue with package installation and activation?" || exit 0
	sudo pacman -S --needed "${common[@]}" "${packages[@]}"
	mkdir -p "$data" "$HOME/.local/bin"
	if ! exists "$walls"; then
		checkout_pin "$walls" https://github.com/shell-ninja/Wallpapers.git 74b2e52abc242c19a5c3125906623deb12fd9981
	fi
	[[ -d $walls ]] || die "Wallpaper directory unavailable: $walls"
	install_font
	prepare_profile
	[[ -s $data/hypr/hyprland.lua ]] || die "Incomplete profile."
	echo "$revision" > "$data/revision"
	default_link "$root/config/desktop/wezterm" "$HOME/.config/wezterm"
	default_link "$root/bin/dotfiles" "$HOME/.local/bin/dotfiles"
	if [[ $development == yes ]]; then
		local app
		for app in fish zsh nvim zellij; do default_link "$root/config/$app" "$HOME/.config/$app"; done
		for app in .zshrc .tmux.conf; do default_link "$root/config/$app" "$HOME/$app"; done
		touch "$state/development"
	fi
	if ! exists "$display"; then
		sudo systemctl enable cosmic-greeter
		sudo systemctl set-default graphical.target
	fi
	sudo systemctl enable NetworkManager bluetooth
	activate "$name"
	echo "After a fresh installation reboot, select Hyprland and press Super+Shift+R once the shell starts."
}
