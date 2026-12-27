# Contributing

Thanks for helping Termux LLM Studio run better on more phones.

## Most valuable contribution: benchmark reports

Run the server on your device, then open a **Benchmark report** issue with:
device model, SoC, RAM, model file, engine (stock/pager), context size,
decode tok/s, TTFT, and RAM usage (VmRSS). A raw `llama-server` log excerpt
makes the report verifiable.

Quick measurement (server running on port 8080):

```bash
curl -s http://127.0.0.1:8080/v1/chat/completions \
  -H 'Content-Type: application/json' \
  -d '{"model":"local","messages":[{"role":"user","content":"Write a short paragraph about Baghdad."}],"max_tokens":128,"temperature":0}' \
  | python -m json.tool | grep -A6 timings
```

## Code contributions

- Shell scripts must pass ShellCheck (CI runs it on every push).
- Keep the stock engine the default; pager stays opt-in.
- Pin external dependencies to exact commits/tags — no floating `latest`.
- Test on a real Termux device when possible and say so in the PR.
