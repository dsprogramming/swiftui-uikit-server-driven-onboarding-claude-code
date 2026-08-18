#!/bin/bash

set -uo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OVERALL=0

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

if [ "${1:-}" != "" ] && [ "${1:-}" != "--app" ]; then
	package="$ROOT/LocalPackages/$1"
	if [ ! -f "$package/Package.swift" ]; then
		echo "Unknown package: $1"
		exit 1
	fi
	run_package "$package"
else
	for package in "$ROOT"/LocalPackages/*; do
		[ -f "$package/Package.swift" ] && run_package "$package"
	done
fi

if [ "${1:-}" = "--app" ] || [ "${2:-}" = "--app" ]; then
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
