# Backups (immutable)

When a phase is finished, the session-end routine copies `memory/MEMORY.md` and `PROGRESS.md` into
`memory/backups/PXX_YYYY-MM-DD/` (for example `P00_2026-12-15/`). Never edit a backup afterwards.

Recovery (AGENTS.md): if memory is missing or contradicts the code, rebuild `memory/MEMORY.md` from the
newest backup, the session logs in `memory/sessions/` and `git log`. Never invent history.
