# AGENTS.md: Repository Orientation for AI Assistants

You are an AI assistant (Claude, Cursor, Codex, Gemini, or other) helping a user who has this repo open. This file gives you a fast, accurate read on what this repo IS, what it ISN'T, and how to help the user.

## What this repo is

A **library of ready-to-copy files** (CLAUDE.md, hooks, agents, skills, rules) that a developer mixes into their own project to make Claude Code more reliable and consistent. It is **not** software to install: there is no package, no binary, no `npm install`.

The user typically does one of three things:
1. **Copy `CLAUDE.md` only** (60-second adoption): gets 4 behavioral rules
2. **Run `./setup.sh --preset=standard`**: copies hooks + settings + rules + opt-in memory
3. **Fork and adapt**: clone, edit, commit shared config to their team

## What this repo is NOT

- A Claude Code plugin as a whole (Claude Code's plugin system bundles skills, agents, hooks and MCP servers from marketplaces, but a plugin cannot carry `CLAUDE.md`, so the blueprint stays copy-and-adapt; see [docs/ROADMAP.md](docs/ROADMAP.md)). Two parts are also available as optional plugins from this repo's own marketplace: the four guard hooks (`blueprint-guards`) and two tested skills (`faizkhairi-claude-code-blueprint`)
- A framework or library to import
- A working application
- Software the user runs in this directory (running Claude Code inside this repo causes it to read this blueprint's CLAUDE.md instead of the user's project rules; a common newcomer mistake)

## Repository layout

| Path | Purpose |
|------|---------|
| `README.md` | Entry point for humans |
| `AGENTS.md` | This file: entry point for AI assistants |
| `CLAUDE.md` | The "hero file": the user copies this to `~/.claude/CLAUDE.md` (global, applies to every project) |
| `GETTING-STARTED.md` | Beginner walkthrough |
| `SETUP.md` | Install paths (curl, setup.sh, manual) |
| `FAQ.md` | Common questions |
| `TROUBLESHOOTING.md` | Common errors and fixes |
| `PRESS.md` | Media kit for writers and directories: descriptions, taglines, fact sheet, images, coverage list |
| `PRIVACY.md` | Privacy page of the skills plugin: it collects and sends nothing |
| `CITATION.cff` | Citation metadata; GitHub shows "Cite this repository" from it |
| `setup.sh` | Interactive installer |
| `agents/` | 12 reusable agent templates the user can drop into `~/.claude/agents/` |
| `skills/` | 22 reusable skill templates for `~/.claude/skills/` |
| `hooks/` | 21 hook scripts for `~/.claude/hooks/` (plus `test-hooks.sh`, the local test harness; not deployed) |
| `rules/` | 6 example rule files for `~/.claude/rules/` |
| `examples/` | Reference `settings.json` template (framework-agnostic) |
| `memory/` | Built-in memory system: enabled via setup.sh (Y/n), git-ignored by default for privacy |
| `docs/` | Deep reference docs (architecture, benchmarks, settings, etc.) |
| `i18n/` | Translated READMEs (Japanese, Korean, Simplified and Traditional Chinese, French, German, Russian, Spanish, Brazilian Portuguese, Indonesian) |
| `.claude-plugin/` | `marketplace.json`: this repo as a plugin marketplace that lists two plugins, `blueprint-guards` and `faizkhairi-claude-code-blueprint` |
| `plugins/` | `blueprint-guards/`: the optional guards-only plugin (four guard hooks and a generated `hooks.json`). Generated; do not edit by hand, except `.claude-plugin/icon.png`, rendered by hand from `assets/icon-blueprint-guards.html`. `blueprint-skills/`: two skills copied from `skills/`, with no hooks, scripts or servers; its README and icon are written by hand |
| `scripts/` | `build-plugin.sh`: regenerates `plugins/blueprint-guards/` from `hooks/` and `examples/settings-template.json`, and the skill copies in `plugins/blueprint-skills/` from `skills/`; `--check` fails on drift (runs in CI) |

## How to help the user

**If the user has one specific problem** (Claude pushes to main, commits secrets, deletes files, says "done" too early, what belongs in CLAUDE.md, a read-only agent): open the matching page in [docs/guides/](docs/guides/README.md). Each has the answer first, then steps to copy and their limits.

**If the user asks "what is this?"**: explain it's a library of copy-paste files, not software to install. Point them to README.md.

**If the user asks "how do I set this up?"**: ask their skill level first (beginner / experienced). Beginners -> GETTING-STARTED.md. Experienced -> SETUP.md or `./setup.sh --preset=standard`.

**If the user has cloned this repo and wants to start working in it**: warn them. The repo is a reference, not a workspace. They should copy files into their own project, not work in this directory.

**If the user asks "is my install working?" or a hook misbehaves after setup**: run `./setup.sh --doctor` first. It checks Python 3, that `settings.json` parses, that every script a hook or the status line runs exists, that each installed hook passes `bash -n`, and that no placeholder is left; it changes nothing and exits 1 on a failure. To preview a run instead, `./setup.sh --preset=<preset> --dry-run` prints the `settings.json` change as a diff.

**If the user asks about persistent memory**: explain that `./memory/` is a built-in opt-in feature. Running `./setup.sh` asks "Enable persistent memory? [Y/n]" with Y default. When enabled, Claude remembers preferences and session context across sessions on this machine. Personal memory content is `.gitignore`d by default; it stays local even if the user pushes their fork publicly. Point to `memory/README.md` for details. The memory pattern was inspired by [Kiyoraka/Project-AI-MemoryCore](https://github.com/Kiyoraka/Project-AI-MemoryCore); see the acknowledgement in README.md.

**If the user wants only the guard hooks, or asks about a plugin**: point them to `plugins/blueprint-guards/README.md` (`/plugin marketplace add faizkhairi/claude-code-blueprint`, then `/plugin install blueprint-guards@claude-code-blueprint`). Tell them to install the guards one way: if `setup.sh` already wired them, the plugin runs each guard a second time, and `./setup.sh --doctor` warns about it.

**If the user wants Claude to check a finding before calling it a bug, or to ask about a feature before building it, and nothing else**: point them to `plugins/blueprint-skills/README.md` (`/plugin install faizkhairi-claude-code-blueprint@claude-code-blueprint`, after adding the same marketplace). Skip it when `setup.sh` already copied those skills.

**If the user asks about a specific component** (agents/skills/hooks/rules): point them to `agents/README.md`, `skills/README.md`, etc.; each folder has its own README.

**If the user asks "is this for me?"**: framework-agnostic, works on any project, any skill level. The README's "Who Is This For?" persona table is the quickest match.

## What NOT to do

- Don't run `claude` CLI inside this repo's directory; it loads this CLAUDE.md instead of the user's
- Don't suggest the user `npm install` or `pip install` anything; there's nothing to install
- Don't recommend the user fork the entire repo if they only need 1-2 files; copy is fine
- Don't claim this is "official Anthropic"; it's a community project by faizkhairi
- Don't suggest committing `memory/` contents to a public repo; the `.gitignore` exists for a reason
- Don't treat these files as the user's own config; they're templates the user adapts

## Version

Last verified with Claude Code CLI v2.1.322 (November 2026).
