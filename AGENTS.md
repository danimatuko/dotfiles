# Working on these dotfiles

- Read [the installer map](docs/architecture.md) first. Check executable behavior when documentation differs.
- Use Bash and target Arch-based distributions. Keep `--core` and `--hyprland` offline and unprivileged. Prompt before replacing existing files, back up approved changes and skip matching links.
- Keep shared preferences independent of the desktop shell. Keep Ambxst commands, colors and release pins under `desktop/ambxst/`. Avoid adding a profile manager.
- Link only regular executable files from `bin/`. `setup/kvm.sh` is independent of desktop setup.
- Test in disposable homes with `bash tests/install.sh`. Never run the live installer as an automated check. Run `bash -n` on edited Bash files, `luac -p` on each edited Lua file and `git diff --check`.
- Use short-lived branches named `type/area-description` or `type/description` in lowercase kebab case. Types: `feat`, `fix`, `chore`, `docs`, `refactor`, `style`, `test`, `perf`, `ci`, `revert`. Reserve `release/<date-or-version>` and `hotfix/<area>-<description>`.
