#!/data/data/com.termux/files/usr/bin/bash
set -e

REPO_URL="https://github.com/talbmax10/termux-llm-studio.git"
INSTALL_DIR="$HOME/.termux-llm-studio"
BIN_DIR="$PREFIX/bin"

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${BLUE}=====================================================${NC}"
echo -e "${GREEN}   Termux LLM Studio - Installer (Android ARM64)     ${NC}"
echo -e "${BLUE}=====================================================${NC}"

if [ -z "$PREFIX" ] || [[ "$PREFIX" != *"com.termux"* ]]; then
    echo -e "${YELLOW}[!] Warning: Not running inside standard Termux environment.${NC}"
fi

echo -e "${BLUE}[1/5] Updating Termux packages & installing dependencies...${NC}"
pkg update -y && pkg upgrade -y
pkg install -y git cmake clang ninja wget curl jq python openssl-tool libopenblas

echo -e "${BLUE}[2/5] Setting up repository directory...${NC}"
if [ -d "$INSTALL_DIR" ]; then
    echo -e "${YELLOW}Existing installation found. Updating...${NC}"
    cd "$INSTALL_DIR" && git pull || true
else
    if [ -f "./bin/llmctl" ]; then
        mkdir -p "$INSTALL_DIR"
        cp -r ./* "$INSTALL_DIR/"
    else
        git clone "$REPO_URL" "$INSTALL_DIR"
    fi
fi

chmod +x "$INSTALL_DIR/bin/llmctl"
chmod +x "$INSTALL_DIR/scripts/"*.sh

echo -e "${BLUE}[3/5] Linking 'llmctl' to PATH...${NC}"
ln -sf "$INSTALL_DIR/bin/llmctl" "$BIN_DIR/llmctl"

echo -e "${BLUE}[4/5] Creating workspace directories...${NC}"
mkdir -p "$HOME/llm-models" "$HOME/.cache/termux-llm-studio" "$INSTALL_DIR/cache"

echo -e "${BLUE}[5/5] Building llama.cpp inference engine...${NC}"
bash "$INSTALL_DIR/scripts/build_engine.sh"

# The pager is experimental and opt-in: if its build fails, keep the working
# stock installation instead of aborting with a half-finished setup.
PAGER_FAILED=0
if [ "${1:-}" = "pager" ]; then
    echo -e "${BLUE}[5b/5] Building experimental pager engine (smolmaxxing eb88dd2)...${NC}"
    echo -e "${YELLOW}    This takes a long time on a phone (expect 30-60 minutes).${NC}"
    if ! bash "$INSTALL_DIR/scripts/build_pager_engine.sh"; then
        PAGER_FAILED=1
        echo -e "${RED}[!] Pager engine build failed.${NC}"
        echo -e "${YELLOW}    The stock engine above is installed and usable: llmctl start${NC}"
        echo -e "${YELLOW}    To retry the pager later, re-run: bash install.sh pager${NC}"
    fi
fi

echo -e "${GREEN}=====================================================${NC}"
if [ "$PAGER_FAILED" = "1" ]; then
    echo -e "${YELLOW} Installation Complete (stock engine only — pager failed, see above)${NC}"
else
    echo -e "${GREEN} Installation Complete!                              ${NC}"
fi
echo -e "${GREEN}=====================================================${NC}"
echo -e "Next steps:"
echo -e "  1. Download a model:  ${YELLOW}llmctl download${NC}"
echo -e "  2. Start the server:  ${YELLOW}llmctl start${NC}"
echo -e "  3. Connect clients:   ${YELLOW}llmctl connect${NC}"
