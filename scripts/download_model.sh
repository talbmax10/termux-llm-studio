#!/data/data/com.termux/files/usr/bin/bash
set -e

MODELS_DIR="$HOME/llm-models"
mkdir -p "$MODELS_DIR"

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

TOTAL_RAM_MB=$(free -m | awk '/^Mem:/{print $2}')
echo -e "${BLUE}=====================================================${NC}"
echo -e "${GREEN}   Model Downloader & Hardware Advisor               ${NC}"
echo -e "${BLUE}=====================================================${NC}"
echo -e "Detected Device RAM: ${YELLOW}${TOTAL_RAM_MB} MB${NC}"
echo ""
echo "Select a curated GGUF model to download:"
echo "  1) Qwen3.6-35B-A3B (UD-Q2_K_XL) - Best for 12GB+ RAM Flagships [~12.3 GB]"
echo "  2) Qwen2.5-Coder-7B-Instruct (Q4_K_M) - Fast Coding & Agents (8GB+ RAM) [~4.7 GB]"
echo "  3) Gemma-4-9B-it (E4B, Q4_K_M) - Balanced Reasoning & Arabic (8GB+ RAM) [~5.4 GB]"
echo "  4) Qwen2.5-3B-Instruct (Q4_K_M) - Ultra-Fast Lightweight (6GB+ RAM) [~2.0 GB]"
echo "  5) Qwen3.6-35B-A3B phone (experts-last) - Pager engine ONLY [~12.3 GB]"
echo "  6) Custom HuggingFace GGUF URL"
echo "  0) Cancel"
echo ""
read -rp "Enter choice [1-6]: " CHOICE

# EXPECTED_SIZE = exact file size in bytes when known (verified against
# Hugging Face on 2026-12-06); MIN_SIZE = sanity floor otherwise.
EXPECTED_SIZE=""
MIN_SIZE=1000000000

case "$CHOICE" in
    1)
        FILENAME="Qwen3.6-35B-A3B-UD-Q2_K_XL.gguf"
        URL="https://huggingface.co/unsloth/Qwen3.6-35B-A3B-GGUF/resolve/main/Qwen3.6-35B-A3B-UD-Q2_K_XL.gguf"
        EXPECTED_SIZE=12290628576
        ;;
    2)
        FILENAME="Qwen2.5-Coder-7B-Instruct-Q4_K_M.gguf"
        URL="https://huggingface.co/bartowski/Qwen2.5-Coder-7B-Instruct-GGUF/resolve/main/Qwen2.5-Coder-7B-Instruct-Q4_K_M.gguf"
        MIN_SIZE=4000000000
        ;;
    3)
        FILENAME="google_gemma-4-E4B-it-Q4_K_M.gguf"
        URL="https://huggingface.co/bartowski/google_gemma-4-E4B-it-GGUF/resolve/main/google_gemma-4-E4B-it-Q4_K_M.gguf"
        MIN_SIZE=5000000000
        ;;
    4)
        FILENAME="Qwen2.5-3B-Instruct-Q4_K_M.gguf"
        URL="https://huggingface.co/bartowski/Qwen2.5-3B-Instruct-GGUF/resolve/main/Qwen2.5-3B-Instruct-Q4_K_M.gguf"
        MIN_SIZE=1800000000
        ;;
    5)
        # Experts-last phone file for the pager engine ONLY. The stock
        # engine cannot use it properly (the pager reads experts from a
        # repack cache built from this exact layout). Verified against
        # Hugging Face on 2026-12-06: 12,348,766,912 bytes, the same file
        # the author's S25 Ultra already runs.
        FILENAME="q36-q2-full.gguf"
        URL="https://huggingface.co/hyperionaidev/Qwen3.6-35B-A3B-phone-GGUF/resolve/main/q36-q2-full.gguf"
        EXPECTED_SIZE=12348766912
        ;;
    6)
        read -rp "Paste direct HuggingFace .gguf URL: " URL
        case "$URL" in
            http://*|https://*) ;;
            *) echo -e "${RED}[!] URL must start with http:// or https://${NC}"; exit 1 ;;
        esac
        case "${URL%%\?*}" in
            *.gguf) ;;
            *) echo -e "${RED}[!] URL must point to a .gguf file.${NC}"; exit 1 ;;
        esac
        FILENAME=$(basename "${URL%%\?*}")
        ;;
    0)
        exit 0
        ;;
    *)
        echo "Invalid choice."
        exit 1
        ;;
esac

TARGET="${MODELS_DIR}/${FILENAME}"

if [ "$CHOICE" = "5" ]; then
    echo -e "${YELLOW}[!] Pager-only file: it only works with the pager engine (llmctl engine pager).${NC}"
    echo -e "    It also needs ~12 GB more free space for the repack cache."
fi

NEED_BYTES=${EXPECTED_SIZE:-$MIN_SIZE}

# Skip re-download when the file is already complete.
if [ -f "$TARGET" ]; then
    HAVE_BYTES=$(stat -c%s "$TARGET" 2>/dev/null || echo 0)
    if [ -n "$EXPECTED_SIZE" ] && [ "$HAVE_BYTES" -eq "$EXPECTED_SIZE" ]; then
        echo -e "${GREEN}[✓] Already downloaded: ${TARGET}${NC}"
        exit 0
    fi
    if [ -z "$EXPECTED_SIZE" ] && [ "$HAVE_BYTES" -ge "$MIN_SIZE" ]; then
        echo -e "${GREEN}[✓] Already downloaded: ${TARGET}${NC}"
        exit 0
    fi
    echo -e "${YELLOW}[!] Partial file found (${HAVE_BYTES} bytes). Resuming...${NC}"
fi

# Free-space check: need the full file plus 1 GB of headroom.
FREE_KB=$(df -k "$MODELS_DIR" | awk 'NR==2 {print $4}')
FREE_BYTES=$((FREE_KB * 1024))
if [ "$FREE_BYTES" -lt $((NEED_BYTES + 1073741824)) ]; then
    echo -e "${RED}[!] Not enough free space in ${MODELS_DIR}.${NC}"
    echo -e "    Need ~$(( (NEED_BYTES + 1073741824) / 1073741824 )) GB, have $((FREE_BYTES / 1073741824)) GB free."
    echo -e "    Free some storage and try again."
    exit 1
fi

echo -e "${BLUE}[*] Downloading ${FILENAME} to ${MODELS_DIR}...${NC}"
wget -c --show-progress -O "$TARGET" "$URL"

# Verify the download actually completed (wget -c can leave a short file
# behind when the server ignores range requests).
GOT_BYTES=$(stat -c%s "$TARGET" 2>/dev/null || echo 0)
if [ -n "$EXPECTED_SIZE" ] && [ "$GOT_BYTES" -ne "$EXPECTED_SIZE" ]; then
    echo -e "${RED}[!] Download incomplete: got ${GOT_BYTES} bytes, expected ${EXPECTED_SIZE}. Delete the file and retry.${NC}"
    exit 1
fi
if [ "$GOT_BYTES" -lt "$MIN_SIZE" ]; then
    echo -e "${RED}[!] Download looks incomplete: got ${GOT_BYTES} bytes (expected at least ${MIN_SIZE}). Delete the file and retry.${NC}"
    exit 1
fi
echo -e "${GREEN}[✓] Saved to ${TARGET} (${GOT_BYTES} bytes)${NC}"
