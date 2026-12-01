#!/usr/bin/env bash
# ==============================================================================
# Olin Nelhuayotl - Render D2 Diagrams to Adaptive Light/Dark SVGs
# ==============================================================================
# Compiles every .d2 diagram source in docs/diagrams/ into a crisp vector .svg
# that previews natively in Antigravity IDE, VS Code, and GitHub without
# relying on flaky Mermaid runtime extensions.
#
# Prerequisites:
#   brew install d2
#
# Usage:
#   ./scripts/render-diagrams.sh
# ==============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
DIAGRAMS_DIR="$REPO_ROOT/docs/diagrams"

# Prefer native Apple Silicon Homebrew d2 when available on macOS
if [ -x "/opt/homebrew/bin/d2" ]; then
    D2_BIN="/opt/homebrew/bin/d2"
elif command -v d2 >/dev/null 2>&1; then
    D2_BIN="$(command -v d2)"
else
    echo "Error: 'd2' binary not found. Install via: brew install d2" >&2
    exit 1
fi

echo "Using D2 compiler: $D2_BIN ($("$D2_BIN" --version))"

count=0
for src in "$DIAGRAMS_DIR"/*.d2; do
    [ -f "$src" ] || continue
    out="${src%.d2}.svg"
    echo "  Rendering $(basename "$src") -> $(basename "$out")..."
    "$D2_BIN" --layout=elk --theme=0 --dark-theme=200 --pad=24 "$src" "$out"
    chmod 644 "$out"
    count=$((count + 1))
done

echo "Rendered $count diagram(s) cleanly."
