#!/bin/bash

# SPDX-FileCopyrightText: 2021-2026 Greg Back <git@gregback.net>
# SPDX-License-Identifier: MIT

# Shell functions for the GitHub CLI (`gh`): https://cli.github.com/

# Don't use GitHub Token environment variable, even if one is set.
alias gh="GITHUB_TOKEN= gh"

# List all members of a GitHub team:
# Args:
# - team_name
# - org_name (defaults to $GITHUB_ORG if not provided)
function gh.members() {
    # TODO: allow passing `org/team` as a single argument
    local team=$1
    local org=${2:-$GITHUB_ORG}
    local response logins
    response=$(gh api -XGET "orgs/${org}/teams/${team}/members" \
        -Fper-page=100 --paginate --cache 1h) || return
    logins=$(jq -r '.[].login' <<<"$response") || return
    sort <<<"$logins"
}

# Use fzf to select one or more members of a GitHub team and join them with commas
function gh.select-members() {
    local members selected
    members=$(gh.members "$@") || return
    selected=$(fzf --multi <<<"$members") || return
    paste -sd, - <<<"$selected"
}

function gh.require-org() {
    if [[ -z "${GITHUB_ORG:-}" ]]; then
        echo "gh.require-org: \$GITHUB_ORG is not set" >&2
        return 2
    fi
}

# Check whether a GitHub login is a member of an organization.
# Echoes "Yes" or "No" for interactive use.
# Exit status: 0 = member, 1 = not a member, 2 = could not determine.
function gh.is-org-member() {
    org=$1
    login=$2
    if [[ -z "$org" || -z "$login" ]]; then
        echo "gh.is-org-member: usage: gh.is-org-member <org> <login>" >&2
        return 2
    fi

    local out code
    # gh exits non-zero for a 404; the status code is parsed below.
    out=$(gh api -i "orgs/${org}/members/${login}" 2>&1) || true
    # Parse status code from response header (HTTP/x.x NNN) or gh error message (HTTP NNN)
    code=$(sed -nE 's/^HTTP\/[0-9.]+ ([0-9]{3}).*/\1/p' <<<"$out") || return
    if [[ -z "$code" ]]; then
        code=$(sed -nE 's/.*\(HTTP ([0-9]{3})\).*/\1/p' <<<"$out") || return
    fi

    code=${code%%$'\n'*} # first match only

    case "$code" in
    204) echo "Yes" ;;
    404)
        echo "No"
        return 1
        ;;
    302)
        echo "gh.is-org-member: cannot determine membership -- requester is not a member of '${org}'" >&2
        return 2
        ;;
    *)
        echo "gh.is-org-member: unexpected response for '${org}/${login}' (HTTP ${code:-unknown}): ${out}" >&2
        return 2
        ;;
    esac
}

function gh.check-token() {
    token=${1:-$GITHUB_TOKEN}
    http --check-status https://api.github.com/user Authorization:"token ${token}"
}

function gh.copy-token() {
    echo "$GITHUB_TOKEN" | pbcopy
}

function gh.rate-limit() {
    local token=${1:-$GITHUB_TOKEN}
    local response
    response=$(http https://api.github.com/rate_limit Authorization:"token ${token}") || return
    jq ".rate | {limit, used, remaining, reset: (.reset | todate) }" <<<"$response"
}

function gh.get-repo-id() {
    # TODO: allow passing the repo with or without the owner (user/org) prefix and determine it from $GITHUB_ORG or $GITHUB_USER
    local response
    response=$(gh api "/repos/$1") || return
    jq -r '.id' <<<"$response"
}

# Export $GITHUB_TOKEN into this shell from 1Password.
# Requires SECRET_NAME (1Password item name), e.g.:
#   SECRET_NAME="<item name>" gh.load-token
function gh.load-token() {
    local exports
    exports=$(load-gh-token.sh) || return
    eval "$exports"
}

# Check if GitHub is down
function gh.down() {
    npx -y is-github-down
}

# Find the GitHub App Installation ID within a particular organization.
# The argument is a regular expression used to find the app name. It doesn't need to be an exact match as long as it's unique.
# Requires a GitHub personal access token with `admin:org` permissions.
function gh.get-installation-id() {
    local app=${1:-renovate}
    local response rows matches
    response=$(gh api "/orgs/${GITHUB_ORG}/installations?per_page=100") || return
    rows=$(jq -r '.installations[] | [.id, .app_slug] | @tsv' <<<"$response") || return
    matches=$(rg "$app" <<<"$rows") || return
    awk -F '\t' 'NR == 1 { print $1 }' <<<"$matches"
}

# Find all the repos that a particular GitHub App is enabled on.
# The argument is a regular expression used to find the app name. It doesn't need to be an exact match as long as it's unique.
# Requires a GitHub personal access token with `admin:org` permissions.
function gh.app-repos() {
    local install_id response
    install_id=$(gh.get-installation-id "$1") || return
    response=$(gh api "/user/installations/${install_id}/repositories?per_page=100") || return
    jq -r '.repositories[].name' <<<"$response"
}

function gh.open() {
    # Not named `path`, which is tied to $PATH in zsh.
    local url domain branch repo_path
    url=$(git config remote.origin.url) || return
    domain=$(cut -f2 -d. <<<"$url") || return
    domain=$(tr ':' / <<<"$domain") || return
    branch=$(git rev-parse --abbrev-ref HEAD) || return
    repo_path=$(git ls-files --full-name "$1") || return
    open "https://github.${domain}/blob/${branch}/${repo_path}"
}
