# ---------------------------------------------------------------------------
# Omarchy bootstrap — do not remove or reorder these three blocks.
# ---------------------------------------------------------------------------

# Omarchy environment (OMARCHY_PATH + PATH), needed even for non-interactive shells
[[ -r /usr/share/omarchy/default/bash/env-bootstrap ]] && source /usr/share/omarchy/default/bash/env-bootstrap

# If not running interactively, don't do anything else (leave this above the rc source)
[[ $- != *i* ]] && return

# All the default Omarchy aliases and functions.
# Don't edit those directly — override them below instead.
source "$OMARCHY_PATH/default/bash/rc"

# ---------------------------------------------------------------------------
# Everything below is mine.
# See what Omarchy already defines before adding:
#   ls $OMARCHY_PATH/default/bash/
#   alias | less
# ---------------------------------------------------------------------------

# --- environment -----------------------------------------------------------
# export EDITOR="code --wait"
# export PGHOST="/var/run/postgresql"

# --- aliases ---------------------------------------------------------------
# alias g='git'
# alias ll='eza -la'

# --- functions -------------------------------------------------------------
# mkcd() { mkdir -p "$1" && cd "$1"; }

# --- path ------------------------------------------------------------------
# export PATH="$HOME/.local/bin:$PATH"

# Android SDK (Expo / React Native) — only where Android Studio installed it,
# so machines without the dev group get no dangling PATH entries.
if [[ -d $HOME/Android/Sdk ]]; then
  export ANDROID_HOME="$HOME/Android/Sdk"
  export ANDROID_USER_HOME="$HOME/.android"
  export PATH="$PATH:$ANDROID_HOME/emulator:$ANDROID_HOME/platform-tools"
fi

# --- per-machine -----------------------------------------------------------
# ~/.config/bash/hosts/<hostname>.sh — add one to the bash package for a
# machine that needs its own env. Every host file is stowed everywhere; only
# the matching one is sourced. Keep this last so it can override the above.
# Short name, matching hypr/host.lua and the supplement's lib.sh.
if [[ -r $HOME/.config/bash/hosts/${HOSTNAME%%.*}.sh ]]; then
  source "$HOME/.config/bash/hosts/${HOSTNAME%%.*}.sh"
fi
