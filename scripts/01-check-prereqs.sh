#!/usr/bin/env bash
# Step 1: check what each tool needs. Read-only; installs nothing.
source "$(dirname "$0")/lib.sh"
step "System: $OS $ARCH"
if [ "$OS" = Darwin ]; then
  v=$(sw_vers -productVersion); major=${v%%.*}
  [ "$major" -ge 14 ] && ok "macOS $v (14+ needed by Freefall & Dive Makeup)" || warn "macOS $v is older than 14"
  xcode-select -p >/dev/null 2>&1 && ok "Command Line Tools installed" || warn "Run: xcode-select --install"
fi
missing=0
check() { # name, min-hint, needed-by
  if have "$1"; then ok "$1 $( ($1 --version 2>/dev/null || $1 version 2>/dev/null) | head -1)  ${c_dim}($3)${c_off}"
  else warn "$1 missing — need $2 ${c_dim}($3)${c_off}"; missing=$((missing+1)); fi
}
check git    "any"        "all"
check curl   "any"        "Freefall installer"
check python3 "3.11+"     "Freefall from source"
check uv     "optional"   "Freefall from source"
check node   "24"         "Opensky from source"
check npm    "any"        "Opensky from source"
check go     "1.27.5"     "Dive Makeup from source"
check claude "any"        "MCP wiring into Claude Code"
if have python3; then python3 -c 'import sys; sys.exit(0 if sys.version_info>=(3,11) else 1)' \
  && ok "python3 is 3.11+" || warn "python3 is older than 3.11"; fi
if have node; then [ "$(node -p 'process.versions.node.split(".")[0]')" -ge 24 ] \
  && ok "node is 24+" || warn "node is older than 24 (Opensky source build wants 24)"; fi
step "API keys present in env (names only)"
for k in ANTHROPIC_API_KEY OPENROUTER_API_KEY DEEPSEEK_API_KEY GEMINI_API_KEY OPENAI_API_KEY; do
  [ -n "${!k:-}" ] && ok "$k set" || echo "  · $k not set"
done
echo; [ $missing -eq 0 ] && ok "All prerequisites found." || warn "$missing optional/required tools missing — see install guide."
