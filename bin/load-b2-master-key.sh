#!/bin/bash

# SPDX-FileCopyrightText: 2021-2024 Greg Back <git@gregback.net>
# SPDX-License-Identifier: MIT

# Load Backblaze Master Application Key from a password stored in 1Password.

# Usage:
#   eval $(load-b2-token.sh)

set -euo pipefail
IFS=$'\n\t'

SECRET_NAME="Backblaze (OTS)"

application_key=$(op item get "${SECRET_NAME}" --reveal --fields applicationKey)
key_id=$(op item get "${SECRET_NAME}" --reveal --fields keyID)

cat <<EOF
export B2_APPLICATION_KEY=${application_key}
export B2_KEY_ID=${key_id}
EOF
echo >&2 "Loading Backblaze Master Application Key from '${SECRET_NAME}'"
