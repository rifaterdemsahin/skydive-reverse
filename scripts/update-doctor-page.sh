#!/usr/bin/env bash
# Run `freefall doctor`, record a new versioned entry with timestamp, and rebuild site/doctor.html.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
FF="${FREEFALL_BIN:-$(command -v freefall || echo "$HOME/skydive-tools/freefall/.venv/bin/freefall")}"
HIST="$ROOT/site/doctor-history.json"
OUT="$ROOT/site/doctor.html"

if [ ! -x "$FF" ]; then
  echo "freefall binary not found at $FF" >&2
  exit 1
fi

DOCTOR_OUT="$("$FF" doctor 2>&1 || true)"
NOW_UTC="$(date -u +"%Y-%m-%d %H:%M:%S UTC")"
NOW_ISO="$(date -u +"%Y-%m-%dT%H:%M:%SZ")"

DOCTOR_OUT="$DOCTOR_OUT" NOW_UTC="$NOW_UTC" NOW_ISO="$NOW_ISO" HIST="$HIST" OUT="$OUT" python3 - <<'PY'
import html
import json
import os
from pathlib import Path

hist_path = Path(os.environ["HIST"])
out_path = Path(os.environ["OUT"])
doctor_out = os.environ["DOCTOR_OUT"]
now_utc = os.environ["NOW_UTC"]
now_iso = os.environ["NOW_ISO"]

history = []
if hist_path.exists():
    history = json.loads(hist_path.read_text(encoding="utf-8"))

version = f"v{len(history) + 1}"
history.insert(0, {
    "version": version,
    "date_utc": now_utc,
    "date_iso": now_iso,
    "output": doctor_out,
})
hist_path.write_text(json.dumps(history, indent=2) + "\n", encoding="utf-8")

cards = []
for entry in history:
    ver = html.escape(entry["version"])
    d_utc = html.escape(entry["date_utc"])
    body = html.escape(entry["output"])
    cards.append(
        f'<section class="card" style="margin-bottom:16px">\n'
        f'  <h2><span class="tag ok">{ver}</span> [{d_utc}]</h2>\n'
        f'  <pre><code>{body}</code></pre>\n'
        f'</section>'
    )

page = f"""<!DOCTYPE html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Freefall Doctor Log · Skydive Reverse</title><link rel="stylesheet" href="/style.css"></head><body>
<header><nav><a class="brand" href="/">🪂 Skydive Reverse</a>
<a href="/">🏠 Home</a>
<a href="/freefall.html">🚀 Freefall setup</a>
<a href="/verify.html">🧪 Verify</a>
<a href="/doctor.html" class="on">🩺 Doctor log</a>
<a href="/voice.html">🎙️ Voice</a>
<a href="/shortcuts.html">⌨️ Shortcuts</a>
<a href="/permissions.html">🔐 Permissions</a>
<a href="/errors.html">🧯 Errors</a>
<a href="/tasks.html">📋 Task log</a>
<a href="/why.html">❓ Why</a>
<a href="/refresh.html">📝 Refresh report</a>
<a href="/analysis.html">🔬 Root cause</a>
<a href="/fix.html">🩹 Report &amp; fix</a>
<a href="/options.html">🧭 Options</a>
<a href="/tokens.html">🪙 Token cap</a>
<a href="/cost.html">💸 Cost</a>
<a href="/luna.html">🟢 Luna vs Gemini</a>
<a href="/buy.html">🛒 Buying OpenAI</a>
<a href="/deepinfra.html">🏗️ DeepInfra</a>
<a href="/install.html">🛠️ Install guide</a>
<a href="/pros-cons.html">⚖️ Pros &amp; cons</a>
<a href="/compare.html">🪂 vs Skydive</a>
<a href="/capabilities.html">🧰 Capabilities</a>
<a href="/usecases.html">💡 Use cases</a>
</nav></header><main>
<p class="tag">🩺 Versioned Freefall Doctor snapshots · Latest: {html.escape(version)} [{html.escape(now_utc)}]</p>
<h1>🩺 Freefall Doctor Log</h1>
<p class="lead">Every run of <code>./scripts/update-doctor-page.sh</code> executes <code>freefall doctor</code>, appends a new versioned snapshot surrounded by its UTC date, and rebuilds this page.</p>
<pre><code>./scripts/update-doctor-page.sh</code></pre>
{chr(10).join(cards)}
</main><footer>Updated [{html.escape(now_utc)}] · {len(history)} version(s) recorded · <a href="https://github.com/rifaterdemsahin/skydive-reverse">Source</a></footer></body></html>
"""
out_path.write_text(page, encoding="utf-8")
print(f"Recorded {version} [{now_utc}] -> {out_path}")
PY
