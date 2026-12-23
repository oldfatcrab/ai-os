# Handoff

Where the setup stands on 2026-12-23, for whoever continues it. Delete this file once its list is done.
Private details are in `ai-os-private/HANDOFF.md`.

## Done

The Mac itself: shell, prompt, window manager and bar, Chinese input, Neovim, Rex, apps and tools. [README](README.md) links the doc for each part; [docs/manual-steps.md](docs/manual-steps.md) logs every install and what is still done by hand.

## Next

1. **AI part.**
   - Done: shared `AGENTS.md` and skills for all agents, in `ai-os-private/agents`.
   - oMLX runs two local models from login on: Qwen4 (text) and bge-m3 (embeddings). Pi uses Qwen4, Hindsight uses bge-m3.
   - Hindsight (memory) starts at login; Claude Code, Codex and Pi read and store general knowledge there, in the `ai-os` folder only ([docs/agent-services.md](docs/agent-services.md)).
   - Orca starts the bots (`ai-os-private/bots`).
   - Main rule: every part (model, agent, memory, skills, knowledge) can be swapped by changing one adapter or one line of config, with no feature that only one vendor has. Keep it simple.
2. **Private services**: see the private handoff.
3. **Wi-Fi name in the bar**: the code is in, but not tested with a real name. Click the Wi-Fi icon, then "Allow Location Access to show the network name".

## Good to know

- **AI quota** in the bar is gray after OmniWM restarts until the next good reading. After any change to its `provider.py`, or the VPN one, OmniWM asks for approval again, and the new hash goes into `private_settings.luau.tmpl` ([docs/window-manager.md](docs/window-manager.md)).
- **Rex quick terminal** (CAC+`) needs Rex open with Remote Control on.
- **Colors** only come from `themes/bicerin.toml`. Homebrew first for every install.
