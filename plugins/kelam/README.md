# kelam (NousData plugin)

Build and run voice AI agents from the terminal. This Claude Code plugin installs the
**Kelam CLI** and ships skills to set it up and to visualize call data.

## Install

```
/plugin marketplace add samsadsam/nousdata
/plugin install kelam@nousdata
```

## What you get

- **Skill `kelam-setup`** — say *"please setup kelam.sh for me"* and Claude installs the
  `kelam` CLI via `curl -fsSL https://kelam.sh | sh` (uv → pipx, bootstrapping uv if needed),
  configures `KELAM_API_URL` / `KELAM_PASSWORD`, verifies it, and plants the operating
  guide in your project (`kelam skill --install`). Also available as the `/kelam:setup` command.
- **Skill `kelam-operate`** — drive agents and calls: "call this number", "batch call
  these leads", "follow the call", "what did the call say", "text them back". Follows
  the CLI's built-in guide (`kelam skill`), so it always matches the installed version.
- **Skill `kelam-viz`** — turns `kelam export` / `kelam stats` output into self-contained
  HTML dashboards. Triggers on "visualize calls", "build a call dashboard", etc.

Not on Claude Code? The same guide reaches GitHub Copilot, Cursor, OpenCode, Codex, and
friends via `kelam skill --install` — it writes AGENTS.md (fenced block), a Claude Code
project skill, a Cursor rule, and Copilot instructions in one shot.

## The CLI in one breath

```
kelam create my-bot              # scaffold + provision a number
kelam deploy <agent_id>          # make it callable
kelam call   <agent_id> +1206... --watch  # real call; follow it live via a JSONL watch file
kelam web    <agent_id>          # or talk in the browser, no phone number
kelam calls                      # every call in the workspace, newest first
kelam export --since 7d | ...    # call logs + metrics -> kelam-viz dashboards
kelam skill                      # the full operating guide for AI agents
```
