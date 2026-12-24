# Recovery

[Home](../README.md) · [Installation](installation.md)

### The installer says a directory already exists

If `~/dotfiles` exists, inspect that checkout and run `./install.sh` there. If the desktop installer detects conflicting Hyprland or Ambxst settings, use `--hyprland` to keep the existing desktop.

### I want my old config back

Find the `~/dotfiles_backup_*` directory printed during installation. For example, to restore WezTerm, first inspect the current link and locate the backup:

```bash
readlink ~/.config/wezterm
ls -d ~/dotfiles_backup_*/.config/wezterm
```

Remove **only the symlink** with `unlink ~/.config/wezterm` after confirming the backup exists. Move the chosen backup directory back to `~/.config/wezterm`. This restores one config; packages and services stay installed.

### Hyprland fails to load

From a text console (Ctrl + Alt + F3), run:

```bash
Hyprland --verify-config -c ~/.config/hypr/hyprland.lua
```

If a personal override caused the error, remove its `dofile` line from the file where you added it, or restore the backed-up entrypoint. Verify again before logging in.

### My changes disappeared after switching branches

Symlinks follow the files in the checked-out branch. Check `git status -sb` and the target with `readlink -f`. Preserve local edits before switching back. Git does not revert installed packages or system services.
