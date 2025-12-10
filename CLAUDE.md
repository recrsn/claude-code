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
