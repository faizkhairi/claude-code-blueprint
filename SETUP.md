# Setup Guide

Action-focused setup for the Claude Code Blueprint. For explanations and background, see [GETTING-STARTED.md](GETTING-STARTED.md). For preset details, see [PRESETS.md](docs/PRESETS.md).

---

## Quick Setup (60 seconds)

Install one file. Four behavioral rules, applied to every project.

```bash
# Installs globally for every project (bash or zsh)
if [ -e ~/.claude/CLAUDE.md ]; then echo "You already have ~/.claude/CLAUDE.md. Nothing changed."; else mkdir -p ~/.claude && curl -fsSL -o ~/.claude/CLAUDE.md.part https://raw.githubusercontent.com/faizkhairi/claude-code-blueprint/main/CLAUDE.md && mv ~/.claude/CLAUDE.md.part ~/.claude/CLAUDE.md; fi
```

Already have a `CLAUDE.md`? The command leaves it as it is. Open [ours](CLAUDE.md) and copy the rules you want into yours.

This gives Claude Code: **Verify-After-Complete**, **Diagnose-First**, **Plan-First**, **Verify-Before-Exit-Plan**. That's enough to start. Add more when you're ready.

---

## Automated Setup (recommended)

Clone or fork the repo, then run the installer:

```bash
git clone https://github.com/faizkhairi/claude-code-blueprint.git
cd claude-code-blueprint
./setup.sh
```

The script will ask you to choose a preset, then install everything to `~/.claude/`.

### Presets

| Preset | Files | What You Get |
|--------|-------|--------------|
| **Minimal** | 4 | CLAUDE.md + 2 hooks (config protection, edit verification) + settings.json |
| **Standard** | 11 | + 5 more hooks, 2 agents (verify-plan, code-reviewer), settings.json |
| **Core** | 21 | + 2 review agents, 6 universal skills, 2 path-scoped rules (curated, broadly useful) |
| **Full** | 63 | + all 12 agents, 22 skills, 6 rules (everything in the blueprint) |

### Usage examples

```bash
./setup.sh                          # Interactive preset selection
./setup.sh --preset=standard        # Install standard (skip menu)
./setup.sh --preset=core            # Install the curated core set
./setup.sh --preset=full --dry-run  # Preview full installation, settings.json change as a diff (no changes)
./setup.sh --preset=minimal --yes   # Minimal, auto-confirm all prompts
./setup.sh --doctor                 # Health check of an existing install (read-only, exit 1 on a failure)
```

The script handles: directory creation, file copying with conflict detection, settings.json merge, placeholder variable replacement, and post-install verification.

`--dry-run` prints the change it would make to `~/.claude/settings.json` as a unified diff (or says it would create the file, or that nothing changes), and writes nothing. The diff can show lines you did not edit, because the merge writes JSON back with a 2-space indent and non-ASCII characters as `\u` escapes. `--doctor` checks an install you already have: Python 3, that settings.json parses, that every script a hook or the status line runs exists, that each installed hook passes `bash -n`, and that no placeholder is left. It changes nothing and exits 1 when a check fails. See [TROUBLESHOOTING.md](TROUBLESHOOTING.md#run-the-doctor-first).

**Requirements:** Bash + standard unix tools, and Python 3. `setup.sh` runs without Python (it then leaves an existing settings.json as it is and saves the template next to it as `settings.json.blueprint-template` for you to merge by hand), but 18 of the 21 hooks use Python 3 to read their JSON input, so `--doctor` reports a missing Python 3 as a failure. Works on macOS, Linux, and Windows (Git Bash).

---

## AI-Assisted Setup

Let Claude Code configure itself. Paste this into a Claude Code session:

```
I want to set up the Claude Code Blueprint from this repository.
Please help me:
1. Install the CLAUDE.md behavioral rules to ~/.claude/CLAUDE.md (global, applies to every project)
2. Set up hooks in my USER-LEVEL config at ~/.claude/hooks/ (NOT in the project directory)
3. Set up permissions in ~/.claude/settings.json (NOT in .claude/settings.json in the project)
If I already have a ~/.claude/CLAUDE.md or ~/.claude/settings.json, keep what is in them and add to them. Do not replace them.
Show me what you're doing at each step so I can learn.
IMPORTANT: Do NOT modify any project-level .claude/ directory. All hooks, permissions, and personal settings belong in ~/.claude/ (your home directory).
```

Claude Code will walk you through the setup interactively, creating files, explaining what each one does, and wiring everything together.

---

## Setup Checklist

After any setup method, verify these items:

- [ ] `CLAUDE.md` exists at ~/.claude/CLAUDE.md
- [ ] `~/.claude/hooks/` contains hook scripts (`ls ~/.claude/hooks/`)
- [ ] `~/.claude/settings.json` exists and is valid JSON
- [ ] `~/.claude/agents/` contains agent definitions (Standard, Core, or Full)
- [ ] `~/.claude/skills/` contains skill directories (Core or Full)
- [ ] Placeholder variables are replaced (`grep -rE '\{[A-Z_]+\}' ~/.claude/` returns nothing; `./memory/` is built-in, not a placeholder)
- [ ] Hooks pass syntax check (see Verify section below)

---

## Verify Your Setup

```bash
# Check hooks are installed
ls ~/.claude/hooks/*.sh 2>/dev/null | wc -l

# Syntax check all hooks
for f in ~/.claude/hooks/*.sh; do bash -n "$f" && echo "OK: $f"; done

# Validate settings.json
python3 -m json.tool ~/.claude/settings.json > /dev/null && echo "settings.json: valid"

# Check for unreplaced placeholders
grep -r './memory\|{PROJECTS_ROOT}' ~/.claude/ 2>/dev/null || echo "No placeholders remaining"

# Run the full hook test suite (from the blueprint repo)
cd claude-code-blueprint && bash hooks/test-hooks.sh
```

---

## Where Config Goes

| File Type | Location | Why |
|-----------|----------|-----|
| CLAUDE.md | `~/.claude/CLAUDE.md` | Global behavioral rules applied to every project on your machine |
| Hooks, settings, agents, skills, rules | `~/.claude/` | Personal/machine-specific; never commit |
| Memory | `~/.claude/projects/*/memory/` | Auto-generated; never commit |

For the full config placement guide with cross-platform paths, see [GETTING-STARTED.md](GETTING-STARTED.md#where-config-belongs-project-vs-personal).

---

## Upgrading from 1.2

The installer merges into `~/.claude/settings.json` and never removes entries, so remove these by hand (see [CHANGELOG.md](CHANGELOG.md) for why):

- The `PreCompact` entry of type `prompt` (keep the `precompact-state.sh` command entry)
- The whole `PostCompact` block
- The `PostToolUseFailure` prompt entry and its old `mcp__*` matcher
- `env.CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS` (keep it only if you use agent teams)
- `effortLevel`

---

## Troubleshooting

**Hooks not firing?** Check that `~/.claude/settings.json` has the hooks wired under the correct event names. See [TROUBLESHOOTING.md](TROUBLESHOOTING.md#hooks-arent-firing).

**Permission denied on setup.sh?** Run `chmod +x setup.sh` or use `bash setup.sh` directly.

**Windows: line ending issues?** Run `git config --global core.autocrlf input` and re-clone. See [GETTING-STARTED.md](GETTING-STARTED.md#windows-notes).

**settings.json merge failed?** The template was saved as `settings.json.blueprint-template`. Merge hooks and permissions manually.
