#!/usr/bin/env bash
# cleanup.sh — Clean up finished ao sessions and their worktrees
#
# Usage:
#   ./scripts/cleanup.sh            # Clean merged/closed sessions
#   ./scripts/cleanup.sh --all      # Clean all non-active sessions
#   ./scripts/cleanup.sh --dry-run  # Preview what would be cleaned

set -euo pipefail

DRY_RUN=false
CLEAN_ALL=false

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run)
      DRY_RUN=true
      shift
      ;;
    --all)
      CLEAN_ALL=true
      shift
      ;;
    *)
      echo "Unknown argument: $1" >&2
      exit 1
      ;;
  esac
done

echo "Swarm Session Cleanup"
echo "─────────────────────"

if $DRY_RUN; then
  echo "[DRY RUN] Showing what would be cleaned..."
  echo ""
fi

if $DRY_RUN; then
  ao session ls
  echo ""
  echo "[DRY RUN] Would run: ao session cleanup"
else
  if $CLEAN_ALL; then
    echo "Cleaning all non-active sessions..."
    ao session cleanup --all 2>/dev/null || ao session cleanup
  else
    echo "Cleaning merged/closed sessions..."
    ao session cleanup
  fi

  echo ""
  echo "Remaining sessions:"
  ao session ls
fi
