# Agent sandbox

Agents may use `~/workspaces`, the Obsidian vault without `Personal/`, and their own tool folders. The rest of
the home folder and other disks under `/Volumes` are closed. The internet is not the target here.

| Agent | What enforces it |
|---|---|
| Pi, Codex, or any command line agent without a good enough sandbox | `agent-sandbox <command>` (`home/dot_local/bin/executable_agent-sandbox`, macOS `sandbox-exec`) |
| Claude Code, in the desktop app, Orca or a terminal | its own sandbox, in `~/.claude/settings.json` (below) |

`~/.local/bin/pi` and `~/.local/bin/codex` are small shims around the first one, so every command line launcher
gets it. A new agent gets a shim of its own, which names its folder in `AGENT_HOME`. Any other folder: add one
line to the list in `agent-sandbox`. The Codex shim turns Codex's own sandbox off: it could read the whole disk,
and it cannot run inside this one.

The wrapper also refuses what would get around it: asking another app (`open`, Apple Events, Rex, Orca, Docker),
and writing to Homebrew, `/Applications` or the zsh completion cache.

Test: `agent-sandbox sh tests/agent-sandbox.sh`. For Claude Code, ask it to run `sh tests/agent-sandbox.sh`.

## What it does not stop

- It guards against accidents and casual snooping, not a determined attacker.
- `~/workspaces` is writable, and it holds things that later run unsandboxed: the chezmoi source and git hooks.
  Read `chezmoi diff` before `chezmoi apply`.
- Claude Code's hooks and local MCP servers run outside its sandbox.
- The ChatGPT desktop app runs its own Codex, which the shim does not reach.
- Claude Code treats its start folder as open. The `claude` function in `dot_zshrc` starts it in `~/workspaces`
  when you are in the home folder. In the desktop app, do not pick the home folder.

## Claude Code

Sandboxed Claude Code cannot run `brew install` or `chezmoi apply`: run those yourself.

`~/.claude/settings.json` also holds hooks written by other tools, so this repo does not manage it. Merge in
(`<home>` is your home folder; `<vault>` is `~/Library/Mobile Documents/iCloud~md~obsidian/Documents/Obsidian`):

```json
{
  "sandbox": {
    "enabled": true,
    "failIfUnavailable": true,
    "allowUnsandboxedCommands": false,
    "enableWeakerNetworkIsolation": true,
    "filesystem": {
      "allowRead": ["~/.local", "~/.npm", "~/.cache", "~/Library/Caches", "~/Library/Keychains", "~/.agents",
                    "~/.orca", "~/.hindsight", "~/.ssh/config", "~/.ssh/known_hosts", "~/.config/git",
                    "~/.config/gh", "~/.config/gws", "~/.config/gws-standup", "~/.config/op",
                    "~/Library/Group Containers/2BUA8C4S2C.com.1password"],
      "allowWrite": ["~/.npm", "~/.cache", "~/Library/Caches"],
      "denyRead": ["<vault>/Personal", "~/workspaces/<private repo or copy>"],
      "denyWrite": ["<vault>/Personal", "~/workspaces/<private repo or copy>", "~/.cache/zsh"]
    },
    "network": {
      "allowLocalBinding": true,
      "allowUnixSockets": ["~/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock",
                           "~/Library/Group Containers/2BUA8C4S2C.com.1password/t/s.sock"],
      "allowMachLookup": ["2BUA8C4S2C.com.1password.*", "com.1password.*"],
      "allowedDomains": ["github.com", "*.github.com", "*.githubusercontent.com", "registry.npmjs.org",
                         "pypi.org", "files.pythonhosted.org", "*.googleapis.com", "*.google.com"]
    }
  },
  "permissions": {
    "blockReadsOutsideWorkingDirectories": true,
    "additionalDirectories": ["<home>/workspaces", "<home>/Library/Mobile Documents/iCloud~md~obsidian/Documents/Obsidian"],
    "deny": ["Read(<vault>/Personal/**)", "Read(~/workspaces/<private repo or copy>/**)"]
  }
}
```

A host outside `allowedDomains` is decided by the permission mode: asked about, or refused in a headless run.
`enableWeakerNetworkIsolation` is there for `gh`: without it, Go programs cannot check TLS certificates.
