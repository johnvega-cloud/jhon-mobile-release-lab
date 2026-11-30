#!/usr/bin/env bash
# Turns the repo into a controlled release process:
#   - main only changes through a pull request whose "verify" check is green
#   - the "internal-testing" environment needs a manual approval
# Author: John Vega
#
#   bash scripts/setup-repo-protection.sh

set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/lib.sh

step "1/3 Cuenta de GitHub"
load_token
USER_ID=$(gh api user --jq .id)

step "2/3 Environment 'internal-testing' con aprobación manual"
gh api --method PUT "repos/$REPO/environments/internal-testing" --input - >/dev/null <<JSON
{
  "reviewers": [ { "type": "User", "id": $USER_ID } ],
  "prevent_self_review": false
}
JSON
ok "revisor requerido: $OWNER (puedes aprobar tus propios despliegues: es un lab de una persona)"

step "3/3 Protección de la rama main"
gh api --method PUT "repos/$REPO/branches/main/protection" --input - >/dev/null <<'JSON'
{
  "required_status_checks": {
    "strict": true,
    "contexts": [ "verify (ticket + tests + lint)" ]
  },
  "enforce_admins": false,
  "required_pull_request_reviews": { "required_approving_review_count": 0 },
  "restrictions": null,
  "allow_force_pushes": false,
  "allow_deletions": false
}
JSON
ok "main exige PR + check 'verify (ticket + tests + lint)' en verde"

echo
echo "🎉 Protección lista: https://github.com/$REPO/settings/branches"
