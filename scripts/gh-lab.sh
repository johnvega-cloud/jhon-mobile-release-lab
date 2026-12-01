#!/usr/bin/env bash
# Runs any gh command as johnvega-cloud (token from lib.sh), never as another
# account that gh may have active on this machine.
# Author: John Vega
#
#   bash scripts/gh-lab.sh run list --repo johnvega-cloud/jhon-mobile-release-lab

set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/lib.sh
load_token >/dev/null
gh "$@"
