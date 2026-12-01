# dotfiles

GNU Stow packages for **Omarchy 4**. The declarative half of a pair with
**[omarchy-supplement](https://github.com/ZiadMohamedAly14/omarchy-supplement)**, which
installs things and deploys this repo.

Rule: **a file that lives in `$HOME` → here. Anything that changes system state →
omarchy-supplement.** No install scripts in this repo.

Themes, backgrounds and branding are deliberately **not** captured — a new machine uses
Omarchy's default look.

## Stow mechanics

Each top-level directory is a package; its interior mirrors `$HOME`:

```
~/dotfiles/hypr/.config/hypr/bindings.lua
          └──┘ └─────────────────────────┘
        package    path relative to $HOME

stow hypr  →  ~/.config/hypr/bindings.lua → ~/dotfiles/hypr/.config/hypr/bindings.lua
```

Two consequences:

- **The clone must be at `~/dotfiles`** — Stow resolves targets relative to the package's
  parent directory.
- **Stow will not overwrite a regular file.** `install-dotfiles.sh` moves conflicts to
  `~/.dotfiles-backup-<timestamp>/` first.
- **Always `--no-folding`.** Otherwise a package whose target directory doesn't exist yet
  is linked as one directory symlink, and the app writes its state into this repo.

Deployed paths are symlinks into this repo, so editing the live file edits the repo file.
No sync step; commit from `~/dotfiles`.

## Packages

| Package | Deploys | Notes |
|---|---|---|
| `bash` | `~/.bashrc` | Omarchy's bootstrap block **must stay first and unmodified**; sources `~/.config/bash/hosts/$HOSTNAME.sh` last |
| `hypr` | `~/.config/hypr/*.lua` | Five override files + `host.lua` + `hosts/<hostname>.lua` — not the loader |
| `alacritty` | `~/.config/alacritty/alacritty.toml` | Replaces Omarchy's file; keeps its theme import so `omarchy theme` still works |
| `starship` | `~/.config/starship.toml` | Literal hex palette — deliberately not theme-aware |
| `desktop` | `~/.local/share/applications/*.desktop` | User overrides shadowing `/usr/share/applications`. Home for Electron apps that need `--password-store=gnome-libsecret` — Chromium can't detect a keyring on Hyprland |
| `cache-cleanup` | `~/.config/systemd/user/cache-cleanup.{service,timer}`, `~/.local/bin/cache-cleanup` | Monthly cache purge; the timer is enabled by omarchy-supplement's `USER_SERVICES` |
| `vscode` | `~/.config/Code/User/keybindings.json` | Only stowed where `code` exists. **Not** `settings.json` — that's a template |

**`templates/` is not a Stow package.** Files Omarchy rewrites can't be symlinks:
`omarchy/shell.json` is replaced via temp file + `mv` (the link becomes a plain file), and
VS Code's `settings.json` is truncated with `>` by `omarchy install editor vscode`
(writing *through* the link) and edited by every theme change. `install-dotfiles.sh`
copies them in once, only while the live file is still stock. To update one, edit the
template; to keep a machine's changes, copy the live file back into `templates/`.

Before capturing a new file, check how Omarchy writes it — `mv`-replace, `>` truncation, or
`sed -i` without `--follow-symlinks` all mean template, not package.

**A package deploys only if its name is in the `PACKAGES` array in omarchy-supplement's
`install-dotfiles.sh`.** Creating a directory here does nothing on its own.

## Omarchy 4 specifics

### Hyprland is Lua

Omarchy ships five user-owned override files in `~/.config/hypr/`, `require`d *after* its
own defaults. That is the whole override mechanism — no config patching, no source lines.

```
hyprland.lua     loader, Omarchy's       ← NOT tracked here, deliberately
bindings.lua     monitors.lua
input.lua        looknfeel.lua           ← all tracked
autostart.lua
```

`hyprland.lua` stays untracked so Omarchy can change the loader between versions. If a
future version adds a new override file, add it here and it will just work.

### Per-host overrides — keep shared files generic

Every file is stowed to every machine. Anything true of only one machine (a monitor mode,
an `nvibrant` level, a machine's env vars) goes in a host file, never in a shared one:

- `hypr/.config/hypr/hosts/<hostname>.lua` — `autostart.lua` ends with
  `require("hypr.host")`; `host.lua` reads `/etc/hostname` and requires
  `hypr.hosts.<hostname>`. It loads after every shared file, so it wins. No host file is
  fine; a host file with an error still shows in `hyprctl configerrors`.
- `bash/.config/bash/hosts/<hostname>.sh` — sourced at the end of `.bashrc` if present.

`monitors.lua` is generic (`preferred`, `auto`). Tool-specific env in `.bashrc` is guarded
on the tool existing (`[[ -d ~/Android/Sdk ]]`).

API — `o.*` are Omarchy helpers, `hl.*` is Hyprland:

```lua
o.bind("SUPER + E", "Editor", { launch = "code" })   -- { launch = } wraps with uwsm-app
hl.unbind("SUPER + F")
hl.config({ input = { kb_options = "ctrl:nocaps" } })
hl.monitor({ output = "DP-2", mode = "2560x1440@144", position = "0x0", scale = 1 })
o.window("qemu", { workspace = "5" })
o.launch_on_start("my-service")
```

**Rules:**

- **Always `hl.unbind()` before rebinding.** Hyprland *stacks* bindings — rebinding a bound
  key leaves two actions on one press. Check with `omarchy menu keybindings --print`, and
  tell the user what the key was previously bound to.
- **Validate every change:** `hyprctl reload && hyprctl configerrors`. Repeat until clean.
- **Never trust remembered window-rule syntax** — it changes between Hyprland versions.
  Fetch https://wiki.hypr.land/Configuring/Basics/Window-Rules/ first, and prefer
  `o.window()`. Examples in `/usr/share/omarchy/default/hypr/windows.lua`.
- Hyphenated Hyprland keys need bracket syntax in Lua: `["tap-to-click"] = false`, since
  bare `tap-to-click` parses as subtraction.

Authoritative reference ships with the system:
`/usr/share/omarchy/default/agents/skills/omarchy/hyprland.md`. Read it before Hyprland
work.

### `.bashrc`

The first three blocks are Omarchy's bootstrap — `env-bootstrap` (sets `OMARCHY_PATH`), the
non-interactive guard, and `source "$OMARCHY_PATH/default/bash/rc"`. **Do not reorder,
edit, or remove them.** Personal config goes below.

Check what Omarchy already defines before adding an alias:
`ls /usr/share/omarchy/default/bash/`

### Careful: `omarchy refresh` writes through symlinks

`omarchy refresh hyprland` and `omarchy reinstall configs` do `cp -f` onto
`~/.config/hypr/*.lua`. If the path is a Stow symlink, the copy writes **through** it into
this repo, replacing your file with Omarchy's default.

Only explicit commands trigger it, never a plain `omarchy update`, and `git diff` shows
exactly what changed — but if a config suddenly reverts, this is why. Recover with
`git checkout`.

## Development happens on the machine

The repo is developed in `~/dotfiles` on the Arch box itself — edits are live through the
symlinks. Validate Hyprland changes with `hyprctl reload && hyprctl configerrors`, and run
`~/omarchy-supplement/audit.sh` to check every stowed file is still a link and the
templates haven't drifted.
