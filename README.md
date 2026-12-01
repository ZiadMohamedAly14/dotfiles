# dotfiles

Config files for [Omarchy 4](https://omarchy.org), managed with GNU Stow.

Deployed by **[omarchy-supplement](https://github.com/ZiadMohamedAly14/omarchy-supplement)** —
this repo doesn't install itself.

## Layout

Each top-level directory except `templates/` is a Stow package whose interior mirrors
`$HOME`:

```
bash/.bashrc                        → ~/.bashrc
hypr/.config/hypr/bindings.lua      → ~/.config/hypr/bindings.lua
```

## Packages

| Package | Contents |
|---|---|
| `bash` | `.bashrc` — Omarchy's bootstrap block plus personal aliases, exports, functions; sources `~/.config/bash/hosts/$HOSTNAME.sh` last |
| `hypr` | The five Hyprland override files (`bindings` `monitors` `input` `looknfeel` `autostart`), plus `host.lua` and `hosts/<hostname>.lua` |
| `alacritty` | `~/.config/alacritty/alacritty.toml` |
| `starship` | `~/.config/starship.toml` |
| `desktop` | `~/.local/share/applications/*.desktop` overrides for Electron apps |
| `cache-cleanup` | Monthly `cache-cleanup.timer` + `~/.local/bin/cache-cleanup` (npm, go, mise, yay caches); enabled by omarchy-supplement |
| `vscode` | `~/.config/Code/User/keybindings.json` only — stowed only where `code` is installed |

`templates/` is **not** a Stow package. It holds files Omarchy rewrites, which a symlink
would not survive — `omarchy/shell.json` (replaced via `mv`) and `vscode/settings.json`
(truncated by the VS Code installer, edited by the theme hook). `install-dotfiles.sh`
copies each in once, only while the live file is still Omarchy's stock version; after
that the machine owns it and `audit.sh` reports drift.

Themes, backgrounds and branding are deliberately not captured — a new machine gets
Omarchy's default look.

`~/.config/hypr/hyprland.lua` is deliberately **not** tracked — it's Omarchy's loader, and
pinning a stale copy would break future versions.

## Usage

Deploy is handled by `install-dotfiles.sh` in omarchy-supplement. Manually:

```bash
cd ~/dotfiles
stow --no-folding bash hypr
```

`--no-folding` links files, never whole directories — otherwise a package whose target
directory doesn't exist yet (`~/.config/Code`) becomes one symlink into the repo, and the
app writes its state here.

Deployed paths are **symlinks into this repo**, so editing the live file edits the repo
file. There's no copy-back step — just commit from `~/dotfiles`.

## Adding a package

1. Create `<name>/` here with the full `$HOME`-relative path inside
2. Add `<name>` to the `PACKAGES` array in omarchy-supplement's `install-dotfiles.sh`

Both steps, or it never deploys.

## Hyprland

Config is **Lua** in Omarchy 4. These files load after Omarchy's defaults, so they win.

```lua
o.bind("SUPER + E", "Editor", { launch = "code" })
hl.unbind("SUPER + F")        -- always unbind before rebinding
```

Bindings **stack** rather than replace — rebinding a bound key gives you two actions on one
press. Check first with `omarchy menu keybindings --print`.

After any change: `hyprctl reload && hyprctl configerrors`.

## Per-machine files

Every file is stowed to every machine, so shared files stay **generic**. What is true of
one machine goes in a host file; only the one matching the hostname loads:

| File | Loaded by |
|---|---|
| `hypr/.config/hypr/hosts/<hostname>.lua` | `host.lua`, required at the end of `autostart.lua` — loads after the other override files, so it wins |
| `bash/.config/bash/hosts/<hostname>.sh` | the end of `.bashrc` |

A missing host file is fine. `hosts/pc.lua` holds the desktop's DP-1 mode and its
`nvibrant` level. Things that only make sense where a tool exists are guarded instead
(`.bashrc` sets the Android env only if `~/Android/Sdk` exists).

## Other things worth capturing later

Not tracked yet. Check first whether Omarchy rewrites the file — if so it belongs in
`templates/`, not a package:

| Path | Controls |
|---|---|
| `~/.config/omarchy/extensions/omarchy-menu.jsonc` | Custom entries in the `SUPER+SPACE` menu |
| `~/.config/omarchy/hooks/<event>.d/` | Scripts on post-boot, post-update, theme-set, battery-low |
| `~/.config/foot/` | Terminal |
| `~/.XCompose` | Emoji and autocomplete shortcuts |

See `/usr/share/omarchy/manual/31-dotfiles.md`.
