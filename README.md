<div align="center">

# Claude Code Blueprint

**Prevent the most common AI coding mistakes: a library of ready-to-copy files (CLAUDE.md, hooks, agents) you mix into your own project to make Claude Code more reliable.**

60 seconds to start. Copy one file. Add more as your project grows. Works with any language, any framework, any skill level.

[![Install Test](https://github.com/faizkhairi/claude-code-blueprint/actions/workflows/install-test.yml/badge.svg)](https://github.com/faizkhairi/claude-code-blueprint/actions/workflows/install-test.yml)
[![Stars](https://img.shields.io/github/stars/faizkhairi/claude-code-blueprint?style=flat)](https://github.com/faizkhairi/claude-code-blueprint)
[![Forks](https://img.shields.io/github/forks/faizkhairi/claude-code-blueprint?style=flat)](https://github.com/faizkhairi/claude-code-blueprint/network/members)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Claude Code](https://img.shields.io/badge/Claude%20Code-compatible-blueviolet)](https://docs.anthropic.com/en/docs/claude-code)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](CONTRIBUTING.md)

**12 agents** · **22 skills** · **21 hooks** · **6 rules**, copy only what you need, or install a preset (minimal / standard / core / full)

<sub>[English](README.md) · [日本語](i18n/README.ja.md) · [한국어](i18n/README.ko.md) · [简体中文](i18n/README.zh.md) · [繁體中文](i18n/README.zh-TW.md) · [Français](i18n/README.fr.md) · [Deutsch](i18n/README.de.md) · [Русский](i18n/README.ru.md) · [Español](i18n/README.es.md) · [Português (Brasil)](i18n/README.pt-BR.md) · [Bahasa Indonesia](i18n/README.id.md)</sub>

<img src="assets/walkthrough.gif" alt="Claude Code Blueprint Walkthrough" width="680">

</div>

---

> **Heads up before you copy:** This is a reference repo, not a project template. You'll copy files OUT of it into your own project. Don't run Claude Code inside this repository (it'll load this blueprint's CLAUDE.md instead of yours). See [GETTING-STARTED.md](GETTING-STARTED.md) for the full walkthrough.
>
> For AI assistants working in this repo: see [AGENTS.md](AGENTS.md) for orientation.

---

## Quick Start

**Do this first.** Install one file and you're done in 60 seconds:

```bash
# Installs globally for every project (bash or zsh)
if [ -e ~/.claude/CLAUDE.md ]; then echo "You already have ~/.claude/CLAUDE.md. Nothing changed."; else mkdir -p ~/.claude && curl -fsSL -o ~/.claude/CLAUDE.md.part https://raw.githubusercontent.com/faizkhairi/claude-code-blueprint/main/CLAUDE.md && mv ~/.claude/CLAUDE.md.part ~/.claude/CLAUDE.md; fi
```

Already have a `CLAUDE.md`? The command leaves it as it is. Open [ours](CLAUDE.md) and copy the rules you want into yours.

That gives Claude Code four behavioral rules that prevent the most common AI coding mistakes: **Verify-After-Complete** · **Diagnose-First** · **Plan-First** · **Verify-Before-Exit-Plan**, applied to every project on your machine. That's the whole first step; try it, then come back for more. See [where config belongs](GETTING-STARTED.md#where-config-belongs-project-vs-personal) if you also want project-specific conventions.

<details>
<summary><strong>Want more than CLAUDE.md?</strong> (hooks, agents, settings)</summary>

Once CLAUDE.md is working, add the rest. Easiest path: run the installer from a cloned/forked copy:

```bash
./setup.sh --preset=standard
```

Or let Claude do it: paste into a Claude Code session: *"Set up the Claude Code Blueprint. Install CLAUDE.md to ~/.claude/CLAUDE.md, set up hooks and settings in ~/.claude/. Show me each step. If I already have a CLAUDE.md or settings.json, keep what is in them and add to them; do not replace them."*

For every install option (fork / clone / cherry-pick / presets) plus a verification checklist, see **[SETUP.md](SETUP.md)**.
</details>

**New to Claude Code, or want the guided version?** The **[beginner guide](GETTING-STARTED.md)** walks you through the same thing step by step. Curious who this is for? See [Who Is This For](#who-is-this-for) below.

If this saved you a redo, [a star](https://github.com/faizkhairi/claude-code-blueprint) helps other people find it.

---

## What It Costs You (Token Budget)

Every file you copy is a recurring per-session context cost. Here is what each component costs and when it loads, so you can decide what to add. Numbers are measured from the actual files (~4 characters per token):

| Component | Token Cost | When It Loads |
|-----------|-----------|---------------|
| **CLAUDE.md** | ~3,400 | Every session start |
| **An always-on rule** (session-lifecycle) | ~770 | Every session |
| **A path-scoped rule** (testing, schema, api) | ~1,070-1,670 | Only when editing matching files, otherwise **zero** |
| **A skill** (review-full, test-check, deploy-check) | ~540-1,490 | Only when its trigger phrase is used |
| **Hooks** (all of them) | **Almost none** | They run outside Claude's context; only the short notes some of them send back use tokens |
| **An agent** (per spawn) | Full context window | Only when you invoke it |

**The economics:** hooks cost almost no tokens, and path-scoped rules cost nothing until you touch a matching file. With the minimal preset the recurring baseline is just CLAUDE.md (~3,400 tokens, roughly 2-7% of a typical session); the full preset keeps ~6,800 tokens in context ([per preset](docs/BENCHMARKS.md#always-loaded-per-preset)). A single prevented redo cycle saves far more than that. See the [full breakdown and savings math](docs/BENCHMARKS.md#token-cost-per-component).

---

## Who Is This For?

**Any developer, any framework, any skill level.** The blueprint configures Claude Code's behavior; it doesn't care what language or framework your project uses.

| You Are | Start Here | Time to Value |
|---------|-----------|---------------|
| **Complete beginner** | [Start Here](GETTING-STARTED.md#new-to-claude-code-start-here) | 1 minute: just copy CLAUDE.md |
| **Solo dev, small project** | [CLAUDE.md](CLAUDE.md) + 2 hooks | 5 minutes |
| **Small startup (2-5 devs)** | Above + shared rules + 2-3 agents | See [Team Setup](GETTING-STARTED.md#setting-up-for-teams) |
| **Established team (5+ devs)** | Full blueprint, adapted | Fork, customize, commit shared config |
| **Learning to code** | [GETTING-STARTED.md](GETTING-STARTED.md) only | Ignore agents/skills/memory until comfortable |
| **Coming from another tool** | [CROSS-TOOL-GUIDE.md](docs/CROSS-TOOL-GUIDE.md) | Concepts transfer; see *Copilot/Cursor in depth* sections |

### Your Progression

Grow as you need to: start with CLAUDE.md (above), add a few hooks, then add agents/skills/rules as your workflow matures. The `core` preset is a good middle step. The exact order is in the [Recommended adoption path](#recommended-adoption-path) below, and [Presets](docs/PRESETS.md) has ready-to-copy configurations for each tier.

---

## What Makes This Different

Other repos dump dozens of agents on you. We give you **12**, and explain why each one exists.

| This Blueprint | Generic Config Repos |
|---------------|---------------------|
| Every component has a [battle story](docs/WHY.md) explaining why it exists | Configs without context |
| [4 behavioral rules](CLAUDE.md) that prevent AI coding mistakes | Lists of settings to copy |
| [Cross-tool guide](docs/CROSS-TOOL-GUIDE.md) for 10 other tools (Copilot, Cursor, Cline, Roo Code, OpenCode, and more) | Single-tool only |
| [Beginner-friendly](GETTING-STARTED.md) with 6 adoption personas | Assumed expertise |
| [Smoke-tested hooks](hooks/test-hooks.sh) with over 1,000 automated checks | Untested scripts |
| Safety-first: [config placement guide](GETTING-STARTED.md#where-config-belongs-project-vs-personal), privacy warnings, [graceful degradation](agents/README.md#agents-are-not-infallible) | No safety guidance |
| [Framework-agnostic](FAQ.md#what-framework-or-language-does-this-work-with): works with any language and stack | Assumes a specific language/framework |

---

## What's Inside

<details>
<summary><strong>12 Agents</strong>: Specialized subagents with model tiering (opus/sonnet/haiku)</summary>

&nbsp;

| Agent | Model | Role |
|-------|-------|------|
| project-architect | opus | System design, architecture decisions, technology choices |
| backend-specialist | sonnet | API endpoints, services, database operations, middleware |
| frontend-specialist | sonnet | UI components, state management, forms, styling |
| code-reviewer | sonnet | Code quality, patterns, best practices (read-only by intent) |
| security-reviewer | sonnet | OWASP Top 10, auth flaws, injection attacks (read-only by intent) |
| db-analyst | sonnet | Schema analysis, query optimization, migration planning (read-only by intent) |
| devops-engineer | sonnet | Deployment configs, CI/CD, Docker, infrastructure (read-only by intent) |
| qa-tester | sonnet | Unit tests, integration tests, E2E tests |
| verify-plan | sonnet | 7-point mechanical plan verification (read-only by intent) |
| docs-writer | haiku | README, API docs, changelogs, architecture docs |
| architecture-reviewer | sonnet | Dependency direction, god files, dead code, modularity (read-only by intent) |
| memory-curator | sonnet | Audits your memory directory for orphans, index drift, broken links, stale entries (report-only) |

"Read-only by intent" means `permissionMode: plan`, which holds only when your main session runs in default or dontAsk mode; agents that set `memory` can still write. See [agents/README.md](agents/README.md) for permission modes, relative cost tiers, frontmatter fields, and maxTurns. The `opus`, `sonnet` and `haiku` aliases resolve to the newest model in each family on the Anthropic API, so agent files need no edit when a new model ships.

</details>

<details>
<summary><strong>22 Skills</strong>: Natural-language-triggered workflows (each also runs as a `/name` command)</summary>

&nbsp;

| Category | Skills | Triggers |
|----------|--------|----------|
| Code Quality | review-full, review-diff | "is this secure?", "scan diff", "check for vulnerabilities" |
| PR Review | pr-review | "review this PR", "review PR #N", "post a PR review" |
| Testing | test-check, e2e-check | "run the tests", "browser test", "are tests passing?" |
| Deployment | deploy-check | "deploy", "push to prod", "ready to ship" |
| Planning | sprint-plan, elicit-requirements, self-audit | "let's build", "new feature", "audit yourself", "did you check everything?" |
| Impact Analysis | blast-radius | "blast radius", "what does this break?", "who uses this?" |
| Delivery Documents | delivery-docs | "what project documents are missing?", "write the handover report", "risk log" |
| Session | load-session, save-session, session-end, save-diary | Session start/end, "save", "bye", "done" |
| Project | scaffold-project, register-project, status, changelog | "new project", "status", "changelog" |
| Database | db-check | "check the schema", "validate models" |
| Debugging | diagnose-before-finding | "diagnose", "root cause", "is this a bug?", "must fix" |
| Utilities | tech-radar | "what's new?", "should we upgrade?" |

See [skills/README.md](skills/README.md) for customization and placeholder variable setup.

</details>

<details>
<summary><strong>21 Hooks</strong>: Deterministic lifecycle automation (always fire, unlike CLAUDE.md rules which the model can deprioritize)</summary>

&nbsp;

| Event | Hook | Purpose |
|-------|------|---------|
| SessionStart | session-start.sh | Inject workspace context |
| InstructionsLoaded | instructions-loaded.sh | Log which rules loaded and why |
| PreToolUse (Bash, PowerShell) | block-git-push.sh | Block pushes to domains you list (blocks no real server until you add one) |
| PreToolUse (Bash, PowerShell) | pre-commit-secret-scan.sh | Block commits containing secrets |
| PreToolUse (Write/Edit) | protect-config.sh | Guard linter/build configs |
| PreToolUse (Write/Edit) | protect-claude-settings.sh | Confirm edits to safety keys in your own settings.json, and flag no-op allow rules for protected paths |
| PreToolUse (Write/Edit/Bash) | agent-write-guard.sh | Keep read-only agents read-only in every permission mode |
| PreToolUse (ExitPlanMode) | guard-exit-plan.sh | Deny leaving plan mode until the plan carries its self-audit |
| PostToolUse (Write/Edit) | notify-file-changed.sh | Verify reminder |
| PostToolUse (Write/Edit) | no-dash-check.sh | Warn on a prose-style violation (example: em-dashes) |
| PostToolUse (Bash) | post-commit-review.sh | Post-commit review |
| PostToolUse (Agent/Task) | verify-subagent-findings.sh | Treat subagent findings as hypotheses to verify |
| PostToolUse (all tools) | context-budget.sh | Warn once at 60% and 85% of the context budget, read from the transcript |
| PostToolUseFailure (MCP) | mcp-failure-hint.sh | Fallback guidance when an MCP tool fails |
| PreCompact | precompact-state.sh | Serialize state to disk + tell the compaction summary what to keep |
| Stop | cost-tracker.sh + session-checkpoint.sh | Metrics + state save |
| Stop | stop-verify-ran.sh | Send Claude back once when it changed code and ran no check after that |
| StopFailure (opt-in) | limit-resume.sh | Resume a session by itself after the 5-hour usage limit resets |
| SessionEnd | session-checkpoint.sh | Guaranteed final save |

2 of them are utility scripts: `verify-mcp-sync.sh` (MCP config checker) and `status-line.sh` (branch/project status), both deployed by the full preset. There is also a companion tool `check-no-dash-file.py` (a pre-post prose sanitizer for the `no-dash-check.sh` hook). The last file in the folder is `test-hooks.sh`, the local test harness, run via `bash hooks/test-hooks.sh` to verify all hooks. It's the only one not deployed to `~/.claude/hooks/`, and isn't counted in the "21 hooks" total.

Run `bash hooks/test-hooks.sh` to verify all hooks pass (over 1,000 automated checks).

See [hooks/README.md](hooks/README.md) for the full lifecycle, testing guide, and design principles.

</details>

<details>
<summary><strong>6 Rules</strong>: Path-scoped behavioral constraints (load only when editing matching files)</summary>

&nbsp;

| Rule | Activates On | Purpose |
|------|-------------|---------|
| api-endpoints | `**/server/api/**/*.{js,ts}` | API route conventions |
| database-schema | `**/prisma/**`, `**/drizzle/**`, `**/migrations/**` | Schema design patterns |
| testing | `**/*.test.*`, `**/*.spec.*` | Test writing conventions |
| testing-general | `**/*.test.*`, `**/*.spec.*` | Framework-agnostic testing conventions (companion to testing) |
| session-lifecycle | Always | Session start/end behaviors |
| memory-session | `**/memory/**` | Memory repository session management |

See [rules/README.md](rules/README.md) for creating custom rules.

</details>

**Also included:**

| Component | Purpose |
|-----------|---------|
| [**CLAUDE.md**](CLAUDE.md) | Battle-tested behavioral rules template |
| [**Settings Template**](examples/settings-template.json) | Full hook + permission configuration. The allow list pre-approves interpreters and network tools, so review it |
| [**Memory System**](memory/) | Built-in opt-in: Claude remembers preferences and session context across runs (git-ignored for privacy) |

---

## Philosophy

1. **Hooks for enforcement, CLAUDE.md for guidance**: Hooks fire deterministically every time. CLAUDE.md instructions are followed most of the time, but not guaranteed; the model can forget or deprioritize a rule. If something MUST happen, make it a hook.

2. **Agent-scoped knowledge, not global bloat**: Design principles live in the frontend agent, not in every session's context. Security patterns live in the security-reviewer, not in CLAUDE.md.

3. **Context is currency**: Every token loaded into context is a token not available for your code. Keep MEMORY.md under 100 lines. Extract to topic files. Use path-scoped rules so irrelevant rules don't load.

4. **Hooks are free, context is cheap**: The 21 hook scripts cost almost no tokens (they run outside Claude's context, and only the short notes some send back use any). CLAUDE.md adds ~3,400 tokens per session, roughly 2-7% of a typical session. The blueprint saves more tokens than it costs by preventing redo cycles. See [BENCHMARKS.md](docs/BENCHMARKS.md#token-cost-per-component).

5. **Battle-tested over theoretical**: Every rule in this repo exists because something went wrong without it. The "WHY" matters more than the "WHAT".

---

## Getting Started

[Quick Start](#quick-start) above is the fast path: copy `CLAUDE.md` and you're going in 60 seconds. For the next step, pick the doc that fits you: **new to Claude Code?** Read **[GETTING-STARTED.md](GETTING-STARTED.md)** (concepts + a guided walkthrough). **Just want the install commands and presets?** Go straight to **[SETUP.md](SETUP.md)** (every option + a verification checklist). To remove it later, follow [Uninstall](SETUP.md#uninstall).

Then grow into the rest with this order:

### Recommended adoption path

1. **Start with [CLAUDE.md](CLAUDE.md)**: the behavioral rules template. Biggest impact with zero setup.
2. **Add 2-3 hooks**: [`protect-config.sh`](hooks/protect-config.sh) + [`notify-file-changed.sh`](hooks/notify-file-changed.sh) + [`cost-tracker.sh`](hooks/cost-tracker.sh). Copy to `~/.claude/hooks/` and wire into [`settings.json`](examples/settings-template.json).
3. **Read [WHY.md](docs/WHY.md)** to understand the reasoning; adapt, don't blindly copy.
4. **Add agents** as your workflow matures, starting with `verify-plan` and `code-reviewer`.
5. **Set up the [memory system](memory/)** when you need cross-session persistence, opt-in during `./setup.sh` (answer Y).

---

## Deep Dives

| | | |
|:--|:--|:--|
| **[Architecture](docs/ARCHITECTURE.md)** | **[Settings Guide](docs/SETTINGS-GUIDE.md)** | **[Battle Stories](docs/WHY.md)** |
| System design, hook lifecycle, component relationships | Every env var, permission, and hook explained with rationale | The incidents and lessons behind every component |
| **[Benchmarks](docs/BENCHMARKS.md)** | **[Presets](docs/PRESETS.md)** | **[Cross-Tool Guide](docs/CROSS-TOOL-GUIDE.md)** |
| Token savings, cost impact, quality metrics | Ready-to-copy configs for solo, team, and CI/CD | Copilot, Cursor, Cline, Roo Code, OpenCode, and more (10 other tools) |
| **[FAQ](FAQ.md)** | **[Getting Started](GETTING-STARTED.md)** | **[Troubleshooting](TROUBLESHOOTING.md)** |
| Top community questions answered | From zero to productive in 30 minutes | Common issues and fixes |
| **[Setup Guide](SETUP.md)** | **[Case Studies](docs/CASE-STUDIES.md)** | **[Roadmap](docs/ROADMAP.md)** |
| Automated installer + verification checklist | Adopter stories and before/after metrics (first entry is the maintainer's own; adopter submissions welcome) | Project direction and what's next |
| **[Self-Monitoring](docs/SELF-MONITORING.md)** | | |
| Optional patterns: gitleaks pre-commit + memory-curator agent | | |

---

## Common Questions

**Here with one problem?** Each page has the answer first, then steps to copy:

- [How do I stop Claude Code from pushing to main?](docs/guides/stop-claude-code-pushing-to-main.md)
- [How do I stop Claude Code from committing secrets?](docs/guides/stop-claude-code-committing-secrets.md)
- [How do I stop Claude Code from deleting my files?](docs/guides/stop-claude-code-deleting-files.md)
- [How do I make Claude Code check its work before saying "done"?](docs/guides/make-claude-code-check-its-work.md)
- [What should I put in CLAUDE.md?](docs/guides/what-to-put-in-claude-md.md)
- [Can a hidden prompt or a subagent change my files, and how do I keep an agent read-only?](docs/guides/keep-a-claude-code-agent-read-only.md)

**Works with my framework?** Yes. The blueprint is framework-agnostic: it configures Claude Code, not your stack. [More...](FAQ.md#what-framework-or-language-does-this-work-with)

**Too advanced for me?** No. Start with one file (CLAUDE.md). Add more only when you need it. [More...](FAQ.md#im-a-juniorintermediate-developer-is-this-for-me)

**Which plan do I need?** Works on Pro, Max, Team, Enterprise, and API. Hooks are free on all plans. [More...](FAQ.md#which-claude-code-plan-do-i-need-does-this-work-with-pro--max--api)

**A colleague sent you this?** Start here: [quickstart for referrals](FAQ.md#a-colleague-sent-me-this-link-what-do-i-do-first).

---

<details>
<summary><strong>Plugin Compatibility</strong></summary>

&nbsp;

This blueprint is designed as a **standalone configuration**; no plugins required. In fact, plugins can interfere with a custom setup:

**Known issues:**
- **Plugins that modify CLAUDE.md** may overwrite your custom behavioral rules
- **Plugins that add hooks** on the same events (e.g., Stop, PreToolUse) will stack with your hooks; this can cause slowdowns or conflicting instructions
- **Plugins that inject context** consume tokens from your context window, leaving less room for your agents and memory system
- **MCP server plugins** work well alongside this setup: they add tools, not rules, so there's no conflict

**Optional: the four guard hooks as a plugin.** If you want only the guards (block-git-push, pre-commit-secret-scan, protect-config, protect-claude-settings) and not the rest, install them from this repo's own marketplace:

```
/plugin marketplace add faizkhairi/claude-code-blueprint
/plugin install blueprint-guards@claude-code-blueprint
```

The plugin carries hooks only: no CLAUDE.md, agents, skills or rules. Pick one path for the guards: if `setup.sh` already wired them into `~/.claude/settings.json`, enabling the plugin too runs each guard twice, and `bash setup.sh --doctor` warns about it. block-git-push's list of blocked domains holds only the placeholder `internal.example.com` until you set your own with `/plugin configure blueprint-guards@claude-code-blueprint`. Until then it blocks no push to a real server. Details: [plugins/blueprint-guards](plugins/blueprint-guards/README.md).

**Optional: two tested skills as a plugin.** `diagnose-before-finding` checks a finding before Claude calls it a bug. `elicit-requirements` asks what a feature must do before Claude builds it.

```
/plugin marketplace add faizkhairi/claude-code-blueprint
/plugin install faizkhairi-claude-code-blueprint@claude-code-blueprint
```

It holds the two skills as plain text: no hooks, scripts or servers. If `setup.sh` already copied these skills, skip the plugin, or Claude Code lists each twice. Test results: [plugins/blueprint-skills](plugins/blueprint-skills/README.md).

**Recommendation:** If you adopt this blueprint, audit your installed plugins and disable any that:
1. Override CLAUDE.md or settings.json hooks
2. Inject prompts on SessionStart (conflicts with your session-lifecycle rule)
3. Add broad permissions that bypass your permission restrictions

Custom setup > generic plugins, because your setup encodes YOUR project's domain knowledge. A plugin can't know your architecture, your team's conventions, or your production constraints.

</details>

---

## Acknowledgments

The memory system pattern in this blueprint was inspired by [Project-AI-MemoryCore](https://github.com/Kiyoraka/Project-AI-MemoryCore) by Kiyoraka, a comprehensive AI memory architecture with 11 feature extensions (LRU project management, memory consolidation, echo recall, and more). If you want a deeper, more feature-rich memory system than the lean built-in version here, check out that project.

**How they differ:** This blueprint covers the *full Claude Code configuration* (agents, skills, hooks, rules, settings) and ships a built-in opt-in memory in `memory/`. Project-AI-MemoryCore goes deep on the memory layer specifically; they're complementary, not competing.

## Press

Writing about the blueprint? [PRESS.md](PRESS.md) has descriptions, facts and images you can reuse.

## License

MIT
