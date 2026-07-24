---
name: omni-video
description: Generate, animate, interpolate, and iteratively edit videos with Google's Gemini Omni Flash through the omni-video-agent MCP server; optionally upload completed videos to YouTube. Use for text-to-video, image-to-video, keyframe interpolation, subject-reference video, editing a local video, stateful edits by interaction ID, video prompting, and Omni video MCP setup or troubleshooting.
---

# Omni Video

Use the `omni-video-agent` MCP tools for video work. Prefer the MCP tools over
calling the Gemini SDK directly because the server handles local inputs,
delivery polling, output saving, and stateful interaction IDs.

## Run the workflow

1. Call `get_help` when choosing a tool, diagnosing the server, or checking
   delivery behavior.
2. Choose the matching starting tool:
   - `generate_video`: create video from text.
   - `animate_image`: animate one local image.
   - `interpolate_images`: transition between two local keyframes.
   - `generate_with_subjects`: preserve subjects from reference images.
   - `edit_user_video`: upload and edit an existing local video.
3. Inspect the returned text for a failure marker before reporting success.
   Successful video calls return an absolute `.mp4` path and an interaction ID.
4. Refine with `edit_video`. Pass the newest interaction ID each time; using an
   older ID forks from that older state.
5. Report the saved path and latest interaction ID.
6. Call `upload_to_youtube` only when the user explicitly requests publishing.
   Keep the default visibility `private` unless the user specifies otherwise;
   confirm before a public upload.

## Compose strong prompts

Describe the scene, subject action, camera movement, lighting, mood, and visual
style. Keep follow-up edits incremental: state only the requested change because
the interaction retains prior visual context.

Use `delivery="uri"` for longer, larger, or high-motion clips. Use
`delivery="inline"` for small clips. `generate_video` accepts `16:9` and `9:16`;
stateful edits inherit the prior aspect ratio.

Video generation can be slow and billable. Warn before large batches and
combine compatible changes into one prompt.

## Handle local files

Pass absolute paths for local image and video inputs. The MCP server must be
able to read those paths. Outputs are saved in the server working directory
with `gen_`, `edit_`, `animated_`, `interpolation_`, `subject_`, or
`user_edit_` prefixes.

Treat tool results beginning with `🔴` or `❌` as failures. Do not claim a file
was created or uploaded unless the tool reports success.

## Configure the MCP dependency

If `omni-video-agent` is unavailable, run the bundled installer:

```bash
mcp/project-setup.sh /absolute/path/to/project
```

It installs this skill at `.agents/skills/omni-video` and adds a repository
entry to `.codex/config.toml`. For a user-wide install, run:

```bash
mcp/project-setup.sh --global
```

Export `GEMINI_API_KEY` before starting Codex. Optionally export
`GEMINI_OMNI_MODEL`; the default is `gemini-omni-flash-preview`. The config
forwards variable names and never stores secret values. Restart Codex after
registration so the MCP tools are discovered.

Install Python dependencies when needed:

```bash
python3 -m pip install -r mcp/requirements.txt
```

For direct SDK work or API-level troubleshooting, read
`references/gemini-interactions-api.md`.

Never commit `.env`, API keys, `client_secrets.json`, `token.pickle`, generated
videos, or user OAuth data.
