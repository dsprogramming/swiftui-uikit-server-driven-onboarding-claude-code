#!/bin/bash
# The gate before any work is called done. `--device <name or UDID>` chooses the simulator, like UITEST_DEVICE.

set -uo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OVERALL=0

TEST_OUTPUT="$(mktemp)"
trap 'rm -f "$TEST_OUTPUT"' EXIT

run() {
	local label="$1"
	shift
	echo "$label"
	if ! "$@"; then
		OVERALL=1
	fi
}

run "Self-testing the Claude Code hooks" "$ROOT/Scripts/test-hooks.sh"
run "Self-testing the invariant guard" "$ROOT/Scripts/check-invariants.sh" --self-test
run "Checking architecture and product invariants" "$ROOT/Scripts/check-invariants.sh"
run "Running SwiftLint" "$ROOT/Scripts/lint.sh"

echo "Testing packages, the UIKit adapter, and building the app"
if ! "$ROOT/Scripts/test.sh" --uikit --app "$@" 2>&1 | tee "$TEST_OUTPUT"; then
	OVERALL=1
fi

echo "Checking the test counts in README.md"
read -r ACTUAL_TESTS ACTUAL_SUITES < <(
	awk '
		/Test run with [0-9]+ tests? in [0-9]+ suites?/ {
			for (i = 1; i <= NF; i++) {
				if ($i == "with") {
					tests += $(i + 1)
					suites += $(i + 4)
				}
			}
		}
		END { print tests + 0, suites + 0 }
	' "$TEST_OUTPUT"
)

COUNT_PHRASES=0
while IFS= read -r phrase; do
	[ -n "$phrase" ] || continue
	COUNT_PHRASES=$((COUNT_PHRASES + 1))
	read -r README_TESTS _ _ README_SUITES _ <<< "$phrase"
	if [ "$README_TESTS" != "$ACTUAL_TESTS" ] || [ "$README_SUITES" != "$ACTUAL_SUITES" ]; then
		echo "README.md says $README_TESTS tests in $README_SUITES suites, but the test runs reported $ACTUAL_TESTS tests in $ACTUAL_SUITES suites."
		OVERALL=1
	fi
done < <(grep -oE '[0-9]+ tests? in [0-9]+ suites?' "$ROOT/README.md")

if [ "$COUNT_PHRASES" -eq 0 ]; then
	echo "README.md has no 'N tests in M suites' phrase to compare with the reported $ACTUAL_TESTS tests in $ACTUAL_SUITES suites."
	OVERALL=1
fi

README_BADGE="$(grep -oE 'Swift%20Testing-[0-9]+%20tests' "$ROOT/README.md" | head -n 1 | sed -E 's/Swift%20Testing-([0-9]+)%20tests/\1/')"
if [ "$README_BADGE" != "$ACTUAL_TESTS" ]; then
	echo "README.md's test badge says ${README_BADGE:-nothing}, but the test runs reported $ACTUAL_TESTS tests in $ACTUAL_SUITES suites."
	OVERALL=1
fi

exit "$OVERALL"
