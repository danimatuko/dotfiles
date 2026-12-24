#!/usr/bin/env bash
# Keep upstream's config/ and local/ siblings: its relative symlinks require both.
release="$data/release"
packages=(
	awww btop cliphist fastfetch ffmpeg ffmpegthumbnailer grim slurp imagemagick
	kitty libnotify mpv network-manager-applet pamixer pavucontrol brightnessctl
	power-profiles-daemon python-pillow python-requests python-gobject python-dbus
	python-psutil python-numpy python-opencv python-pyudev qt6ct qt6-svg qt6-declarative
	qt6-imageformats qt6-multimedia qt6-multimedia-gstreamer qt6-shadertools qt6-5compat
	ripgrep satty wf-recorder yazi hypridle hyprsunset cava pacman-contrib
	ttf-jetbrains-mono-nerd ttf-nerd-fonts-symbols otf-font-awesome noto-fonts-emoji
)

hyprconf_links() {
	local operation=$1
	"$operation" "$release/extras/fonts" "$HOME/.local/share/fonts/hyprconf"
	"$operation" "$release/config" "$HOME/.hyprconf"
	"$operation" "$release/config/quickshell" "$HOME/.config/quickshell"
	"$operation" "$release/local/share/hyprconf" "$HOME/.local/share/hyprconf"
}

preflight() { hyprconf_links check_link; }

seed_preferences() {
	local file
	# Only explicitly reviewed settings can travel with the repository.
	for file in bar.json dock.json island.json launcher.json widgets.json lockscreen.json \
		monitor.lua keybinds.lua; do
		if [[ -f $profile/settings/$file ]]; then
			if [[ $file == *.json ]]; then jq empty "$profile/settings/$file"; fi
			cp "$profile/settings/$file" "local/share/hyprconf/$file"
		fi
	done
}

seed_hyprconf() (
	local src="$HOME/.local/src/hyprconf-$revision" stage
	checkout_pin "$src" "$url" "$revision"
	stage=$(mktemp -d "$data/staging.XXXXXX")
	trap 'rm -rf "$stage"' EXIT
	cd "$stage"
	git -C "$src" archive "$revision" config/hypr config/quickshell config/.version \
		local/share/hyprconf extras/fonts | tar -x
	# The full upstream setup also replaces unrelated editor and toolkit settings.
	# Limit palette regeneration to the compositor, shell and its own scripts.
	local colors=config/hypr/scripts/py/hypr-colors.py
	grep -qx '    generate_hypr_lua(colors)' "$colors" || die "Review Hyprconf theme hooks."
	grep -qx 'def sync_kvantum_only():' "$colors" || die "Review Hyprconf Qt hooks."
	sed -i -e '/^    generate_hypr_lua(colors)$/a\
    generate_shell_colors(colors)\
    sync_quickshell_colors(colors)\
    return' \
		-e '/^def sync_kvantum_only():$/a\    return' "$colors"
	python -m py_compile "$colors"
	# Keep the reviewed version until the pin changes. Pyprland is optional.
	sed -i '/hyprconf.sh --daemon/d; /hl.exec_cmd("pypr /d' config/hypr/configs/exec.lua
	printf '#!/bin/sh\necho "Managed by dotfiles; see dotfiles status."\n' > config/hypr/scripts/sh/hyprconf.sh
	ln -sT "$root/config/desktop/lua" config/hypr/lua
	printf '\ndofile(os.getenv("HOME") .. "/.hyprconf/hypr/overrides.lua")\n' >> config/hypr/hyprland.lua
	ln -sT "$profile/overrides.lua" config/hypr/overrides.lua
	# A writable copy lets the monitor panel save changes without altering Ambxst.
	cp "$root/config/desktop/lua/monitors.lua" local/share/hyprconf/monitor.lua
	seed_preferences
	local settings=local/share/hyprconf/wallpaper_config.json
	jq --arg dir "$walls" '.wallpaper_dir=$dir' "$settings" > settings.tmp
	mv settings.tmp "$settings"
	[[ -s config/hypr/configs/keybinds.lua && -s config/quickshell/island/shell.qml ]] ||
		die "Incomplete Hyprconf release"
	mv -T "$stage" "$release"
	trap - EXIT
)

prepare_profile() {
	if ! exists "$release"; then seed_hyprconf; fi
	mkdir -p "$HOME/.local/share/fonts"
	hyprconf_links link_once
	fc-cache "$HOME/.local/share/fonts/hyprconf"
	if ! exists "$data/hypr"; then ln -sT "$release/config/hypr" "$data/hypr"; fi
}
