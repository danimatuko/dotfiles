# Where do I change this?

[Home](../README.md) · [Shortcuts](keybindings.md)

| Change | Edit |
| --- | --- |
| Terminal font, tabs and transparency | [WezTerm](../config/wezterm/wezterm.lua) |
| Shell shortcuts | [Fish abbreviations](../config/fish/conf.d/abbreviations.fish), [Bash aliases](../config/bash/aliases.sh) |
| Editor settings | [Neovim](../config/nvim/) |
| OpenCode settings, global instructions, commands and skills | [OpenCode](../config/opencode/) |
| Git identity and commit-message hook | [.gitconfig](../config/.gitconfig), [conventional-commits](../config/git/hooks/conventional-commits) |
| Terminal, Qt and cursor settings | [environment.lua](../config/hypr/environment.lua) |
| USB automount and login sound | [autostart.lua](../config/hypr/autostart.lua) |
| App shortcuts, navigation and master layout | [binds.lua](../config/hypr/binds.lua) |
| US/Hebrew input and touchpad | [input.lua](../config/hypr/input.lua) |
| Laptop resolution, scaling and external screens | [monitors.lua](../config/hypr/monitors.lua) |
| Window opacity, shadows and blur | [decoration.lua](../config/hypr/decoration.lua) |
| Main Hyprland file and imports | [hyprland.lua](../config/hypr/hyprland.lua) |
| Bar, dock and appearance | [Ambxst settings](../desktop/ambxst/config/ambxst/config/) |
| Apps installed on a fresh machine | [Package lists](../packages/) |
| Ambxst release and binary checksums | [version.conf](../desktop/ambxst/version.conf) |

**Before editing:** `readlink -f ~/.config/wezterm` shows which directory is active. If you kept an existing config during installation, edits to the repository copy may have no effect.

**Changing laptops?** Check output names with `hyprctl monitors`. The current `eDP-1` rule requests 2880×1800 at 120 Hz and 1.5 scale. Other displays use their preferred modes.

Closing the lid moves workspaces off `eDP-1` only when another physical, independent display is active. Opening the lid or unplugging the last external display restores the panel. Hyprland checks `/proc/acpi/button/lid/LID0/state` on reload and when displays connect or disconnect. Adjust that path if your laptop uses a different lid device. System sleep and the session lock keep their existing settings.

**Screen stuck off?** Press `Super+Ctrl+F12` once and wait about three seconds. This enables and wakes `eDP-1`, even while locked. If Hyprland already reports the panel as on, the shortcut briefly turns it off and back on. External displays stay on. The override lasts until the next lid close or config reload.

Run `lua tests/monitors.lua` from the repository root to simulate docking and undocking without touching the running desktop.

If disconnecting the screen that manages Ambxst wallpapers leaves a black background, install the local mod once from the repository root (Ambxst 1.4.2):

```bash
ambxst mods install "$PWD/desktop/ambxst/mods/wallpaper-recovery"
ambxst mods enable local.wallpaper-recovery
ambxst reload
```

To undo, run `ambxst mods disable local.wallpaper-recovery` and reload Ambxst.

To open the native Bluetooth panel beside the system tray on a horizontal bar (Ambxst 1.4.2):

```bash
ambxst mods install "$PWD/desktop/ambxst/mods/bluetooth-menu"
ambxst mods enable local.bluetooth-menu
ambxst reload
```

To undo, run `ambxst mods disable local.bluetooth-menu` and reload Ambxst.
