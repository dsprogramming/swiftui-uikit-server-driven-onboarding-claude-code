#!/bin/bash
# Autocorrects and strictly lints the Swift file from a PostToolUse event.
#
# Exit 2 returns the violations to the agent so it fixes them in the same step.
# A missing SwiftLint is reported to the agent rather than passed silently, because a gate that disappears
# without a word is worse than no gate: everyone keeps trusting it.

input=$(cat)

file_path=$(printf '%s' "$input" |
	python3 -I -c 'import json,sys; print(json.load(sys.stdin).get("tool_input",{}).get("file_path",""))' 2>/dev/null)

[[ "$file_path" == *.swift && -f "$file_path" ]] || exit 0

cd "${CLAUDE_PROJECT_DIR:-.}" 2>/dev/null || exit 0
[[ -f .swiftlint.yml ]] || exit 0

if ! command -v swiftlint >/dev/null 2>&1; then
	printf '%s\n' '{"hookSpecificOutput":{"hookEventName":"PostToolUse","additionalContext":"SwiftLint is not installed, so the edited Swift file was not linted. Tell the person to run: brew install swiftlint"}}'
	exit 0
fi

swiftlint --fix --config .swiftlint.yml "$file_path" >/dev/null 2>&1

lint_output=$(swiftlint lint --strict --quiet --config .swiftlint.yml "$file_path" 2>&1)
lint_status=$?

if [[ $lint_status -ne 0 && -n "$lint_output" ]]; then
	{
		echo "SwiftLint violations in $file_path — fix them before continuing:"
		echo "$lint_output"
	} >&2
	exit 2
fi

exit 0
