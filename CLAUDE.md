# CLAUDE.md — plan to run this lab (for Claude Code on John's Mac)

The project files are complete. Your job is to **publish, configure and get the
pipeline green**, fixing whatever fails, without asking unless a step truly
needs John (browser login). John may be asleep: log every decision in
`docs/RUN-LOG.md` (create it) with time, what you did, and the result.

## Hard rules
- GitHub account: **johnvega-cloud** only. Always go through `scripts/lib.sh`
  (`load_token`), which uses the token gh stores as `JohnMaldonado`.
  **Never** use or push to the HyonaBadguy account.
- Commits must be authored as `John Vega <noreply of johnvega-cloud>`; the
  includeIf in ~/.gitconfig handles it for anything under
  `laboratorio-code-clinic/repos/`. Verify with `git config user.name`.
- Never commit a keystore, password, or JSON key. Never print secrets.
- Do not delete the repo, rewrite published history, or touch other repos.
- Keep the Mac cool: no local Android builds unless strictly needed; CI does
  the building. Run `caffeinate -i` in the background so the Mac doesn't sleep.

## Plan
0. **Install the workflow**: the remote session could not write into `.github/`, so the
   workflow was left at `ci/mobile-release.yml`. Run:
   `mkdir -p .github/workflows && mv ci/mobile-release.yml .github/workflows/ && rmdir ci`
   (it was already validated with actionlint + shellcheck).
1. **Publish** (from `laboratorio-code-clinic/tools/`):
   `bash publicar-repo-lab.sh jhon-mobile-release-lab jhon-mobile-release-lab "Mobile release pipeline lab: Android app from PR to signed, verified build for testers with a governance gate" "android,github-actions,mobile-devops,ci-cd,release-engineering"`
   The first run on main will fail at "Fail fast if signing secrets are missing". Expected.
2. **Signing**: `bash scripts/setup-signing.sh`
3. **Protection**: `bash scripts/setup-repo-protection.sh`
4. **Run the pipeline**: `source scripts/lib.sh && load_token && gh workflow run mobile-release.yml --repo "$REPO" --ref main`,
   then watch with `gh run watch --repo "$REPO"`.
   - If ①, ② or ③ fail: read the log (`gh run view --log-failed`), fix the code
     or workflow, commit with a message starting `LAB-1:` and push to main.
     (Admins can push to main despite protection; that is fine for setup fixes.)
     Likely spots: AGP/Kotlin/Gradle version mismatch (AGP 8.11.1 needs Gradle ≥ 8.13;
     Kotlin 2.1.21), compileSdk 36 not on the runner, lint errors.
   - ④ waits for approval. Approve it via API if John's account can:
     `gh api repos/$REPO/actions/runs/<run_id>/pending_deployments -X POST -f "environment_ids[]=<id>" -f state=approved -f comment="lab run"`
     Without Firebase secrets ④ just logs a warning: that counts as green.
5. **Demo**: `bash scripts/demo-blocked-pr.sh`. Confirm PR A fails on unit tests
   and PR B fails on the ticket check. Leave both PRs open for John to see.
6. **Update** `laboratorio-code-clinic/LABORATORIO.md` only if it has a section
   for extra labs; otherwise add one line under a new heading "Labs extra":
   `jhon-mobile-release-lab — https://github.com/johnvega-cloud/jhon-mobile-release-lab — listo`.
7. **Report** at the end of `docs/RUN-LOG.md`: repo URL, green run URL, PR URLs,
   what was changed and why, and what is left for John (Firebase, 10 min,
   `docs/firebase-setup.md`).

## Done means
- Repo public on johnvega-cloud, README badge green on main
- Secrets set (4 signing secrets), environment `internal-testing` with reviewer,
  branch protection on main
- One full run green ①→④ with artifacts `release-1.0.N` and `release-evidence-1.0.N`
- Two demo PRs open and blocked
