<div align="center">

# 📱 Termux LLM Studio

**Turn your Android smartphone into a high-performance, offline AI inference server & autonomous agent hub.**

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE) [![Lint](https://github.com/talbmax10/termux-llm-studio/actions/workflows/lint.yml/badge.svg)](https://github.com/talbmax10/termux-llm-studio/actions/workflows/lint.yml)
[![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20Termux-3DDC84?logo=android&logoColor=white)](https://termux.dev)
[![Engine](https://img.shields.io/badge/Engine-llama.cpp-orange)](https://github.com/ggml-org/llama.cpp)
[![API](https://img.shields.io/badge/API-OpenAI%20Compatible-black)](#ecosystem--supported-clients)

*One-line compilation of `llama.cpp` with ARM64 optimizations, tuned settings for running 35B MoE models on 12GB RAM phones, interactive model downloading, and plug-and-play bridges for RikkaHub, Hermes Agent, and Droid Agent.*

🌐 [العربية](README.ar.md) | English

[Quick Start](#-quick-start) • [Features](#-key-features) • [Supported Clients](#-ecosystem--supported-clients) • [CLI Reference](#-cli-reference) • [Benchmarks](docs/BENCHMARKS.md)

</div>

---


![Termux LLM Studio demo](assets/demo.gif)

*Illustrative simulation of the on-device flow. Measured numbers below; raw server log in [docs/BENCHMARKS.md](docs/BENCHMARKS.md).*

## 📊 Measured on a real phone

Galaxy S25 Ultra, Qwen3.6-35B-A3B (`q36-q2-full.gguf`, experts-last phone file),
llama-server with the MoE pager engine, 2 threads, warm cache, 128 generated tokens:

| Context | Decode | TTFT | Prompt eval |
|---|---|---|---|
| 262,144 (256K) | **20.74 tok/s** | 1.13 s | 19.57 tok/s |

![Raw llama-server log on Galaxy S25 Ultra](assets/benchmark-s25-ultra.png)

*Raw `llama-server` log from the author's S25 Ultra (2026-12-27): `eval time = 6124.27 ms / 128 tokens (48.22 ms per token, 20.74 tokens per second)`. Cold-cache warmup run measured 14.17 tok/s; the table is the warm run. Measured on the author's live setup — the one-line installer builds the same pinned engines but has not yet been re-measured end-to-end.*

## ✨ Key Features

* **⚡ One-Line Native Build:** Automatically installs dependencies and compiles `llama.cpp` (`llama-server` & `llama-cli`) tuned for Android ARM64 (`NEON`, `OpenMP`).
* **🧠 Big MoE Models on 12 GB:** Run Mixture-of-Experts models like **Qwen3.6-35B-A3B** with 64K context on 12 GB RAM phones via `mmap` + `q8_0` KV cache and tuned batch settings. Stock `llama.cpp` has no expert pager — see [docs/BENCHMARKS.md](docs/BENCHMARKS.md) for the honest note and the optional patched-build route.
* **🔀 Optional MoE Pager Engine (experimental):** An opt-in second engine built from the [smolmaxxing](https://github.com/hyperionaidev/smolmaxxing) fork (pinned commit `eb88dd2`, `llama.cpp` v0.8.0 + patch) that pages MoE experts from flash with a repack cache. Install with `bash install.sh pager`, then `llmctl engine pager`. The stock engine stays the default.
* **📦 Smart Model Downloader:** Built-in hardware advisor inspects your device's RAM and fetches curated GGUF models directly from Hugging Face.
* **🔌 Universal OpenAI API:** Exposes `http://127.0.0.1:8080/v1` in the background so native Android apps and CLI coding agents share a single local brain.
* **🛠️ Clean CLI (`llmctl`):** Manage server lifecycle, monitor live `VmRSS` memory usage, switch models, and adjust context windows effortlessly.

---

## 🚀 Quick Start

Open **Termux** on your Android device and run:

```bash
curl -sSL https://raw.githubusercontent.com/talbmax10/termux-llm-studio/main/install.sh | bash
```

**Prefer to inspect before running?** Manual install:

```bash
pkg install git
git clone https://github.com/talbmax10/termux-llm-studio.git
cd termux-llm-studio
less install.sh        # read it first
bash install.sh        # or: bash install.sh pager
```

Once installed, download a model and launch the server:

```bash
# 1. Choose & download a GGUF model
llmctl download

# 2. Start the local API server in the background
llmctl start

# 3. Get connection details for your apps & agents
llmctl connect
```

**MoE pager mode (experimental, optional):** the stock engine above is
the default. To run the 35B model through the expert pager instead —
the setup the author uses on a Galaxy S25 Ultra — install with the
`pager` argument, then download the phone file, build the repack cache
once, and switch engines:

```bash
curl -sSL https://raw.githubusercontent.com/talbmax10/termux-llm-studio/main/install.sh | bash -s pager

llmctl download          # option 5: Qwen3.6-35B-A3B phone file (experts-last, ~12.3 GB)
bash ~/.termux-llm-studio/scripts/build_repack_cache.sh   # one-time, ~12 GB cache
llmctl engine pager      # switch (stock stays available with: llmctl engine stock)
llmctl start
```

Pager mode needs ~25 GB free in total (12.3 GB model + ~12 GB cache),
an ARMv8.2+dotprod phone, and a long build (30–60 minutes). Its numbers
are upstream-reported, not yet re-measured with this installer — see
[docs/BENCHMARKS.md](docs/BENCHMARKS.md).

---

## 🌐 Ecosystem & Supported Clients

`termux-llm-studio` acts as the local inference backend for the entire mobile AI ecosystem:

| Category | App / Agent | Integration Method |
| :--- | :--- | :--- |
| **Android Chat UI** | **[RikkaHub](https://github.com/rikkahub)** / **ChatterUI** / **Layla** | Add Custom OpenAI Provider -> `http://127.0.0.1:8080/v1` |
| **Standalone App** | **PocketPal AI** | Great zero-Termux option for <4B models; use **Termux LLM Studio** when you need 35B MoE models, 64K+ context, or agent tool-use. |
| **Autonomous Agents** | **Hermes Agent** / **OpenClaw** / **OpenCode** | Use `configs/hermes_bridge.yaml` or set `OPENAI_API_BASE=http://127.0.0.1:8080/v1` |
| **UI Automation** | **Droid Agent** / **Mobile-Agent** | Point the agent's LLM endpoint to `http://127.0.0.1:8080/v1` for 100% offline phone control |

👉 See the full setup walkthrough in **[docs/CLIENTS.md](docs/CLIENTS.md)**.

---

## 💻 CLI Reference

| Command | Description |
| :--- | :--- |
| `llmctl start` | Start `llama-server` in the background with auto-tuned RAM flags |
| `llmctl stop` | Gracefully stop the running inference server |
| `llmctl restart` | Restart the server to apply new model or context settings |
| `llmctl status` | View server state, active model, and real-time `VmRSS` RAM footprint |
| `llmctl download` | Interactive Hugging Face GGUF model downloader |
| `llmctl model` | Switch between downloaded `.gguf` models |
| `llmctl ctx 65536` | Set context window size (`16384`, `32768`, `65536`, `131072`) |
| `llmctl engine [stock\|pager]` | Switch engine (pager = experimental smolmaxxing build) |
| `llmctl update-pager` | Build/rebuild the experimental pager engine |
| `llmctl connect` | Display ready-to-copy URLs and configs for RikkaHub, Hermes, and Droid Agent |
| `llmctl logs` | Tail live server output and token generation speeds |
| `llmctl update` | Pull and recompile the latest `llama.cpp` release |

---

## 📁 Repository Structure

```text
termux-llm-studio/
├── install.sh              # One-line automated installer
├── CHANGELOG.md            # Fix history
├── CHANGELOG.ar.md         # Arabic translation of the changelog
├── .gitignore              # Build output, downloaded models, local state
├── README.ar.md            # Arabic translation of this README
├── bin/
│   └── llmctl              # Main CLI control utility
├── scripts/
│   ├── build_engine.sh     # ARM64 CMake/Ninja builder for llama.cpp
│   ├── build_pager_engine.sh  # Optional smolmaxxing pager engine (eb88dd2)
│   ├── build_repack_cache.sh  # One-time repack cache for the pager engine
│   ├── download_model.sh   # Curated GGUF downloader with RAM check
│   └── optimize_ram.sh     # Thread & KV-cache tuning
├── configs/
│   ├── presets.json        # Device RAM presets (6GB / 8GB / 12GB+)
│   └── hermes_bridge.yaml  # Plug-and-play Hermes Agent config
└── docs/
    ├── CLIENTS.md          # Integration guide for apps & agents
    ├── CLIENTS.ar.md       # Arabic translation of the client guide
    ├── BENCHMARKS.md       # Real-world Snapdragon benchmark metrics
    └── BENCHMARKS.ar.md    # Arabic translation of the benchmarks
```

---

## 🤝 Contributing

Contributions, benchmark submissions from different Snapdragon/Dimensity devices, and new agent bridge templates are welcome! Feel free to open an issue or submit a Pull Request.

## 📄 License

Released under the [MIT License](LICENSE).
