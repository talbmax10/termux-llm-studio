#!/data/data/com.termux/files/usr/bin/bash

# Memory & thread tuning for Android Termux (stock llama.cpp build).
#
# NOTE: stock llama.cpp has NO MoE expert pager. Env vars such as
# GGML_MOE_PAGER / GGML_MOE_BIAS / GGML_MOE_OVERLAP / GGML_MOE_POOL only
# exist in the experimental smolmaxxing fork
# (github.com/hyperionaidev/smolmaxxing) and are silently ignored by the
# stock engine this project builds. Do NOT re-add them here.
#
# What actually keeps a large MoE model alive on a 12 GB phone with the
# stock build:
#   * mmap (llama.cpp default): model weights stay on flash and are paged
#     in by the OS instead of being fully copied into RAM.
#   * q8_0 KV cache (-ctk q8_0 -ctv q8_0, added by llmctl for MoE models):
#     halves the KV memory at large context windows vs f16.
#   * Small micro-batch (-ub 16): limits how many experts one batch pins.
# The optional pager route is documented in docs/BENCHMARKS.md — it needs
# the patched engine AND an experts-last GGUF, it is not this script.

TOTAL_RAM_MB=$(free -m | awk '/^Mem:/{print $2}')

export OMP_NUM_THREADS=$(nproc)

if [ "$TOTAL_RAM_MB" -le 14000 ]; then
    echo "[*] Low-RAM device detected (${TOTAL_RAM_MB} MB): keeping batch sizes small, KV cache q8_0."
fi
