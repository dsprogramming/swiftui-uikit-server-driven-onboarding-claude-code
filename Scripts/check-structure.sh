#!/bin/bash

set -uo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DOMAIN="$ROOT/LocalPackages/CourierOnboarding/Sources/CourierDomain"
DATA="$ROOT/LocalPackages/CourierOnboarding/Sources/CourierData"
UI="$ROOT/LocalPackages/CourierOnboarding/Sources/CourierUI"
FAILED=0

reject() {
	local directory="$1"
	local pattern="$2"
	local message="$3"
	if rg -n "$pattern" "$directory"; then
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
