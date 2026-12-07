@AGENTS.md
@memory/MEMORY.md

## Claude Code
- Start a session with /next-step (or the user pastes SESSION_PROMPT.md) and end it with /wrap-up.
- Shell: PowerShell is primary. Each command runs in a fresh shell, so prefix toolchain commands with
  `. .\tools\dev-env.ps1;` (for example `. .\tools\dev-env.ps1; flutter test`).
- Never print environment variables wholesale (no `Get-ChildItem env:`, `set`, `printenv`): the user's
  environment may contain secrets.
