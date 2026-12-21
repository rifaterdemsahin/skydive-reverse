#!/usr/bin/env bash
# Step 3: install Opensky (saadkamal/opensky).
#   default : download the signed release for this OS into $TOOLS_DIR/opensky
#   --source: clone, npm ci, ready for `npm start`
source "$(dirname "$0")/lib.sh"
VER="${OPENSKY_VERSION:-0.9.9}"; base="https://github.com/saadkamal/opensky/releases/download/v$VER"
mkdir -p "$TOOLS_DIR/opensky"
if [ "${1:-}" = "--source" ]; then
  step "Opensky from source"
  [ -d "$TOOLS_DIR/opensky/src/.git" ] || run "git clone https://github.com/saadkamal/opensky.git '$TOOLS_DIR/opensky/src'"
  run "cd '$TOOLS_DIR/opensky/src' && npm ci --ignore-scripts"
  ok "Run it: cd $TOOLS_DIR/opensky/src && npm start"; exit 0
fi
case "$OS-$ARCH" in
  Darwin-arm64)  f="Opensky-$VER-mac-arm64.dmg" ;;
  Linux-x86_64)  f="Opensky-$VER-linux-x64.AppImage" ;;
  MINGW*|MSYS*|CYGWIN*) f="Opensky-$VER-win-x64-Setup.exe" ;;
  *) err "No Opensky build for $OS/$ARCH"; exit 1 ;;
esac
step "Downloading $f"
run "curl -fL --progress-bar -o '$TOOLS_DIR/opensky/$f' '$base/$f'"
case "$f" in
  *.dmg) run "open '$TOOLS_DIR/opensky/$f'"; ok "Drag Opensky to Applications (signed + notarized)." ;;
  *.AppImage) run "chmod +x '$TOOLS_DIR/opensky/$f'"; ok "Run $TOOLS_DIR/opensky/$f (see docs/linux.md for desktop tools)." ;;
  *.exe) ok "Run $TOOLS_DIR/opensky/$f" ;;
esac
