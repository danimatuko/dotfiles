# Installation

[Home](../README.md) · [Recovery](troubleshooting.md)

## Keep an existing desktop

From the repository directory, run:

```bash
./install.sh --core
./install.sh --hyprland
```

1. **Core** links your application settings and executable commands. Install the apps separately. Check the identity in [`.gitconfig`](../config/.gitconfig) before accepting that link.
2. **Hyprland** links `~/.config/personal-hypr` to [`config/hyprland/`](../config/hyprland/) and offers to append an import to a regular `~/.config/hypr/hyprland.lua`. The installer validates a temporary copy before replacing the original.

**Upgrading from the old `hyprland/` folder?** Run `./install.sh --hyprland` before reloading Hyprland. Accept the prompt to back up and replace the old link. The Lua import stays the same.

For a generated or symlinked config, put this line **last** in the desktop’s persistent Lua overrides:

```lua
dofile(os.getenv("HOME") .. "/.config/personal-hypr/init.lua")
```

Keep the checkout in place. Matching links are skipped on subsequent runs. When prompted to replace an existing entry, choose **No** to keep it or **Yes** to back it up first.

## Set up a fresh machine

Start with an updated Arch-based system, working graphics drivers, internet and sudo access. From a text console, run `./install.sh --all`. Choose `--desktop` instead to skip core links and the extra [package lists](../packages/).

- Both modes install desktop packages, OpenMono Nerd and Ambxst. The upstream installer also uses AUR packages and axctl.
- Both enable NetworkManager and Bluetooth for boot. Check for conflicting network managers. COSMIC Greeter is enabled only if no display manager is configured.
- An existing `~/Pictures/Wallpapers` directory is preserved. Otherwise the installer downloads a pinned collection.

Reboot, choose Hyprland, then press **Super + Shift + R** once Ambxst starts. Check that **Super + Enter** opens WezTerm and **Super + Shift + W** opens the wallpaper picker.
