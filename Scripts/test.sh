#!/bin/bash
# Tests the local packages on the host, and optionally the targets that need a real platform.
#
#   Scripts/test.sh              every package through `swift test`
#   Scripts/test.sh AppToolkit   one package
#   Scripts/test.sh --app        every package, then an iOS build of the app
#   Scripts/test.sh --uikit      every package, then the UIKit adapter tests on a simulator
#
# `--device <name or UDID>` chooses that simulator, like UITEST_DEVICE.

set -uo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OVERALL=0

PACKAGE=""
RUN_APP=0
RUN_UIKIT=0

while [ $# -gt 0 ]; do
	case "$1" in
	--device)
		UITEST_DEVICE="${2:?--device needs a name or a UDID}"
		shift
		;;
	--app) RUN_APP=1 ;;
	--uikit) RUN_UIKIT=1 ;;
	-*)
		echo "Unknown option: $1" >&2
		exit 1
		;;
	*) PACKAGE="$1" ;;
	esac
	shift
done

run_package() {
	local package_dir="$1"
	local package_name
	package_name="$(basename "$package_dir")"

	echo "Testing $package_name"
	if (cd "$package_dir" && swift test); then
		echo "Passed: $package_name"
	else
		echo "Failed: $package_name"
		OVERALL=1
	fi
}

# `UIKitNavigationRouter` and its navigation observer exist only where UIKit does, so the host run compiles them away.
# Running the same package test target against a simulator is what gives those tests somewhere to execute.
run_uikit_tests() {
	# shellcheck source=Scripts/simulator.sh
	. "$ROOT/Scripts/simulator.sh"

	local udid
	if ! udid="$(resolve_simulator)"; then
		OVERALL=1
		return
	fi

	echo "Testing the UIKit adapter on $(describe_device "$udid") [$udid]"
	if (cd "$ROOT/LocalPackages/AppToolkit" && xcodebuild test \
		-scheme AppToolkit \
		-destination "platform=iOS Simulator,id=$udid"); then
		echo "Passed: UIKit adapter"
	else
		echo "Failed: UIKit adapter"
		OVERALL=1
	fi
}

if [ -n "$PACKAGE" ]; then
	package="$ROOT/LocalPackages/$PACKAGE"
	if [ ! -f "$package/Package.swift" ]; then
		echo "Unknown package: $PACKAGE" >&2
		exit 1
	fi
	run_package "$package"
else
	for package in "$ROOT"/LocalPackages/*; do
		[ -f "$package/Package.swift" ] && run_package "$package"
	done
fi

if [ "$RUN_UIKIT" -eq 1 ]; then
	run_uikit_tests
fi

if [ "$RUN_APP" -eq 1 ]; then
	echo "Building RouteReady for an iOS Simulator"
	if ! xcodebuild \
		-project "$ROOT/RouteReady.xcodeproj" \
		-scheme RouteReady \
		-destination 'generic/platform=iOS Simulator' \
		build; then
		OVERALL=1
	fi
fi

exit "$OVERALL"
