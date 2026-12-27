# Delivery

This document is the runbook for CI, the macOS runner choice, releases, and the end-to-end result bundle.
The design behind it is decision [D20](PLAN.md#d20--continuous-integration-and-releases); this page says how to operate it.

## 1. The pipeline at a glance

```mermaid
flowchart LR
    push["Push to main<br/>or pull request"] --> gate["gate (macOS)<br/>verify.sh, uitest.sh,<br/>then simulator-app.sh"]
    manual["Manual dispatch<br/>runner and device inputs"] --> gate
    tag["Tag v*"] --> gate
    gate --> artifact["ui-test-results artifact<br/>UITests.xcresult"]
    gate --> app["simulator-app artifact<br/>RouteReady-simulator-debug.zip"]
    gate --> release["release (Ubuntu)<br/>tag only, after the gate"]
    release --> notes["GitHub release<br/>notes from CHANGELOG.md<br/>and the simulator app"]
```

| Trigger | What runs | What it publishes |
|---|---|---|
| Push to `main` | `gate`: `Scripts/verify.sh`, `Scripts/uitest.sh`, then `Scripts/simulator-app.sh` | The `ui-test-results` and `simulator-app` artifacts |
| Pull request | `gate` against the pull request head | The `ui-test-results` and `simulator-app` artifacts |
| Manual dispatch | `gate`, with optional runner and simulator inputs | The `ui-test-results` and `simulator-app` artifacts |
| `v*` tag | `gate`, then `release` if the gate passes | Both artifacts and the GitHub release |

The whole gate is one job on one macOS runner, so it acquires a macOS runner once (D20).
Its job id is `gate`; its display name, which is also the status-check name a ruleset requires, is always **Gate**, whatever runner is chosen.
In order, the `gate` job:

1. checks out the repository;
2. on `macos-15` and `macos-15-intel` only, selects Xcode 26.3 instead of the image's default 16.4;
3. prints the toolchain in **Show the toolchain**: `xcodebuild -version`, `swift --version`, and the first available iPhone simulators;
4. installs SwiftLint 0.59.1 if the runner has another version, from the release's portable zip;
5. runs `Scripts/verify.sh`;
6. runs `Scripts/uitest.sh -resultBundlePath "$RUNNER_TEMP/UITests.xcresult" -retry-tests-on-failure -test-iterations 2 -test-repetition-relaunch-enabled YES` and a limit of ten minutes for each scenario, with `UITEST_DEVICE` set from the optional `device` input, or to iPhone 17 Pro on the macOS 15 images; the script waits until the simulator has started before it builds and tests;
7. uploads the result bundle as the `ui-test-results` artifact;
8. runs `Scripts/simulator-app.sh` and uploads the packed debug app as the `simulator-app` artifact.

### Permissions, concurrency, and artifacts

- The workflow sets `permissions: contents: read`; only the `release` job raises it to `contents: write` so it can create the GitHub release.
- The gate's `timeout-minutes` is 120, because the whole gate takes about half an hour on `macos-15-intel`.
- The concurrency group is `ci-${{ github.ref }}`, and `cancel-in-progress` is true only for pull requests.
- The upload step runs whenever the workflow is not cancelled (`if: ${{ !cancelled() }}`), so a failed run keeps its bundle.
- `ui-test-results` is the `.xcresult` bundle at `$RUNNER_TEMP/UITests.xcresult`, kept for 14 days; `if-no-files-found: ignore` skips the upload without failing the job when no bundle exists.
- After a failure CI runs the suite a second time in a new test process, with `-retry-tests-on-failure -test-iterations 2 -test-repetition-relaunch-enabled YES`; a scenario that fails both times fails the gate, and a green first pass is not repeated.
  The bundle records the retry, so a flake is visible rather than hidden.
- A scenario still running after ten minutes is stopped and counts as failed, with `-test-timeouts-enabled YES` and an allowance of 600 seconds; without it a hung simulator holds the job until `timeout-minutes`.
- The release job runs on `ubuntu-latest`, needs `gate`, and only runs for a ref that starts with `refs/tags/v`.

### Supply chain

- Every action is pinned to the full commit SHA of its release, with the version in a comment: `actions/checkout@<sha> # v7`, `actions/upload-artifact@<sha> # v7`, and `actions/download-artifact@<sha> # v8.0.2`.
  Resolve a tag again with `gh api repos/actions/checkout/commits/v7 --jq .sha`.
- `.github/dependabot.yml` asks Dependabot to check the `github-actions` ecosystem weekly.
- When the runner's SwiftLint is not 0.59.1, the workflow downloads the portable zip and checks it against `SWIFTLINT_SHA256` with `shasum -a 256` before unpacking it; a mismatch fails the step.

### Choosing a runner

A push or pull request uses `macos-15-intel`, as D20 records.
It is slower than `macos-latest`, but `macos-latest` often gives no machine within 15 minutes, and GitHub then cancels the run.
Hosted macOS capacity is scarce and a job can wait in the queue; each runner image has its own queue.
To use another image, cancel the queued run and start the workflow by hand, or use **Actions → CI → Run workflow** and pick the image:

```bash
gh run cancel <run-id>
```

```bash
gh workflow run ci.yml --ref main -f runner=macos-latest
```

The manual run's `runner` input offers `macos-15-intel` (the default), `macos-15`, `macos-26`, and `macos-latest`.
The chosen image is in the run's title (`CI on macos-15`) and is printed by **Show the toolchain**, which also prints the Xcode and Swift versions that image provides.
`macos-latest` and `macos-26` are the same image while GitHub points `macos-latest` at macOS 26, so one does not help when the other is busy.
On the macOS 15 images the workflow selects Xcode 26.3, because the test output of the default Xcode 16.4 has no suite counts and the README check in `Scripts/verify.sh` cannot pass.
Manual runs on one branch go one at a time: a second one stays `pending` until the first ends, so cancel the first to switch images.
The status check is named **Gate** on every runner, so a ruleset never has to name the image.

The `device` input names the simulator for the end-to-end suite.
Leave it empty for iPhone 17 Pro on the macOS 15 images and the first available iPhone on the others, or pass a simulator name or UDID:

```bash
gh workflow run ci.yml --ref main -f runner=macos-15 -f device='iPhone 16 Pro'
```

List and watch runs:

```bash
gh run list --workflow ci.yml --limit 5
```

```bash
gh run watch <run-id>
```

## 2. Results and reports

| Where | Artifact or path | How to open it |
|---|---|---|
| CI logs | Actions run | `gh run view <run-id> --log-failed` |
| CI result bundle | `ui-test-results` artifact, kept 14 days | Download it and open the `.xcresult` in Xcode, as below |
| Screenshots and other attachments | Inside the `.xcresult` | Xcode's result viewer, on the failed test |
| Local UI run | No file unless asked for | `Scripts/uitest.sh -resultBundlePath build/UITests.xcresult`, then open the bundle |
| Local verification | Standard output of `Scripts/verify.sh` | Its four `Test run with ...` lines and the README count check |

Find the run that failed:

```bash
gh run list --workflow ci.yml --limit 3
```

The artifact stores the contents of the `.xcresult` directory without the directory itself, so give the download a directory whose name ends in `.xcresult`:

```bash
mkdir -p ui-test-results/UITests.xcresult
```

```bash
gh run download <run-id> -n ui-test-results -D ui-test-results/UITests.xcresult
```

```bash
open ui-test-results/UITests.xcresult
```

From the browser, download `ui-test-results` from **Artifacts** on the run page, unzip it, rename the extracted folder to `UITests.xcresult`, and open it.
For a summary without Xcode:

```bash
xcrun xcresulttool get test-results summary --path ui-test-results/UITests.xcresult
```

A failed CI run gives you the failing step and test, the result bundle with screenshots and the recorded retry, and a local reproduction.
Run the same gates locally with `Scripts/verify.sh`, then `Scripts/uitest.sh`; any argument to the latter is passed to `xcodebuild test` unchanged, so one scenario can be run on its own:

```bash
UITEST_DEVICE='iPhone 17 Pro' Scripts/uitest.sh -only-testing:RouteReadyUITests/<TestClass>/<testMethod>
```

## 3. Release

**Current release:** [`v0.1.0`](https://github.com/dsprogramming/swiftui-uikit-server-driven-onboarding-claude-code/releases/tag/v0.1.0), prepared on 2026-12-25; its notes are the `0.1.0` section of [CHANGELOG.md](../CHANGELOG.md).

### Checklist

1. [CHANGELOG.md](../CHANGELOG.md) has a `## [x.y.z]` section for the release: move the `[Unreleased]` entries under it, add the date, and open a fresh empty `[Unreleased]` section.
2. `MARKETING_VERSION` is `x.y.z` in both the Debug and Release build configurations of `RouteReady.xcodeproj/project.pbxproj`; the tag is `vx.y.z` and the app's `Info.plist` reads its version from this setting.
3. `Scripts/verify.sh` and `Scripts/uitest.sh` pass locally.
4. CI is green on the exact commit to be tagged.
5. The [release-readiness check](DEFINITION-OF-DONE.md#release-readiness-check) passes, and the final diff is reviewed.

The `/release-check x.y.z` command walks this checklist and prints the tag command without running it.

### Create a release

Merge the changelog and version changes through a pull request after CI is green, then create a signed tag on the merged commit:

```bash
git tag -s v0.1.0 -m "RouteReady 0.1.0"
```

```bash
git push origin v0.1.0
```

The tag starts the same `gate` job.
When both scripts pass, the `release` job extracts the `x.y.z` section from `CHANGELOG.md` up to the next `## [` heading, rewrites relative Markdown links in it to point at the tag, and runs `gh release create --verify-tag --title "RouteReady x.y.z" --notes-file ...`.
It fails before creating anything when that section is missing or empty.
The release carries `RouteReady-simulator-debug.zip` from the same run: the debug app for simulators on Apple silicon and Intel.
Unpack it and install it with `xcrun simctl install booted RouteReady.app`; it does not run on a real device.
The `release` job needs `gate`, so a tag cannot publish a release while the gate is red.

A signed tag uses the Git signing key configured on your machine (for SSH signing, `gpg.format=ssh` and `user.signingkey`); `git tag -v v0.1.0` should report a good signature.

Watch the tag run and check its release:

```bash
gh run list --workflow ci.yml --limit 3
```

```bash
gh run watch <run-id>
```

```bash
gh release view v0.1.0 -R dsprogramming/swiftui-uikit-server-driven-onboarding-claude-code
```

## 4. Troubleshooting

| Symptom | Check or fix |
|---|---|
| `gate` is queued for a long time, or is cancelled before it starts | Hosted macOS capacity is short; cancel the queued run and dispatch by hand on another image |
| `Scripts/verify.sh` fails | Run it locally; the step log names the failing step, and the README count check prints both totals when they differ |
| `Scripts/uitest.sh` fails only in CI | Download the bundle; the failed test, its screenshots, and the retry are in it. Try the `device` input with an installed simulator's name |
| `The test runner failed to initialize for UI testing` with `Timed out while loading Accessibility` | No scenario has run, so the retry of a failed scenario does not cover it; the simulator was too slow after its start. Rerun the failed job |
| `ui-test-results` is missing | `Scripts/uitest.sh` produced no bundle, or the run was cancelled; the upload is skipped in both cases |
| The `release` job is skipped | The ref must be a `v*` tag and the gate must pass |
| `CHANGELOG.md has no section for x.y.z.` | Add a `## [x.y.z]` section with notes before pushing the tag |
| The app version on the release is wrong | Set `MARKETING_VERSION` in both build configurations before tagging |
