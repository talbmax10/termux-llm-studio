# Ecosystem & Client Integration Guide

🌐 [العربية](CLIENTS.ar.md) | English

`termux-llm-studio` exposes a standard OpenAI-compatible REST API at `http://127.0.0.1:8080/v1`. This allows seamless integration with native Android chat apps, autonomous CLI agents, and UI automation tools.

---

## 1. Native Android Chat Interfaces

### RikkaHub (Recommended)
1. Open **RikkaHub** -> **Settings** -> **Providers**.
2. Tap **Add Provider** and choose **OpenAI Compatible**.
3. Set **Base URL** to: `http://127.0.0.1:8080/v1`
4. Set **API Key** to: `sk-local-termux`
5. Fetch models or manually add your GGUF filename.
6. *Tip:* Disable bloated default system prompts in RikkaHub to save prefill time on long contexts.

### ChatterUI & Layla
* Navigate to **API Connections** -> **OpenAI-Compatible Endpoint**.
* Enter `http://127.0.0.1:8080/v1/chat/completions` and select your active model.

### PocketPal AI (Standalone Alternative)
* **PocketPal AI** runs GGUF models directly inside an isolated Android APK without Termux.
* **When to use PocketPal:** Quick offline chats with small models (1B–4B) without terminal setup.
* **When to use Termux LLM Studio:** Running large MoE models (35B via `mmap` + `q8_0` KV cache), 64K–256K context windows, and connecting autonomous agents (`Hermes`, `OpenCode`, `Droid Agent`).

---

## 2. Autonomous CLI & Coding Agents

### Hermes Agent
Configure `~/.hermes/config.yaml` (or copy `configs/hermes_bridge.yaml`):
```yaml
model:
  provider: openai
  base_url: http://127.0.0.1:8080/v1
  api_key: sk-local-termux
```

### OpenCode / Claude Code / OpenClaw
Point the OpenAI-compatible environment variables to your local server:
```bash
export OPENAI_API_BASE="http://127.0.0.1:8080/v1"
export OPENAI_API_KEY="sk-local-termux"
```

---

## 3. Android UI Automation Agents

### Droid Agent / Mobile-Agent
1. Grant Accessibility / ADB permissions to your Android automation agent.
2. In the agent's model configuration, select **Custom OpenAI Endpoint**.
3. Set URL to `http://127.0.0.1:8080/v1` so screen reasoning and action planning execute 100% on-device.
