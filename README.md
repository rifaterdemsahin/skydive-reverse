# skydive-reverse

**Site:** https://skydive-reverse.fly.dev (🚀 [Freefall setup, step by step](https://skydive-reverse.fly.dev/freefall.html) · 🎙️ [voice](https://skydive-reverse.fly.dev/voice.html) · 🧯 [errors](https://skydive-reverse.fly.dev/errors.html) · 📋 [task log](https://skydive-reverse.fly.dev/tasks.html) · ❓ [why](https://skydive-reverse.fly.dev/why.html) · 📝 [refresh report](https://skydive-reverse.fly.dev/refresh.html) · 🔬 [root cause](https://skydive-reverse.fly.dev/analysis.html) · 🩹 [report & fix](https://skydive-reverse.fly.dev/fix.html) · 🧭 [options](https://skydive-reverse.fly.dev/options.html) · 🪙 [token cap](https://skydive-reverse.fly.dev/tokens.html) · 💸 [cost](https://skydive-reverse.fly.dev/cost.html) · 🟢 [luna vs gemini](https://skydive-reverse.fly.dev/luna.html) · 🛒 [buying openai](https://skydive-reverse.fly.dev/buy.html) · 🏗️ [deepinfra](https://skydive-reverse.fly.dev/deepinfra.html) · install guide · pros & cons · vs Skydive · capabilities · use cases)

## Run & test, in order

```bash
DRY_RUN=1 ./scripts/run-all.sh        # preview every command
./scripts/01-check-prereqs.sh         # read-only check of OS, git, python 3.11+, node 24, go, claude CLI
./scripts/02-install-freefall.sh      # official installer  (--source: python CLI + MCP server)
./scripts/03-install-opensky.sh       # signed release       (--source: npm ci)
./scripts/04-install-divemakeup.sh    # go build from source (note: MITNC-1.0 license)
./scripts/05-wire-mcp.sh              # claude mcp add freefall + Antigravity/Cursor JSON
./scripts/06-smoke-test.sh            # offline tests, no keys: doctor, fake:demo dry-run, npm run check, --eval
./tests/test.sh                       # repo tests (syntax, dry-runs, site links)
fly deploy                            # deploy site/ (nginx) to Fly.io
```

Tools install to `~/skydive-tools` (override with `TOOLS_DIR`).

## Local Freefall Shortcut Override

Freefall's Push-to-Talk shortcut was changed from its default `⌃Space` to **`⌃⇧Space` (`Control + Shift + Space`)** so it doesn't collide with Skydive (or macOS input-source switching):

- **Push to talk (hold):** `⌃⇧Space` (`keyCode: 49`, `modifiers: ["control", "shift"]`)
- **Open command box:** `⇧⌘Space` (`keyCode: 49`, `modifiers: ["shift", "cmd"]`, unchanged)
- **Emergency stop:** `Esc ×2` (always active)
- **Where it's stored:** `defaults` domain `ai.freefall.app`, key `companion` (raw JSON `Data` blob), verified with `freefall doctor` (`Talk shortcut  ok`).
- **Full guide:** [site/voice.html](site/voice.html) (GUI + CLI instructions to change or revert).

---

Following OpenAI's release of **Skydive** (its macOS-only, ChatGPT-locked voice and screen computer-use agent), developers have released several open-source, reverse-engineered alternatives. These options replace the closed ChatGPT backend so you can bring your own models—including **DeepSeek**, **Claude**, and **Google Antigravity** (via MCP).

| Option | License | Platforms | Best Compatibility (DeepSeek / Claude / Antigravity) | Key Highlight |
| --- | --- | --- | --- | --- |
| **Freefall** | MIT | macOS (Apple Silicon); Windows & Linux in preview | **All 3** (Anthropic/Claude, OpenRouter/DeepSeek, MCP for Antigravity & Claude Code) | Two-brain architecture (fast safety gate + deep planner) with built-in MCP server |
| **Opensky** | MIT | macOS, Windows (signed), Linux | **DeepSeek & Claude** (supports OpenAI-compatible endpoints like Fireworks/OpenRouter) | Cross-platform desktop installers; popular for running DeepSeek Flash on Windows |
| **Dive Makeup** | MITNC-1.0 ("MIT + NO CLAUDE", was Apache-2.0 before v0.7.8) | macOS 14+, Windows 10/11 (Linux preview) | **Claude & MCP clients** (Anthropic-compatible planners + built-in MCP server) | Lightweight (~30 MB Go binary); defaults to a read-only visual tutor overlay |
| **Denker** | Closed (Free tier) | macOS, Windows | **Claude Code** (runs natively on your existing Claude Code/Codex/OpenCode) | Batches steps and runs parallel agents instead of clicking one step at a time |

---

### 1. Freefall (`walidboulanouar/freefall`)

Freefall is the most direct match if you want to plug into **Google Antigravity**, **Claude**, or **DeepSeek**.

* **How it works:** It splits execution into a Swift menu-bar app (or CLI) and a Python "brain" that handles planning and a safety gate. It runs in dry-run or background Accessibility mode by default so it doesn't hijack your mouse cursor.
* **Using with Antigravity & Claude:** It ships with a built-in **MCP server** (`freefall mcp`). You can add it to Antigravity's `mcp_config.json` (or Claude Code/Cursor) to give those agents safe screen-reading and clicking capabilities.
* **Using with DeepSeek:** Supports any OpenRouter, OpenAI-compatible, or local model (via Ollama/LM Studio/vLLM).
* **Caveat:** You need to build the macOS app from source, and the Windows/Linux builds are still unsigned previews.

### 2. Opensky (`saadkamal/opensky`)

If you are on Windows or Linux and want ready-to-run installers rather than building from source, Opensky is the easiest drop-in.

* **How it works:** A voice- or text-driven desktop agent with native installers for macOS (Apple Silicon), Windows x64, and Linux x64.
* **Using with DeepSeek:** Widely used with **DeepSeek Flash** via providers like Fireworks AI, which works out to roughly $2/hour of active screen automation.

### 3. Dive Makeup (`web-casa/divemakeup`)

Written in Go without Electron or WebView, Dive Makeup weighs roughly 30 MB and draws its UI natively on the GPU.

* **Safety-first design:** By default, it acts as a read-only visual tutor that draws click-through annotations on your screen. You have to explicitly opt in before it takes control of your mouse and keyboard, and it pauses capture around password managers or lock screens.
* **Model & MCP support:** Works with Anthropic-compatible planners, Gemini, and Qwen Omni Realtime for voice, and includes an MCP server for Claude Desktop, Cursor, and Codex.

### 4. Denker (Non-open-source alternative)

If you don't specifically need open-source code and already pay for **Claude Code**, Denker lets you run desktop computer-use tasks directly on top of your existing Claude Code, Codex, or OpenCode subscription (free plan includes 25 on-screen requests/month on Mac and Windows).
