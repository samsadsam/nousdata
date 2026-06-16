# kelam (NousData plugin)

Build and run voice AI agents from the terminal. This Claude Code plugin installs the
**Kelam CLI** and ships skills to set it up and to visualize call data.

## Install

```
/plugin marketplace add samsadsam/nousdata
/plugin install kelam@nousdata
```

(Replace `samsadsam/nousdata` with wherever the NousData marketplace is hosted.)

## What you get

- **Skill `kelam-setup`** — say *"please setup kelam.sh for me"* and Claude installs the
  `kelam` CLI (uv → pipx → pip), configures `KELAM_API_URL` / `KELAM_PASSWORD`, and verifies it.
  Also available as the `/kelam:setup` command.
- **Skill `kelam-viz`** — turns `kelam export` / `kelam stats` output into self-contained
  HTML dashboards. Triggers on "visualize calls", "build a call dashboard", etc.
- **`install.sh`** — the standalone one-command installer (the `kelam.sh` script), bundled so
  setup works offline.

## The CLI in one breath

```
kelam create my-bot              # scaffold + provision a number
kelam deploy <agent_id>          # make it callable
kelam call   <agent_id> +1206... # place a real phone call
kelam web    <agent_id>          # or talk in the browser, no phone number
kelam export --since 7d | ...    # call logs + metrics -> kelam-viz dashboards
```
