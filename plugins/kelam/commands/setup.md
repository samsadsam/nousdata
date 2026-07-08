---
description: Install and configure the Kelam CLI (kelam.sh) on this machine.
---

Set up the Kelam CLI for me end-to-end by following the `kelam-setup` skill:

1. Run the installer: `curl -fsSL https://kelam.sh | sh`.
2. Confirm `kelam` is on PATH (`command -v kelam`).
3. If I'm using a non-default server, ask me for `KELAM_API_URL` (the CLI defaults to the public Kelam box) and for `KELAM_PASSWORD` if the server uses shared-password auth; export them in this shell and append them to my shell profile.
4. Verify with `kelam list` and report the result.
5. If we're inside a project, run `kelam skill --install` so every coding agent here (Claude, Copilot, Cursor, OpenCode) gets the kelam operating guide (AGENTS.md fenced block + harness-specific files).

$ARGUMENTS
