# jhon-mobile-release-lab

[![mobile-release](https://github.com/johnvega-cloud/jhon-mobile-release-lab/actions/workflows/mobile-release.yml/badge.svg?branch=main&event=push)](https://github.com/johnvega-cloud/jhon-mobile-release-lab/actions/workflows/mobile-release.yml)

A hands-on lab of a **mobile release pipeline**: an Android app goes from a
pull request to a signed, verified build in testers' hands, with a governance
gate and release evidence along the way. Built by John Vega to learn mobile
release engineering end to end.

> The app is fictional lab code, not medical software. It contains one
> safety-style business rule so the pipeline has something meaningful to test.

## The problem

Shipping to phones is not like shipping to servers. You don't control the
devices, a store sits between you and the users, and once a user installs a
version there is no rollback. So the release has to be right *before* it
leaves: tested, signed with a protected key, traceable to a ticket, and the
exact binary that was verified is the one that gets distributed.

## Pipeline

```
 pull request ──► ① VERIFY ──► ✔ / ✘ on the PR (branch protection)
                  ticket in PR title · unit tests · lint
                        │
          merge to main ▼
                  ② BUILD + SIGN
                  versionCode = run number · signed AAB + APK
                  apksigner verify · SHA-256 checksums
                        │
                        ▼
                  ②b SMOKE TEST (emulator)
                  same signed APK installs, starts, shows its version
                  no crash in logcat · screenshot as evidence
                        │
                        ▼
                  ③ GOVERNANCE GATE
                  secret scan (Trivy) · checksum re-verified
                  dependency inventory · release-evidence.md
                        │
                        ◆ manual approval (environment: internal-testing)
                        ▼
                  ④ DISTRIBUTE
                  checksum re-verified · Firebase App Distribution → testers
```

| Stage | What it proves |
|---|---|
| ① verify | No change reaches `main` without a ticket reference, passing tests and clean lint |
| ② build + sign | The release is signed with the upload key from GitHub Secrets; the key never lives in the repo or stays on the runner |
| ②b smoke | The exact signed APK that testers will get installs, starts and renders its main screen with the right version, with no crash, on an Android 14 emulator |
| ③ gate | The artifact is unchanged since it was built, the repo has no leaked secrets, and the evidence of the release is stored |
| ④ distribute | A human approves, and testers receive exactly the binary the gate checked |

## The app

One screen that shows the installed version and build number (so a bug report
maps back to a pipeline run) and a rule implemented in
[`StimulationLevelValidator`](app/src/main/java/com/johnvega/therapylab/StimulationLevelValidator.kt):
a level must stay between 0 and 10 and one adjustment cannot move it by more
than 2. The [unit tests](app/src/test/java/com/johnvega/therapylab/StimulationLevelValidatorTest.kt)
cover the boundaries.

## Run it

| Step | Command |
|---|---|
| Publish the repo | `bash ../../tools/publicar-repo-lab.sh jhon-mobile-release-lab jhon-mobile-release-lab "<description>" "android,github-actions,mobile-devops"` |
| Create the upload key and load the secrets | `bash scripts/setup-signing.sh` |
| Branch protection + approval environment | `bash scripts/setup-repo-protection.sh` |
| Firebase testers (optional) | [`docs/firebase-setup.md`](docs/firebase-setup.md) |
| Demo: two PRs the pipeline must block | `bash scripts/demo-blocked-pr.sh` |

Local build (needs the Android SDK, e.g. from Android Studio):
`gradle :app:testDebugUnitTest :app:lintDebug :app:assembleDebug`

## Design choices

- **Gradle without a committed wrapper.** CI pins the Gradle version through
  `gradle/actions/setup-gradle`. A wrapper can be added later with
  `gradle wrapper`.
- **Firebase App Distribution instead of the Play internal track.** Free and
  available the same day; the Play track needs a paid developer account and a
  first manual upload. The AAB is built anyway, ready for Play.
- **versionCode from the run number.** Android requires it to always increase;
  using the run number makes that automatic and traceable.
- **Build once, promote the same artifact.** Stages ②b, ③ and ④ re-verify the
  SHA-256 instead of rebuilding.
- **Smoke test the release binary, not a debug build.** Stage ②b installs the
  signed, minified APK, so it catches what unit tests cannot: R8 stripping a
  class, a signing problem, a missing resource. It only checks that the app
  starts; UI flows (Espresso) are a next step.

## Next steps

- Port the same pipeline to Azure DevOps (Secure Files, environments, approvals)
- Mobile binary scan (MobSF) in the gate
- iOS target: macOS runner, certificate + provisioning profile, TestFlight

---
Author: John Vega

