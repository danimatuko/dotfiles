# Dani’s dotfiles

My Arch Linux setup for Hyprland and Ambxst. I keep my terminal, editor and keyboard shortcuts separate so I can try another desktop without rebuilding my workflow.

**[Installation](docs/installation.md) · [Where to edit](docs/customization.md) · [Shortcuts](docs/keybindings.md) · [Recovery](docs/troubleshooting.md)**

![Hyprland with the Ambxst top bar and floating dock over a neon city wallpaper](docs/images/desktop.webp)

## First install

On Arch or an Arch-based distribution, run as your regular user:

```bash
curl -fsSL https://raw.githubusercontent.com/danimatuko/dotfiles/main/bootstrap.sh | bash
```

This runs [bootstrap.sh](bootstrap.sh) from `main`, clones into `~/dotfiles` and opens the installer. Already have a checkout? Run `./install.sh` there.

The menu uses [Gum](https://github.com/charmbracelet/gum) when available in an interactive terminal. Otherwise, enter a number to select a mode.

## Which mode do I need?

| I want to… | Run |
| --- | --- |
| Use my app configs and commands | `./install.sh --core` |
| Add my shortcuts to an existing Hyprland desktop | `./install.sh --hyprland` |
| Install just the Ambxst desktop and its dependencies | `./install.sh --desktop` |
| Set up a fresh machine, including development tools | `./install.sh --all` |

**Trying another shell?** Run `--core` and then `--hyprland`. Both work offline without sudo. For `--desktop` or `--all`, log out of Hyprland first.

## Daily tools

[WezTerm](config/wezterm/) · [Fish](config/fish/) · [Neovim](config/nvim/) · [OpenCode](config/opencode/) · [Hyprland](config/hyprland/) · [Ambxst](desktop/ambxst/)

See [how the installer works](docs/architecture.md) before changing its behavior.

License: MIT
