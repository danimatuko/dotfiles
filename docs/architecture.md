# How the installer works

[Home](../README.md) · [Where to edit](customization.md)

[Bootstrap](../bootstrap.sh) handles the first clone. [Install](../install.sh) selects a mode and delegates to two Bash scripts:

| Script | Responsibility |
| --- | --- |
| [links.sh](../setup/links.sh) | Personal app and Git hook links, commands, backups and Hyprland overrides |
| [desktop.sh](../setup/desktop.sh) | Arch packages, fonts, wallpapers, [Ambxst installation](../desktop/ambxst/install.sh) and boot services |

`--all` runs desktop setup first, includes the core and development package lists, then links personal configs. The Ambxst entrypoint already loads the shared Hyprland preferences.

## What travels between desktops?

Keep personal app settings in [`config/`](../config/), including shared Hyprland preferences in [`config/hypr/`](../config/hypr/). Desktop installs link this folder to `~/.config/hypr`. `--hyprland` links only the shared modules into an existing desktop. Desktop-specific commands belong in [`desktop/ambxst/`](../desktop/ambxst/). For example, Ambxst sets `WEZTERM_THEME_FILE`; WezTerm falls back to its defaults when that variable is absent.

The [Ambxst pin](../desktop/ambxst/version.conf) identifies a source commit and release binaries. Arch packages and secondary dependencies can still change. Test upgrades in a branch before updating the pin.

## Verification

Run `bash tests/install.sh` on Arch with Hyprland and jq installed. It uses temporary homes, real Hyprland validation and simulated package, download and service operations. Verify login, locking, reboot and hardware separately on a clean system.
