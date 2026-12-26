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
	for file in "$root"/bin/*; do
		[[ -f $file && -x $file && ! -L $file ]] || continue
		link_config "$file" "$HOME/.local/bin/${file##*/}"
	done
}

link_hyprland() {
	local entry="$HOME/.config/hypr/hyprland.lua"
	local src="$root/config/hyprland" dest="$HOME/.config/personal-hypr"
	local line='dofile(os.getenv("HOME") .. "/.config/personal-hypr/init.lua")'
	if exists "$dest" && [[ ! $dest -ef $src ]]; then
		# Only migrate the old installer link from this checkout.
		[[ -L $dest && $(readlink -- "$dest") == "$root/hyprland" ]] ||
			die "Existing ~/.config/personal-hypr is unmanaged."
	fi
	link_config "$src" "$dest"
	# Declining migration must also skip the import.
	[[ $dest -ef $src ]] || return 0
	if [[ ! -f $entry || -L $entry || -L ${entry%/*} ]]; then
		echo "Add this line last in your desktop's Hyprland Lua overrides:"
		echo "$line"
		return
	fi
	if grep -Fq '/.config/personal-hypr/init.lua' "$entry"; then return; fi
	confirm "Back up $entry and append personal overrides?" || { echo "$line"; return 0; }
	# Validate beside the entrypoint so that relative Lua imports still work.
	(
		candidate=$(mktemp --suffix=.lua "${entry%/*}/.personal.XXXXXX")
		trap 'rm -f "$candidate"' EXIT
		cp -p "$entry" "$candidate"
		printf '\n%s\n' "$line" >> "$candidate"
		Hyprland --verify-config -c "$candidate" || die "Validation failed; original config unchanged."
		backup_file "$entry"
		mv -T "$candidate" "$entry"
	)
}
