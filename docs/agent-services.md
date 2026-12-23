# Agent services

Installed 2026-12-21. Hindsight holds 10 memories chosen from the old Mac; Claude Code, Codex and Pi use Hindsight, in the `ai-os` folder only. oMLX (two models loaded) and Hindsight start at login. Each one speaks a standard HTTP API, so it can be swapped without touching the others.

| Service | What | Installed by | Start it | Address |
| --- | --- | --- | --- | --- |
| [Hindsight](https://github.com/hindsightai/hindsight) | Agent memory | `home/run_onchange_after_hindsight.sh.tmpl` (uv, Python 3.13), then `hindsight/setup.sh` | at login | `127.0.0.1:8888` |
| [oMLX](https://github.com/jundot/omlx) | Runs models on this Mac, OpenAI-style API | `home/run_onchange_after_omlx-app.sh.tmpl` | at login (`oMLX.app`) | `127.0.0.1:8000` |

- **Hindsight** starts at login. Settings are in `hindsight/server.env`; after a change, run `hindsight/setup.sh` again. It adds oMLX's API key and writes `~/.hindsight/server/.env`. The log is `~/Library/Logs/com.golsonxie.hindsight.log`. To stop it: `launchctl bootout gui/$UID/com.golsonxie.hindsight`.
  - Embeddings come from bge-m3 in oMLX, so oMLX has to run. Changing that model means rebuilding the index. About 530 MB of memory with its own PostgreSQL.
  - Haiku extracts the memories and Sonnet consolidates them, through this Mac's Claude login, so new conversation text goes to Anthropic. For another vendor change provider and model in `server.env`. The stored memories stay.
  - It keeps general knowledge only (`HINDSIGHT_API_RETAIN_MISSION`). What concerns one project goes into that project's Markdown files.
- **Claude Code and Hindsight**: `npx @vectorize-io/hindsight-coding-agents@0.10.1 install claude-code --server self-hosted --api-url http://127.0.0.1:8888`. It adds three hooks to `~/.claude/settings.json`, an MCP server and two skills; `uninstall claude-code` removes them. Settings: `home/private_dot_hindsight/private_coding-agent.json`.
  - Codex and Pi: the same command with `install codex` or `install pi`, same settings. Codex runs the hooks only after you trust them: start `codex` in this folder and accept.
  - Six Claude Code sessions at once while Qwen4 wrote: all worked, no swap. With Hindsight stopped, Claude Code works as usual, without memory.
- **Pi** (`pi-coding-agent` in the Brewfile) uses Qwen4 in oMLX: `home/private_dot_pi/private_agent/private_models.json`. Its default model is in `~/.pi/agent/settings.json` (`defaultProvider`: `omlx`, `defaultModel`), which Pi rewrites itself, so it is not managed here. A short answer took 33 s, a longer one 2 minutes. For another vendor: `/login`, then `/model`.
- **Settings of the connection**:
  - Add a folder to `optInPaths` to turn memory on there. Anywhere else nothing is read or stored. To turn it off everywhere: `"disabled": true`.
  - The first message of a session gets at most 1,000 tokens of matching memories. A session is saved every 10 messages, or after 10 quiet minutes.
  - `NO_PROXY` is needed: without it, calls to oMLX went through the macOS system proxy and failed with 502.
  - Search always returns something, also for an unrelated question. `min_scores` cuts that off: `{"semantic": 0.6}` is in use, on observations only, set in `private_coding-agent.json` (in a test with made-up memories: about 2 per question, none for unrelated questions). The graph and time searches ignore this limit, so both are off in `server.env`. Test again once there are many real memories: is anything missed without them?
  - Python is pinned to 3.13 because onnxruntime has no 3.15 build yet.
- **oMLX** is the app, not the Homebrew build: only the app has the native kernels, which read a prompt about twice as fast. It brings the `omlx` command too (`~/.omlx/bin`). Models and settings are in `~/.omlx`; requests need the API key from its settings.

## Dictation (set up 2026-12-24)

TypeWhisper (hold a key, speak, release) sends the recording to `Qwen3-ASR-1.7B-8bit` in oMLX over `/v1/audio/transcriptions`. Model: `mlx-community/Qwen3-ASR-1.7B-8bit` in `~/.omlx/models/mlx-community/`, not pinned, so it loads on first use. Restart oMLX (or reload models in its admin page) after adding it. Settings in TypeWhisper are by hand: [manual-steps.md](manual-steps.md#still-manual).

Measured with a 10 s clip made by `say`, Chinese with English terms, not a real whisper:

| Case | Time |
| --- | --- |
| first use (loads the model) | 2.5 s |
| loaded, WAV | 1.0 s |
| loaded, M4A upload | 2.1 s (one run) |
| while Qwen4 was writing | 1.1 s |

oMLX used 8 GB before, 10 GB with the speech model, 12 GB at peak with Qwen4 writing, no swap, under the 16 GB ceiling. Without a word list it wrote "Claude Code" as "cloud code"; with the words in the request's `prompt` (TypeWhisper's dictionary) it was right. No live text while speaking: TypeWhisper's realtime mode needs `/v1/realtime` for transcription, which oMLX uses for voice chat.

`mic-lock` keeps the Vibe Key's microphone (`AU05`) the default while it is plugged in ([manual-steps.md](manual-steps.md)).

To swap the model: put another speech model in `~/.omlx/models` and pick it in TypeWhisper. To swap the server or app: anything that speaks `/v1/audio/transcriptions` works; change the base URL.

## Local models (tested 2026-12-22, Mac mini M4, 32 GB)

Text model: `mlx-community/Swift-Qwen4-35B-A3B-oQ4e-mtp`, UkisAI's fine-tune of Qwen4-35B-A3B, 35 GB on disk. On a new Mac:

1. Download it into `~/.omlx/models` (the app can do it, or `uvx --from huggingface_hub hf download <model> --local-dir ~/.omlx/models/<model>`), and `mlx-community/bge-m3-mlx-fp16` for embeddings.
2. In the model's settings turn on: trust remote code, Qwen4 PLE SSD offload, MoE expert offload with **12.5%** resident, thinking, MTP. Context 65536, default model.
   For bge-m3: type embedding, context 8192 (its real limit). Its old settings were chat options that an embedding model ignores.
   **Pin both**: pinned models load when oMLX starts and are never unloaded.
3. In the memory settings: custom ceiling, **16 GB**, for everything the server has loaded. oMLX then reads long prompts in smaller pieces. Scheduler: **1 request at a time** (three chapters sent together: all done in 198 s, with 2 at once 303 s; each expert change means reading from SSD), 16 texts per embedding batch. SSD cache: 20 GB, because "auto" may take half of the free disk.

Experts that are not in memory are read from SSD when needed, so the share kept in memory changes speed, not accuracy. oMLX.app 0.8.8, 6,200-token prompt, one run each, no swap in any of them:

| Setup | Memory, idle | Peak | Reads prompt | Writes |
| --- | --- | --- | --- | --- |
| Homebrew 0.8.7 (no native kernels), 25% | 9.4 GB | 14 GB (8,400 tokens) | 156 tok/s | 9 tok/s |
| 40% | 11 GB | 15 GB | 339 tok/s | 13 tok/s |
| 25% | 9.1 GB | 12 GB | 328 tok/s | 9 tok/s |
| 12.5% | 6.8 GB | 10 GB | 346 tok/s | 8 tok/s |
| 12.5%, 12 GB ceiling, with bge-m3 | 7.1 GB | 11 GB | 343 tok/s | 8 tok/s |
| the same, 25,300-token prompt | 7.7 GB | 11 GB | 335 tok/s | 9 tok/s |

- Both models pinned, 12.5%, one run each, no swap:

  | Setup, 16 GB ceiling | Idle | Peak, 53,000 tokens | Reads 6,200 / 53,000 tokens | Writes |
  | --- | --- | --- | --- | --- |
  | plain | 7.6 GB | 13 GB | 333 / 350 tok/s | 8.8 tok/s |
  | **MTP (used)** | 8.1 GB | 13 GB | 327 / 318 tok/s | 13.5 tok/s |
  | MTP + Neural Engine prefill | 8.8 GB | 16 GB | 330 / 272 tok/s | 14.4 tok/s |

  MTP gave exactly the same text as plain. Neural Engine prefill is off: it was no faster on 6,200 tokens, slower on 53,000, reached the ceiling, and computes part of the prompt in INT8, which changed the text.
- The rest waits in oMLX's queue. Its length is fixed at 32 in the code, then callers get a 503 with Retry-After. The setting counts per model: bge-m3 still answered in 0.02 s (0.3 s at most) while Qwen4 was busy. Give callers a long timeout, an hour for chapters.
- Stress test with 2 requests at once, 18 minutes, embedding calls all the time: a 62,000-token prompt (240 s; 18 s when sent again, from the cache), two of 32,000 at once, six chapters at once, five short ones. Nothing failed except the prompt over 64K, which was refused as it should be. Peak 15 GB, no swap, both models stayed loaded, 8.8 GB afterwards.
- 12 GB is enough for both without MTP: embedding calls during a 53,000-token prompt were all answered within a second.
- A 10 GB ceiling is too low with bge-m3 loaded: the request was aborted. Without bge-m3 even 9 GB works.
- With thinking on, allow at least 20,000 output tokens: an article audit needed 13,200 and was cut off at 12,000.
- The context setting only rejects prompts that are longer; 32K, 64K and 128K gave the same text for the same prompt. Give the model one chapter, not the book: notes on chapter 1 got slightly worse with 53,000 or 111,000 tokens of the book in front of it. Memory held (peak 10 GB, no swap), reading took 3 and 6.6 minutes.
