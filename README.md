# Swarm

> Agent orchestrator for managing parallel AI coding agent sessions

Swarm is a configuration and workflow layer built on top of [Agent Orchestrator](https://github.com/anthropics/agent-orchestrator) (`ao`). It manages a fleet of Claude Code agents that work in parallel on GitHub issues — each in its own isolated git worktree.

## Overview

```
GitHub Issues → ao spawn → Claude Code agents → PRs → Review → Merge
```

Each agent:
- Gets its own git worktree (isolated from `main`)
- Picks up a GitHub issue
- Implements, tests, and opens a PR
- Responds to CI failures and review comments autonomously

## Prerequisites

- [Agent Orchestrator](https://github.com/anthropics/agent-orchestrator) (`ao` CLI)
- Node.js 18+
- `gh` CLI (authenticated)
- `tmux`
- `git` 2.25+

```bash
# Verify your setup
ao doctor
```

## Quick Start

```bash
# 1. Clone this repo
git clone https://github.com/darwinposo/swarm
cd swarm

# 2. Start the orchestrator
ao start swarm

# 3. Spawn an agent for a GitHub issue
ao spawn swarm <issue-number>

# 4. Watch the dashboard
ao dashboard
```

## Configuration

The [`agent-orchestrator.yaml`](./agent-orchestrator.yaml) file defines how agents are managed.

### Key Options

| Field | Description | Default |
|-------|-------------|---------|
| `projects.<id>.repo` | GitHub repo (`owner/name`) | Required |
| `projects.<id>.path` | Local repo path | Required |
| `projects.<id>.defaultBranch` | Base branch for worktrees | `main` |
| `defaults.agent` | AI agent runtime | `claude-code` |
| `defaults.runtime` | Session runtime | `tmux` |
| `reactions` | Automated responses to CI/review events | See config |

### Environment Variables

```bash
# Optional: Slack notifications
export SLACK_WEBHOOK_URL="https://hooks.slack.com/services/..."

# GitHub auth (usually set by gh CLI)
# export GITHUB_TOKEN="ghp_..."
```

## Workflow

### Spawning Agents

```bash
# Spawn a single agent for issue #42
ao spawn swarm 42

# Spawn agents for multiple issues
ao batch-spawn swarm 42 43 44 45

# Check what's running
ao status
```

### Monitoring

```bash
# Terminal status overview
ao status

# Web dashboard (localhost:3000)
ao dashboard

# Open a session in a new terminal tab
ao open swa-1
```

### Managing Sessions

```bash
# List all sessions
ao session ls

# Send a message to a running agent
ao send swa-1 "Focus on the auth module first"

# Kill a specific session
ao session kill swa-1

# Clean up finished sessions
ao session cleanup
```

## Agent Behavior

Agents follow the rules defined in `agentRules` in the config:

- Always work in feature branches (never commit to `main`)
- Run tests before pushing
- Write conventional commit messages (`feat:`, `fix:`, `chore:`)
- Create focused PRs (one issue per PR)
- Respond to review comments and CI failures

## Reactions (Automation)

The orchestrator can automatically react to events:

| Event | Default Action |
|-------|---------------|
| CI failed | Send failure details to agent for fixing |
| Changes requested | Send review comments to agent |
| PR approved + CI green | Notify for merge |

## Project Structure

```
swarm/
├── agent-orchestrator.yaml   # Orchestrator configuration
├── scripts/                  # Helper scripts
│   ├── spawn-batch.sh        # Batch issue spawning
│   ├── status-summary.sh     # Rich status display
│   └── cleanup.sh            # Session cleanup
├── .github/
│   ├── workflows/
│   │   └── validate-config.yml  # CI: validate ao config
│   └── ISSUE_TEMPLATE/
│       ├── agent-task.md        # Template for agent-ready tasks
│       └── bug-report.md        # Bug report template
└── .claude/
    ├── settings.json            # Claude Code hooks
    └── metadata-updater.sh      # Session metadata hook
```

## Troubleshooting

```bash
# Check overall health
ao doctor

# Check a specific session's output
ao session ls
tmux attach -t <session-name>

# Restart the orchestrator
ao stop swarm && ao start swarm
```

## Contributing

1. Fork the repo
2. Create a feature branch: `git checkout -b feat/your-feature`
3. Commit with conventional commits: `git commit -m "feat: add X"`
4. Open a PR

## License

MIT
