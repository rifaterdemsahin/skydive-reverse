#!/usr/bin/env bash
# Step 6: offline smoke tests — no API key, no clicks, nothing leaves the machine.
source "$(dirname "$0")/lib.sh"
pass=0; fail=0; skip=0
t() { local name="$1"; shift; if eval "$@" >/tmp/skyrev.$$ 2>&1; then ok "$name"; pass=$((pass+1));
      else err "$name"; tail -5 /tmp/skyrev.$$ | sed 's/^/    /'; fail=$((fail+1)); fi; }
s() { echo "  · skip: $*"; skip=$((skip+1)); }
FF="$(command -v freefall || echo "$TOOLS_DIR/freefall/.venv/bin/freefall")"
DM="$TOOLS_DIR/divemakeup/bin/dive-launcher"
step "Freefall"
if [ -x "$FF" ]; then
  t "freefall doctor"                    "'$FF' doctor"
  t "freefall dry-run demo (fake model)" "'$FF' run --provider fake:demo --decider local --text hi"
else s "freefall not installed"; fi
[ -d /Applications/Freefall.app ] && ok "Freefall.app present" || s "Freefall.app not in /Applications"
step "Opensky"
if [ -d "$TOOLS_DIR/opensky/src/node_modules" ]; then
  t "opensky offline tests (npm run check)" "cd '$TOOLS_DIR/opensky/src' && npm run check"
else s "opensky source not installed"; fi
[ -d /Applications/Opensky.app ] && ok "Opensky.app present" || s "Opensky.app not in /Applications"
step "Dive Makeup"
if [ -x "$DM" ]; then
  t "dive-launcher --doctor --json" "'$DM' --doctor --json"
  t "dive-launcher --eval (offline sandboxes)" "'$DM' --eval"
else s "dive-launcher not built"; fi
rm -f /tmp/skyrev.$$
echo; echo "passed=$pass failed=$fail skipped=$skip"; [ $fail -eq 0 ]
