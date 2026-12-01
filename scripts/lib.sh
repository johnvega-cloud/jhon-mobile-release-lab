#!/usr/bin/env bash
# Shared helpers for the lab scripts. Author: John Vega
# Every gh call uses the token of the repo owner's account, never whichever
# account gh has active on this machine. If gh stores that account under a
# different name, set it in LAB_GH_USER or in scripts/.lab.local (git-ignored):
#   LAB_GH_USER="name-gh-stores"
# load_token still checks that the token really belongs to $OWNER.

# shellcheck disable=SC2034  # used by the scripts that source this file
OWNER="johnvega-cloud"
REPO_NAME="jhon-mobile-release-lab"
REPO="$OWNER/$REPO_NAME"
# shellcheck source=/dev/null
[ -f "$(dirname "${BASH_SOURCE[0]}")/.lab.local" ] && . "$(dirname "${BASH_SOURCE[0]}")/.lab.local"
GH_STORED_USER="${LAB_GH_USER:-$OWNER}"

step() { echo; echo "==> $*"; }
ok()   { echo "   ✅ $*"; }
fail() { echo; echo "❌ ERROR: $*"; echo "   Para aquí y pégale este error a Claude."; exit 1; }

load_token() {
  TOKEN=$(gh auth token --user "$GH_STORED_USER" 2>/dev/null) || fail "gh no tiene guardada la cuenta $GH_STORED_USER"
  local login
  login=$(GH_TOKEN="$TOKEN" gh api user --jq .login)
  [ "$login" = "$OWNER" ] || fail "el token es de '$login', se esperaba '$OWNER'"
  export GH_TOKEN="$TOKEN"
  ok "cuenta de GitHub: $login"
}
