#!/usr/bin/env bash
# Run every step in order. Pass DRY_RUN=1 to print commands without running them.
#   ./scripts/run-all.sh            # installers (Freefall app, Opensky release, Dive Makeup source)
#   SOURCE=1 ./scripts/run-all.sh   # build Freefall & Opensky from source too (enables more tests)
source "$(dirname "$0")/lib.sh"
d="$(dirname "$0")"; src=""; [ "${SOURCE:-0}" = 1 ] && src="--source"
bash "$d/01-check-prereqs.sh"
bash "$d/02-install-freefall.sh" $src || warn "Freefall step failed"
bash "$d/03-install-opensky.sh"  $src || warn "Opensky step failed"
bash "$d/04-install-divemakeup.sh"    || warn "Dive Makeup step failed"
bash "$d/05-wire-mcp.sh"              || warn "MCP step failed"
bash "$d/06-smoke-test.sh"
