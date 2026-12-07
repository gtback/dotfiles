#!/bin/bash

# SPDX-FileCopyrightText: 2021-2026 Greg Back <git@gregback.net>
# SPDX-License-Identifier: MIT

# Allow user to select from a list of items stored in 1Password, then copy that
# item's password to the clipboard.
function op.copy-password() {
    local items rows id data username password
    items=$(op item list --format json) || return
    rows=$(jq -r '.[] | [.id, .title,  "(" + .additional_information + ")"] | @tsv' <<<"$items") || return
    rows=$(sort <<<"$rows") || return
    id=$(fzf -1 -q "${1:-}" --with-nth 2,3 --bind 'enter:become(echo {1})' <<<"$rows") || return
    data=$(op item get "$id" --format json) || return

    username=$(jq -r '.fields[] | select(.purpose == "USERNAME").value' <<<"$data") || return
    password=$(jq -r '.fields[] | select(.purpose == "PASSWORD").value' <<<"$data") || return
    printf '%s\n' "$password" | pbcopy

    echo >&2 "Password for '$username' copied to clipboard"
}

function op.get-password() {
    op item get "${1}" --reveal --fields password
}

function op.get-credential() {
    op item get "${1}" --reveal --fields credential
}
