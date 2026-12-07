#!/bin/bash

# SPDX-FileCopyrightText: 2023-2026 Greg Back <git@gregback.net>
# SPDX-License-Identifier: MIT

vscode_dir="${HOME}/dotfiles/VSCode"
extensions_file="${vscode_dir}/extensions"

# Read one or more extension files, stripping comments and blank lines.
# Safe for glob expansion — silently skips paths that don't exist.
code.read-extension-files() {
    for f in "$@"; do
        if [[ -f "$f" ]]; then
            sed -e '/^#/d' -e '/^$/d' "$f" || return
        fi
    done
}

# Emit the sorted union of the base extension list and any requested profile(s).
# Usage: code.configured-extensions [profile ...]
# With no arguments, defaults to $CODE_EXTENSION_PROFILES (space- or comma-separated).
# Example: code.configured-extensions elastic
code.configured-extensions() {
    local profiles=()
    if [[ $# -gt 0 ]]; then
        profiles=("$@")
    elif [[ -n "${CODE_EXTENSION_PROFILES:-}" ]]; then
        # Split CODE_EXTENSION_PROFILES on spaces and commas, drop empty tokens.
        # Using command substitution so word-splitting works in both bash and zsh.
        local words
        words=$(printf '%s\n' "${CODE_EXTENSION_PROFILES}" | tr ', ' '\n') || return
        # shellcheck disable=SC2207
        profiles=($(printf '%s\n' "$words"))
    fi

    local files=("$extensions_file") profile profile_file lines
    for profile in ${profiles[@]+"${profiles[@]}"}; do
        profile_file="${vscode_dir}/extensions.${profile}"
        if [[ -f "$profile_file" ]]; then
            files+=("$profile_file")
        else
            echo "code.configured-extensions: no profile file for '${profile}' (expected ${profile_file})" >&2
        fi
    done

    lines=$(code.read-extension-files "${files[@]}") || return
    printf '%s\n' "$lines" | sort -u
}

# Open the git repository of the current directory in VS Code
alias coder="code \$(git rev-parse --show-toplevel)"
