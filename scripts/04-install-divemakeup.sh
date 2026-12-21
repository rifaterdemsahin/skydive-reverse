#!/usr/bin/env bash
# Step 4: build Dive Makeup (web-casa/divemakeup) from source with Go.
# NOTE: licensed MITNC-1.0 ("MIT + NO CLAUDE") since v0.7.8 — read LICENSE before
# using it together with Claude. Prebuilt installers: GitHub Releases or https://dive.makeup only.
source "$(dirname "$0")/lib.sh"
have go || { err "Go not found. brew install go (README pins Go 1.27.5)"; exit 1; }
mkdir -p "$TOOLS_DIR"
step "Dive Makeup from source into $TOOLS_DIR/divemakeup"
[ -d "$TOOLS_DIR/divemakeup/.git" ] && run "git -C '$TOOLS_DIR/divemakeup' pull --ff-only" \
  || run "git clone https://github.com/web-casa/divemakeup '$TOOLS_DIR/divemakeup'"
run "cd '$TOOLS_DIR/divemakeup' && go build -o bin/ ./cmd/..."
warn "License is MITNC-1.0 — check $TOOLS_DIR/divemakeup/LICENSE for the Claude restriction."
ok "Launch read-only tutor: $TOOLS_DIR/divemakeup/bin/dive-launcher --lang en"
