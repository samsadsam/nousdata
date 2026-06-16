---
description: Install and configure the Kelam CLI (kelam.sh) on this machine.
---

Set up the Kelam CLI for me end-to-end by following the `kelam-setup` skill:

1. Run the bundled installer: `sh "${CLAUDE_PLUGIN_ROOT}/install.sh"` (falls back to `curl -fsSL https://kelam.sh | sh`).
2. Confirm `kelam` is on PATH (`command -v kelam`).
3. Ask me for `KELAM_API_URL` (and `KELAM_PASSWORD` if the server uses shared-password auth) if you don't already know them, export them in this shell, and append them to my shell profile.
4. Verify with `kelam list` and report the result.

$ARGUMENTS
