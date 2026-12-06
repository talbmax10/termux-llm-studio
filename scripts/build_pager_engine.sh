#!/data/data/com.termux/files/usr/bin/bash
# build_pager_engine.sh — build the experimental MoE-pager engine.
#
# This is the OPTIONAL pager engine. The default (stock) engine built by
# build_engine.sh stays untouched; this script builds a second engine
# into ~/.termux-llm-studio/pager-engine/ and llmctl switches to it with
# `llmctl engine pager`.
#
# What it builds (all pinned, nothing "latest"):
#   * llama.cpp v0.8.0 (commit 8642541b255bfb5dc39cd351a178be09013a55d6)
#   * hyperionaidev/smolmaxxing patch at commit eb88dd2 (E166: fixes the
#     pager's 8-expert assumption for Qwen3-Next; MIT, Copyright (c) 2026
#     Mohamed Rashad — see docs/BENCHMARKS.md for attribution)
#   * Native Termux build, shared libraries, same layout as the
#     build-termux directory on the author's Galaxy S25 Ultra
#     (llama-server is a ~6 KB launcher; the engine lives in the
#     libllama/libggml .so files next to it).
#
# Pinned to the exact pair the upstream project documents
# (llama.cpp v0.8.0 + this patch, smolmaxxing docs/tv-box-setup.md step 1).
# Verified 2026-12-06: the patch applies cleanly to llama.cpp v0.8.0
# (git apply --check, 35 files, 4400 insertions).
# The build itself takes a long time on a phone (expect 30-60 minutes)
# and is NOT build-tested on this repo's side — the author's phone is
# the test device. The script self-checks that the built libraries
# actually contain the pager code before reporting success.
set -e

PAGER_DIR="$HOME/.termux-llm-studio/pager-engine"
SRC_DIR="$PAGER_DIR/llama.cpp"
PATCH_URL="https://raw.githubusercontent.com/hyperionaidev/smolmaxxing/eb88dd2/patches/llama.cpp-v0.8.0-tvbox.patch"
PATCH_FILE="$PAGER_DIR/llama.cpp-v0.8.0-tvbox.patch"
LLAMA_TAG="v0.8.0"

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

command -v cmake >/dev/null || { echo -e "${RED}[!] cmake not found. Run install.sh first.${NC}"; exit 1; }
command -v ninja >/dev/null || { echo -e "${RED}[!] ninja not found. Run install.sh first.${NC}"; exit 1; }

echo -e "${BLUE}[*] Fetching llama.cpp ${LLAMA_TAG} (pager-engine source)...${NC}"
if [ -d "$SRC_DIR" ]; then
    cd "$SRC_DIR"
    git fetch -q --tags --depth 1 origin "$LLAMA_TAG" || git fetch -q --tags origin "$LLAMA_TAG"
    git checkout -q "$LLAMA_TAG"
    # Pristine tree: drop any previously applied patch before re-applying.
    git reset -q --hard "$LLAMA_TAG"
    git clean -q -fd
else
    git clone -q --depth 1 --branch "$LLAMA_TAG" https://github.com/ggml-org/llama.cpp.git "$SRC_DIR"
    cd "$SRC_DIR"
fi

echo -e "${BLUE}[*] Fetching the smolmaxxing patch (commit eb88dd2)...${NC}"
curl -fsSL "$PATCH_URL" -o "$PATCH_FILE"
if [ ! -s "$PATCH_FILE" ] || ! head -n 1 "$PATCH_FILE" | grep -q '^diff --git'; then
    echo -e "${RED}[!] Patch download failed or is not a diff. Check the URL and retry.${NC}"
    exit 1
fi

echo -e "${BLUE}[*] Applying the patch...${NC}"
git apply --check "$PATCH_FILE"
git apply "$PATCH_FILE"

echo -e "${BLUE}[*] Configuring CMake (Termux native, shared libs)...${NC}"
NPROC=$(nproc)
cmake -S . -B build-termux -G Ninja \
    -DCMAKE_BUILD_TYPE=Release \
    -DBUILD_SHARED_LIBS=ON \
    -DLLAMA_CURL=OFF \
    -DGGML_OPENMP=OFF \
    -DGGML_NATIVE=OFF \
    -DGGML_CPU_ARM_ARCH=armv8.2-a+dotprod+fp16 \
    -DLLAMA_OPENSSL=OFF \
    -DLLAMA_BUILD_TESTS=OFF

echo -e "${BLUE}[*] Compiling llama-server, llama-bench and llama-cli (${NPROC} threads, this takes a while)...${NC}"
cmake --build build-termux --config Release --target llama-server llama-bench llama-cli -j"$NPROC"

BIN_DIR="$SRC_DIR/build-termux/bin"
# Self-check: the pager code must actually be in the built libraries.
# (The launcher binary is only ~6 KB; the pager lives in libggml-cpu.
# Grepping the launcher alone gives a false "not found" — check the .so.)
if ! grep -a -q 'GGML_MOE_PAGER' "$BIN_DIR"/libggml-cpu.so* 2>/dev/null; then
    echo -e "${RED}[!] Built libraries do not contain GGML_MOE_PAGER — the patch did not take effect. Do not use this build.${NC}"
    exit 1
fi

echo -e "${GREEN}[✓] Pager engine built: ${BIN_DIR}/llama-server${NC}"
echo -e "    Next: download the phone model (llmctl download, option 5),"
echo -e "    build the repack cache (bash ~/.termux-llm-studio/scripts/build_repack_cache.sh),"
echo -e "    then switch with: llmctl engine pager"
