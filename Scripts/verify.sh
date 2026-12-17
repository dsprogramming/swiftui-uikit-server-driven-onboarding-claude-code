#!/bin/bash

set -uo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OVERALL=0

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
run "Testing packages, the UIKit adapter, and building the app" "$ROOT/Scripts/test.sh" --uikit --app

exit "$OVERALL"
