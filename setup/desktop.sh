#!/usr/bin/env bash
# Sourced by install.sh for the Arch desktop installation.

check_desktop_targets() {
	local app target src
	for app in hypr ambxst personal-hypr; do
		target="$HOME/.config/$app"
		src="$desktop/config/$app"
		if [[ $app == personal-hypr ]]; then src="$root/config/hyprland"; fi
		if exists "$target" && [[ ! $target -ef $src ]]; then
			die "Keeping $target. Use --hyprland for an existing desktop."
		fi
	done
}

install_desktop() {
	local desktop="$root/desktop/ambxst" walls="$HOME/Pictures/Wallpapers"
	local display=/etc/systemd/system/display-manager.service
	local -a files=("$root/packages/desktop.txt") packages
	source "$desktop/version.conf"
	source "$desktop/install.sh"

	# Check for conflicts before asking for sudo or downloading packages.
	check_desktop_targets
	if [[ $mode == --all ]]; then files+=("$root/packages/core.txt" "$root/packages/development.txt"); fi
	mapfile -t packages < <(sort -u "${files[@]}")
	if ! exists "$display"; then packages+=(cosmic-greeter); fi
	heading "Installation summary"
	echo "  Hyprland and Ambxst $version · fonts and wallpapers"
	if [[ $mode == --all ]]; then echo "  Personal configurations, terminal apps and development tools"; fi
	echo "  ${#packages[@]} packages requested via pacman, plus upstream dependencies (including AUR)"
	echo "  Enable NetworkManager and Bluetooth at boot"
	if ! exists "$display"; then echo "  Enable COSMIC Greeter"; fi
	confirm "Continue?" || exit 0
	step "Installing packages"
	sudo pacman -S --needed "${packages[@]}"

	step "Preparing fonts and wallpapers"
	install_font
	if ! exists "$walls"; then
		checkout_pin "$walls" https://github.com/shell-ninja/Wallpapers.git 74b2e52abc242c19a5c3125906623deb12fd9981
	fi
	step "Setting up Ambxst"
	prepare_ambxst

	step "Linking and validating Hyprland"
	link_config "$root/config/hyprland" "$HOME/.config/personal-hypr"
	link_config "$desktop/config/ambxst" "$HOME/.config/ambxst"
	Hyprland --verify-config -c "$desktop/config/hypr/hyprland.lua"
	link_config "$desktop/config/hypr" "$HOME/.config/hypr"

	step "Enabling boot services"
	if ! exists "$display"; then
		sudo systemctl enable cosmic-greeter
		sudo systemctl set-default graphical.target
	fi
	sudo systemctl enable NetworkManager bluetooth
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
