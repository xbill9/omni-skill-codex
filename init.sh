#!/usr/bin/env bash
# Bootstrap this checkout for use from Codex.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

python3 -m pip install -r "$SCRIPT_DIR/requirements.txt"
bash "$SCRIPT_DIR/project-setup.sh" "$SCRIPT_DIR" --skip-deps

echo
echo "Export GEMINI_API_KEY, then restart Codex in $SCRIPT_DIR."
