#!/bin/bash
# Proves that every Claude Code hook in .claude/ does what docs/AI-WORKFLOW.md says it does.
#
# Each hook is driven with the JSON payload Claude Code would send, against a scratch tree where the outcome is known,
# so a hook that silently stopped blocking fails here instead of in a session where nobody is watching.

set -uo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
HOOKS="$ROOT/.claude/hooks"
SCRATCH="$(mktemp -d)"
trap 'rm -rf "$SCRATCH"' EXIT

FAILURES=0
CHECKS=0

expect() {
	local description="$1" expected="$2" actual="$3"
	CHECKS=$((CHECKS + 1))
	if [[ "$actual" != "$expected" ]]; then
		echo "FAIL: $description (expected $expected, got $actual)"
		FAILURES=$((FAILURES + 1))
	fi
}

expect_contains() {
	local description="$1" needle="$2" haystack="$3"
	CHECKS=$((CHECKS + 1))
	if [[ "$haystack" != *"$needle"* ]]; then
		echo "FAIL: $description (output lacks \"$needle\")"
		FAILURES=$((FAILURES + 1))
	fi
}

edit_payload() {
	printf '{"tool_name":"Write","tool_input":{"file_path":"%s"}}' "$1"
}

# --- PreToolUse: the Bash guard proves its own rules.
if ! python3 -I "$HOOKS/guard-bash.py" --self-test; then
	FAILURES=$((FAILURES + 1))
fi
CHECKS=$((CHECKS + 1))

guard_output=$(printf '{"tool_name":"Bash","tool_input":{"command":"git status && git commit -m x"}}' | python3 -I "$HOOKS/guard-bash.py")
expect_contains "the guard answers a chained commit with a deny decision" '"permissionDecision": "deny"' "$guard_output"

guard_output=$(printf '{"tool_name":"Read","tool_input":{"file_path":"CLAUDE.md"}}' | python3 -I "$HOOKS/guard-bash.py")
expect "the guard ignores tools other than Bash" "" "$guard_output"

# --- PostToolUse: the SwiftLint hook, in a scratch project that carries the real configuration.
lint_root="$SCRATCH/lint"
mkdir -p "$lint_root"
cp "$ROOT/.swiftlint.yml" "$lint_root/"
printf 'let value: Int? = 1\nlet forced = value!\n' >"$lint_root/Violating.swift"
printf 'let value = 1\n' >"$lint_root/Clean.swift"
printf 'not swift\n' >"$lint_root/notes.md"

if command -v swiftlint >/dev/null 2>&1; then
	edit_payload "$lint_root/Violating.swift" | CLAUDE_PROJECT_DIR="$lint_root" "$HOOKS/swiftlint-changed-file.sh" >/dev/null 2>&1
	expect "a Swift file with a violation is returned to the agent" 2 $?

	edit_payload "$lint_root/Clean.swift" | CLAUDE_PROJECT_DIR="$lint_root" "$HOOKS/swiftlint-changed-file.sh" >/dev/null 2>&1
	expect "a clean Swift file passes" 0 $?
else
	echo "FAIL: swiftlint is not installed, so the lint hook cannot be proved"
	FAILURES=$((FAILURES + 1))
fi

edit_payload "$lint_root/notes.md" | CLAUDE_PROJECT_DIR="$lint_root" "$HOOKS/swiftlint-changed-file.sh" >/dev/null 2>&1
expect "a non-Swift file is ignored" 0 $?

missing_output=$(edit_payload "$lint_root/Violating.swift" | PATH=/usr/bin:/bin CLAUDE_PROJECT_DIR="$lint_root" "$HOOKS/swiftlint-changed-file.sh" 2>&1)
expect "a missing SwiftLint does not block the edit" 0 $?
expect_contains "a missing SwiftLint is reported to the agent" "SwiftLint is not installed" "$missing_output"

# --- Stop: the invariant hook, against stub guards whose verdict is known.
stop_root="$SCRATCH/stop"
mkdir -p "$stop_root/Scripts" "$stop_root/LocalPackages"
printf '#!/bin/bash\necho "Feature.swift:1: error: [INV-3] CourierUI must not import CourierData"\nexit 1\n' >"$stop_root/Scripts/check-invariants.sh"
chmod +x "$stop_root/Scripts/check-invariants.sh"

stop_output=$(printf '{"stop_hook_active":false}' | CLAUDE_PROJECT_DIR="$stop_root" "$HOOKS/check-invariants-on-stop.sh" 2>&1)
expect "a violated invariant blocks the stop" 2 $?
expect_contains "the blocking message names the violation" "[INV-3]" "$stop_output"

printf '{"stop_hook_active":true}' | CLAUDE_PROJECT_DIR="$stop_root" "$HOOKS/check-invariants-on-stop.sh" >/dev/null 2>&1
expect "a stop that is already continuing is not blocked again" 0 $?

printf '#!/bin/bash\necho "Invariants: OK (no violations)."\n' >"$stop_root/Scripts/check-invariants.sh"
printf '{"stop_hook_active":false}' | CLAUDE_PROJECT_DIR="$stop_root" "$HOOKS/check-invariants-on-stop.sh" >/dev/null 2>&1
expect "holding invariants let the stop through" 0 $?

if [[ $FAILURES -eq 0 ]]; then
	echo "Hook self-test passed: $CHECKS checks."
	exit 0
fi
echo "Hook self-test failed: $FAILURES of $CHECKS checks."
exit 1
