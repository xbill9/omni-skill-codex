# Repository guidance

This repository packages the `omni-video` Codex skill and the
`omni-video-agent` FastMCP server.

- Treat root `server.py`, `requirements.txt`, `SKILL.md`,
  `agents/openai.yaml`, `mcp/project-setup.sh`, and `references/` as sources.
- Run `make skill` after changing a source so `skills/omni-video` stays synced.
- Run `make test` and the skill validator before packaging.
- Keep MCP transport on stdio.
- Never commit Gemini keys, `.env`, Codex config containing secrets, YouTube
  OAuth credentials, tokens, or generated videos.
- Preserve the eight-tool public MCP surface unless a requested change
  explicitly changes the API.
