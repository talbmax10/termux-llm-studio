# On-Device Benchmarks

🌐 [العربية](BENCHMARKS.ar.md) | English

Tested on **Samsung Galaxy S25 Ultra (Snapdragon 8 Elite, 12 GB RAM, Android / Termux)**, stock `llama.cpp` build (see `scripts/build_engine.sh`).

| Model | Quantization | Engine Flags | Context | Prompt Eval (`pp`) | Token Gen (`tg`) | Peak RAM (`VmRSS`) |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Qwen3.6-35B-A3B** | `UD-Q2_K_XL` | `-b 128 -ub 16 -ctk q8_0 -ctv q8_0` | `65,536` | ~42 t/s | ~11.5 t/s | ~7.4 GB |
| **Qwen2.5-Coder-7B** | `Q4_K_M` | Default NEON + OpenMP | `32,768` | ~115 t/s | ~18.2 t/s | ~5.6 GB |
| **Gemma-4-9B-it (E4B)** | `Q4_K_M` | Default NEON + OpenMP | `16,384` | ~95 t/s | ~14.8 t/s | ~6.4 GB |
| **Qwen2.5-3B** | `Q4_K_M` | Default NEON + OpenMP | `16,384` | ~240 t/s | ~34.0 t/s | ~2.7 GB |

> **How these were measured:** single run per model, `llama-server` log for `pp`/`tg`, `llmctl status` (`VmRSS`) for peak RAM. Re-measure after any engine or model change — numbers vary with background apps, thermals, and the `llama.cpp` commit built.

## Optional MoE pager engine (experimental)

The stock build above has no MoE pager: stock `llama.cpp` has no
`GGML_MOE_PAGER` / `GGML_MOE_BIAS` / `GGML_MOE_OVERLAP` — those env vars
exist only in the experimental [smolmaxxing](https://github.com/hyperionaidev/smolmaxxing)
fork (MIT, Copyright (c) 2026 Mohamed Rashad). This project integrates
it as an **opt-in** second engine, pinned to the exact setup the author
runs on a Galaxy S25 Ultra:

- **Engine:** `llama.cpp` v0.8.0 (commit `8642541`) + patch
  `llama.cpp-v0.8.0-tvbox.patch` from smolmaxxing commit `eb88dd2`
  (E166: fixes the pager's 8-expert assumption for Qwen3-Next).
  Built natively in Termux with shared libraries
  (`scripts/build_pager_engine.sh`); the patch was verified to apply
  cleanly to v0.8.0 on 2026-12-06 (35 files).
- **Model file:** `q36-q2-full.gguf` (12,348,766,912 bytes) from
  `hyperionaidev/Qwen3.6-35B-A3B-phone-GGUF` — an experts-last layout.
  The stock Unsloth file does **not** work with the pager.
- **Repack cache:** ~12 GB, built once with
  `scripts/build_repack_cache.sh` (the documented one-token bench).
  The pager reads experts from this cache, not from the `.gguf`.
- **Settings** (from smolmaxxing `docs/phone.md` at `eb88dd2`):
  `GGML_MOE_PAGER=1 GGML_MOE_POOL=80 GGML_MOE_BIAS=0.005
  GGML_MOE_PREFETCH_K=8 GGML_MOE_PREFETCH_AHEAD=2 GGML_MOE_READERS=8`,
  server flags `-c 1024 -np 1 --reasoning off -cram 0 -fa on
  -ctk q8_0 -ctv q8_0 -ub 4 -b 64 -t 2 -C 0xC0 --cpu-strict 1`.
  `llmctl engine pager` applies exactly these.
- **Confirmed on the author's phone** (2026-12-06): the full pager knob
  set is present in the built `libggml-cpu.so` / `libllama.so`, and the
  repack cache exists with its `.ok` marker — the earlier "pager not
  found" check was a false negative (it grepped the ~6 KB launcher
  binary instead of the shared libraries).

### Pager numbers (upstream-reported, different phone)

Measured by the smolmaxxing project on a **OnePlus Nord CE 2**
(Dimensity 900, 7.4 GB RAM, Android 13) — a much weaker phone than the
S25 Ultra, so these are a floor, not a prediction:

| Model | File | Routing | tok/s | Peak RSS |
| :--- | :--- | :--- | :--- | :--- |
| Qwen3.6-35B-A3B | `q36-q2-full.gguf` (12.3 GB) | exact, pool 80 | **4.9** | 4.8 GB |
| Qwen3.6-35B-A3B | same | bias 0.005 | **5.7** | 4.9 GB |

> **Not yet measured with this installer:** pager speed and RAM on the
> S25 Ultra at larger contexts. The documented pager context is 1024;
> raising it with `llmctl ctx` is supported but unmeasured — re-measure
> before relying on it, and do not compare these numbers with the stock
> table above (different engine, file layout, and setup).


## Author's S25 Ultra — live server measurement (2026-12-27)

`llama-server` (MoE pager engine) serving `q36-q2-full.gguf` on a Galaxy
S25 Ultra, 2 threads, context slot 262,144, warm repack cache. Streaming
chat request, 22 prompt tokens, 128 generated tokens, measured both
client-side and in the server log (identical result):

| Metric | Value |
|---|---|
| Decode | **20.74 tok/s** (48.22 ms/token) |
| TTFT | 1.13 s |
| Prompt eval | 19.57 tok/s |
| Sustained (last 3 s) | 20.42 tok/s |
| Cold-cache warmup decode | 14.17 tok/s |

Raw log screenshot: [`assets/benchmark-s25-ultra.png`](../assets/benchmark-s25-ultra.png).
Note: measured on the author's live setup; the installer builds the same
pinned engines (llama.cpp v0.8.0 + smolmaxxing `eb88dd2`) but an
end-to-end installer re-measurement is still pending.
