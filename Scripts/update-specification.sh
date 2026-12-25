#!/bin/bash
# Usage:
#   Scripts/update-specification.sh [path]   copy the examples of server-driven-app-contracts into the package tests, and its built-in flow into the app
#
# The path is a checkout of server-driven-app-contracts; without it, the folder routeready-spec next to this repository is used.
# The tests read the copy, so they need neither the network nor the other repository.

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SPEC="${1:-$ROOT/../routeready-spec}"
TARGET="$ROOT/LocalPackages/CourierOnboarding/Tests/CourierOnboardingTests/Specification"
BUILT_IN="$ROOT/LocalPackages/CourierOnboarding/Sources/CourierData/Resources/flow.json"

if [ ! -d "$SPEC/examples/flows" ] || [ ! -d "$SPEC/examples/plans" ]; then
	echo "update-specification: error: $SPEC is not a checkout of server-driven-app-contracts."
	exit 1
fi
if [ -n "$(git -C "$SPEC" status --porcelain)" ]; then
	echo "update-specification: error: $SPEC has changes that are not committed, so the copy could not name its source."
	exit 1
fi

for folder in flows plans; do
	mkdir -p "$TARGET/$folder"
	find "$TARGET/$folder" -name '*.json' -delete
	cp "$SPEC/examples/$folder/"*.json "$TARGET/$folder/"
done
cp "$SPEC/contract/vocabulary.json" "$TARGET/vocabulary.json"
cp "$SPEC/contract/built-in-flow.json" "$BUILT_IN"
git -C "$SPEC" rev-parse HEAD >"$TARGET/COMMIT"
echo "Copied the examples and the built-in flow of server-driven-app-contracts $(git -C "$SPEC" rev-parse --short HEAD)."
