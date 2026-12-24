# Dotfiles

Personal desktop configuration for Arch Linux with Hyprland.

## Overview

This repository is organized around shell scripts in setup/ and managed config files in config/.

Current top-level directories:

- setup: install, link, and uninstall scripts used by install.sh
- config: managed app and shell configuration files
- profiles: desktop-specific settings, installers and pinned releases
- bin: active user command entrypoints linked to ~/.local/bin
- themes: shared theme assets
- scripts: helper scripts and unit files

## Fresh Arch install

On a fresh, updated Arch Linux system with curl, working graphics drivers and
internet access, run as a regular sudo user from an interactive terminal:

```bash
curl -fsSL https://raw.githubusercontent.com/danimatuko/dotfiles/main/bootstrap.sh | bash
```

This runs code from `main` once the profile changes have landed there. It
installs Git if needed, clones into `~/dotfiles` and opens the menu.
For an existing checkout, review the scripts and run `bash ~/dotfiles/install.sh`.
Keep the checkout in place: installed settings link to it.

Select **install**, then **ambxst** or **hyprconf**. Both install Hyprland,
QuickShell, WezTerm, Dolphin, Obsidian, Vivaldi, PipeWire, fonts, NetworkManager
and Bluetooth. COSMIC Greeter is enabled if there is no display manager.
The installer leaves an existing wallpaper library intact or downloads a
pinned collection into `~/Pictures/Wallpapers`. It enables services for boot;
check for conflicting network managers before rebooting.

The optional development group includes Fish, Zsh, Neovim, tmux, Zellij,
Node.js and CLI tools. Existing app configs and your login shell are preserved.
Ambxst uses upstream dependency installation including AUR packages and axctl.
Hyprconf installs the desktop components directly from the pinned archive.
Its full system setup, updater, cross-app palette sync and optional Pyprland
and live wallpaper dependencies are skipped.

Reboot into Hyprland. On first login press Super+Shift+R after Ambxst starts
to load its generated settings. Shared shortcuts include Super+Enter for
WezTerm, Super+Shift+T for settings and Super+Shift+W for wallpapers.
Hyprconf's own shortcut viewer uses Super+Shift+H and may show upstream
defaults for overridden keys.

## Try another desktop and come back

`bash ~/dotfiles/install.sh status` works inside Hyprland. For changes, log
out first, switch to a text console (Ctrl+Alt+F3) and log in as the same user.
Use the menu or these commands. The installer also links `~/.local/bin/dotfiles`
if free; it accepts the same arguments.

```bash
# Only if the current Ambxst setup predates the profile manager:
bash ~/dotfiles/install.sh adopt

# First time: install dependencies and activate Hyprconf
bash ~/dotfiles/install.sh install hyprconf

# After trying it, log out and return to the previous desktop
bash ~/dotfiles/install.sh rollback

# Subsequent switches reuse local settings without package installation
bash ~/dotfiles/install.sh switch hyprconf
bash ~/dotfiles/install.sh switch ambxst
```

`adopt` preserves the existing Ambxst config at `~/.config/hypr.before-dotfiles`
and registers it as a working profile. It leaves the actual shell installation
and personal settings in place. Other unmanaged desktops and conflicting
QuickShell directories block installation. Each activation checks the target
with `Hyprland --verify-config` before replacing the `~/.config/hypr` link.
If login fails, return to a text console, inspect `~/.local/state/dotfiles/verify.log`
and run `rollback`. This switches profiles; installed packages and services
remain. `uninstall` detaches managed links and restores an adopted desktop.
It retains package installations, original files and private profile state.

### Customizations and versions

- `config/desktop/lua/` holds personal shortcuts, US/Hebrew input and the
  eDP-1 rule (2880×1800, 120 Hz, scale 1.5). Other monitors use preferred modes.
  Hyprconf starts with a writable copy of the monitor rules.
- Fresh Ambxst installs link to `profiles/ambxst/config/`. Review changes
  for private values before committing. Wallpaper selection stays in the cache.
- Hyprconf's writable settings are in `~/.local/share/hyprconf` and the shell
  files are in `~/.hyprconf`. These link into `~/.local/state/dotfiles/hyprconf/`.
  Switching preserves them on this machine. To reproduce a customization on
  a new machine, copy the reviewed file into `profiles/hyprconf/settings/`
  and commit it. The installer seeds `bar.json`, `dock.json`, `island.json`,
  `launcher.json`, `widgets.json`, `lockscreen.json`, `monitor.lua` and
  `keybinds.lua` on first install only. Check for private paths and location
  data. Personal shortcuts are in `profiles/hyprconf/overrides.lua`.
- `profiles/*/profile.conf` records the source URL, version and exact commit.
  `list` shows pins and installed revisions. `update` reapplies dependencies
  and links for the active managed pin. It does not upgrade Arch or migrate
  settings to a new release. Test pin changes in a branch with a clean home,
  review upstream install hooks and checksums, and retain the previous Git
  revision. Arch, AUR and secondary upstream dependencies can change.

### Profile checks

On Arch with Hyprland and QuickShell, provide local clones of Ambxst and
Hyprconf (Hyprconf checked out at the pinned tag) and the pinned Ambxst
binary. The generated Lua argument can be an empty string on a clean machine.

```bash
bash tests/profiles.sh ~/.local/src/ambxst /path/to/hyprconf \
  ~/.local/share/ambxst/hyprland.lua /usr/local/bin/ambxst
```

This uses a temporary home, real Hyprland config validation, simulated package
and service operations, and a stub upstream Ambxst installer. Before a release,
test both fresh installs in a disposable Arch VM. Check login, screen lock,
the wallpaper picker, settings persistence and rollback after logout.

## Legacy installation

Clone and run:

```bash
git clone --depth=1 https://github.com/danimatuko/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh --legacy
```

The legacy flow has its own links and backup handling. Running it over a
managed profile can replace its links. The following operations apply only
to that older setup:

- It is interactive and runs privileged actions
- It can back up current files into ~/dotfiles_backup_<timestamp>
- It runs staged setup scripts from setup/
- It links commands from bin/ into ~/.local/bin
- It asks before linking config files from config/

See [`REINSTALL_CHECKLIST.md`](REINSTALL_CHECKLIST.md) for the system reproducibility checklist.

### Legacy operations

```bash
# Relink user commands
bash ~/dotfiles/setup/link-bin.sh

# Relink dotfiles/configs (moves existing targets to a timestamped backup)
bash ~/dotfiles/setup/link-dotfiles.sh

# Preview uninstall (dry-run)
bash ~/dotfiles/setup/uninstall.sh

# Apply uninstall
bash ~/dotfiles/setup/uninstall.sh --apply

# Apply uninstall and restore latest backup
bash ~/dotfiles/setup/uninstall.sh --apply --restore-latest-backup
```

### Legacy desktop shell

The desktop shell is based on QuickShell/Noctalia and runs on Hyprland.

- Hyprland: https://github.com/hyprwm/Hyprland

### Legacy managed configurations

- Bash aliases include shortcuts for Neovim and common dotfiles workflows.
- Zellij is available as an installed terminal multiplexer and starts only when invoked explicitly.
- Ghostty themes are managed under `config/ghostty/themes/`.
- Neovim uses AstroNvim v6 with its plugin lockfile in `config/nvim/lazy-lock.json`.
- Hyprland uses Lua modules under `config/hypr/lua/`; `SUPER+TAB` opens Gloview, while `SUPER+SHIFT+TAB` and `SUPER+CTRL+TAB` show desktop and all-workspace views.

## Verification

```bash
# Check shell scripts
for f in setup/*.sh bin/*; do [ -f "$f" ] && bash -n "$f"; done

# Check Hyprland and Neovim Lua files
for f in config/hypr/hyprland.lua config/hypr/lua/*.lua config/nvim/init.lua config/nvim/lua/*.lua config/nvim/lua/plugins/*.lua; do luac -p "$f"; done
```

## Notes

- Target platform is Arch Linux with Wayland/Hyprland.
- Root repository behavior is script-driven; there is no root package.json task runner.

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
