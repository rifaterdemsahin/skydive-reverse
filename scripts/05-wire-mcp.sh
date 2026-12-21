#!/usr/bin/env bash
# Step 5: register the MCP servers with Claude Code (and print Antigravity config).
source "$(dirname "$0")/lib.sh"
FF="$(command -v freefall || echo "$TOOLS_DIR/freefall/.venv/bin/freefall")"
DM="$TOOLS_DIR/divemakeup/bin/dive-launcher"
step "Freefall MCP"
if [ -x "$FF" ]; then
  have claude && run "claude mcp add freefall -- '$FF' mcp" && ok "Added to Claude Code" || warn "claude CLI not found"
  cat <<JSON
  Antigravity mcp_config.json / Cursor .cursor/mcp.json:
  { "mcpServers": { "freefall": { "command": "$FF", "args": ["mcp"] } } }
JSON
else warn "freefall not installed (run 02-install-freefall.sh --source)"; fi
step "Dive Makeup MCP"
if [ -x "$DM" ]; then run "'$DM' --print-mcp-config --mcp-host antigravity"
  warn "Not auto-adding Dive Makeup to Claude Code: its MITNC-1.0 license restricts Claude use."
else warn "dive-launcher not built (run 04-install-divemakeup.sh)"; fi
