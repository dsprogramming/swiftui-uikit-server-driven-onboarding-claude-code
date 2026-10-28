#!/bin/bash
# Runs the end-to-end onboarding suite against a simulator.
#
# This is a release-readiness gate rather than a per-change one: it boots a simulator, installs the app,
# and drives the real flow, so it costs about a minute where the package tests cost milliseconds.
#
# Override the device with UITEST_DEVICE, for example:
#   UITEST_DEVICE='iPhone 17 Pro Max' Scripts/uitest.sh

set -uo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"

if ! xcrun simctl help >/dev/null 2>&1; then
	echo "Xcode command line tools are unavailable; cannot run the end-to-end suite." >&2
	exit 1
fi

available_devices() {
	xcrun simctl list devices available 2>/dev/null
}

pick_device() {
	local booted
	booted=$(available_devices | grep '(Booted)' | grep 'iPhone' | head -1 |
		sed -E 's/^[[:space:]]*([^(]+) \(.*/\1/' | sed -E 's/[[:space:]]+$//')
	if [ -n "$booted" ]; then
		printf '%s' "$booted"
		return 0
	fi

	available_devices | grep 'iPhone' | head -1 |
		sed -E 's/^[[:space:]]*([^(]+) \(.*/\1/' | sed -E 's/[[:space:]]+$//'
}

DEVICE="${UITEST_DEVICE:-$(pick_device)}"

if [ -z "$DEVICE" ]; then
	echo "No available iPhone simulator was found. Install one through Xcode, or set UITEST_DEVICE." >&2
	exit 1
fi

echo "Running the end-to-end onboarding suite on $DEVICE"

xcodebuild test \
	-project "$ROOT/RouteReady.xcodeproj" \
	-scheme RouteReady \
	-destination "platform=iOS Simulator,name=$DEVICE" \
	-only-testing:RouteReadyUITests
status=$?

if [ "$status" -eq 0 ]; then
	echo "Passed: end-to-end onboarding suite"
else
	echo "Failed: end-to-end onboarding suite"
fi

exit "$status"
