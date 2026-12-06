#!/data/data/com.termux/files/usr/bin/bash
set -e

ENGINE_DIR="$HOME/.termux-llm-studio/llama.cpp"
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}[*] Cloning or updating llama.cpp...${NC}"
if [ -d "$ENGINE_DIR" ]; then
    cd "$ENGINE_DIR"
    git fetch --all
    git reset --hard origin/master
else
    git clone --depth 1 https://github.com/ggml-org/llama.cpp.git "$ENGINE_DIR"
    cd "$ENGINE_DIR"
fi

echo -e "${BLUE}[*] Configuring CMake for Android ARM64 (NEON / DotProd)...${NC}"
NPROC=$(nproc)
cmake -B build -G Ninja \
    -DCMAKE_BUILD_TYPE=Release \
    -DBUILD_SHARED_LIBS=OFF \
    -DLLAMA_CURL=OFF \
    -DGGML_OPENMP=ON \
    -DGGML_NATIVE=ON

echo -e "${BLUE}[*] Compiling llama-server and llama-cli using ${NPROC} threads...${NC}"
cmake --build build --config Release --target llama-server llama-cli -j"$NPROC"

ln -sf "$ENGINE_DIR/build/bin/llama-server" "$PREFIX/bin/llama-server"
ln -sf "$ENGINE_DIR/build/bin/llama-cli" "$PREFIX/bin/llama-cli"

echo -e "${GREEN}[✓] Engine built successfully!${NC}"
