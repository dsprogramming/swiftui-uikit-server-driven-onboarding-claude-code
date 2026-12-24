#!/bin/bash
# Builds the debug app for every simulator and packs it as build/RouteReady-simulator-debug.zip.
#
# A release carries this file, so a test tool in another repository can install the app without building it.
# It is a debug build because only a debug build accepts a configuration from the launch environment, as decision D17 records.
# It runs in a simulator only: a real device needs a signed build.

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DERIVED="$ROOT/build/simulator-app"
APP="$DERIVED/Build/Products/Debug-iphonesimulator/RouteReady.app"
ZIP="$ROOT/build/RouteReady-simulator-debug.zip"

# The project builds one architecture in Debug, and the app has to start on Apple silicon and on Intel.
xcodebuild build -quiet \
	-project "$ROOT/RouteReady.xcodeproj" \
	-scheme RouteReady \
	-configuration Debug \
	-destination 'generic/platform=iOS Simulator' \
	-derivedDataPath "$DERIVED" \
	ONLY_ACTIVE_ARCH=NO

# In a debug build the executable is a stub, and the code is in the library next to it.
for binary in "$APP/RouteReady" "$APP/RouteReady.debug.dylib"; do
	[ -e "$binary" ] || continue
	archs=" $(lipo -archs "$binary") "
	if [[ "$archs" != *" arm64 "* || "$archs" != *" x86_64 "* ]]; then
		echo "$(basename "$binary") has to be built for arm64 and x86_64, and it has:$archs" >&2
		exit 1
	fi
done

rm -f "$ZIP"
ditto -c -k --keepParent "$APP" "$ZIP"

version="$(plutil -extract CFBundleShortVersionString raw "$APP/Info.plist")"
echo "Packed RouteReady $version for the simulator: ${ZIP#"$ROOT"/}"
