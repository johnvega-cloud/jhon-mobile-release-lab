#!/usr/bin/env bash
# Shared helpers for the lab scripts. Author: John Vega
# Same account logic as laboratorio-code-clinic/tools/publicar-repo-lab.sh:
# gh stores the Tech Consulting account under its old name (JohnMaldonado),
# but the login is now johnvega-cloud. Every gh call uses that token, so the
# other account on this Mac (HyonaBadguy) is never touched.

# shellcheck disable=SC2034  # used by the scripts that source this file
OWNER="johnvega-cloud"
REPO_NAME="jhon-mobile-release-lab"
REPO="$OWNER/$REPO_NAME"
GH_STORED_USER="JohnMaldonado"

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
