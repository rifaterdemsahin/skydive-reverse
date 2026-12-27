#!/usr/bin/env bash
# Repo tests: script syntax, dry-run of every step, site pages + internal links.
set -uo pipefail
cd "$(dirname "$0")/.."
fail=0; t(){ if eval "$2" >/dev/null 2>&1; then echo "ok   $1"; else echo "FAIL $1"; fail=1; fi; }
for f in scripts/*.sh; do t "bash -n $f" "bash -n $f"; done
command -v shellcheck >/dev/null && for f in scripts/*.sh; do t "shellcheck $f" "shellcheck -S error -x $f"; done
t "01 prereqs runs" "bash scripts/01-check-prereqs.sh"
T=$(mktemp -d)
for s in 02-install-freefall 03-install-opensky; do
  t "$s dry-run"          "TOOLS_DIR=$T DRY_RUN=1 bash scripts/$s.sh"
  t "$s --source dry-run" "TOOLS_DIR=$T DRY_RUN=1 bash scripts/$s.sh --source"
done
command -v go >/dev/null && t "04-install-divemakeup dry-run" "TOOLS_DIR=$T DRY_RUN=1 bash scripts/04-install-divemakeup.sh"
t "05 wire-mcp dry-run" "TOOLS_DIR=$T DRY_RUN=1 bash scripts/05-wire-mcp.sh"
t "06 smoke (nothing installed → all skipped, exit 0)" "TOOLS_DIR=$T bash scripts/06-smoke-test.sh"
rm -rf "$T"
for p in index freefall verify doctor run-explained voice shortcuts permissions errors tasks why refresh analysis fix options tokens cost luna buy deepinfra install pros-cons compare capabilities usecases; do t "site/$p.html exists" "test -s site/$p.html"; done
for href in $(grep -oh 'href="/[^"]*"' site/*.html | sort -u | sed 's/href="\///;s/"//'); do
  [ -z "$href" ] && href=index.html; t "link /$href resolves" "test -f site/$href"; done
exit $fail
