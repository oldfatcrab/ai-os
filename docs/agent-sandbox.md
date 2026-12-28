# Agent sandbox

Pi runs in a sandbox: `~/workspaces`, the Obsidian vault without `Personal/`, and its own tool folders. Claude
Code has had none since 2026-12-28 ("allow all": no more clicking "Allow once"). The internet is not the target
here.

| Agent | What enforces it |
|---|---|
| Pi, or any command line agent without a good enough sandbox | `agent-sandbox <command>` (`home/dot_local/bin/executable_agent-sandbox`, macOS `sandbox-exec`) |
| Claude Code, in the desktop app, Orca or a terminal | nothing but its permission mode and the rules below |

`~/.local/bin/pi` is a small shim around the first one, so every command line launcher gets it. A new agent gets a shim of its own, which names its folder in `AGENT_HOME`. Any other folder: add one
line to the list in `agent-sandbox`.

The wrapper also refuses what would get around it: asking another app (`open`, Apple Events, Rex, Orca, Docker),
and writing to Homebrew, `/Applications` or the zsh completion cache.

Test: `agent-sandbox sh tests/agent-sandbox.sh`.

## What it does not stop

- The wrapper guards against accidents and casual snooping, not a determined attacker.
- `~/workspaces` is writable, and it holds things that later run unsandboxed: the chezmoi source and git hooks.
- Claude Code can read, change, delete and send anything this user can, apart from what macOS itself refuses.
  A task that reads mail or web pages can be talked into it by what it reads.

## Claude Code

`~/.claude/settings.json` also holds hooks written by other tools, so this repo does not manage it. In it:

```json
{
  "sandbox": { "enabled": false },
  "permissions": {
    "defaultMode": "auto",
    "deny": ["Read(<vault>/Personal/**)", "Read(~/workspaces/<private repo or copy>/**)"]
  }
}
```

`<vault>` is `~/Library/Mobile Documents/iCloud~md~obsidian/Documents/Obsidian`. The deny rules never prompt; they
stop Claude's file tools, not every shell command. Project tasks have no bypass mode, so `auto` is the most open
they get: its reviewer can still refuse a risky step. Orca has its own switch: Settings → Agents → Agent
permissions.

To have the sandbox again, start from the block this file held before 2026-12-28 (`git log -p` this file).
