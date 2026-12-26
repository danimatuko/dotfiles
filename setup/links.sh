#!/usr/bin/env bash
# Back up only the entries the user explicitly agrees to replace.
backup=

backup_file() {
	local dest=$1
	if [[ -z $backup ]]; then
		backup=$(mktemp -d "$HOME/dotfiles_backup_$(date +%Y%m%d-%H%M%S).XXXXXX")
		echo "Backup: $backup"
	fi
	mkdir -p "$backup/$(dirname "${dest#"$HOME"/}")"
	if [[ ${2:-} == move ]]; then
		mv -T -- "$dest" "$backup/${dest#"$HOME"/}"
	else
		cp -a -- "$dest" "$backup/${dest#"$HOME"/}"
	fi
}

link_config() {
	local src=$1 dest=$2
	[[ -e $src ]] || die "Missing $src"
	if [[ -L $dest && $dest -ef $src ]]; then return 0; fi
	mkdir -p "$(dirname "$dest")"
	if exists "$dest"; then
		confirm "Back up and replace $dest?" || { echo "Keeping $dest"; return 0; }
		backup_file "$dest" move
	fi
	ln -sT "$src" "$dest"
}

link_core() {
	local app file
	for app in bash fish wezterm nvim; do
		link_config "$root/config/$app" "$HOME/.config/$app"
	done
	# OpenCode also stores local service files and dependencies here.
	for file in AGENTS.md cli.json opencode.jsonc commands skills; do
		link_config "$root/config/opencode/$file" "$HOME/.config/opencode/$file"
	done
	for file in .bashrc .gitconfig; do
		link_config "$root/config/$file" "$HOME/$file"
	done
	link_config "$root/config/git/hooks/conventional-commits" "$HOME/.config/git/hooks/conventional-commits"
	for file in "$root"/bin/*; do
		[[ -f $file && -x $file && ! -L $file ]] || continue
		link_config "$file" "$HOME/.local/bin/${file##*/}"
	done
}

link_hyprland() {
	local dir="$HOME/.config/hypr" src="$root/config/hypr" file
	local entry="$dir/hyprland.lua"
	local line='require("environment"); require("binds"); require("input"); require("monitors")'
	# Only migrate the previous desktop link from this checkout.
	if [[ -L $dir && $(readlink -- "$dir") == "$root/desktop/ambxst/config/hypr" ]]; then
		Hyprland --verify-config -c "$src/hyprland.lua"
		link_config "$src" "$dir"
		return
	fi
	if [[ $entry -ef $src/hyprland.lua ]]; then return; fi
	[[ ! -L $dir ]] || die "Keeping symlinked $dir. Edit its source instead."
	for file in environment.lua autostart.lua binds.lua input.lua monitors.lua decoration.lua; do
		link_config "$src/$file" "$dir/$file"
		[[ $dir/$file -ef $src/$file ]] || return 0
	done
	if [[ ! -f $entry || -L $entry ]]; then
		echo "Add to your Hyprland Lua config: $line"
		return
	fi
	if grep -Fqx "$line" "$entry"; then return; fi
	confirm "Back up $entry and append personal overrides?" || { echo "$line"; return 0; }
	# Validate beside the entrypoint so that relative Lua imports still work.
	(
		candidate=$(mktemp --suffix=.lua "${entry%/*}/.personal.XXXXXX")
		trap 'rm -f "$candidate"' EXIT
		awk -v old='dofile(os.getenv("HOME") .. "/.config/personal-hypr/init.lua")' \
			-v previous='hl.env("TERMINAL", "wezterm"); require("binds"); require("input"); require("monitors")' \
			'$0 != old && $0 != previous' "$entry" > "$candidate"
		chmod --reference="$entry" "$candidate"
		printf '\n%s\n' "$line" >> "$candidate"
		Hyprland --verify-config -c "$candidate" || die "Validation failed; original config unchanged."
		backup_file "$entry"
		mv -T "$candidate" "$entry"
	)
}
