# Deep Dives

Reference documentation for users who want to understand the blueprint deeply, customize beyond the defaults, or learn the reasoning behind each design choice.

For getting started, see the [root README](../README.md) instead.

## Contents

### One problem, one page

- [How do I stop Claude Code from pushing to main?](guides/stop-claude-code-pushing-to-main.md)
- [How do I stop Claude Code from committing secrets?](guides/stop-claude-code-committing-secrets.md)
- [How do I stop Claude Code from deleting my files?](guides/stop-claude-code-deleting-files.md)
- [How do I make Claude Code check its work before saying "done"?](guides/make-claude-code-check-its-work.md)
- [What should I put in CLAUDE.md?](guides/what-to-put-in-claude-md.md)
- [Can a hidden prompt or a subagent change my files, and how do I keep an agent read-only?](guides/keep-a-claude-code-agent-read-only.md)

### Start here

- **[WHY.md](WHY.md)**: Battle stories behind each component
- **[PRESETS.md](PRESETS.md)**: Ready-to-copy configurations for solo, team, and CI/CD
- **[ARCHITECTURE.md](ARCHITECTURE.md)**: System design, hook lifecycle, component relationships
- **[SETTINGS-GUIDE.md](SETTINGS-GUIDE.md)**: Every env var, permission, and hook explained with rationale

### Reference

- **[BENCHMARKS.md](BENCHMARKS.md)**: Token cost per component, plan-by-plan breakdown
- **[CROSS-TOOL-GUIDE.md](CROSS-TOOL-GUIDE.md)**: How the patterns map to Cursor, Copilot, Cline, Roo Code, OpenCode, and more (10 other tools)
- **[HOOK-DETAILS.md](HOOK-DETAILS.md)**: What the guard hooks read in a command, and what they miss
- **[SELF-MONITORING.md](SELF-MONITORING.md)**: Optional patterns: gitleaks pre-commit + memory-curator agent

### Project

- **[ROADMAP.md](ROADMAP.md)**: Project direction and what's next
- **[CASE-STUDIES.md](CASE-STUDIES.md)**: Adopter stories and before/after metrics (the first entry is the maintainer's own setup; adopter submissions welcome)
