# Contributing to Claude Code Blueprint

Thank you for taking the time to contribute. This blueprint is a living reference, and contributions from real-world Claude Code usage make it more valuable for everyone.

## Table of Contents

- [What We Welcome](#what-we-welcome)
- [What We Don't Accept](#what-we-dont-accept)
- [How to Contribute](#how-to-contribute)
- [File Naming Conventions](#file-naming-conventions)
- [Testing Your Contribution](#testing-your-contribution)
- [PR Guidance](#pr-guidance)
- [Code of Conduct](#code-of-conduct)

---

## What We Welcome

### New Battle Stories
Additions to `docs/WHY.md` that document a real incident: what went wrong, what was learned, and what component was built as a result. The more specific and grounded in an actual problem, the better.

### Hook Scripts
Shell scripts for `hooks/` that automate lifecycle events (SessionStart, PreToolUse, PostToolUse, Stop, SessionEnd, etc.). Must be general-purpose, not tied to a specific project, company, or environment. Before submitting, run `bash hooks/test-hooks.sh`: every hook must pass the smoke suite (exit 0 on empty, malformed, and missing-field stdin). This suite also runs in CI on every pull request (the `hook-tests` job), so a hook that fails the smoke suite blocks merge.

### Agent Templates
New `.md` files for `agents/` that define a specialized subagent role. Should include a clear `description` field (for Claude's tool selection), a well-scoped system prompt, and an appropriate model tier recommendation. Adding one changes a published total, so run `bash tests/count-check.sh` before submitting (see [Component Counts](#component-counts) below).

### Skill Templates
New skill directories under `skills/` with a `SKILL.md` entry point. Skills should trigger from natural language through a precise `description` (they are also runnable as `/name`), and should solve a problem that recurs across projects. Adding one changes a published total, so run `bash tests/count-check.sh` before submitting, and add the directory to `SKILL_DIRS` in `setup.sh` so the installer actually ships it.

### Component Counts
Totals like "12 agents" appear in the README, its translations, `AGENTS.md`, `PRESS.md`, the docs, the HTML card sources, and the `setup.sh` menu. Adding a component makes every one of those copies stale at once.

Before submitting, run:

```bash
bash tests/count-check.sh
```

It derives each total from the filesystem and the installer's own arrays, then names every document that disagrees, with a file and line for each. A thirteenth agent produces seventeen failures across thirteen files, which is the checklist to work through. This runs in CI on every pull request (the `count-check` job) and is a required check, so a stale count blocks merge.

The same script also has an "i18n table parity" section: the hooks table and the skills table in every `i18n/README.<lang>.md` must list the same hook scripts and skill names, in the same order, as the English `README.md`. When you add a hook or skill row to the English tables, add the matching row to every translation (translate the Purpose or Triggers text, keep the script and skill names verbatim) or the guard names the file and the missing entries.

A last section checks that every skills table (the English README, every translation and `skills/README.md`) and the `SKILL_DIRS` list in `setup.sh` name exactly the directories under `skills/`. A new skill directory therefore needs a row in each table and an entry in `SKILL_DIRS`; the failure lists what is missing, extra or listed twice.

Two failure modes are worth knowing:

- `MISSING_ANCHOR` means the guard could not find the text it expected. The document was reworded, so update the binding in `tests/count-check.sh` rather than the count.
- `AMBIGUOUS` means the anchor matched more than one line. Usually a half-finished edit left two copies of a sentence.

### Adding a translation
Translations live in `i18n/README.<lang>.md` (for example `README.it.md` or `README.pt-BR.md`). Only the README is translated; the deep-dive docs stay in English. To add one:

1. Translate the current English `README.md`. Keep the `##` section headers in English so anchor links work in every language. Keep hook event names, script names, skill names and agent names verbatim, in the same table rows and order. Keep every number, and prefix relative links with `../`.
2. Add the file to `I18N_LATIN` in `tests/i18n-files.sh` if it writes four-digit token figures with no separator (`~3300`, not `~3,300`), as the Latin and Cyrillic translations do, because a comma is the decimal mark in most of those languages. A language that keeps the comma separator (`~3,300`, the CJK ones) goes in `I18N_CJK` and also needs its own bindings in both scripts, whatever parentheses it uses (Korean writes ASCII ones); `tests/count-check.sh` says so if they are missing. Both guard scripts read this list, and `tests/count-check.sh` fails if any file under `i18n/` is missing from it.
3. Add a link to the new file on the language line near the top of every README, the English one included (the line sits inside `<sub>`, links separated by ` · `). Each README's line must link every README, itself included, with the same labels in the same order as the English line: copy it, then use `../README.md` for English and drop the `i18n/` prefix.
4. In `PRESS.md`, add a row for the new language to the "Tagline in each language" table: the same label and link as on `README.md`'s language line (with the `i18n/` prefix), then the bold line 5 of your file without the `**`. Also raise the README languages count in the fact sheet and in the about-150-words description. Whenever a README's line 5 changes, update its row too.
5. Run `bash tests/count-check.sh` and `bash tests/token-budget.sh`. A `MISSING_ANCHOR` for your file means a counted phrase was worded differently from the patterns the scripts know; either rephrase it to match a sibling translation or add a binding for it. A line like `says 3,300, expected 3300` means a figure is written in the wrong format for its group.

### Releases (maintainers)
A release commit adds the `## [x.y.z] - YYYY-MM-DD` heading to `CHANGELOG.md` and, in the same commit, updates the "Latest release" row in `PRESS.md` and `version` and `date-released` in `CITATION.cff` to match. `tests/count-check.sh` fails until all three agree.

### Token Budget
`CLAUDE.md` loads into every session, so its size is a published cost: the README, its translations, `GETTING-STARTED.md`, `FAQ.md`, `docs/BENCHMARKS.md` and `docs/CASE-STUDIES.md` state its token figure and the share of a session it takes. If you edit `CLAUDE.md`, a rule, or a skill, run:

```bash
bash tests/token-budget.sh
```

It prints what each preset keeps in context and fails when a published figure no longer matches the files (the `CLAUDE.md` figure must be the measurement rounded to the nearest 100, and every percentage and count must be exact; other sizes may be within 10%), or when `CLAUDE.md` reaches 200 lines or the byte ceiling set in the script. Growing past the ceiling is allowed when it is deliberate: raise `CLAUDE_MD_MAX_BYTES` in the same pull request and update the figures it names. It runs in the `count-check` job, and reports `MISSING_ANCHOR` and `AMBIGUOUS` the same way.

### Cross-Tool Mappings
Additions to `CROSS-TOOL-GUIDE.md` mapping a Claude Code concept to its equivalent in Copilot, Cursor, Cline, Roo Code, OpenCode, Codex CLI, Gemini CLI, Amazon Q, Windsurf, Aider, or other AI coding tools.

### Bug Fixes
Corrections to broken scripts, incorrect instructions, misleading documentation, or commands that don't work on a supported platform (macOS, Linux, Windows/WSL).

### Documentation Improvements
Clarifications, expanded explanations, better examples, or corrections to any `.md` file. Typo fixes are welcome.

---

## What We Don't Accept

- **Project-specific configurations**: `.env` files, database URLs, internal hostnames, team-specific conventions that don't generalize
- **Untested components**: Hooks, agents, or skills that haven't been run against real Claude Code sessions
- **Promotional content**: Links to paid tools, commercial products, or self-promotional material unrelated to the blueprint's purpose
- **Platform-only solutions**: Scripts that only work on one OS without a stated reason or fallback
- **Credentials of any kind**: API keys, tokens, passwords, or connection strings (even example/fake ones that could be mistaken for real)

---

## How to Contribute

### 1. Fork the repository

```bash
git clone https://github.com/your-username/claude-code-blueprint.git
cd claude-code-blueprint
```

### 2. Create a feature branch

Use a descriptive branch name:

```bash
git checkout -b add/hook-cost-limiter
git checkout -b fix/notify-hook-windows-path
git checkout -b docs/battle-story-context-bleed
```

### 3. Make your changes

Follow the naming conventions and structure outlined below.

### 4. Run the NDA sweep (required)

Before opening a PR, search your changes for anything that could be traced to a real person, company, or internal system:

```bash
# Check for internal URLs
grep -r "\.internal\." .
grep -r "localhost:[0-9]" .

# Check for company/project names that aren't the blueprint itself
# Replace YOURCOMPANY with actual names you may have accidentally included
grep -ri "YOURCOMPANY" .
```

Remove or genericize anything found.

### 5. Open a pull request

Use the PR template. Fill in all sections, especially the NDA checklist.

---

## File Naming Conventions

| Component | Convention | Example |
|-----------|-----------|---------|
| Agents | `kebab-case.md` | `agents/security-reviewer.md` |
| Hooks | `kebab-case.sh` | `hooks/cost-tracker.sh` |
| Skills | `skill-name/SKILL.md` | `skills/save-session/SKILL.md` |
| Rules | `kebab-case.md` | `rules/session-lifecycle.md` |
| Examples | `descriptive-name.json` or `.md` | `examples/settings-template.json` |

### Agent file structure

```markdown
---
name: agent-name
description: One sentence used by Claude for tool selection. Be specific about when this agent should be invoked.
model: opus  # or sonnet, haiku (shorthand; Claude Code resolves to full model IDs)
---

[System prompt content]
```

### Skill file structure

Skills live in a named directory under `skills/`:

```
skills/
  my-skill/
    SKILL.md       # Entry point: trigger phrase + instructions
    helpers.md     # Optional supporting content
```

### Hook script conventions

- Use `#!/bin/bash` as the shebang (consistent with all existing hooks)
- Exit 0 on success, non-zero to block (for PreToolUse hooks that enforce policy)
- Write errors to stderr: `echo "Error: ..." >&2`
- Include a comment block at the top explaining when the hook fires and what it does

---

## Testing Your Contribution

### Hooks

1. Wire the hook into a local `settings.json` under the appropriate event
2. Trigger the event in a real Claude Code session
3. Confirm the hook fires and produces the expected behavior
4. Test on at least one platform (macOS, Linux, or Windows/WSL)

### Agents

1. Add the agent file to `~/.claude/agents/`
2. In a Claude Code session, invoke the agent explicitly or rely on description-based selection
3. Confirm the agent behaves within its scoped role and doesn't bleed into unintended areas

### Skills

1. Place the skill directory under `~/.claude/skills/`
2. In a Claude Code session, use natural language that should trigger the skill
3. Confirm the skill executes correctly end-to-end

### Automated checks (run these before opening a PR)

The sections above cover manual testing in a live session. These seven suites run in CI on every pull request and all are required checks, so a failure blocks merge:

```bash
bash hooks/test-hooks.sh    # hook smoke suite
bash tests/count-check.sh   # published component counts
bash tests/pin-check.sh     # every workflow action pinned by commit SHA
bash tests/token-budget.sh  # published token figures, CLAUDE.md size limits
bash scripts/build-plugin.sh --check  # both plugins match their sources
bash tests/plugin-hooks.sh  # plugin hooks.json commands on deny and allow fixtures
bash tests/ask-rules.sh     # the template's ask rules against real commands
```

A no-argument `bash hooks/test-hooks.sh` runs every section. To run the section you are working on, pass `--section` or set `TEST_SECTIONS`: `bash hooks/test-hooks.sh --section 9`, or `TEST_SECTIONS=9,10 bash hooks/test-hooks.sh`. `--section` may be repeated, and one value may be a comma list (`--section 9,10`). When both the option and the variable are set, the run includes every section named by either. The section numbers are the `# N.` section headers in `hooks/test-hooks.sh` (1 to `LAST_SECTION`, set near the top of the script). A new section raises `LAST_SECTION`, puts its `# N.` header on the line right after its own `if section_selected N; then`, and keeps its cases before the matching `fi`. Until the headers, the wrappers and `LAST_SECTION` agree, every run exits 2. A partial run prints a `Sections run:` line in the summary, after PASS, FAIL and SKIP. The `hook-tests` job calls the script with no selector, so that job stays a full run.

If you add or change a `uses:` line in a workflow, pin it as `owner/repo@<40-character sha> # v1.2.3`. Resolve the SHA with `git ls-remote https://github.com/<owner>/<repo> 'refs/tags/<tag>' 'refs/tags/<tag>^{}'`; when a `^{}` line is printed (an annotated tag), its SHA is the commit. Write every `uses:` block style, one per line; the guard fails flow-style forms. Dependabot keeps the workflow pins current.

If you change `block-git-push.sh`, `pre-commit-secret-scan.sh`, `protect-config.sh` or `protect-claude-settings.sh`, or their entries in `examples/settings-template.json`, run `bash scripts/build-plugin.sh` and commit the regenerated `plugins/blueprint-guards/` with your change; `--check` fails the PR otherwise. The same goes for `skills/diagnose-before-finding` and `skills/elicit-requirements`, which are copied into `plugins/blueprint-skills/`. That plugin may hold no hooks, scripts or servers. When you change the wording of one of these two skills, run its cases too: [tests/skill-evals](tests/skill-evals/README.md).

`tests/install-matrix.sh` exercises every installer preset. It is slower and also runs in CI, so run it when you have touched `setup.sh` or a preset array.

[tests/trap-evals](tests/trap-evals/README.md) compares plain Claude Code with the `full` preset on small jobs. It calls the real API, costs money and is not part of CI. Run it only on a disposable machine. The published results are in [docs/BENCHMARKS.md](docs/BENCHMARKS.md#tests-against-plain-claude-code).

### NDA sweep (mandatory for all contributions)

Before submitting:
- No real company names, project names, or internal product names
- No internal hostnames or IP addresses (including `*.internal`, `*.corp`, `*.lan`)
- No real personal names in example content
- No API keys, tokens, or credentials, even placeholder-looking ones
- Example output should use `your-project`, `your-company`, `example.com`, or similar generic values

---

## PR Guidance

Use the PR template provided at `.github/PULL_REQUEST_TEMPLATE.md`. Key requirements:

- **Title**: Use a verb phrase, for example `Add cost-limiter hook`, `Fix notify hook on Windows`, `Document battle story: context bleed`
- **Description**: What does this change and why?
- **NDA checklist**: All items must be checked before review begins
- **Related issues**: Link any issue this resolves with `Closes #N`

PRs without a completed NDA checklist will not be reviewed until it is filled in.

---

## Code of Conduct

This project follows the [Contributor Covenant v2.1](CODE_OF_CONDUCT.md). By participating, you agree to uphold these standards.
