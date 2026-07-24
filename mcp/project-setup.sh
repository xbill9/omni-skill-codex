#!/usr/bin/env bash
# Install the omni-video Codex skill and register its stdio MCP server.
set -euo pipefail

SKILL_NAME="omni-video"
SERVER_NAME="omni-video-agent"
MODEL_NAME="gemini-omni-flash-preview"
SKIP_DEPS=0
GLOBAL=0
TARGET=""

usage() {
    cat <<'EOF'
Usage:
  mcp/project-setup.sh /path/to/project [options]
  mcp/project-setup.sh --global [options]

Options:
  --model <name>        Default GEMINI_OMNI_MODEL
  --server-name <name>  MCP server name (default: omni-video-agent)
  --skip-deps           Skip the Python dependency check
  -h, --help            Show help
EOF
}

while [ $# -gt 0 ]; do
    case "$1" in
        --global) GLOBAL=1 ;;
        --model) MODEL_NAME="${2:?--model requires a value}"; shift ;;
        --server-name) SERVER_NAME="${2:?--server-name requires a value}"; shift ;;
        --skip-deps) SKIP_DEPS=1 ;;
        -h|--help) usage; exit 0 ;;
        -*) echo "Unknown option: $1" >&2; usage; exit 1 ;;
        *)
            [ -z "$TARGET" ] || { echo "Only one target directory is allowed." >&2; exit 1; }
            TARGET="$1"
            ;;
    esac
    shift
done

[ "$GLOBAL" -eq 1 ] || [ -n "$TARGET" ] || { usage; exit 1; }
[ "$GLOBAL" -eq 0 ] || [ -z "$TARGET" ] || {
    echo "--global and a target directory are mutually exclusive." >&2
    exit 1
}

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SKILL_SRC="$(cd "$SCRIPT_DIR/.." && pwd)"

if [ "$GLOBAL" -eq 1 ]; then
    DEST="${CODEX_HOME:-$HOME/.codex}/skills/$SKILL_NAME"
    CONFIG_FILE="${CODEX_HOME:-$HOME/.codex}/config.toml"
else
    TARGET="$(cd "$TARGET" && pwd)"
    DEST="$TARGET/.agents/skills/$SKILL_NAME"
    CONFIG_FILE="$TARGET/.codex/config.toml"
fi

mkdir -p "$DEST/mcp" "$DEST/references" "$DEST/agents"
cp "$SKILL_SRC/SKILL.md" "$DEST/SKILL.md"
cp "$SKILL_SRC/mcp/server.py" "$DEST/mcp/server.py"
cp "$SKILL_SRC/mcp/requirements.txt" "$DEST/mcp/requirements.txt"
cp "$SKILL_SRC/mcp/project-setup.sh" "$DEST/mcp/project-setup.sh"
cp "$SKILL_SRC/agents/openai.yaml" "$DEST/agents/openai.yaml"
cp "$SKILL_SRC"/references/*.md "$DEST/references/"
chmod +x "$DEST/mcp/project-setup.sh" 2>/dev/null || true
echo "Installed skill to $DEST"

if [ "$SKIP_DEPS" -eq 0 ] && ! python3 -c "import google.genai, mcp" >/dev/null 2>&1; then
    echo "Missing Python dependencies. Install with:"
    echo "  python3 -m pip install -r $DEST/mcp/requirements.txt"
fi

CONFIG_FILE="$CONFIG_FILE" SERVER_NAME="$SERVER_NAME" SERVER_PATH="$DEST/mcp/server.py" \
MODEL_NAME="$MODEL_NAME" python3 - <<'PY'
import json
import os
import re
from pathlib import Path

path = Path(os.environ["CONFIG_FILE"])
name = os.environ["SERVER_NAME"]
header = f"[mcp_servers.{name}]"
block = "\n".join(
    [
        header,
        'command = "python3"',
        f"args = [{json.dumps(os.environ['SERVER_PATH'])}]",
        f'env = {{ GEMINI_OMNI_MODEL = {json.dumps(os.environ["MODEL_NAME"])} }}',
        'env_vars = ["GEMINI_API_KEY", "GOOGLE_API_KEY"]',
        "",
    ]
)
path.parent.mkdir(parents=True, exist_ok=True)
text = path.read_text() if path.exists() else ""
pattern = re.compile(
    rf"(?ms)^\[mcp_servers\.{re.escape(name)}\]\n.*?(?=^\[|\Z)"
)
if pattern.search(text):
    text = pattern.sub(block, text)
else:
    text = text.rstrip() + ("\n\n" if text.strip() else "") + block
path.write_text(text)
print(f"Registered {name!r} in {path}")
PY

echo "Export GEMINI_API_KEY, then restart Codex."
echo "Generated videos are saved in the MCP server working directory."
