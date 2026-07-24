#!/usr/bin/env bash
# Load a Gemini key into the current shell without writing it to Codex config.

KEY_FILE="${GEMINI_KEY_FILE:-$HOME/gemini.key}"

if [ -n "${GEMINI_API_KEY:-}" ]; then
    :
elif [ -f "$KEY_FILE" ]; then
    GEMINI_API_KEY="$(tr -d '\r\n' < "$KEY_FILE")"
else
    echo "GEMINI_API_KEY is not set and $KEY_FILE does not exist." >&2
    echo "Export GEMINI_API_KEY before launching Codex." >&2
    return 1 2>/dev/null || exit 1
fi

export GEMINI_API_KEY
export GOOGLE_API_KEY="${GOOGLE_API_KEY:-$GEMINI_API_KEY}"
echo "Gemini credentials loaded into this shell."
