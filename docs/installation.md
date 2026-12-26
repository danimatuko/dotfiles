# Installation

[Home](../README.md) · [Recovery](troubleshooting.md)

## Keep an existing desktop

If your previous Ambxst installation linked `~/.config/hypr` to `desktop/ambxst/config/hypr`, run `./install.sh --hyprland` after updating. Accept the backup prompt to switch to `config/hypr/`. The old entrypoint forwards to the new file until you switch. The old `~/.config/personal-hypr` link is no longer used.

From the repository directory, run:

```bash
./install.sh --core
./install.sh --hyprland
```

1. **Core** links your application settings, executable commands and the [conventional-commits Git hook](../config/git/hooks/conventional-commits). Install the apps separately. Check the identity in [`.gitconfig`](../config/.gitconfig) before accepting that link.
2. **Hyprland** links `environment.lua`, `autostart.lua`, `binds.lua`, `input.lua`, `monitors.lua` and `decoration.lua` from [`config/hypr/`](../config/hypr/) into `~/.config/hypr/`. It offers to load `environment`, `binds`, `input` and `monitors` in an existing regular `hyprland.lua` and validates a temporary copy first. For a generated entrypoint, add the printed imports to its persistent overrides. Ambxst’s entrypoint also loads `autostart` and `decoration`.

Keep the checkout in place. Matching links are skipped on subsequent runs. When prompted to replace an existing entry, choose **No** to keep it or **Yes** to back it up first.

## Set up a fresh machine

Start with an updated Arch-based system, working graphics drivers, internet and sudo access. From a text console, run `./install.sh --all`. Choose `--desktop` instead to skip core links and the extra [package lists](../packages/).

- Both modes install desktop packages, OpenMono Nerd and Ambxst. The upstream installer also uses AUR packages and axctl.
- Both enable NetworkManager and Bluetooth for boot. Check for conflicting network managers. COSMIC Greeter is enabled only if no display manager is configured.
- An existing `~/Pictures/Wallpapers` directory is preserved. Otherwise the installer downloads a pinned collection.

Reboot, choose Hyprland, then press **Super + Shift + R** once Ambxst starts. Check that **Super + Enter** opens WezTerm and **Super + Shift + W** opens the wallpaper picker.
