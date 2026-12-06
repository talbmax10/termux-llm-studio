# Changelog

🌐 [العربية](CHANGELOG.ar.md) | English

## Unreleased — pre-publish fixes (2026-12-06)

### Added — optional MoE pager engine (smolmaxxing, experimental)
- New opt-in pager engine, pinned to the author's own S25 Ultra setup:
  `llama.cpp` v0.8.0 (commit `8642541`) + patch
  `llama.cpp-v0.8.0-tvbox.patch` from `hyperionaidev/smolmaxxing`
  commit `eb88dd2` (MIT). The patch was verified to apply cleanly to
  v0.8.0 (35 files, 4400 insertions), and the pager knob set was
  confirmed present in the author's built `libggml-cpu.so` /
  `libllama.so` on his phone (the earlier "not found" was a false
  negative — the check grepped the ~6 KB launcher, not the libraries).
- `scripts/build_pager_engine.sh`: builds the patched engine natively
  in Termux (shared libs, `build-termux` layout) into
  `~/.termux-llm-studio/pager-engine/`, self-checks that the built
  libraries contain `GGML_MOE_PAGER`, and never touches the stock build.
- `scripts/build_repack_cache.sh`: builds the one-time ~12 GB repack
  cache from the documented one-token bench, with a free-space check
  and a `.ok`-marker verification.
- `scripts/download_model.sh` option 5: the experts-last phone file
  `q36-q2-full.gguf` (12,348,766,912 bytes) from
  `hyperionaidev/Qwen3.6-35B-A3B-phone-GGUF` — pager-only, with an
  exact-size check; custom URL moved to option 6.
- `llmctl engine [stock|pager]`: switches engines (stock stays the
  default); `llmctl update-pager` rebuilds the pager engine;
  `llmctl ctx` sets the context of the currently active engine
  (pager default 1024, the documented value). Pager start applies the
  documented env values (`POOL=80`, `BIAS=0.005`, `PREFETCH_K=8`,
  `PREFETCH_AHEAD=2`, `READERS=8`) and flags, refuses to start without
  the repack cache, and warns when the model is not the phone file.
- `configs/presets.json`: new `pager_12gb_moe` profile with the same
  documented values; `install.sh pager` builds both engines.
- `README.ar.md`: full Arabic translation of the README, with a
  language switcher at the top of both files (English ↔ العربية).
- `docs/BENCHMARKS.ar.md`: full Arabic translation of the benchmarks,
  including the S25 Ultra table; the same table is now also inline in
  `README.ar.md` under "اختبارات الأداء".
- `docs/CLIENTS.ar.md`: full Arabic translation of the client guide.
- `CHANGELOG.ar.md`: full Arabic translation of this changelog.
- `docs/BENCHMARKS.md`: full pager section with upstream-reported
  numbers (OnePlus Nord CE 2: 4.9 tok/s exact, 5.7 at bias 0.005).
  Pager speed on the S25 Ultra with this installer is not yet measured.
- The pager build itself is not build-tested here (no Android NDK on
  the review machine) — the author's phone is the test device.

### Fixed — model download links (verified against Hugging Face)
- Qwen3.6-35B-A3B: the old filename `Qwen3.6-35B-A3B-Q2_K.gguf` does not
  exist (404). Now downloads `Qwen3.6-35B-A3B-UD-Q2_K_XL.gguf`
  (12,290,628,576 bytes) from `unsloth/Qwen3.6-35B-A3B-GGUF`.
- Gemma: `bartowski/gemma-4-9b-it-GGUF` does not exist. Now downloads
  `google_gemma-4-E4B-it-Q4_K_M.gguf` (~5.4 GB) from
  `bartowski/google_gemma-4-E4B-it-GGUF` (Gemma-4-9B-it, E4B).

### Fixed — MoE "pager" claim (was false for the stock build)
- Removed the fake `GGML_MOE_PAGER` / `GGML_MOE_BIAS` / `GGML_MOE_OVERLAP`
  env vars from `scripts/optimize_ram.sh` and `configs/presets.json`.
  They only exist in the experimental smolmaxxing fork and are silently
  ignored by the stock `llama.cpp` engine this project builds.
- `llmctl start` now uses the real stock levers for MoE models instead:
  `-ctk q8_0 -ctv q8_0` (halves KV-cache RAM at large context).
- `README.md`, `docs/CLIENTS.md`, and `docs/BENCHMARKS.md` no longer
  claim a pager; the optional patched-build route is documented honestly
  in `docs/BENCHMARKS.md` with its requirements (patched engine +
  experts-last GGUF + repack cache).

### Fixed — small reliability issues found in the same review
- `llmctl`: the printed API key is now actually enforced — the server
  starts with `--api-key sk-local-termux`.
- `llmctl ctx`: rejects non-numeric values and anything outside
  1024–262144 instead of saving it blindly.
- `llmctl logs`: prints a clear message when no log file exists yet
  instead of failing.
- `download_model.sh`: checks free disk space before downloading, skips
  re-download when the file is already complete, verifies the downloaded
  size, and validates custom URLs (must be http(s) and end in `.gguf`).

### Added
- `.gitignore` (build dir, downloaded `*.gguf`, local cache) and this
  changelog.
