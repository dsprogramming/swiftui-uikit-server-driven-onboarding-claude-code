#!/bin/bash
# Runs the cross-file architecture guard before a task stops.

input=$(cat)

active=$(printf '%s' "$input" |
	python3 -I -c 'import json,sys; print(json.load(sys.stdin).get("stop_hook_active", False))' 2>/dev/null)

[[ "$active" == "True" || "$active" == "true" ]] && exit 0

cd "${CLAUDE_PROJECT_DIR:-.}" 2>/dev/null || exit 0

[[ -x Scripts/check-invariants.sh ]] || exit 0
[[ -d LocalPackages ]] || exit 0

findings=$(Scripts/check-invariants.sh 2>&1)
status=$?

if [[ $status -ne 0 ]]; then
	{
		echo "Architecture or product invariants are violated — fix these before finishing:"
		echo "$findings"
		echo
		echo "Reference: docs/ARCHITECTURE.md, Engineering constitution."
	} >&2
	exit 2
fi

exit 0
