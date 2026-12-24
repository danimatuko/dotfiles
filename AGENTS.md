# AGENTS.md

Guidance for agents working in `/home/danimatuko/dotfiles`.

## Scope

- Root rules apply repo-wide unless a deeper `AGENTS.md` overrides them.

## Installer boundaries

- Target Arch and Arch-based distributions. Keep the installer in Bash.
- `install.sh` dispatches four modes. Keep personal links (`setup/links.sh`) independent of package and service changes (`setup/desktop.sh`).
- `--core` and `--hyprland` must work without sudo, network access or a particular desktop shell. Preserve existing files, ask before replacement and back up approved changes. Repeated runs should leave matching links alone.
- Keep shared Lua preferences in `hyprland/` and personal app configs in `config/`. Desktop commands, pin checks and colors belong under `desktop/ambxst/`. Keep hardware-specific preferences separate from shortcuts.
- Keep dependency pins in `desktop/ambxst/version.conf`. Use short-lived branches for experiments. Avoid introducing another profile manager.
- `bin/` holds personal commands. Link regular executable files only. `setup/kvm.sh` is independent of the desktop installation.
- Never run the live installer for automated checks. Use `bash tests/install.sh` on Arch with Hyprland installed. It uses disposable homes, real config validation and simulated system operations.
- Check shell edits with `bash -n`, Lua files individually with `luac -p`, and review `git diff --check`.

## Branch Naming Convention

Use branch names in one of these formats:

- Preferred: `<type>/<area>-<short-description>`
- Allowed: `<type>/<short-description>`

### Types

- Required `type` values: `feat`, `fix`, `chore`, `docs`, `refactor`, `style`, `test`, `perf`, `ci`, `revert`

### Area and Description

- `area` is optional but recommended (for example: `hypr`, `setup`, `bin`, `nvim`)
- `short-description` is required, action-focused, and lowercase kebab-case

### Reserved Prefixes

- `release/<date-or-version>` (for example: `release/2026-05-17`, `release/v1.2.0`)
- `hotfix/<area>-<short-description>` (for example: `hotfix/hypr-lockscreen-crash`)

### Examples

- `feat/hypr-shell-controls`
- `fix/hyprlock-theme-paths`
- `chore/setup-prune-legacy-links`
- `docs/branch-naming-convention`
- `refactor/bin-network-script-cleanup`
- `fix/update-readme-links`

### Rules

- Use lowercase letters, numbers, and `-` only
- Do not use spaces, underscores, or camelCase
- Keep names concise (prefer ~50 characters or fewer)
- Keep one primary concern per branch
