#!/usr/bin/env bash
# THE DEMO for the interview story: opens two pull requests that the
# pipeline must block.
#   PR A: breaks the safety rule (MAX_STEP 2 -> 5)  -> unit tests fail
#   PR B: correct code but no ticket in the title   -> traceability check fails
# Author: John Vega
#
#   bash scripts/demo-blocked-pr.sh          # opens both PRs
#   bash scripts/demo-blocked-pr.sh cleanup  # closes them and deletes the branches

set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/lib.sh
load_token

VALIDATOR="app/src/main/java/com/johnvega/therapylab/StimulationLevelValidator.kt"
BR_A="demo/unsafe-max-step"
BR_B="demo/missing-ticket"

if [ "${1:-}" = "cleanup" ]; then
  for br in "$BR_A" "$BR_B"; do
    gh pr close "$br" --repo "$REPO" --delete-branch 2>/dev/null && ok "cerrado: $br" || echo "   (no había PR para $br)"
  done
  git checkout main >/dev/null 2>&1 && git pull --ff-only >/dev/null 2>&1 || true
  exit 0
fi

# shellcheck disable=SC2015
git diff --quiet && git diff --cached --quiet || fail "tienes cambios sin commit; haz commit o stash primero"
git checkout main && git pull --ff-only

step "PR A: rompe la regla de seguridad (MAX_STEP = 5)"
git checkout -B "$BR_A"
sed -i '' 's/const val MAX_STEP = 2/const val MAX_STEP = 5/' "$VALIDATOR"
git commit -am "LAB-2: allow larger stimulation steps"
git push -u origin "$BR_A" --force
gh pr create --repo "$REPO" --base main --head "$BR_A" \
  --title "LAB-2: allow larger stimulation steps" \
  --body "Demo: this change breaks the safety rule. The verify job must fail and block the merge."

step "PR B: código correcto pero sin ticket en el título"
git checkout main
git checkout -B "$BR_B"
echo "" >> README.md
git commit -am "docs: spacing"
git push -u origin "$BR_B" --force
gh pr create --repo "$REPO" --base main --head "$BR_B" \
  --title "Small README spacing fix" \
  --body "Demo: no ticket reference in the title. The traceability check must fail."

git checkout main
echo
echo "🎉 Abre https://github.com/$REPO/pulls y mira los dos PRs bloqueados (puede tardar 1-2 min)."
echo "   Cuando termines: bash scripts/demo-blocked-pr.sh cleanup"
