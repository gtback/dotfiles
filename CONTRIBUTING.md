# Contributing

This is a personal dotfiles repo. This file documents conventions for commit
style, repo structure, and shell code — for both humans and agents making
changes.

## Commit messages

`scope: Imperative description` — colon delimiter, per
<https://scopedcommits.com/>.

Commits before 2026-08 use `[scope] Description`. That bracket form is **not**
the convention going forward; ignore it when inferring style from `git log`.

Scope is usually the top-level directory touched (`vscode`, `git`, `brew`,
`sh`, `mise`). For changes spanning several, use a broader scope or list them
comma-separated; use `global` or `all` only for genuinely tree-wide changes.

## Pre-commit hooks

These run automatically on every commit — write code that passes them:

- `shellcheck` — all shell scripts
- `shellcheck` masked returns (SC2312), executable scripts and the `sh/`
  libraries they source (listed in `.pre-commit-config.yaml`)
- `shell-strict-mode` — executable shell scripts must start with
  `set -euo pipefail` and `IFS=$'\n\t'` (see [Strict mode](#strict-mode))
- `shfmt -i 4 -bn` — 4-space indent; binary operators (`|`, `&&`, `||`) begin
  continuation lines
- `black` — Python files
- `lib/pkgs` unit tests, when `lib/pkgs/` or the `brew.*` scripts change
- `end-of-file-fixer`, `trailing-whitespace`

## Python libraries (`lib/`)

Shared Python lives in `lib/`, currently the `pkgs` package behind
`bin/brew.compile` and `bin/brew.usage`.

- Stdlib only: no packaging and no venv. Keep `lib/pkgs/brewfile.py` free of
  3.10+ syntax, since `brew.up` may run it under macOS's system Python.
- `bin/` scripts import with
  `sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "lib"))`,
  then `from pkgs import …`.
- Run the tests with `python3 -m unittest discover -s lib -t lib`. A
  pre-commit hook runs them when `lib/pkgs/` or those scripts change.

## Shell code

### Library vs. script vs. alias

**Aliases** (`sh/aliases`) — pure string substitution, no arguments or logic.

**Functions in `sh/*.sh`** — two cases only:

1. Must run in the current shell (e.g. `kn()` changes kubectl context,
   `cd`-based helpers)
2. Composable library primitives sourced and called by `bin/` scripts

**Scripts in `bin/`** — everything else: self-contained operations that don't
modify shell state, always get [strict mode](#strict-mode), and benefit from
being runnable standalone.

### `sh/` loading

All `sh/*.sh` files are auto-sourced by `.zshrc` (plus `sh/<os>/*.sh` and
`sh/local/*.sh`). Only `sh/aliases` and `sh/exports` get the `.<os>` /
`.<hostname>` / `.local` cascade. Name files after a topic: `code.sh`,
`brew.sh`, `git.sh`. Functions follow dot-namespacing: `topic.verb` or
`topic.verb-noun`. No `case`-based subcommand dispatch — separate functions per
verb.

### `bin/` script template

```bash
#!/bin/bash

# SPDX-FileCopyrightText: <year> Greg Back <git@gregback.net>
# SPDX-License-Identifier: MIT

# One-line description of what the script does.
# Additional context if needed.
#
# Usage: script-name [args]
# Example: script-name foo

set -euo pipefail
IFS=$'\n\t'

# shellcheck source=../sh/topic.sh
source "${XDG_CONFIG_HOME}/sh/topic.sh"
```

Scripts that use top-level variables from a sourced file need
`# shellcheck disable=SC2154` (shellcheck resolves functions from sourced files
but not always top-level variable assignments).

### Strict mode

Every executable shell script starts with the
[unofficial bash strict mode](http://redsymbol.net/articles/unofficial-bash-strict-mode/):

```bash
set -euo pipefail
IFS=$'\n\t'
```

The `shell-strict-mode` pre-commit hook enforces this on every file with the
executable bit and a shell shebang. Files that are sourced (`sh/*`, `_bashrc`,
`virtualenvwrapper/post*`) are not executable and must **not** set it, since
`set -e` and `IFS` would leak into the interactive shell.

Consequences to write for:

- `IFS` no longer includes a space, so unquoted `$var` and `for x in $(cmd)`
  split on newlines and tabs only. Quote expansions as usual; this fixes
  filenames with spaces rather than breaking them.
- To split on spaces, set `IFS` for just that command: `IFS=' ' read -r -a
  arr <<<"$str"`. To join with spaces, build the string with `printf -v` or
  `local IFS=' '`; `"$*"` joins with a newline now.
- When parsing `git for-each-ref` or similar output with `read`, separate the
  fields with a tab (`%09`), and put fields that can be empty last. Tab is
  IFS whitespace, so consecutive tabs collapse.
- `cmd && other` as the last command of a function (or script) returns 1 when
  `cmd` fails, which `set -e` treats as an error. Use `if`.
- A failing `$(cmd)` inside an argument, test or heredoc, and any failure
  inside `<(cmd)`, is ignored. Assign to a variable first; use `|| true`
  inside `$(…)` where failure is fine.
- In a sourced library, write `x=$(cmd) || return`: an interactive shell has
  no `set -e`. Don't use `exit`, and check changes under both zsh and bash.
- A `grep` in a pipeline exits 1 on no match; guard with `|| true` where "no
  match" is fine.

### Idioms

```bash
# Positional arg with default
arg=${1:-default}

# Arg or interactive fzf picker
NAMESPACE=${1:-$(kubectl get namespaces | fzf | awk '{print $1}')}

# Safe empty-array expansion (works in bash 3.2 + zsh)
for item in ${arr[@]+"${arr[@]}"}; do ...

# Splitting a string into array (works in both bash and zsh)
# shellcheck disable=SC2207
arr=($(printf '%s\n' "$VAR" | tr ', ' '\n' | grep -v '^$'))

# BSD grep workaround: macOS grep mishandles ^$ inside alternation with -E
grep -Ev '^#' "$f" | grep -Ev '^$'   # not: grep -Ev '(^#|^$)'
```

## Repo structure

### Gitignore layers

- `*.local` — any local override (e.g. `sh/exports.local`, `git/config.local`)
- `**/local/**` — private per-machine content (e.g. `sh/local/private.sh`,
  `brewfile/local/*.Brewfile`). Shareable named sets belong in a tracked sibling
  directory (e.g. `brewfile/presets/`), not under `local/`.
- `.vscode/*` with explicit allowlist — VS Code workspace files are globally
  gitignored (in `~/.config/git/ignore`); only `settings.json`, `tasks.json`,
  `launch.json`, `extensions.json` are excepted

### Directory naming

Directories that symlink into XDG (`~/.config/`) are lowercase to match the
convention of programs that read them. Directories with custom per-file
symlinking (like `VSCode/`) can be capitalized for visual distinction. Avoid
near-duplicate names that differ only in case — macOS uses a case-insensitive
filesystem by default.

`VSCode/` and `.vscode/` serve different purposes: `.vscode/` is repo workspace
config (read by VS Code when opening this repo), `VSCode/` is user-profile
config (specific files symlinked by `install.sh` into `~/Library/Application
Support/Code/User/`).

`claude/` and `.claude/` serve different purposes: `.claude/` is repo project
config (read by Claude Code when working in this repo), `claude/` is user-global
config (`claude/CLAUDE.md` is symlinked to `~/.claude/CLAUDE.md`, and
`claude/settings.json` is merged by `claude.render` into
`~/.claude/settings.json`).

### `install.sh` symlink patterns

Two modes:

- **Whole directory:** `symlink sh` → `~/.config/sh` — all files inherit the
  path
- **Per-file:** `symlink VSCode/settings.json
  "$vscode_settings_dir/settings.json"` — when only specific files belong in the
  target

### Profile pattern

Some tools support multiple named configurations tracked in the same directory.
`brewfile/` and `VSCode/extensions` both use this pattern:

| File                               | Purpose                                              |
|------------------------------------|------------------------------------------------------|
| `VSCode/extensions`                | Universal base set                                   |
| `VSCode/extensions.<name>`         | Named add-on (tracked, public IDs)                   |
| `VSCode/extensions.local`          | Machine-local overrides (gitignored by `*.local`)    |
| `brewfile/Brewfile`                | Universal base                                       |
| `brewfile/presets/<name>.Brewfile` | Tracked preset — generic, public tool grouping       |
| `brewfile/local/*.Brewfile`        | Private presets (gitignored by `**/local/**`)        |
| `brewfile/$HOSTNAME.Brewfile`      | Host profile — selects presets, trims with `exclude` |

Machine identity lives in the untracked layer (`sh/local/*.sh`, gitignored by
`**/local/**`). That file exports e.g. `CODE_EXTENSION_PROFILES=private` to opt
the machine in. Presets are tracked because the IDs are public; secrets and
internal paths are not.

Tools that mix runtime state into their config directory (pi, Claude Code) cannot
be whole-directory symlinked. Instead, individual config files are symlinked and
settings are **rendered** by a `bin/` script that deep-merges the layer files
into the live location. See `bin/pi.mcp-render` and `bin/claude.render`.

### Dependency declaration

| Tool                    | Where declared                              |
|-------------------------|---------------------------------------------|
| Homebrew formulae/casks | `brewfile/Brewfile` (+ host-specific files) |
| pipx packages           | `pipx/pipx.lock`                            |
| mise-managed runtimes   | `mise/config.toml`                          |
| `npx`-invoked packages  | not declared — worth fixing                 |
