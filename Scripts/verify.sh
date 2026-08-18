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

run "Checking module boundaries" "$ROOT/Scripts/check-structure.sh"
run "Running SwiftLint" "$ROOT/Scripts/lint.sh"
run "Testing packages and building the app" "$ROOT/Scripts/test.sh" --app

exit "$OVERALL"
