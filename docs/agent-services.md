# Agent services

Installed 2026-12-21, software only: no keys, no models, no data from the old Mac, nothing starts at login, no agent uses them yet. Each one speaks a standard HTTP API, so it can be swapped without touching the others.

| Service | What | Installed by | Start it | Address |
| --- | --- | --- | --- | --- |
| [Hindsight](https://github.com/hindsightai/hindsight) | Agent memory | `home/run_onchange_after_hindsight.sh.tmpl` (uv, Python 3.13) | below | `127.0.0.1:8888` |
| [oMLX](https://github.com/jundot/omlx) | Runs models on this Mac, OpenAI-style API | Brewfile | `brew services start jundot/omlx/omlx` | `127.0.0.1:8000` |
| [Magpie](https://usemagpie.ai) | Gateway that picks a model for each agent | Brewfile | `magpie daemon install` | `127.0.0.1:3425` |

- **Hindsight** listens on every network interface unless told otherwise, so always pass `--host 127.0.0.1`. This starts it with local search models (about 800 MB, downloaded on first start) and no LLM:

  ```bash
  HINDSIGHT_API_LLM_PROVIDER=none HINDSIGHT_API_EMBEDDINGS_PROVIDER=onnx HINDSIGHT_API_RERANKER_PROVIDER=onnx hindsight-api --host 127.0.0.1
  ```

  Saving memories properly needs an LLM: set `HINDSIGHT_API_LLM_PROVIDER`, `_BASE_URL`, `_MODEL` and `_API_KEY`. Python is pinned to 3.13 because onnxruntime has no 3.15 build yet.
- **oMLX** is the Homebrew build, without the optional custom kernels: those need full Xcode, and some large models (Qwen3.5 and later, GLM-5.2) are much slower without them.
- **Magpie** here is the command-line version, as on the old Mac. Run only one gateway: do not also start its desktop app.

## Local model test (2026-12-22, Mac mini M4, 32 GB)

Model `mlx-community/Swift-Qwen4-35B-A3B-oQ4e-mtp` (UkisAI's fine-tune of Qwen4-35B-A3B, 35 GB on disk), in oMLX with
`trust_remote_code`, `qwen4_ple_ssd_offload` (n-gram table on SSD) and `moe_expert_offload_enabled`. The rest of each
layer's experts are read from SSD when needed. One run each, temperature 0:

| Experts kept in memory | Model weights (oMLX) | Process, idle | Peak, 4k-token prompt | Speed | First token, 4k prompt |
| --- | --- | --- | --- | --- | --- |
| 12.5% | 5.6 GB | 6.8 GB | 11 GB | 8 to 10 tok/s | 21 s |
| 25% (default) | 7.8 GB | 9.0 GB | 13 GB | 10 to 12 tok/s | 23 s |
| 40% | 10.3 GB | 11 GB | 16 GB | 11 to 14 tok/s | 21 s |

- bge-m3 (`bge-m3-mlx-fp16`) in the same server adds about 1.1 GB; 10 embeddings took 2.3 s. No swap in any run.
- The peak is the prompt being processed; it drops back afterwards. Longer prompts need more.
