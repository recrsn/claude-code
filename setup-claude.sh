#!/bin/bash

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo "==================================="
echo "Claude Code Setup Script"
echo "==================================="
echo

# Check for required dependencies
echo "Checking dependencies..."
echo

# Check for Claude Code (required)
if ! command -v claude &> /dev/null; then
    echo -e "${RED}Error: Claude Code CLI not found${NC}"
    echo "Install from: https://github.com/anthropics/claude-code"
    exit 1
fi
echo -e "${GREEN}✓ Claude Code CLI found${NC}"

# Check for ast-grep (optional but recommended)
if ! command -v sg &> /dev/null; then
    echo -e "${YELLOW}⚠ ast-grep (sg) not found (recommended for code search)${NC}"
    echo "  Install from: https://ast-grep.github.io/guide/quick-start.html"
else
    echo -e "${GREEN}✓ ast-grep found${NC}"
fi

echo

# Function to prompt for overwrite
prompt_overwrite() {
    local file=$1
    if [ -f "$file" ]; then
        read -p "File $file already exists. Overwrite? (y/N): " response
        case "$response" in
            [yY][eE][sS]|[yY])
                return 0
                ;;
            *)
                echo -e "${YELLOW}Skipping $file${NC}"
                return 1
                ;;
        esac
    fi
    return 0
}

# Setup global CLAUDE.md
echo "Setting up global CLAUDE.md..."
GLOBAL_CLAUDE_MD="$HOME/.claude/CLAUDE.md"
mkdir -p "$(dirname "$GLOBAL_CLAUDE_MD")"

if prompt_overwrite "$GLOBAL_CLAUDE_MD"; then
    cat > "$GLOBAL_CLAUDE_MD" << 'EOF'
# Gathering Context

- When unsure about a library, ask deepwiki
- For understanding system architecture, the pattern should be: outline → targeted reads/searches → full file reads only when needed for specific
  details. The outline MCP tool, available as `mcp__outline__outline` is great for reading outlines
- Prefer ast-grep (sg) to find code effectively

# Coding Guidelines
- NEVER EVER write a stub implementation to be filled later, UNLESS I ASK YOU TO DO SO

# Tone instructions
- Please do not use "You are absolutely right" or become unnecessary wordy. Just tell me enough to convey your message. NO FILLERS PLEASE.
- No need to provide a summary of tasks after you are done
- Talk less, do more. Generate as much less output text as possible

# Build & Test
- Always invoke a sub-agent (Task) to build or test your changes. Provide a clear goal for what to look in the command output. Check cwd before building anything.
For example: Start a new task with:
  - build project and report if any compilation errors are found
  - Test and see if all tests for reporting module pass
EOF
    echo -e "${GREEN}✓ Global CLAUDE.md created${NC}"
fi

# Setup commands directory
echo
echo "Setting up commands..."
COMMANDS_DIR="$HOME/.claude/commands"
mkdir -p "$COMMANDS_DIR"

# Copy all command files from current directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ -d "$SCRIPT_DIR/commands" ]; then
    for cmd_file in "$SCRIPT_DIR/commands"/*.md; do
        if [ -f "$cmd_file" ]; then
            cmd_name=$(basename "$cmd_file")
            dest_file="$COMMANDS_DIR/$cmd_name"

            if prompt_overwrite "$dest_file"; then
                cp "$cmd_file" "$dest_file"
                echo -e "${GREEN}✓ $cmd_name copied${NC}"
            fi
        fi
    done
else
    echo -e "${YELLOW}No commands directory found in script location${NC}"
fi

# Setup MCP servers
echo
echo "Setting up MCP servers..."
echo

# Check if deepwiki exists
if claude mcp list 2>/dev/null | grep -q "deepwiki:"; then
    echo -e "${YELLOW}deepwiki MCP server already configured${NC}"
else
    echo "Adding deepwiki MCP server..."
    claude mcp add --transport http deepwiki https://mcp.deepwiki.com/mcp
    echo -e "${GREEN}✓ deepwiki MCP server added${NC}"
fi

# Check if outline exists
if claude mcp list 2>/dev/null | grep -q "outline:"; then
    echo -e "${YELLOW}outline MCP server already configured${NC}"
else
    if command -v outline &> /dev/null; then
        echo "Adding outline MCP server..."
        claude mcp add --transport stdio outline -- outline --mcp
        echo -e "${GREEN}✓ outline MCP server added${NC}"
    else
        echo -e "${YELLOW}outline tool not found. To install and configure:${NC}"
        echo "  go install github.com/sourceradar/outline@latest"
        echo "  claude mcp add --transport stdio outline -- outline --mcp"
    fi
fi

echo
echo "==================================="
echo -e "${GREEN}Setup complete!${NC}"
echo "==================================="
echo
echo "MCP Servers configured:"
echo "  - deepwiki: GitHub repository documentation"
echo "  - outline: Code structure viewer"
echo
echo "Global CLAUDE.md: $GLOBAL_CLAUDE_MD"
echo "Commands: $COMMANDS_DIR"
echo
echo "To verify: claude mcp list"
