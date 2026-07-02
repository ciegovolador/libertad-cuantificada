# Sync runbook
## One-time
- git init && git add -A && git commit -m "scaffold" ; push to a private remote
- npm i -g @anthropic-ai/claude-code
- open IDE integrated terminal -> run: claude
- add connectors: claude mcp add <name> --scope project -- <command>
## Daily loop
- Claude Code (terminal/IDE): edit manuscript/ + analysis/, commit, push.
- Claude Science (web): produce figures/tables into artifacts/; either download
  them, or grant the session read-write host access to this folder so it writes
  in directly. git pull before starting on either side.
## Skills
- Plain-prose SKILL.md port fully to Claude Code.
- Skills relying on the Claude Science runtime (host.*, artifact store, managed
  compute) port as DOCUMENTATION ONLY — their kernel.py won't run in Claude Code.
