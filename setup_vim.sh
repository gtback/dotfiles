#!/bin/bash

# SPDX-FileCopyrightText: 2013-2026 Greg Back <git@gregback.net>
# SPDX-License-Identifier: MIT

set -euo pipefail
IFS=$'\n\t'

bundleDir="${XDG_DATA_HOME}/vim/bundle"

# Install Vundle
mkdir -p "$bundleDir"

[[ -d "$bundleDir"/Vundle.vim ]] || git clone https://github.com/VundleVim/Vundle.vim.git "$bundleDir"/Vundle.vim

vim +PluginInstall! +qall
