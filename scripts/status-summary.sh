#!/usr/bin/env bash
# status-summary.sh — Display a rich summary of all active ao sessions
#
# Usage:
#   ./scripts/status-summary.sh
#   ./scripts/status-summary.sh --watch   # Refresh every 30 seconds

set -euo pipefail

WATCH=false
INTERVAL=30

while [[ $# -gt 0 ]]; do
  case "$1" in
    --watch)
      WATCH=true
      shift
      ;;
    --interval)
      INTERVAL="$2"
      shift 2
      ;;
    *)
      echo "Unknown argument: $1" >&2
      exit 1
      ;;
  esac
done

show_status() {
  clear
  echo "═══════════════════════════════════════════════════════"
  echo "  SWARM STATUS  $(date '+%Y-%m-%d %H:%M:%S')"
  echo "═══════════════════════════════════════════════════════"
  echo ""

  ao status

  echo ""
  echo "───────────────────────────────────────────────────────"
  echo "  Open PRs"
  echo "───────────────────────────────────────────────────────"
  gh pr list --repo darwinposo/swarm --limit 20 2>/dev/null || echo "  (could not fetch PRs)"
  echo ""
}

if $WATCH; then
  while true; do
    show_status
    echo ""
    echo "  Refreshing in ${INTERVAL}s... (Ctrl+C to exit)"
    sleep "$INTERVAL"
  done
else
  show_status
fi
