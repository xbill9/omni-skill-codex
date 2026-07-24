# Omni Video Skill for Codex

`omni-video` gives Codex a video-generation workflow backed by the
`omni-video-agent` MCP server. The server uses Google's
`gemini-omni-flash-preview` Interactions API and exposes tools for:

- text-to-video generation;
- stateful multi-turn video editing;
- still-image animation and keyframe interpolation;
- subject-reference generation;
- editing a local video; and
- optional YouTube upload.

## Install in a Codex project

Requirements: Python 3.10+, Codex, and a Gemini API key.

```bash
git clone https://github.com/xbill9/omni-skill-codex.git
cd omni-skill-codex
python3 -m pip install -r requirements.txt
./project-setup.sh /absolute/path/to/project
```

The installer copies the skill to
`<project>/.agents/skills/omni-video` and adds the stdio MCP server to
`<project>/.codex/config.toml`.

Export the key before launching Codex:

```bash
export GEMINI_API_KEY="your-key"
```

Restart Codex in the target project. The `omni-video-agent` tools should then
be available, and prompts such as “generate a portrait video…” or “animate
this image…” should trigger the skill.

For a user-wide installation:

```bash
./project-setup.sh --global
```

This installs under `${CODEX_HOME:-~/.codex}/skills` and registers the MCP
server in `${CODEX_HOME:-~/.codex}/config.toml`.

The config forwards `GEMINI_API_KEY` or `GOOGLE_API_KEY` from the Codex
environment; it does not write the secret value to TOML.

## MCP tools

| Tool | Purpose |
| --- | --- |
| `generate_video` | Create video from a prompt |
| `edit_video` | Continue from the latest interaction ID |
| `animate_image` | Animate a local still image |
| `interpolate_images` | Transition between two keyframes |
| `generate_with_subjects` | Use local subject reference images |
| `edit_user_video` | Upload and edit a local video |
| `upload_to_youtube` | Publish a completed file with OAuth |
| `get_help` | Show tool and prompting guidance |

Video calls save an `.mp4` locally and return its absolute path plus an
interaction ID. Use the newest interaction ID for every follow-up edit.

## Development

```bash
make install
make test
make lint
make skill
make skill-package
```

The root `SKILL.md`, `server.py`, `requirements.txt`, `agents/openai.yaml`,
`mcp/project-setup.sh`, and `references/` are authoritative.
`make skill` refreshes the distributable `skills/omni-video` bundle.

Do not commit `.env`, Gemini credentials, YouTube OAuth files, or generated
videos. This is a third-party community project and is not affiliated with
OpenAI or Google.
