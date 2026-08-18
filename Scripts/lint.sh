#!/bin/bash

set -uo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT" || exit 1

if ! command -v swiftlint >/dev/null 2>&1; then
	echo "swiftlint is not installed. Install it with: brew install swiftlint"
	exit 1
fi

if [ "${1:-}" = "--fix" ]; then
	swiftlint --fix --config .swiftlint.yml
fi

swiftlint lint --strict --config .swiftlint.yml
