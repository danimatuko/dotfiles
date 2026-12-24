#!/usr/bin/env bash
repo="$HOME/.local/src/ambxst"

preflight() {
	if exists "$HOME/.config/ambxst" && [[ ! $HOME/.config/ambxst -ef $profile/config/ambxst ]]; then
		die "Existing Ambxst settings found. Use adopt to preserve your current desktop."
	fi
	if exists "$HOME/.local/bin/ambxst"; then die "Existing local Ambxst launcher found."; fi
}

install_ambxst() (
	# Keep the upstream dependency and launcher setup. Pin the binary, isolate
	# temporary files, and leave the checkout and services to our installer.
	local temp arch checksum
	case $(uname -m) in
		x86_64) arch=amd64; checksum=$sha_amd64 ;;
		aarch64|arm64) arch=arm64; checksum=$sha_arm64 ;;
		*) die "No pinned Ambxst binary for this architecture" ;;
	esac
	temp=$(mktemp -d)
	trap 'rm -rf "$temp"' EXIT
	curl -fsSL "https://github.com/Axenide/Ambxst/releases/download/$version/ambxst-linux-$arch" \
		-o "$temp/ambxst"
	(cd "$temp" && echo "$checksum  ambxst" | sha256sum -c -)
	git -C "$repo" show "$revision:install.sh" |
		sed -e 's| get.axeni.de/axctl| https://get.axeni.de/axctl|' \
			-e '/^configure_services$/d; /^setup_repo$/d; /^migrate_old_paths$/d; /^download_binary$/d' \
			-e '/^setup_launcher() {/,/^}/s|/tmp/ambxst|"$TMPDIR/ambxst"|g' \
			> "$temp/install.sh"
	TMPDIR="$temp" bash "$temp/install.sh"
)

prepare_profile() {
	checkout_pin "$repo" "$url" "$revision"
	if [[ ! -f $data/revision ]] || ! command -v ambxst >/dev/null; then
		install_ambxst
	fi
	command -v ambxst
	command -v qs
	link_once "$profile/config/ambxst" "$HOME/.config/ambxst"
	if ! exists "$data/hypr"; then ln -sT "$profile/config/hypr" "$data/hypr"; fi
	local cache="$HOME/.cache/ambxst" wallpaper="$walls/retro-truck.png"
	mkdir -p "$cache"
	if ! exists "$cache/wallpapers.json"; then
		[[ -f $wallpaper ]] || wallpaper=""
		jq -n --arg dir "$walls" --arg wall "$wallpaper" \
			'{wallPath:$dir,currentWall:$wall,matugenScheme:"scheme-tonal-spot",
			activeColorPreset:"",tintEnabled:false,perScreenWallpapers:{}}' > "$cache/wallpapers.json"
	fi
}
