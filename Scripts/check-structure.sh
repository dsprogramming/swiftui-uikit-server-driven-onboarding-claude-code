#!/bin/bash
# Usage:
#   Scripts/check-structure.sh   fast import-boundary check
#
# Set STRUCTURE_ROOT to check a tree other than this repository.

set -uo pipefail

if ! command -v grep >/dev/null 2>&1; then
	echo "check-structure: error: grep is required but was not found."
	exit 1
fi

ROOT="${STRUCTURE_ROOT:-$(cd "$(dirname "$0")/.." && pwd)}"
DOMAIN="$ROOT/LocalPackages/CourierOnboarding/Sources/CourierDomain"
DATA="$ROOT/LocalPackages/CourierOnboarding/Sources/CourierData"
UI="$ROOT/LocalPackages/CourierOnboarding/Sources/CourierUI"
FAILED=0

reject() {
	local directory="$1"
	local pattern="$2"
	local message="$3"

	if [ ! -d "$directory" ]; then
		echo "$directory: error: expected source directory is missing."
		FAILED=1
		return
	fi

	local hits
	hits="$(grep -rnE --include='*.swift' "$pattern" "$directory")"
	local status=$?
	# grep exits 0 with matches and 1 without them; anything else is a failure of the search itself.
	if [ "$status" -gt 1 ]; then
		echo "$directory: error: import search failed with status $status."
		FAILED=1
		return
	fi

	if [ -n "$hits" ]; then
		echo "$hits"
		echo "$message"
		FAILED=1
	fi
}

reject "$DOMAIN" '^[[:space:]]*import (SwiftUI|UIKit|CourierData|CourierUI|AppComposition)' \
	"CourierDomain must remain platform and application independent."
reject "$DATA" '^[[:space:]]*import (SwiftUI|UIKit|CourierUI|AppComposition)' \
	"CourierData must not depend on presentation or composition."
reject "$UI" '^[[:space:]]*import (CourierData|AppComposition)' \
	"CourierUI must reach configuration through domain boundaries."

if [ "$FAILED" -eq 0 ]; then
	echo "Module boundaries: OK"
fi

exit "$FAILED"
