#!/bin/bash
# Shared simulator resolution for the scripts that need a real device.
#
# Source it rather than running it:
#   . "$ROOT/Scripts/simulator.sh"
#   udid="$(resolve_simulator)" || exit 1
#   echo "Running on $(describe_device "$udid")"
#
# A destination is always built from a UDID. A bare name leaves the runtime to `xcodebuild`, which resolves it as the
# newest installed iOS and then finds no device when the named iPhone exists only on an older one.
#
# UITEST_DEVICE overrides the choice and takes either a name or a UDID.
# The scripts also accept it as `--device`, which lets two runs work side by side on two simulators.

available_devices() {
	xcrun simctl list devices available 2>/dev/null
}

# Every simulator line carries its UDID in parentheses after the device name.
first_udid() {
	sed -nE 's/.*\(([0-9A-Fa-f]{8}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{12})\).*/\1/p' | head -1
}

# A booted iPhone comes first, so a simulator that is already open is reused rather than another one started.
pick_iphone() {
	local booted
	booted=$(available_devices | grep 'iPhone' | grep '(Booted)' | first_udid)
	if [ -n "$booted" ]; then
		printf '%s' "$booted"
		return 0
	fi

	available_devices | grep 'iPhone' | first_udid
}

# Takes a UDID as it stands and resolves a name against the available list, preferring a booted match.
resolve_device() {
	local requested="$1"
	local matches booted

	if printf '%s' "$requested" | grep -qE '^[0-9A-Fa-f]{8}(-[0-9A-Fa-f]{4}){3}-[0-9A-Fa-f]{12}$'; then
		available_devices | grep -F "$requested" | first_udid
		return 0
	fi

	matches=$(available_devices | grep -F "$requested (")
	booted=$(printf '%s\n' "$matches" | grep '(Booted)' | first_udid)
	if [ -n "$booted" ]; then
		printf '%s' "$booted"
		return 0
	fi

	printf '%s\n' "$matches" | first_udid
}

# Reports the runtime as well as the device name, because the iOS version is what a name alone hides.
describe_device() {
	available_devices | awk -v udid="$1" '
		/^-- .* --$/ {
			runtime = $0
			gsub(/^-- | --$/, "", runtime)
			next
		}
		index($0, udid) {
			name = $0
			sub(/^[[:space:]]+/, "", name)
			sub(/ \(.*/, "", name)
			printf "%s on %s", name, runtime
			exit
		}
	'
}

# Starts the simulator if it is off, and returns only when iOS on it has finished starting.
# `xcodebuild` can launch the test runner earlier than that, and on a slow machine the runner then gives up on the accessibility service before the first test.
start_simulator() {
	if ! xcrun simctl bootstatus "$1" -b; then
		echo "The simulator $1 did not start." >&2
		return 1
	fi
}

# Prints the UDID to drive, or explains on stderr and fails.
resolve_simulator() {
	local udid

	if ! xcrun simctl help >/dev/null 2>&1; then
		echo "Xcode command line tools are unavailable; cannot drive a simulator." >&2
		return 1
	fi

	if [ -n "${UITEST_DEVICE:-}" ]; then
		udid="$(resolve_device "$UITEST_DEVICE")"
		if [ -z "$udid" ]; then
			echo "No available simulator matches UITEST_DEVICE='$UITEST_DEVICE'. Available iPhone simulators:" >&2
			available_devices | grep 'iPhone' >&2
			return 1
		fi
	else
		udid="$(pick_iphone)"
		if [ -z "$udid" ]; then
			echo "No available iPhone simulator was found. Install one through Xcode, or set UITEST_DEVICE." >&2
			return 1
		fi
	fi

	printf '%s' "$udid"
}
