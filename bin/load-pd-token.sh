#!/bin/bash

# SPDX-FileCopyrightText: 2023-2024 Greg Back <git@gregback.net>
# SPDX-License-Identifier: MIT

# Load PagerDuty API Token from a password stored in 1Password.

# Usage:
#   eval $(load-pd-token.sh)

set -euo pipefail
IFS=$'\n\t'

SECRET_NAME="PagerDuty API Token"

token=$(op item get "${SECRET_NAME}" --reveal --fields password)

cat <<EOF
export PAGERDUTY_API_TOKEN=${token}
EOF
echo >&2 "Loading '${SECRET_NAME}'"
