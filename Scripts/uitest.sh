#!/bin/bash
# Runs the end-to-end onboarding suite against a simulator.
#
# This is a release-readiness gate rather than a per-change one: it boots a simulator, installs the app,
# and drives the real flow, so it costs about three minutes where the package tests cost milliseconds.
#
# Override the device with UITEST_DEVICE, which takes a name or a UDID, for example:
#   UITEST_DEVICE='iPhone 17 Pro Max' Scripts/uitest.sh
#   UITEST_DEVICE=50A01119-CAE7-4C1F-A2B6-FC1C0C1E7353 Scripts/uitest.sh
#
# The same as a first argument:
#   Scripts/uitest.sh --device 'iPhone 17 Pro Max'
#
# Any other arguments are passed to `xcodebuild test` unchanged.
# Continuous integration uses this to keep a result bundle and to retry a failed scenario, for example:
#   Scripts/uitest.sh -resultBundlePath build/UITests.xcresult -retry-tests-on-failure -test-iterations 2

set -uo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"

# shellcheck source=Scripts/simulator.sh
. "$ROOT/Scripts/simulator.sh"

if [ "${1:-}" = "--device" ]; then
	UITEST_DEVICE="${2:?--device needs a name or a UDID}"
	shift 2
fi

DEVICE_UDID="$(resolve_simulator)" || exit 1

echo "Running the end-to-end onboarding suite on $(describe_device "$DEVICE_UDID") [$DEVICE_UDID]"

# Before the build rather than after it, so the simulator also has the time of the build to settle.
start_simulator "$DEVICE_UDID" || exit 1

xcodebuild test \
	-project "$ROOT/RouteReady.xcodeproj" \
	-scheme RouteReady \
	-destination "platform=iOS Simulator,id=$DEVICE_UDID" \
	-only-testing:RouteReadyUITests \
	"$@"
status=$?

if [ "$status" -eq 0 ]; then
	echo "Passed: end-to-end onboarding suite"
else
	echo "Failed: end-to-end onboarding suite"
fi

exit "$status"
