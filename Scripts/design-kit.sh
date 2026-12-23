#!/bin/bash
# Usage:
#   Scripts/design-kit.sh   redraw docs/design/images/design-kit-light.png and design-kit-dark.png
#
# The pictures come from the real tokens and components, so run this after changing LocalPackages/DesignSystem.

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
# The build goes to the root .build folder, which lint and Git already skip.
swift run --scratch-path "$ROOT/.build/design-kit" --package-path "$ROOT/Scripts/design-kit" DesignKit "$ROOT/docs/design/images"
