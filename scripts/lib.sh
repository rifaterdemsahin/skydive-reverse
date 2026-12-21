#!/usr/bin/env bash
# Shared helpers for the skydive-reverse scripts.
set -euo pipefail
TOOLS_DIR="${TOOLS_DIR:-$HOME/skydive-tools}"
OS="$(uname -s)"; ARCH="$(uname -m)"
DRY_RUN="${DRY_RUN:-0}"
c_ok=$'\e[32m'; c_warn=$'\e[33m'; c_err=$'\e[31m'; c_dim=$'\e[2m'; c_off=$'\e[0m'
ok()   { echo "${c_ok}✔${c_off} $*"; }
warn() { echo "${c_warn}!${c_off} $*"; }
err()  { echo "${c_err}✘${c_off} $*" >&2; }
step() { echo; echo "${c_dim}──${c_off} $*"; }
have() { command -v "$1" >/dev/null 2>&1; }
run()  { if [ "$DRY_RUN" = 1 ]; then echo "  [dry-run] $*"; else eval "$@"; fi; }
need_mac_arm() {
  if [ "$OS" != "Darwin" ] || [ "$ARCH" != "arm64" ]; then
    warn "This step targets macOS on Apple silicon (found $OS/$ARCH)."; return 1; fi
}
