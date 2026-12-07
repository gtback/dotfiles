#!/bin/bash

# SPDX-FileCopyrightText: 2022-2026 Greg Back <git@gregback.net>
# SPDX-License-Identifier: MIT

# This is the output of `brew shellenv`, but doesn't assume that `brew` is
# currently available on `$PATH`.
export HOMEBREW_PREFIX="${LOCAL_HIERARCHY}"
export HOMEBREW_CELLAR="${LOCAL_HIERARCHY}/Cellar"
export HOMEBREW_REPOSITORY="${LOCAL_HIERARCHY}"
export PATH="${LOCAL_HIERARCHY}/bin:${LOCAL_HIERARCHY}/sbin${PATH+:$PATH}"
export MANPATH="${LOCAL_HIERARCHY}/share/man${MANPATH+:$MANPATH}:"
export INFOPATH="${LOCAL_HIERARCHY}/share/info:${INFOPATH:-}"

export HOMEBREW_BUNDLE_NO_LOCK=1
export HOMEBREW_CLEANUP_MAX_AGE_DAYS=14
export HOMEBREW_NO_ENV_HINTS=1

# https://docs.brew.sh/Analytics#opting-out
export HOMEBREW_NO_ANALYTICS=1

export HOMEBREW_BAT=1
export HOMEBREW_INSTALL_BADGE="✅"

export HOMEBREW_VERIFY_ATTESTATIONS=1

# https://blog.jpalardy.com/posts/untangling-your-homebrew-dependencies/
alias brew.graph-deps="brew graph --installed --reduce --highlight-leaves | fdp -T png -o graph.png"

alias brew.reset="brew update-reset && brew update"

brew.find-all-brewfiles() {
    # - Find all Brewfiles in code/ and dotfiles/
    # - Find any Brewfiles in the home directory (if any exist)
    fd -I Brewfile "${HOME}/code" "${HOME}/dotfiles"
    fd --max-depth 1 Brewfile "${HOME}"
}

brew.find-brewfiles() {
    # - Remove all files listed in the BREWFILE_IGNORE variable (typically used for
    #   files for other hostnames)
    local brewfiles
    brewfiles=$(brew.find-all-brewfiles) || return
    printf '%s\n' "$brewfiles" | grep -E -v "${BREWFILE_IGNORE:-xxxxxx}"
}
