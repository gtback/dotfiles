#!/usr/bin/env bash

# SPDX-FileCopyrightText: 2020-2026 Greg Back <git@gregback.net>
# SPDX-License-Identifier: MIT

# /bin/bash on macOS is old and doesn't support `-e` escape codes

set -eufo pipefail
IFS=$'\n\t'

RED='\e[31m'
YELLOW='\e[33m'
GREEN='\e[32m'
RESET='\e[0m'

red() {
    echo -e "${RED}$1${RESET}"
}

yellow() {
    echo -e "${YELLOW}$1${RESET}"
}

green() {
    echo -e "${GREEN}$1${RESET}"
}

# If you don't pass a second argument, the first argument is symlinked into
# `$XDG_CONFIG_HOME`.
symlink() {
    SRC="$dotfiles_dir/$1"
    [ -e "$SRC" ] || (echo "No file named $SRC" && exit 1)
    DEST="${2:-$XDG_CONFIG_HOME/$1}"

    if [ -L "$DEST" ]; then
        # If $DEST is a symlink, check if it's already pointing to the right place.
        current_src="$(readlink -f "$DEST")"
        if [ "$current_src" != "$SRC" ]; then
            red "'$DEST' is symlink to '$current_src', not '$SRC'"
            return 1
        else
            green "'$DEST' is already a symlink to '$SRC'"
            return 0
        fi
    elif [ -d "$DEST" ]; then
        # If $DEST exists, but it's a directory, this is OK (we'll symlink
        # *into* that directory), but if it's a file, raise an error.
        new_dest="$DEST/$(basename "$1")"
        if [ -L "$new_dest" ]; then
            green "'$new_dest' is already a symlink to '$SRC'"
            return 0
        elif [ -e "$new_dest" ]; then
            current_src="$(readlink -f "$new_dest")"
            if [ "$current_src" != "$SRC" ]; then
                red "'$new_dest' is symlink to '$current_src', not '$SRC'"
                return 1
            else
                green "'$new_dest' is already a symlink to '$SRC'"
                return 0
            fi
        else
            yellow "Creating $new_dest"
        fi
    elif [ -e "$DEST" ]; then
        red "File already exists at '$DEST'"
        return 1
    fi
    ln -svfFn "$SRC" "$DEST"
}

pushd "$HOME/dotfiles" >/dev/null
dotfiles_dir=$(git rev-parse --show-toplevel)

# If this is running for the first time, these variables won't be set.
set +u
source env/xdg.sh
set -u

# Ensure the primary XDG directories exist
mkdir -p "$XDG_CACHE_HOME" "$XDG_CONFIG_HOME" "$XDG_DATA_HOME"

# Set up directory with environment variables
symlink env

symlink sh

# Set up ZSH
symlink zsh
# .zshenv needs to be in $HOME to bootstrap ZDOTDIR
symlink zsh/zshenv ~/.zshenv
mkdir -p "$XDG_CACHE_HOME/zsh"
mkdir -p "$XDG_DATA_HOME/zsh"

symlink agents
symlink brewfile
symlink broot
symlink direnv
symlink gh
symlink git
symlink gnupg
symlink krew
symlink mise
symlink pip
symlink pipx
symlink pypoetry
symlink tmux
symlink uv
symlink vim

# VSCode's `mise.binPath` points at ~/.local/bin/mise, since GUI-launched VSCode
# doesn't have the shell's PATH and the Homebrew prefix differs between Intel and
# Apple Silicon. Hosts that install mise with the official installer already have
# a real binary there, which must not be replaced with a symlink.
local_mise="$HOME/.local/bin/mise"
if [ -e "$local_mise" ] && [ ! -L "$local_mise" ]; then
    green "'$local_mise' is a standalone binary; leaving it alone"
elif mise_bin="$(command -v mise)"; then
    if [ "$mise_bin" = "$local_mise" ]; then
        green "'$local_mise' is already the mise on PATH"
    else
        mkdir -p "$HOME/.local/bin"
        ln -sfn "$mise_bin" "$local_mise"
        green "'$local_mise' -> '$mise_bin'"
    fi
else
    yellow "mise not found; skipping ~/.local/bin/mise symlink"
fi

symlink _jsbeautifyrc ~/.jsbeautifyrc
symlink _pythonstartup ~/.pythonstartup

symlink starship.toml ~/.config/starship.toml

# Joplin does not respect XDG_CONFIG_HOME, and puts both data and cache data in
# the hard-coded `~/.config/joplin-desktop/` directory.
# https://github.com/laurent22/joplin/issues/6524
joplin_dir="$HOME/.config/joplin-desktop"
mkdir -p "$joplin_dir"
symlink joplin-desktop/userchrome.css "$joplin_dir/userchrome.css"
symlink joplin-desktop/userstyle.css "$joplin_dir/userstyle.css"

# TODO: Make this work outside of macOS
vscode_settings_dir="$HOME/Library/Application Support/Code/User"
mkdir -p "$vscode_settings_dir"
symlink VSCode/keybindings.json "$vscode_settings_dir/keybindings.json"
symlink VSCode/settings.json "$vscode_settings_dir/settings.json"
symlink VSCode/tasks.json "$vscode_settings_dir/tasks.json"

# TODO: Make this work outside of macOS
symlink espanso "$HOME/Library/Preferences"

# Claude Code keeps runtime state (~/.claude.json, sessions/, projects/) alongside
# config in ~/.claude, so link individual files rather than the directory.
# settings.json is NOT symlinked — claude.render generates it from settings layers.
mkdir -p "$HOME/.claude"
symlink claude/CLAUDE.md "$HOME/.claude/CLAUDE.md"

# gcloud keeps auth state in ~/.config/gcloud, so link individual files rather
# than the directory.
mkdir -p "$HOME/.config/gcloud"
symlink gcloud/.default-cloud-sdk-components "$HOME/.config/gcloud/.default-cloud-sdk-components"

# pi keeps state (auth.json, models-store.json, trust.json) alongside config in
# $PI_CODING_AGENT_DIR, so link individual files rather than the directory.
mkdir -p "$PI_CODING_AGENT_DIR" "$PI_CODING_AGENT_SESSION_DIR"
symlink pi/AGENTS.md "$PI_CODING_AGENT_DIR/AGENTS.md"
symlink pi/settings.json "$PI_CODING_AGENT_DIR/settings.json"
symlink pi/mcp.json.tpl "$PI_CODING_AGENT_DIR/mcp.json.tpl"

if [ -e "$HOME/.bashrc" ] && grep -q 'source ~/dotfiles/_bashrc' "$HOME/.bashrc"; then
    green ".bashrc has already been modified"
else
    yellow "Updating .bashrc"
    echo 'source ~/dotfiles/_bashrc' >>"$HOME/.bashrc"
fi

# Symlink all virtualenvwrapper hooks
set +f
for f in virtualenvwrapper/*; do
    # TODO: Handle first time install (before this is defined) better
    [[ -z "${WORKON_HOME:-}" ]] || symlink "$f" "$WORKON_HOME"
done
set -f

launch_agents="$HOME/Library/LaunchAgents"
mkdir -p "$launch_agents"
symlink macos/com.local.KeyRemapping.plist "$launch_agents/com.local.KeyRemapping.plist"

# On Apple Silicon, Homebrew installs into /opt/homebrew rather than /usr/local.
# https://docs.brew.sh/Installation
machine_arch=$(arch)
if [ "$machine_arch" == "arm64" ]; then
    export LOCAL_HIERARCHY="/opt/homebrew"
fi
languagetool_etc="${LOCAL_HIERARCHY}/etc/languagetool"
if [ -d "$languagetool_etc" ]; then
    symlink languagetool/server.properties "$languagetool_etc/server.properties"
else
    yellow "languagetool not installed; skipping server.properties symlink"
fi

popd >/dev/null
