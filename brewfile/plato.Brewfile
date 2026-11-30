# frozen_string_literal: true

file ./presets/x86_64.Brewfile

brew "ffmpeg"

cask "adobe-digital-editions"
cask "anki"
cask "backblaze"
cask "balenaetcher"
cask "bitwarden"
cask "docker-desktop"
cask "drawio"
cask "dropbox"
cask "firefox"
cask "jellyfin"
cask "libreoffice-still"
cask "netnewswire"
cask "quicken"
cask "thunderbird"
cask "ungoogled-chromium"
cask "xmind"

mas "Apple Configurator", id: 1037126344
mas "Brother iPrint&Scan", id: 1193539993
mas "Cardhop", id: 1290358394
mas "Okta Verify", id: 490179405
mas "WireGuard", id: 1451685025

# Moved to mise (see mise/config.plato.toml) to get prebuilt binaries instead
# of from-source builds now that Homebrew has dropped Intel-macOS bottles
# past Sonoma. The tools shared with mjolnir are in presets/x86_64.Brewfile.
exclude brew "pipx"
exclude brew "tpack"
