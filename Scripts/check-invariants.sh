#!/bin/bash
# Usage:
#   Scripts/check-invariants.sh              check the project
#   Scripts/check-invariants.sh --self-test  prove that the guard catches each violation class

set -uo pipefail

ROOT="${INVARIANT_ROOT:-$(cd "$(dirname "$0")/.." && pwd)}"
STATUS=0
FINDINGS=0
SELF_TEST_TMP=""

cleanup() {
	[ -n "$SELF_TEST_TMP" ] && rm -rf "$SELF_TEST_TMP"
	return 0
}
trap cleanup EXIT

report() {
	echo "$1: error: [$2] $3"
	STATUS=1
	FINDINGS=$((FINDINGS + 1))
}

advisory() {
	echo "$1: note: [$2] $3"
}

OPT_OUT='invariant:allow'

scan_swift() {
	local directory="$1"
	local pattern="$2"
	local invariant="$3"
	local message="$4"
	[ -d "$directory" ] || return 0

	local hit
	while IFS= read -r hit; do
		[ -n "$hit" ] || continue
		case "$hit" in *"$OPT_OUT"*) continue ;; esac
		local file="${hit%%:*}"
		local rest="${hit#*:}"
		local line="${rest%%:*}"
		report "$file:$line" "$invariant" "$message"
	done < <(grep -rnE --include='*.swift' "$pattern" "$directory" 2>/dev/null)
}

check_product_pattern() {
	local file="$1"
	local pattern="$2"
	local message="$3"
	if [ ! -f "$file" ] || ! grep -qE "$pattern" "$file" 2>/dev/null; then
		report "$file:1" "INV-10" "$message"
	fi
}

check_all() {
	local root="$1"
	local domain="$root/LocalPackages/CourierOnboarding/Sources/CourierDomain"
	local data="$root/LocalPackages/CourierOnboarding/Sources/CourierData"
	local ui="$root/LocalPackages/CourierOnboarding/Sources/CourierUI"
	local navigation="$root/LocalPackages/AppToolkit/Sources/AppNavigation"
	local design="$root/LocalPackages/DesignSystem/Sources/DesignSystem"
	local composition="$root/LocalPackages/AppComposition/Sources/AppComposition"
	local app="$root/RouteReady"

	# INV-1: Source targets follow the allowed-import matrix.
	scan_swift "$domain" '^[[:space:]]*import (CourierData|CourierUI|AppComposition|AppNavigation|DesignSystem)' \
		"INV-1" "CourierDomain must not import another project target"
	scan_swift "$data" '^[[:space:]]*import (CourierUI|AppComposition|AppNavigation|DesignSystem|SwiftUI|UIKit)' \
		"INV-1" "CourierData may depend only on CourierDomain and system data frameworks"
	scan_swift "$ui" '^[[:space:]]*import (CourierData|AppComposition)' \
		"INV-1" "CourierUI must use domain boundaries instead of data or composition"
	scan_swift "$navigation" '^[[:space:]]*import (CourierDomain|CourierData|CourierUI|AppComposition|DesignSystem)' \
		"INV-1" "AppNavigation must remain feature-independent"
	scan_swift "$design" '^[[:space:]]*import (UIKit|CourierDomain|CourierData|CourierUI|AppComposition|AppNavigation)' \
		"INV-1" "DesignSystem must remain SwiftUI-only and feature-independent"
	scan_swift "$composition" '^[[:space:]]*import RouteReady' \
		"INV-1" "AppComposition must not depend on the application target"

	# INV-2: Domain is platform-independent.
	scan_swift "$domain" '^[[:space:]]*import (UIKit|SwiftUI|Observation|Combine|Contacts|CoreLocation|MapKit)' \
		"INV-2" "CourierDomain must not import a platform or presentation framework"
	scan_swift "$domain" '\b(URLSession|Bundle\.module|UserDefaults)\b' \
		"INV-2" "CourierDomain must not contain resource, persistence, or transport implementation"

	# INV-3: UI cannot see Data.
	scan_swift "$ui" '^[[:space:]]*import CourierData' \
		"INV-3" "CourierUI must not import CourierData"

	# INV-4: The app target is lifecycle-only.
	scan_swift "$app" '^[[:space:]]*import (CourierDomain|CourierData|CourierUI|AppNavigation|DesignSystem)' \
		"INV-4" "the app target may import only AppComposition and UIKit"

	# INV-5: View models do not own navigation or the feature flow.
	if [ -d "$ui" ]; then
		local view_model
		while IFS= read -r view_model; do
			[ -n "$view_model" ] || continue
			local hit
			while IFS= read -r hit; do
				[ -n "$hit" ] || continue
				case "$hit" in *"$OPT_OUT"*) continue ;; esac
				report "$view_model:${hit%%:*}" "INV-5" \
					"view models must not reference navigation, coordinator, flow, session, or repository ownership"
			done < <(grep -nE '\b(NavigationRouter|OnboardingCoordinator|OnboardingFlow|OnboardingSession|OnboardingDefinitionRepository|OnboardingDefinitionProviding)\b' "$view_model" 2>/dev/null)
		done < <(find "$ui" \( -name '*ViewModel.swift' -o -name '*ViewModels.swift' \) 2>/dev/null)
	fi

	# INV-6: Flow progression is synchronous and platform-independent.
	local flow="$domain/Flow/OnboardingFlow.swift"
	if [ -f "$flow" ]; then
		local hit
		while IFS= read -r hit; do
			[ -n "$hit" ] || continue
			case "$hit" in *"$OPT_OUT"*) continue ;; esac
			report "$flow:${hit%%:*}" "INV-6" "OnboardingFlow must contain no async or await"
		done < <(grep -nE '\b(async|await)\b' "$flow" 2>/dev/null)
	fi

	# INV-7: Raw wire vocabulary stays in CourierData and its resources.
	local wire_pattern='"(transport_mode|equipment_readiness|service_area|weekly_hours|capacity_summary|city_center|insulated_delivery_bag|phone_mount|protective_helmet|reflective_gear|vehicle_documents)"'
	scan_swift "$domain" "$wire_pattern" "INV-7" "raw wire identifier must be mapped inside CourierData"
	scan_swift "$ui" "$wire_pattern" "INV-7" "UI must use typed domain values rather than wire identifiers"

	# INV-8: Fractional domain quantities use Decimal rather than Double.
	scan_swift "$domain" '(hours|rate|multiplier|capacity|stops)[[:space:]]*:[[:space:]]*Double\b' \
		"INV-8" "fractional domain quantities use Decimal, not Double"

	# INV-9: Public domain values explicitly declare Sendable where possible.
	if [ -d "$domain" ]; then
		local declaration
		while IFS= read -r declaration; do
			[ -n "$declaration" ] || continue
			case "$declaration" in *Sendable*|*"$OPT_OUT"*) continue ;; esac
			local file="${declaration%%:*}"
			local rest="${declaration#*:}"
			advisory "$file:${rest%%:*}" "INV-9" \
				"public domain type lacks explicit Sendable conformance; confirm that this is necessary"
		done < <(grep -rnE --include='*.swift' '^[[:space:]]*public (struct|enum|protocol) ' "$domain" 2>/dev/null)
	fi

	# INV-10: Client-owned product dependencies cannot be removed by configuration.
	local step_contract="$domain/Flow/OnboardingStep+Contract.swift"
	local session="$domain/Flow/OnboardingSession.swift"
	local equipment_configuration="$domain/Models/EquipmentConfiguration.swift"
	local capacity_configuration="$domain/Models/CapacityConfiguration.swift"

	check_product_pattern "$step_contract" 'case \.equipmentReadiness: \[\.transportMode\]' \
		"equipment readiness must require transport selection"
	check_product_pattern "$step_contract" 'case \.capacitySummary: Set\(SessionKey\.allCases\)' \
		"capacity summary must require every session key"
	check_product_pattern "$session" 'if transportMode != value \{ equipmentReadiness = nil \}' \
		"changing transport must clear stale equipment readiness"
	check_product_pattern "$equipment_configuration" 'Set\(requirements\.keys\) == Set\(TransportMode\.allCases\)' \
		"equipment requirements must cover every transport mode"
	check_product_pattern "$capacity_configuration" 'Set\(transportMultipliers\.keys\) == Set\(TransportMode\.allCases\)' \
		"capacity multipliers must cover every transport mode"
	check_product_pattern "$capacity_configuration" 'Set\(areaMultipliers\.keys\) == Set\(ServiceArea\.allCases\)' \
		"capacity multipliers must cover every service area"

	# INV-11: No third-party package dependencies.
	if [ -d "$root/LocalPackages" ]; then
		local dependency
		while IFS= read -r dependency; do
			[ -n "$dependency" ] || continue
			local file="${dependency%%:*}"
			local rest="${dependency#*:}"
			report "$file:${rest%%:*}" "INV-11" \
				"URL package dependency declared; update the recorded decision before introducing one"
		done < <(grep -rn --include='Package.swift' '\.package(url:' "$root/LocalPackages" 2>/dev/null)
	fi

	# INV-12: Screens take every colour, font, size, and image from DesignSystem.
	scan_swift "$ui" '(Color[.(]|\.font\(|\.system\(size|systemName:|systemImage:|\.(foregroundStyle|foregroundColor|tint|background|fill|stroke)\(\.[a-z]|(cornerRadius|lineWidth|spacing|[wW]idth|[hH]eight|minLength): *-?[0-9]*[1-9]|\.(padding|offset)\([^)]*[0-9])' \
		"INV-12" "screens must use DesignSystem tokens and components instead of their own style values"
}

self_test() {
	SELF_TEST_TMP=$(mktemp -d "${TMPDIR:-/tmp}/routeready-invariants.XXXXXX") || exit 1
	local tmp="$SELF_TEST_TMP"
	local courier="$tmp/LocalPackages/CourierOnboarding/Sources"

	mkdir -p "$courier/CourierDomain/Flow" "$courier/CourierDomain/Models"
	mkdir -p "$courier/CourierData" "$courier/CourierUI"
	mkdir -p "$tmp/LocalPackages/AppToolkit/Sources/AppNavigation"
	mkdir -p "$tmp/LocalPackages/DesignSystem/Sources/DesignSystem"
	mkdir -p "$tmp/LocalPackages/AppComposition/Sources/AppComposition" "$tmp/RouteReady"

	cat >"$courier/CourierDomain/Bad.swift" <<-'EOF'
		import SwiftUI
		import CourierData
		public struct BadCapacity {
		    let rate: Double
		    let wireType = "transport_mode"
		}
	EOF
	cat >"$courier/CourierDomain/Flow/OnboardingFlow.swift" <<-'EOF'
		public struct OnboardingFlow {
		    func advance() async {}
		}
	EOF
	cat >"$courier/CourierDomain/Flow/OnboardingStep+Contract.swift" <<-'EOF'
		public struct OnboardingStepContract {}
	EOF
	cat >"$courier/CourierDomain/Flow/OnboardingSession.swift" <<-'EOF'
		public struct OnboardingSession {}
	EOF
	cat >"$courier/CourierDomain/Models/EquipmentConfiguration.swift" <<-'EOF'
		public struct EquipmentConfiguration {}
	EOF
	cat >"$courier/CourierDomain/Models/CapacityConfiguration.swift" <<-'EOF'
		public struct CapacityConfiguration {}
	EOF
	cat >"$courier/CourierData/Bad.swift" <<-'EOF'
		import SwiftUI
	EOF
	cat >"$courier/CourierUI/BadViewModel.swift" <<-'EOF'
		import CourierData
		final class BadViewModel {
		    let session: OnboardingSession
		}
	EOF
	cat >"$courier/CourierUI/BadView.swift" <<-'EOF'
		let title = Text("Plan").padding(20)
	EOF
	cat >"$tmp/LocalPackages/AppToolkit/Sources/AppNavigation/Bad.swift" <<-'EOF'
		import CourierUI
	EOF
	cat >"$tmp/LocalPackages/DesignSystem/Sources/DesignSystem/Bad.swift" <<-'EOF'
		import UIKit
	EOF
	cat >"$tmp/RouteReady/Bad.swift" <<-'EOF'
		import CourierUI
	EOF
	cat >"$tmp/LocalPackages/AppToolkit/Package.swift" <<-'EOF'
		dependencies: [.package(url: "https://example.com/package.git", from: "1.0.0")]
	EOF

	local output
	STATUS=0
	FINDINGS=0
	output=$(check_all "$tmp" 2>&1)

	local expected="INV-1 INV-2 INV-3 INV-4 INV-5 INV-6 INV-7 INV-8 INV-9 INV-10 INV-11 INV-12"
	local failed=0
	local invariant
	for invariant in $expected; do
		if printf '%s' "$output" | grep -q "\[$invariant\]"; then
			echo "  ok    $invariant detected"
		else
			echo "  FAIL  $invariant not detected"
			failed=1
		fi
	done

	local clean
	clean=$(mktemp -d "${TMPDIR:-/tmp}/routeready-clean.XXXXXX") || exit 1
	local clean_domain="$clean/LocalPackages/CourierOnboarding/Sources/CourierDomain"
	mkdir -p "$clean_domain/Flow" "$clean_domain/Models"
	cat >"$clean_domain/Flow/OnboardingFlow.swift" <<-'EOF'
		public struct OnboardingFlow: Sendable {}
	EOF
	cat >"$clean_domain/Flow/OnboardingStep+Contract.swift" <<-'EOF'
		public enum SessionKey: CaseIterable, Sendable { case transportMode, equipmentReadiness }
		public struct OnboardingStepContract: Sendable {
		    func requirements(_ kind: Kind) -> Set<SessionKey> {
		        switch kind {
		        case .equipmentReadiness: [.transportMode]
		        case .capacitySummary: Set(SessionKey.allCases)
		        }
		    }
		}
	EOF
	cat >"$clean_domain/Flow/OnboardingSession.swift" <<-'EOF'
		public struct OnboardingSession: Sendable {
		    mutating func apply(_ value: Mode) {
		        if transportMode != value { equipmentReadiness = nil }
		    }
		}
	EOF
	cat >"$clean_domain/Models/EquipmentConfiguration.swift" <<-'EOF'
		public struct EquipmentConfiguration: Sendable {
		    func validate() {
		        _ = Set(requirements.keys) == Set(TransportMode.allCases)
		    }
		}
	EOF
	cat >"$clean_domain/Models/CapacityConfiguration.swift" <<-'EOF'
		public struct CapacityConfiguration: Sendable {
		    func validate() {
		        _ = Set(transportMultipliers.keys) == Set(TransportMode.allCases)
		        _ = Set(areaMultipliers.keys) == Set(ServiceArea.allCases)
		    }
		}
	EOF

	STATUS=0
	FINDINGS=0
	local clean_output
	clean_output=$(check_all "$clean" 2>&1 | grep ': error:' || true)
	rm -rf "$clean"

	if [ -n "$clean_output" ]; then
		echo "  FAIL  clean tree produced findings:"
		echo "$clean_output"
		failed=1
	else
		echo "  ok    clean tree produces no findings"
	fi

	echo
	if [ "$failed" -eq 0 ]; then
		echo "Self-test passed."
		return 0
	fi

	echo "SELF-TEST FAILED — the guard must be repaired before it can enforce the project."
	return 1
}

if [ "${1:-}" = "--self-test" ]; then
	echo "Invariant guard self-test"
	self_test
	exit $?
fi

if [ ! -d "$ROOT/LocalPackages" ]; then
	echo "No LocalPackages directory — nothing to check."
	exit 0
fi

check_all "$ROOT"

if [ "$STATUS" -eq 0 ]; then
	echo "Invariants: OK (no violations)."
else
	echo
	echo "Invariants: $FINDINGS violation(s). See docs/ARCHITECTURE.md, Engineering constitution."
fi

exit "$STATUS"
