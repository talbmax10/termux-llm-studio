#!/data/data/com.termux/files/usr/bin/bash
# build_repack_cache.sh — one-time repack-cache build for the pager engine.
#
# The MoE pager does not read experts from the .gguf directly: it reads
# them from a repacked cache built once per model file. This script runs
# the documented one-token bench that writes it
# (smolmaxxing docs/phone.md at eb88dd2):
#   GGML_REPACK_CACHE=$PWD/cache/q36f ./bin/llama-bench \
#       -m q36-q2-full.gguf -t 2 -C 0xC0 --cpu-strict 1 -p 0 -n 1 -r 1
#
# The cache is ~12 GB for the 35B phone file, so the pager workflow
# needs ~25 GB free in total (12.3 GB model + ~12 GB cache).
# Usage: bash build_repack_cache.sh [path/to/model.gguf]
set -e

STUDIO_DIR="$HOME/.termux-llm-studio"
MODELS_DIR="$HOME/llm-models"
PAGER_BIN_DIR="$STUDIO_DIR/pager-engine/llama.cpp/build-termux/bin"
MODEL="${1:-$MODELS_DIR/q36-q2-full.gguf}"
CACHE_DIR="${PAGER_CACHE_DIR:-$STUDIO_DIR/cache/q36f}"
# CPU affinity mask for the 2 fastest cores (docs value; S25 Ultra: the
# two prime cores are 6 and 7, i.e. 0xC0). Override with PAGER_AFFINITY.
AFFINITY="${PAGER_AFFINITY:-0xC0}"

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

if [ ! -x "$PAGER_BIN_DIR/llama-bench" ]; then
    echo -e "${RED}[!] Pager engine not built yet.${NC}"
    echo -e "    Run first: bash ${YELLOW}$STUDIO_DIR/scripts/build_pager_engine.sh${NC}"
    exit 1
fi
if [ ! -f "$MODEL" ]; then
    echo -e "${RED}[!] Model not found: $MODEL${NC}"
    echo -e "    Run first: ${YELLOW}llmctl download${NC} (option 5, the phone file)."
    exit 1
fi

mkdir -p "$CACHE_DIR"

# The cache is ~12 GB: need it plus 1 GB of headroom.
FREE_KB=$(df -k "$CACHE_DIR" | awk 'NR==2 {print $4}')
FREE_BYTES=$((FREE_KB * 1024))
if [ "$FREE_BYTES" -lt $((13 * 1073741824)) ]; then
    echo -e "${RED}[!] Not enough free space for the repack cache.${NC}"
    echo -e "    Need ~13 GB, have $((FREE_BYTES / 1073741824)) GB free."
    echo -e "    Free some storage and try again."
    exit 1
fi

echo -e "${BLUE}[*] Writing the repack cache (one-token bench; takes several minutes)...${NC}"
echo -e "    Model: ${MODEL}"
echo -e "    Cache: ${CACHE_DIR}"
cd "$PAGER_BIN_DIR"
LD_LIBRARY_PATH="$PAGER_BIN_DIR" GGML_REPACK_CACHE="$CACHE_DIR" \
    ./llama-bench -m "$MODEL" -t 2 -C "$AFFINITY" --cpu-strict 1 -p 0 -n 1 -r 1

# The completion marker is a *.ok file either inside the cache dir or
# next to it (q36f.<bytes>.ok), depending on the llama.cpp version.
if ls "$CACHE_DIR"/*.ok >/dev/null 2>&1 || ls "$(dirname "$CACHE_DIR")"/*.ok >/dev/null 2>&1; then
    echo -e "${GREEN}[✓] Repack cache ready in ${CACHE_DIR}${NC}"
    echo -e "    Switch with: ${YELLOW}llmctl engine pager${NC} then ${YELLOW}llmctl start${NC}"
else
    echo -e "${RED}[!] No .ok marker found near ${CACHE_DIR} — the cache may be incomplete. Check the output above.${NC}"
    exit 1
fi
