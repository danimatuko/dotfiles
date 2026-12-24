# Personal Arch dotfiles

Keep the same terminal, editor and Hyprland shortcuts when trying a different
desktop shell. Ambxst is the daily driver. The installer uses Bash and symlinks.

## Installation

On a fresh Arch or Arch-based system with curl and working graphics drivers:

```bash
curl -fsSL https://raw.githubusercontent.com/danimatuko/dotfiles/main/bootstrap.sh | bash
```

This runs the version on `main`. It asks before installing Git and cloning into
`~/dotfiles`. To review the scripts first, clone the repository yourself.
From an existing checkout run `./install.sh` for the menu or choose one mode:

| Command | What changes |
| --- | --- |
| `./install.sh --core` | Link personal configs and commands. No packages or sudo. |
| `./install.sh --hyprland` | Add personal Lua overrides to an existing Hyprland desktop. No packages or sudo. |
| `./install.sh --desktop` | Install the pinned Ambxst desktop, Hyprland and desktop dependencies. |
| `./install.sh --all` | Install the desktop, personal and development packages, and core links. |

Run as your regular user. Keep this checkout in place. `--core` links Bash,
Fish, Zsh, WezTerm, Ghostty, Kitty, Neovim, Zellij, tmux, Git and executable
scripts from `bin/`. Review `config/.gitconfig` for the personal identity.
Existing entries prompt individually. Declining preserves the entry; accepting
moves it to a timestamped `~/dotfiles_backup_*` directory before linking.
To restore, remove the individual symlink and move the corresponding backup
back to its original location. Rerunning skips matching links.

## Trying another desktop

Install your chosen shell first. Review its installer for changes to shared
apps and services. Then run `./install.sh --core` and `./install.sh --hyprland`.
The latter links `hyprland/` at `~/.config/personal-hypr`. It asks before
appending a single line to a regular `~/.config/hypr/hyprland.lua` and checks
the result with Hyprland. For symlinked or generated configs use the shell's
own persistent Lua override file and put this last:

```lua
dofile(os.getenv("HOME") .. "/.config/personal-hypr/init.lua")
```

Personal shortcuts take precedence. Super+Enter opens WezTerm. Launcher,
clipboard and lock commands stay with the shell. Review `hyprland/input.lua`
for US/Hebrew input and `hyprland/monitors.lua` for the laptop panel
(eDP-1, 2880×1800 at 120 Hz, scale 1.5). Other monitors use preferred modes.
Check for conflicting monitor rules in the desktop's own configuration.

Use a separate branch for experiments. Switching branches may change linked
files immediately and does not undo system packages or services. The former
Hyprconf integration is available in Git history at `8583c4b`.

## Fresh Ambxst installation

Use a text console after logging out of Hyprland. Desktop modes require sudo,
pacman and internet access. They stop on conflicting Hyprland or Ambxst
configurations. They enable NetworkManager and Bluetooth for boot, preserve
an existing display manager and otherwise enable COSMIC Greeter. Check for
conflicting network services before rebooting. Existing `~/Pictures/Wallpapers`
collections are kept. The Ambxst installer also installs AUR dependencies and
axctl. Review `desktop/ambxst/version.conf` for the source and binary pins;
distribution packages and secondary dependencies may change.

Reboot into Hyprland and press Super+Shift+R after Ambxst starts on first
login. Super+Shift+T opens settings; Super+Shift+W opens the wallpaper picker.
WezTerm uses the optional `WEZTERM_THEME_FILE` passed by Ambxst.

## Verification

`bash tests/install.sh` exercises all modes in disposable homes on Arch with
Hyprland and jq installed. It simulates downloads, packages and services.
Verify login, lock, hardware and reboot separately on a clean machine.

## Branch Naming

Use branch names in one of these formats:

- Preferred: `<type>/<area>-<short-description>`
- Allowed: `<type>/<short-description>`

Allowed `type` values:

- `feat`, `fix`, `chore`, `docs`, `refactor`, `style`, `test`, `perf`, `ci`, `revert`

Reserved prefixes:

- `release/<date-or-version>`
- `hotfix/<area>-<short-description>`

Examples:

- `feat/hypr-shell-controls`
- `fix/hyprlock-theme-paths`
- `chore/setup-prune-legacy-links`

See `AGENTS.md` for full rules and additional examples.

## License

MIT
