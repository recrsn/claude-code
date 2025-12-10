# Claude Code Setup

Opinionated configuration for [Claude Code](https://claude.com/claude-code) with custom commands, guidelines, and MCP servers.

## Quick Install

```bash
git clone https://github.com/recrsn/claude-code /tmp/claude-code-setup && cd /tmp/claude-code-setup && ./setup-claude.sh && cd - && rm -rf /tmp/claude-code-setup
```

## What's Included

### Global Configuration (`CLAUDE.md`)
- Context gathering best practices (outline → search → read pattern)
- Coding guidelines (no stub implementations)
- Concise communication preferences
- Build & test workflows using sub-agents

### Custom Commands
- **`/cleanup`** - Review diffs and remove unnecessary changes (extra comments, defensive checks, type workarounds)

### MCP Servers
- **deepwiki** - GitHub repository documentation access
- **outline** - Code structure viewer for faster navigation

## Installation

```bash
./setup-claude.sh
```

The script will:
1. Install global `~/.claude/CLAUDE.md` configuration
2. Copy custom commands to `~/.claude/commands/`
3. Configure MCP servers (deepwiki and outline)

Existing files prompt for overwrite confirmation.

## Requirements

- [Claude Code CLI](https://github.com/anthropics/claude-code)
- [outline tool](https://github.com/sourceradar/outline) (optional): `go install github.com/sourceradar/outline@latest`

## Verification

```bash
claude mcp list
```

Should show configured deepwiki and outline servers.

## Usage

After installation, Claude Code will automatically:
- Follow guidelines from `CLAUDE.md` in all projects
- Use efficient context gathering patterns (ast-grep, outline, deepwiki)
- Provide concise responses without filler
- Make custom commands available via slash syntax (e.g., `/cleanup`)
