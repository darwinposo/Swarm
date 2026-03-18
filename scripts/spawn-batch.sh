#!/usr/bin/env bash
# spawn-batch.sh — Spawn ao agents for a set of GitHub issue numbers
#
# Usage:
#   ./scripts/spawn-batch.sh 42 43 44
#   ./scripts/spawn-batch.sh $(gh issue list --label "agent-ready" --json number -q '.[].number')
#
# Options:
#   --dry-run   Print what would be spawned without actually spawning
#   --project   Override project name (default: swarm)

set -euo pipefail

PROJECT="swarm"
DRY_RUN=false
ISSUES=()

# Parse arguments
while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run)
      DRY_RUN=true
      shift
      ;;
    --project)
      PROJECT="$2"
      shift 2
      ;;
    [0-9]*)
      ISSUES+=("$1")
      shift
      ;;
    *)
      echo "Unknown argument: $1" >&2
      exit 1
      ;;
  esac
done

if [[ ${#ISSUES[@]} -eq 0 ]]; then
  echo "Usage: $0 [--dry-run] [--project <name>] <issue-number> [issue-number...]"
  exit 1
fi

echo "Project: $PROJECT"
echo "Issues:  ${ISSUES[*]}"
echo ""

if $DRY_RUN; then
  echo "[DRY RUN] Would spawn:"
  for issue in "${ISSUES[@]}"; do
    echo "  ao spawn $PROJECT $issue"
  done
else
  ao batch-spawn "$PROJECT" "${ISSUES[@]}"
fi
