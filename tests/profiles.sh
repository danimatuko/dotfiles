#!/usr/bin/env bash
# Usage: bash tests/profiles.sh /path/to/Ambxst /path/to/hyprconf [generated.lua] [binary]
# Both repositories must contain the pinned commits. No system writes or network.
set -euo pipefail
cd "$(dirname "$0")/.."
amb=$(realpath "${1:?provide a local Ambxst clone}")
hc=$(realpath "${2:?provide a local Hyprconf clone}")
generated=${3:-}
export TEST_AMBXST_BINARY=${4:-$(command -v ambxst)}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export HOME="$tmp/home" XDG_RUNTIME_DIR="$tmp/run" PATH="$tmp/bin:/usr/bin"
unset XDG_CONFIG_HOME XDG_DATA_HOME XDG_STATE_HOME XDG_CACHE_HOME HYPRLAND_INSTANCE_SIGNATURE
mkdir -p "$tmp/bin" "$HOME/.local/src" "$HOME/Pictures/Wallpapers" "$XDG_RUNTIME_DIR"
chmod 700 "$XDG_RUNTIME_DIR"
printf '#!/bin/bash\nexit 1\n' > "$tmp/bin/pgrep"
printf '#!/bin/bash\necho "OpenMono Nerd"\n' > "$tmp/bin/fc-match"
printf '#!/bin/bash\necho "$*" >> "$HOME/packages"\n' > "$tmp/bin/sudo"
printf '#!/bin/bash\nexit 1\n' > "$tmp/bin/ambxst"
printf '#!/bin/bash\n[[ $2 == https://github.com/Axenide/Ambxst/releases/download/1.4.2/ambxst-linux-* ]] || exit 1\ncp "$TEST_AMBXST_BINARY" "$4"\n' > "$tmp/bin/curl"
cat > "$tmp/bin/git" <<'EOF'
#!/bin/bash
case "$3" in
	show) echo 'echo simulated Ambxst installer' ;;
	rev-parse|archive) exec /usr/bin/git "$@" ;;
	*) echo "Unexpected git call: $*" >&2; exit 1 ;;
esac
EOF
chmod +x "$tmp/bin/"*
source profiles/ambxst/profile.conf
git -C "$amb" rev-parse --verify "$revision^{commit}" >/dev/null
/usr/bin/git clone -q --shared --no-checkout "$amb" "$HOME/.local/src/ambxst"
/usr/bin/git -C "$HOME/.local/src/ambxst" checkout -q --detach "$revision"
source profiles/hyprconf/profile.conf
ln -s "$hc" "$HOME/.local/src/hyprconf-$revision"
[[ $(git -C "$hc" rev-parse HEAD) == "$revision" ]]

verify() {
	local config="$HOME/.config/hypr/hyprland.lua"
	[[ -s $config ]]
	if ! Hyprland --verify-config -c "$config" > "$tmp/verify.log" 2>&1; then
		tail -30 "$tmp/verify.log"
		exit 1
	fi
	tail -3 "$tmp/verify.log"
}
cli() { bash install.sh "$@"; }
cli --ambxst <<< $'n\ny'
verify
if [[ -n $generated ]]; then
	mkdir -p "$HOME/.local/share/ambxst"
	cp "$generated" "$HOME/.local/share/ambxst/hyprland.lua"
	verify
fi
[[ -s $HOME/.config/ambxst/binds.json ]]
echo saved > "$HOME/.cache/ambxst/test"
if cli switch hyprconf; then exit 1; fi
mkdir "$HOME/.config/quickshell"
if cli install hyprconf <<< $'n\ny'; then exit 1; fi
rmdir "$HOME/.config/quickshell"
cli install hyprconf <<< $'n\ny'
verify
[[ -e $HOME/.hyprconf/hypr/.cache/current_wallpaper.png ]]
[[ -e $HOME/.config/quickshell/island/config.json ]]
settings=$(realpath "$HOME/.local/share/hyprconf/wallpaper_config.json")
[[ $(jq -r .wallpaper_dir "$settings") == "$HOME/Pictures/Wallpapers" ]]
echo '-- customized' >> "$HOME/.local/share/hyprconf/monitor.lua"
cli rollback
verify
[[ $(<"$HOME/.cache/ambxst/test") == saved ]]
cli switch hyprconf
grep -q customized "$HOME/.config/hypr/configs/monitor.lua"
cli switch ambxst
echo 'invalid lua!' >> "$HOME/.local/share/hyprconf/monitor.lua"
# The upstream monitor loader handles errors, so break the entrypoint as well.
echo 'invalid lua!' >> "$HOME/.hyprconf/hypr/hyprland.lua"
if cli switch hyprconf 2>/dev/null; then exit 1; fi
[[ $HOME/.config/hypr -ef profiles/ambxst/config/hypr ]]
cli uninstall <<< y
[[ ! -L $HOME/.config/hypr && -s $settings ]]

export HOME="$tmp/adopt"
mkdir -p "$HOME/.config/hypr" "$HOME/.local/src" "$HOME/Pictures/Wallpapers"
ln -s "$hc" "$HOME/.local/src/hyprconf-$revision"
echo '-- Ambxst personal settings' > "$HOME/.config/hypr/hyprland.lua"
cli adopt <<< y
[[ -L $HOME/.config/hypr ]]
cli install hyprconf <<< $'y\ny'
[[ -L $HOME/.config/fish ]]
cli rollback
grep -q personal "$HOME/.config/hypr/hyprland.lua"
cli uninstall <<< y
[[ ! -L $HOME/.config/hypr ]]
grep -q personal "$HOME/.config/hypr/hyprland.lua"
echo "Profile checks passed"
