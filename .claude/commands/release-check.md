---
description: Check that RouteReady is ready to be tagged as a release, and print the tag command without running it (usage — /release-check 1.0.0)
---

Check release readiness for version $ARGUMENTS.

1. Run `Scripts/verify.sh`. Stop and report if it fails.
2. Run `Scripts/uitest.sh`. Stop and report if any scenario fails; name the device it ran on.
3. Go through every item in the "Release-readiness check" of `docs/DEFINITION-OF-DONE.md` and the global criteria above it, with file or command evidence for each. Items that need a person's eyes, such as truncation at large text sizes, are listed as manual, never marked as passed.
4. Confirm that the test counts, scenario counts, and statuses quoted in `README.md` and `docs/TESTING.md` match what steps 1 and 2 just printed. Update them if they drifted.
5. Confirm that `MARKETING_VERSION` in the Xcode project and the top entry of `CHANGELOG.md`, if present, both say $ARGUMENTS.
6. Review `git status --short` and `git diff --stat`; the tree must be clean or contain only the changes this check made.

Report `criterion | PASS/FAIL/MANUAL | evidence`.

When everything passes, print the commands for the person to run, and run none of them:

`git tag -s v$ARGUMENTS -m $'RouteReady $ARGUMENTS'`

`git push origin v$ARGUMENTS`

Then say that pushing the tag starts the CI workflow, which reruns both suites on GitHub and, only if they pass, publishes the GitHub release from the `$ARGUMENTS` section of `CHANGELOG.md`, so that section must exist before the tag is pushed.

Never commit, tag, or push.
