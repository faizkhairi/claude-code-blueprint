# Roadmap

This project evolves based on real-world usage and community feedback. If you want to influence the direction, open a [Discussion](https://github.com/faizkhairi/claude-code-blueprint/discussions/categories/ideas) or submit a PR.

The Claude Code Blueprint is a reference architecture for configuring Claude Code itself. It is intentionally framework-agnostic and tool-agnostic. Roadmap items must serve adoption, understanding, or community engagement around that mission. Items that contradict it (framework recipes, scaffolders, build tooling) are explicitly out of scope; see "Not Planned" below.

---

## Completed

- **FAQ.md**: 9 community questions answered (framework support, skill levels, plans, tools)
- **setup.sh**: Interactive installer with 4 presets (minimal/standard/core/full)
- **SETUP.md**: Action-focused setup guide with checklist and verification commands
- **Beginner accessibility**: Persona table above the fold, Level 1/2/3 progression, "Got This Link from a Colleague?" flow
- **Framework-agnostic signaling**: Hero subtitle, comparison table, GitHub topics and description updated
- **Cross-tool guide**: 10 other tools mapped (Copilot, Cursor, Cline, Roo Code, OpenCode, Codex CLI, Gemini CLI, Amazon Q, Windsurf, Aider)
- **Hook smoke tests**: over 1,000 automated checks in `hooks/test-hooks.sh` (run locally)
- **Translation parity check**: `tests/count-check.sh` fails CI when a translated README's hooks or skills table drifts from the English one (added after the translations fell six hook rows behind)
- **First case study**: the maintainer's own setup in [CASE-STUDIES.md](CASE-STUDIES.md), labelled as not independent
- **Localized READMEs**: Japanese, Korean, Simplified Chinese, Traditional Chinese, French, German, Russian, Spanish, Brazilian Portuguese and Indonesian landing pages, listed in `tests/i18n-files.sh` and checked against `i18n/` by `tests/count-check.sh`
- **Built-in opt-in memory**: Setup.sh prompts to enable persistent session memory; no external repo required
- **AGENTS.md**: AI-assistant orientation file at repo root
- **Optional guards plugin (`blueprint-guards`)**: the four deterministic guard hooks (block-git-push, pre-commit-secret-scan, protect-config, protect-claude-settings), installable from this repo's own marketplace. It sat under Not Planned until December 2026. What changed: plugin hooks merge with your own hooks instead of replacing them, so the plugin adds guards without taking over a setup; third-party marketplaces do not auto-update by default, so an update is a choice you make; `claude plugin validate` can check the plugin in CI; and a guard hook teaches itself when it fires, so it works for someone who never read the docs. The plugin carries hooks only, because a plugin cannot carry `CLAUDE.md` and the rest of the blueprint is meant to be read and adapted. `scripts/build-plugin.sh` generates the plugin from `hooks/` and the settings template, and CI fails when they drift. See [plugins/blueprint-guards](../plugins/blueprint-guards/README.md)
- **CI gates**: nine jobs run on push and pull request. Four are required status checks that must pass before a pull request can merge into `main`: `links` (lychee, including `#anchor` fragments), `install-matrix` (`tests/install-matrix.sh`), `hook-tests` (`hooks/test-hooks.sh`), and `count-check` (`tests/count-check.sh`, plus `tests/pin-check.sh`, which fails on any workflow action not pinned by commit SHA, and `tests/token-budget.sh`, which fails when a published token or size figure drifts from the files or `CLAUDE.md` outgrows its limits; it also runs `scripts/build-plugin.sh --check`, which fails when the blueprint-guards plugin's hook copies or `hooks.json` drift from `hooks/` and the settings template, and `tests/plugin-hooks.sh`, which runs the plugin's `hooks.json` commands on deny and allow fixtures). Five are advisory by design and do not gate merges: `required-checks` (`tests/required-checks.sh`) compares the workflow jobs against the branch ruleset and warns when a job is not enforced or when this bullet or `CONTRIBUTING.md` misstates which checks gate a merge, and cannot itself be required without deadlocking, since adding it to the ruleset is the act that makes it pass; `shellcheck` lints `hooks/*.sh`, `setup.sh`, `tests/*.sh`, `scripts/*.sh` and the plugin's hook copies; `plugin-validate` runs `claude plugin validate` at a pinned CLI version on the marketplace and the plugin; `install-portability` runs `tests/install-matrix.sh`, `hooks/test-hooks.sh`, `tests/count-check.sh`, the two plugin checks and `tests/token-budget.sh` on macOS and on Windows under Git Bash, since the required jobs run on Linux only; `judge-eval-offline` dry-runs `tests/judge-eval.sh` and runs `tests/judge-eval-test.sh`, with no API key and no API call. This is still a reference-config repo rather than a build target, so the gates assert that the config installs and that its published totals are accurate, not that a product builds.

## In Progress

_Nothing currently in progress. Open a Discussion if you want to drive a specific direction._

## Planned

Items we intend to build. No timeline; contributions welcome.

- **Rule-drift detection**: flag rules that have not loaded in the last N sessions, as review candidates, never as safe to delete. Design note and a suggested first version in [issue 55](https://github.com/faizkhairi/claude-code-blueprint/issues/55) (help wanted)
- **Discussion templates**: Q&A and Show & Tell category templates (shipped in `.github/DISCUSSION_TEMPLATE/`)
- **Community case studies**: Anonymized before/after metrics and workflow improvements from real adopters. Submission template lives at [CASE-STUDIES.md](CASE-STUDIES.md). The first entry is the maintainer's own setup, labelled as not independent; stories from other adopters are still wanted
- **FUNDING.yml**: GitHub Sponsors button config (file shipped; actual Sponsors enrollment is a manual GitHub UI process)
- **Additional Claude Code product-feature integration**: As new Claude Code features ship (new hooks, agent capabilities, settings), document and integrate them through the same understand-then-adapt lens

## Community Wishlist

Have an idea? Post it in [Discussions > Ideas](https://github.com/faizkhairi/claude-code-blueprint/discussions/categories/ideas).

We review ideas regularly and promote popular ones to Planned.

## Not Planned

Things we've considered and explicitly decided against:

- **Framework-specific CLAUDE.md recipes**: Blueprint is Claude Code's *harness*, not a project starter. Framework-specific rules belong in your own fork's CLAUDE.md. Even ones we previously shipped (Python/React/Go/Rails) were removed because they contradicted the mission. If you want a stack-specific template, fork and add your own.
- **CLI scaffolder (`create-claude-blueprint` etc.)**: Defeats the "understand and adapt each component" principle. An installer that hides the choices removes the educational value.
- **Video walkthrough on YouTube**: The existing `assets/walkthrough.gif` is sufficient for a docs-first GitHub repo. Production-quality video adds maintenance burden without proportional value.
- **SVG / Mermaid architecture diagrams**: ASCII art in [ARCHITECTURE.md](ARCHITECTURE.md) is intentional. Renders everywhere, needs no tooling, copy-pastes into any editor, survives GitHub re-renders.
- **npm package**: This is a reference architecture, not a library. Installing it via npm would defeat the purpose of understanding and adapting each component. The `setup.sh` script handles automated installation.
- **Localized deep-dive docs**: The README translations serve as landing pages. Deep-dive docs (GETTING-STARTED, SETTINGS-GUIDE, AGENTS.md, etc.) remain English-only. Developers who need those docs can read English. If community translators volunteer per the [i18n issues](https://github.com/faizkhairi/claude-code-blueprint/issues?q=label%3Ai18n), we'll reconsider.
- **A plugin for the whole blueprint**: Claude Code's plugin system bundles skills, agents, hooks, and MCP servers, but the blueprint as a whole stays a readable reference you copy and adapt, not an installable package. A plugin cannot carry `CLAUDE.md`, the part that shapes every session. Plugin agents also lose the `permissionMode`, `hooks`, and `mcpServers` frontmatter fields, which the review agents' design relies on (for example `permissionMode: plan` for read-only review). Plugins that inject context or modify CLAUDE.md still conflict with the blueprint's philosophy; MCP server plugins are fine and documented. To package your own fork, see [Packaging Your Fork as a Plugin](../GETTING-STARTED.md#packaging-your-fork-as-a-plugin). The one exception is the optional guards-only plugin under Completed, which ships the four guard hooks and nothing else.

---

## Contributing

See [CONTRIBUTING.md](../CONTRIBUTING.md) for how to submit changes. The most impactful contributions right now:

1. **Battle stories**: Real incidents that led to a configuration decision (submit via the [battle story template](https://github.com/faizkhairi/claude-code-blueprint/issues/new?template=battle_story.md))
2. **Cross-tool mappings**: How blueprint concepts translate to AI coding tools beyond the 10 currently documented in [CROSS-TOOL-GUIDE.md](CROSS-TOOL-GUIDE.md)
3. **Skill description improvements**: See [issue #4](https://github.com/faizkhairi/claude-code-blueprint/issues/4), add capability statements and dynamic detection to existing skills
4. **i18n polish**: Native-speaker review of [Japanese](https://github.com/faizkhairi/claude-code-blueprint/issues/6), [Korean](https://github.com/faizkhairi/claude-code-blueprint/issues/7), [Simplified Chinese](https://github.com/faizkhairi/claude-code-blueprint/issues/8), [Traditional Chinese](https://github.com/faizkhairi/claude-code-blueprint/issues/108), [French](https://github.com/faizkhairi/claude-code-blueprint/issues/103), [German](https://github.com/faizkhairi/claude-code-blueprint/issues/104), [Russian](https://github.com/faizkhairi/claude-code-blueprint/issues/105), [Spanish](https://github.com/faizkhairi/claude-code-blueprint/issues/106), [Brazilian Portuguese](https://github.com/faizkhairi/claude-code-blueprint/issues/107) or [Indonesian](https://github.com/faizkhairi/claude-code-blueprint/issues/109) translations
5. **Hook decision tests**: two good first issues, [block-git-push.sh](https://github.com/faizkhairi/claude-code-blueprint/issues/75) and [pre-commit-secret-scan.sh](https://github.com/faizkhairi/claude-code-blueprint/issues/76)
6. **Case studies**: Submit your before/after experience via [CASE-STUDIES.md](CASE-STUDIES.md)
