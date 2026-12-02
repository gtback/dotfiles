# frozen_string_literal: true

# For x86_64 (Intel) Macs: plato and mjolnir. Homebrew has no current bottles
# for them, so formulae would build from source (rust and llvm for these two),
# and upstream stopped shipping x86_64-apple-darwin binaries for some tools.
# The mise side is mise/config.x86_64.toml.

# delta's releases after 0.18.2 only ship aarch64-apple-darwin binaries, so
# mise pins 0.18.2 instead.
exclude brew "git-delta"

# mise is installed with the official installer (https://mise.run) so that it
# isn't built from source, and updates with `mise self-update`.
exclude brew "mise"

# Moved to mise (see mise/config.x86_64.toml) to get prebuilt binaries instead
# of from-source builds now that Homebrew has dropped Intel-macOS bottles
# past Sonoma.
exclude brew "bat"
exclude brew "direnv"
exclude brew "dust"
exclude brew "eza"
exclude brew "fd"
exclude brew "fzf"
exclude brew "gh"
exclude brew "mcfly"
exclude brew "pipx"
exclude brew "ripgrep"
exclude brew "sd"
exclude brew "shellcheck"
exclude brew "shfmt"
exclude brew "starship"
exclude brew "tmux"
exclude brew "tpack"
exclude brew "zoxide"

# broot's mise backend (github:canop/broot) only bundles an aarch64-apple-darwin
# binary in its release zip despite shipping a separate x86_64-apple-darwin
# tarball upstream, so it doesn't work via mise on these Intel hosts. Not
# important enough to keep on Homebrew just for this.
exclude brew "broot"
