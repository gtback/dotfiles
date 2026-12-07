#!/bin/bash

# SPDX-FileCopyrightText: 2023-2024 Greg Back <git@gregback.net>
# SPDX-License-Identifier: MIT

# Load Okta API Token from a password stored in 1Password.

# Usage:
#   eval $(load-okta-token.sh)

set -euo pipefail
IFS=$'\n\t'

SECRET_NAME=${1:-"Okta API Token"}

token=$(op item get "${SECRET_NAME}" --reveal --fields password)

cat <<EOF
export OKTA_API_TOKEN=${token}
EOF
echo >&2 "Loading '${SECRET_NAME}'"
