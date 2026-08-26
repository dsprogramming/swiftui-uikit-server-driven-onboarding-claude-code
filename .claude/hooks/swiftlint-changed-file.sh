#!/bin/bash
# Autocorrects and strictly lints the Swift file from a PostToolUse event.

input=$(cat)

file_path=$(printf '%s' "$input" |
	python3 -c 'import json,sys; print(json.load(sys.stdin).get("tool_input",{}).get("file_path",""))' 2>/dev/null)

[[ "$file_path" == *.swift && -f "$file_path" ]] || exit 0

cd "${CLAUDE_PROJECT_DIR:-.}" 2>/dev/null || exit 0

command -v swiftlint >/dev/null 2>&1 || exit 0
[[ -f .swiftlint.yml ]] || exit 0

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
