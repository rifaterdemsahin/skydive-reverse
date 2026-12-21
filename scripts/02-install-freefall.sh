#!/usr/bin/env bash
# Step 2: install Freefall (walidboulanouar/freefall).
#   default : official one-line installer (verifies SHA-256, no sudo) -> Freefall.app
#   --source: clone + build the Python brain/CLI into $TOOLS_DIR/freefall/.venv
source "$(dirname "$0")/lib.sh"
mode="${1:-installer}"
if [ "$mode" = "--source" ]; then
  step "Freefall from source into $TOOLS_DIR/freefall"
  mkdir -p "$TOOLS_DIR"
  [ -d "$TOOLS_DIR/freefall/.git" ] && run "git -C '$TOOLS_DIR/freefall' pull --ff-only" \
    || run "git clone https://github.com/walidboulanouar/freefall '$TOOLS_DIR/freefall'"
  if [ "$OS" = Darwin ]; then run "cd '$TOOLS_DIR/freefall' && make brain-only"   # CLI + brain, skips the Swift app
  else run "cd '$TOOLS_DIR/freefall' && python3 -m venv .venv && .venv/bin/pip install -e '.[dev]'"; fi
  ok "CLI at $TOOLS_DIR/freefall/.venv/bin/freefall"
  echo "  Add to PATH:  export PATH=\"$TOOLS_DIR/freefall/.venv/bin:\$PATH\""
else
  step "Freefall via official installer"
  echo "  Source: https://walidboulanouar.github.io/freefall/install.sh"
  run "curl -fsSL https://walidboulanouar.github.io/freefall/install.sh | sh"
  ok "Installed. Grant Screen Recording, Accessibility, Input Monitoring to Freefall.app (not Terminal)."
fi
