# Changelog

All notable changes to this project are documented here.

The format is based on [Keep a Changelog](https://keepachangelog.com/), and the project uses date-based releases.

## [Unreleased]

## [1.10.0] - 2027-01-03

### Upgrade notes
- `setup.sh` does not take these out of an existing `settings.json`. Yours keeps what an earlier install put there: the environment scrub, the `"__ HEADING __"` lines, the per-reply `Stop` prompt and `"defaultMode": "dontAsk"`. Delete what you do not want.
- `./setup.sh --doctor` warns about the heading lines, and on Linux and WSL about the environment scrub. It does not warn about the `Stop` prompt or `defaultMode`.

### Changed
- `CLAUDE_CODE_SUBPROCESS_ENV_SCRUB` is opt-in. On Linux it can make `git add -A` fail and leave empty files in your project. It also makes `claude -p` ignore the permission mode. It does hide API keys from hooks and commands. See [the settings guide](docs/SETTINGS-GUIDE.md#claude_code_subprocess_env_scrub).
- The per-reply `Stop` prompt is opt-in. It costs one Sonnet call for each reply. Turn it on with [examples/stop-judge-settings.json](examples/stop-judge-settings.json).
- The settings template no longer sets `defaultMode`, `autoMode` or `additionalDirectories`, so a new install asks before an action that no rule covers.
- The `"__ HEADING __"` lines are gone from the `allow` list. Claude Code read them as rules.
- `CLAUDE.md` says what to do when nobody can answer, as in a headless run: write the plan in the reply, carry it out, and still stop before anything that cannot be undone. The added text moves the published cost of `CLAUDE.md` from ~3,300 to ~3,400 tokens.

### Added
- [Uninstall steps](SETUP.md#uninstall).
- [Test results against plain Claude Code](docs/BENCHMARKS.md#tests-against-plain-claude-code), measured on v1.9.2 and again with the v1.10.0 preset, and the jobs and a runner in [tests/trap-evals](tests/trap-evals/README.md).

### Fixed
- Run without a terminal and without `--yes`, `setup.sh` replaced your own `CLAUDE.md`. It now keeps it.
- A merge removed your own hooks when their path had a `hooks/` folder, for example a project's `.claude/hooks/format.sh`, if no script of that name was in `~/.claude/hooks/`. It now removes an entry only when the command does nothing but run a blueprint script that is not installed. Backups of an affected `settings.json` are in `~/.claude/backup/`.
- The installer now prints the full path of the blueprint's memory folder.
- The overview card, the social card and the walkthrough no longer say that the project is not a plugin, and the architecture card no longer shows the `Stop` security check.
- The docs now say that the push guard blocks no push to a real server until you add your own address, and that the `allow` list pre-approves interpreters and network tools.

## [1.9.2] - 2027-01-02

### Fixed
- The Quick Start command no longer replaces your `~/.claude/CLAUDE.md`. It used `curl -o`, which overwrote the file without a warning or a backup. It now leaves an existing file as it is and says so, and a failed or cut-off download leaves no `CLAUDE.md` behind. The command is written for bash or zsh. If you ran the old command over your own file, restore it from your own backup.
- The paste-into-Claude setup prompts and the other "copy CLAUDE.md" steps now say to keep what you already have. `setup.sh` no longer suggests a `cp` over your own `CLAUDE.md` when you skip that step.

## [1.9.1] - 2027-01-02

### Changed
- The README and one skill of the skills plugin no longer contain install steps, shell commands or file names such as `settings.json`, because Anthropic's plugin directory refuses a plugin whose text has them. How to install the plugin is in [README.md](README.md) and [GETTING-STARTED.md](GETTING-STARTED.md). The skills do the same as before.
- `scripts/build-plugin.sh --check` fails on such text in the skills plugin.

## [1.9.0] - 2027-01-02

### Added
- The template's `ask` list covers deletes that Claude Code does not stop by itself: `find` with `-delete` or `-exec rm`, a recursive `rm` in your home folder, `Remove-Item -Recurse`, `rmdir`, `rd`, `del /s` and `erase /s` through `cmd`, and `robocopy`. Plain `rm -rf node_modules` is not asked about.
- The `ask` list has rules for the PowerShell tool. A `Bash(...)` rule does not cover it: in our test in `bypassPermissions` mode, `git reset --hard` in PowerShell ran without a question.
- A guide: [How do I stop Claude Code from deleting my files?](docs/guides/stop-claude-code-deleting-files.md)
- `tests/ask-rules.sh` runs in CI. Every `ask` rule must catch a real command, and everyday commands must stay free.
- `docs/HOOK-DETAILS.md` holds what the guard hooks read and what they miss. It was one long paragraph in `hooks/README.md`.

### Changed
- **If you upgrade:** `setup.sh` adds the new `ask` rules to your `settings.json`. A rule you already have in `allow`, `ask` or `deny` is left alone. To allow one of these commands for good, move its exact rule from `ask` to `allow`. Run `./setup.sh --dry-run` first to see the changes.
- `hooks/README.md` starts with what each hook does and what you notice, and shows how to turn one off.
- `CLAUDE.md` tells Claude to stop and ask when a delete is refused, and not to try another command.

### Fixed
- The settings guide said that the template needs no PowerShell rules. That is true in `dontAsk` mode only.
- The docs said that hooks never block Claude, and in another place that only one does. Seven scripts can stop Claude or ask you.
- The READMEs counted the 2 utility scripts on top of the 21 hooks. They are 2 of the 21.

## [1.8.1] - 2027-01-02

### Changed
- The skills plugin is shown as "Faiz Khairi's Blueprint for Claude Code". Anthropic's plugin directory refuses a display name that starts with "Claude". The install name, `faizkhairi-claude-code-blueprint`, and the skills are the same.
- `scripts/build-plugin.sh --check` fails on a display name that starts with "Claude" or "Anthropic".

## [1.8.0] - 2027-01-02

### Added
- The settings template has an `ask` list: 44 rules for commands that are hard to undo, such as `gh repo delete`, `git restore .`, `docker volume rm` and `npm publish`. Most of them used to run without a question, because the template allows `gh`, `docker`, `npm` and several git commands with any arguments. In `dontAsk` mode and in headless runs they are now refused; otherwise Claude Code asks you first. This catches ordinary mistakes and is not a security boundary. See [the ask list](docs/SETTINGS-GUIDE.md#the-ask-list).
- `hooks/stop-verify-ran.sh`: when Claude changed a code file and ran no test, build, lint or type check after that, it is sent back once. Set `STOP_VERIFY_EXTRA` for a check command it does not know. Full preset only.

### Changed
- **If you upgrade:** `setup.sh` adds the `ask` rules to your `settings.json`. A rule you already have in `allow`, `ask` or `deny` is left alone, but a broad rule such as `Bash(gh *)` does not count as having it. To allow one of these commands for good, move its exact rule from `ask` to `allow`. Run `./setup.sh --dry-run` first to see the changes.
- `notify-file-changed.sh` runs in the foreground, so its reminder reaches Claude in the same turn and not one turn later. It now covers Python, shell, Go, Rust, Java, C#, PHP, Ruby, SQL and more. `setup.sh` removes `"async": true` from an existing entry, but only when the new script is installed.
- `precompact-state.sh` writes one file for each session in `~/.claude/precompact/`, so two sessions no longer overwrite each other. Its own files there are deleted after 14 days. The old shared file, `~/.claude/precompact-state.json`, is removed after the first new snapshot, so point any hook or note of yours that reads it to the file the summary names.
- The docs say that hooks cost almost no tokens, where they said zero. The short notes that some hooks send back do use tokens.
- The settings guide explains that `CLAUDE_CODE_SUBPROCESS_ENV_SCRUB`, which the template sets, makes `claude -p` ignore the template's `dontAsk` mode.

### Removed
- The template no longer allows commands that start with `DATABASE_URL`, `NPM_TOKEN` or `API_KEY` in advance. An upgrade does not remove them from your own file.

## [1.7.1] - 2027-01-02

### Changed
- The skills plugin is now called `faizkhairi-claude-code-blueprint`. Anthropic's plugin directory refuses `blueprint-skills`, because it is too close to another listing. If you installed `blueprint-skills`, run `/plugin uninstall blueprint-skills@claude-code-blueprint`, then `/plugin marketplace update claude-code-blueprint` and `/plugin install faizkhairi-claude-code-blueprint@claude-code-blueprint`. The skills are the same.

### Added
- `PRIVACY.md`: the skills plugin collects and sends nothing.

## [1.7.0] - 2027-01-02

### Added
- `blueprint-skills`, an optional plugin with two skills, `diagnose-before-finding` and `elicit-requirements`. It holds no hooks, scripts or servers. Install it with `/plugin install blueprint-skills@claude-code-blueprint`, and only if `setup.sh` has not already copied these skills. Its README shows how they scored with and without the plugin, and what they still miss.
- `tests/skill-evals/`: the 17 test cases behind those scores, and how to run them.
- `setup.sh --doctor` warns when a skill is installed twice, by the plugin and in `~/.claude/skills`.
- `scripts/build-plugin.sh --check` fails when a file that is not on its list, such as a hook or a script, is added to the skills plugin.

### Changed
- `diagnose-before-finding` also starts for raised limits, timeouts and retry counts, flaky tests, and two numbers that should match. The code change no longer comes first in its reply, even when you ask for it. When two numbers disagree it says what each one counts. It stays quiet when you change a setting and nothing is failing.

## [1.6.0] - 2027-01-02

### Added
- `docs/guides/`: five pages that each answer one question, with steps to copy and their limits. They cover pushes to main, committed secrets, checking work before "done", what to put in CLAUDE.md, and keeping an agent read-only.
- `hooks/limit-resume.sh`, an opt-in `StopFailure` hook that continues a session after the 5-hour usage limit resets, for the editor extension, where the built-in `autoContinueAtUsageLimit` has no effect. Weekly limits never wake a session. No preset installs it; the settings block is in `hooks/README.md`.

### Changed
- `elicit-requirements` starts on ordinary wording such as "we need a CSV import", reads the code before it asks, suggests a default with each question, and covers who, when, size, repeats, failure and what is left out, unless you already decided them.
- `diagnose-before-finding` also starts when someone asks to bypass a check or says an earlier fix did not help. Its reply gives the check that settles the question before the fix, and takes failed attempts out first.
- `review-diff` checks six things that apply to any language. Its four Nuxt/Vue checks moved to an example of adding your own stack's rows, a hard delete counts only when the project soft-deletes, and it no longer repeats a secret it finds. It now points to `review-full`, where it used to name a command that does not exist here. `review-full` describes its auth, API call and query checks without framework names.
- The docs name model families and aliases, and give a version only where behaviour depends on it, so they do not go stale with each release. Price ratios were checked again on 2027-01-02.
- `docs/ROADMAP.md` lists shipped items as completed and links only open issues.
- The README, its translations and the end of `setup.sh` ask for a star in one line.

### Fixed
- `blast-radius` no longer prints values from `.env`, settings or secrets files. Its search showed whole lines, and now shows only the name. The search inside submodules works again, and so does a search for a name that starts with a dash. It also treats text it finds as data, not as instructions.
- `save-session`, `session-end` and the `session-lifecycle` rule commit and push memory only when the memory folder is its own repository. If you keep memory inside a private fork, commit and push it by hand. They used to run a push to `origin main` from wherever `memory/` sat, which by default is inside your project.
- `hooks/block-git-push.sh` and `hooks/pre-commit-secret-scan.sh` no longer follow a `cd` that may not have run. After `if false; then cd elsewhere; fi`, a function that is never called, a `case` arm or a PowerShell block, the push or the commit is judged in the folder before the `cd` as well as after it, so a protected remote or a staged secret there is still seen. The price: a push or commit can now be blocked for the folder a block did not take.
- The git hooks see through `flock`: `flock FILE git push`, with options or with `-c 'command'`, is judged like the command it runs.
- `hooks/verify-mcp-sync.sh` reads the config files as UTF-8, also with a byte order mark, so a curly quote or an accented name no longer turns into a read error on Windows. When a file cannot be read it now says the comparison failed, where two unreadable files used to report `IN SYNC`.

## [1.5.1] - 2026-12-26

### Changed
- `hooks/block-git-push.sh`, `hooks/pre-commit-secret-scan.sh` and `hooks/post-commit-review.sh` start Python only when the command could hold a push or a commit. A short check in Bash lets every other command through, so `ls` costs a fraction of what it did. Text the check cannot read for certain still goes to the parser.
- Section 9 of `hooks/test-hooks.sh` uses its own temp folder, so its leftover-file checks no longer count the files of another run or of a live session (issue 91).
- The French README reads more naturally (thanks @sapeyasapeya-create, PR 113).

### Fixed
- `hooks/block-git-push.sh` and `hooks/pre-commit-secret-scan.sh` read a PowerShell `( )` after a command name as one argument. Before, it ended the command, so the words after it were never judged: `git push > (Join-Path $PWD x.log) internal main` went through, and so did `git commit -m (Get-Date) file` with a secret in the file.
- The same two hooks now see a push or a commit after `return`, `throw` or `exit` and in a glued block (`else{git push}`) in PowerShell, and in `function f { ...; }` and `coproc` in Bash.
- They also see it after a PowerShell block comment (`<# note #> git push`), after a here-string that holds an apostrophe, after `$a,$b =` and `${r} =`, and behind `winpty`, `exec -a NAME`, `sudo --user NAME`, `stdbuf -o L` and a `{fd}>file` redirect.
- In Bash they read a `$( )` and backticks inside an unquoted heredoc, they judge each heredoc on a line that has two, and `((x<<2))` is no longer taken for a heredoc that hides the lines after it.
- A PowerShell `( )` as the value of `-C`, `--git-dir` or `--work-tree` blocks the push or commit, as a variable there already did, because the repository is not known. For a push, `--repo` and `-c` do the same. `git -c user.name="$NAME"` still passes.
- `hooks/pre-commit-secret-scan.sh` scans every changed file when a file argument of `git add` or `git commit` is built at run time, comes from a pipe or a file (`xargs git add`, `--pathspec-from-file`), or cannot be staged by the hook itself (`git add {a,b}.txt`). It blocks the commit when that scan could miss a file: `git add -f "$FILE"`, which may name an ignored file, or a tree git cannot stage as a whole.
- `hooks/block-git-push.sh` no longer blocks a harmless PowerShell condition such as `if ($a -eq $b) { git status }`.

## [1.5.0] - 2026-12-25

### Added
- `judge-eval-offline`, an advisory CI job that runs `JUDGE_DRY_RUN=1 bash tests/judge-eval.sh` and the new `tests/judge-eval-test.sh`, which feeds canned API responses through the eval's scoring (`JUDGE_REPLAY_DIR`). No API key, no API call; live runs stay manual.
- `tests/judge-eval.sh` reports a case that passes without being unanimous as FLAKY, prints a PASS / FLAKY / FAIL / ERROR summary, and takes `JUDGE_MIN_AGREEMENT`, `JUDGE_FAIL_ON_FLAKY` and `JUDGE_FIXTURES_DIR`. It validates the fixtures first, in every mode.
- README translations in seven more languages: French, German, Russian, Spanish, Brazilian Portuguese, Traditional Chinese and Indonesian (`i18n/README.{fr,de,ru,es,pt-BR,zh-TW,id}.md`). Every README's language line links all eleven. The list of translations lives in one file, `tests/i18n-files.sh`, read by `tests/count-check.sh` and `tests/token-budget.sh`; each new file has its own bindings for the published counts and token figures.
- Two guards in `tests/count-check.sh`: the files in `i18n/` must match that list, and the language line in every README must link every README, itself included, with the English line's labels and order. A CJK entry with no bindings of its own fails, and so does a misnamed file under `i18n/`. `CONTRIBUTING.md` has a new "Adding a translation" section.
- `PRESS.md`, a media kit for writers and directories: descriptions at three lengths, the tagline in every README language, a fact sheet, reusable images, what the blueprint is and is not, and third-party coverage. Every README links it from a new Press section.
- `CITATION.cff`, so GitHub shows "Cite this repository". `tests/count-check.sh` binds the PRESS.md counts and taglines, requires the `CITATION.cff` abstract to equal the PRESS.md one-line description, and checks that PRESS.md and `CITATION.cff` name the newest released version and date in this changelog, so a release has to update both.
- The blueprint-guards plugin has an icon, `plugins/blueprint-guards/.claude-plugin/icon.png` (1024 x 1024), rendered by hand from `assets/icon-blueprint-guards.html`. The plugin directory shows it on the listing; `claude plugin validate` no longer warns that it is missing.
- `delivery-docs` skill: keeps a fixed set of nine project documents (charter to handover report) in `docs/delivery/`, with a status table of what is missing. Names, dates, costs, scope and approvals need a recorded source or stay a visible blank, dates use the project's time zone, signed files are never edited, and security weaknesses stay out of public repositories. A go-live check is answered Yes, No, Not proven or Not applicable, so "no record found" is not written as "never done". One person may write all nine, but does not sign for the owner or the receiver. Full preset only. The blueprint now has 22 skills and the full preset installs 62 files. Story in `docs/WHY.md`.
- `docs/BENCHMARKS.md` explains what refills the context after a compaction, and why the plan file should hold only the active plan.
- Section 12 of `hooks/test-hooks.sh`: behaviour tests for `status-line.sh` and `notify-file-changed.sh` (thanks @vasco-branco06, PR 114).

### Changed
- `tests/judge-eval.sh` checks each judge reply against the prompt hook response schema (boolean `ok`, a non-empty `reason` when `ok` is false, boolean `impossible` if present). Schema, API and curl errors are no longer counted as disagreement: agreement is computed over valid verdicts, a case with too few of them reports ERROR, and the script exits 2.

### Fixed
- `hooks/pre-commit-secret-scan.sh` scans the files of a PowerShell pathspec commit that redirects all streams to a file. The `*>` operator was read as a second pathspec that matched nothing, so staging the named files failed as a whole and the commit went through unscanned.
- `hooks/block-git-push.sh` no longer blocks a PowerShell push only because it redirects all streams (`*>`, `*>>`, `*>&1`, `*>$null`). The redirect was read as the remote name, so the push was refused as going to an unknown remote.
- `hooks/block-git-push.sh` and `hooks/pre-commit-secret-scan.sh` read sh redirects the way bash does. The operator needs no space before it (`push>log`), `>|`, `&>` and `<>` are one operator each, and the file name may be quoted. Before, a remote or a file named after such a redirect was never judged, and some harmless pushes were blocked. A here-string (`<<< text`) was read as a heredoc, which hid every command on the lines after it. An escaped `\>` is plain text.
- `hooks/precompact-state.sh` records this session's own plan file, matched by session id. It used to record the newest file in `~/.claude/plans/`, which is another session's plan when two sessions run side by side. With no match it now says `none`. The snapshot also carries the session id.
- Hook tests: `guard_decision` in `hooks/test-hooks.sh` reads the hook's exit code. A guard that crashed with no output used to read as `silent`, the same as an allow, so an "allow" case passed on a crash. Exit 2 now reads `block-exit2` and any other non-zero exit `rc=N`. New cases cover those results and give each guard it reads a 10 s budget (skipped where there is no GNU `timeout` or `gtimeout`, as on a stock macOS).
- Three bold links in the Korean and Simplified Chinese READMEs rendered with literal `**`, because the closing marker sat between `)` and a CJK character. The bold now wraps the link text.
- The Stop hook row in the Japanese, Korean and Simplified Chinese READMEs left "security and claim-evidence check" in English; it is translated.
- Proofreading pass over all ten translations: typos, grammar, English left in table cells and link texts, Title Case where the language uses sentence case, and per-language punctuation (French non-breaking spaces before `: ; ? ! %`). Meaning fixes include "memory" rendered as RAM (内存) and "schema" as 架构 in Simplified Chinese, and "override" rendered as "ignore" in Korean. The Japanese, Korean and Simplified Chinese hook lines drop a "100%" claim the English removed earlier. Each change was checked by a second, independent review; native-speaker review is still welcome. Contributors then polished the Traditional Chinese README (thanks @linhoward-web, PR 115) and the Brazilian Portuguese one (thanks @tirasgo, PR 116).
- The language line at the top of every README fits on one line on desktop: it is set in small type with ` · ` separators, matching the counts line above it.
- The AI-assistant pointer to `AGENTS.md` near the top of the Japanese, Korean and Simplified Chinese READMEs is now in every README, the English one included.

## [1.4.0] - 2026-12-14

### Added
- `setup.sh --doctor`, a read-only health check of an existing install. It checks for a working Python 3 (the Windows Store `python3` stub does not count), git and gitleaks, that `~/.claude/settings.json` parses and its `hooks` block has the expected shape (a UTF-8 BOM is a WARN), that every script a hook or the status line runs exists, that each installed hook passes `bash -n` (and each `.py` hook compiles, in memory), and that no installer placeholder (`{USER_NAME}`, `{PROJECTS_ROOT}`, `{CLAUDE_CONFIG_PATH}`, `{MEMORY_MD_PATH}`) is left. It prints one `[OK]`, `[INFO]`, `[WARN]` or `[FAIL]` line per check, writes nothing, and exits 1 when a check fails; a missing gitleaks is a WARN, and a machine where setup never ran reports "not installed" and exits 0 when the prerequisite checks pass. It cannot be combined with `--preset` or `--dry-run`. `TROUBLESHOOTING.md` now opens with it.
- `install-portability`, an advisory CI job that runs `tests/install-matrix.sh`, `hooks/test-hooks.sh`, `tests/count-check.sh`, `scripts/build-plugin.sh --check`, `tests/plugin-hooks.sh` and `tests/token-budget.sh` on macos-latest and on windows-latest under Git Bash. The required jobs still run on Linux only; the job is in the `ADVISORY` list of `tests/required-checks.sh`.
- `hooks/context-budget.sh`, a PostToolUse hook (async, full preset) that warns before the context window fills. It reads the last assistant `usage` from the transcript (input + cache read + cache creation tokens: the prompt size of the latest turn, slightly under the true context, and not a count of file reads) and compares it to `CONTEXT_BUDGET_TOKENS` (default 200000; set it for a 1M-window model; a non-numeric value falls back to the default). It warns once per climb at 60% and at 85%, through a `systemMessage` worded for Claude (async output reaches only Claude), telling it to tell you and suggest `/compact`. The warned levels live in `~/.claude/context-budget/<session_id>` and are cleared when the size falls below 40%, so the levels re-arm after `/compact`. It reads the newest 64 KB of the transcript (up to 1 MB) and exits 0 on any error. Wired in `examples/settings-template.json` (timeout 10) and the full preset in `setup.sh`: 19 hooks (17 lifecycle + 2 utility). Cases in `hooks/test-hooks.sh`.
- `tests/token-budget.sh`, run by the `count-check` CI job. It measures what stays in context in every session: `CLAUDE.md` (block-level HTML comments outside code fences removed, as Claude Code loads it), rules without `paths:` frontmatter, and the skill and agent descriptions each `setup.sh` preset installs, at about 4 bytes per token. It prints a per-preset table and the on-demand ranges for path-scoped rules and skill bodies, then fails when a published token figure, size or derived percentage in the README, the three translated READMEs, `GETTING-STARTED.md`, `FAQ.md`, `TROUBLESHOOTING.md`, `docs/BENCHMARKS.md` or `docs/CASE-STUDIES.md` no longer matches the measurement, when a pattern it binds is missing or matches twice, or when `CLAUDE.md` reaches 200 lines or passes 15,650 bytes. Documented in `CONTRIBUTING.md`.
- `hooks/test-hooks.sh --section N` (repeatable, or a comma list) and `TEST_SECTIONS=N,N` run chosen sections; when both are set the run is their union. With no selector every section runs as before. A partial run adds a `Sections run:` line to the summary, and an unknown section exits 2 before any case runs. Documented in `CONTRIBUTING.md`.
- `skills/blast-radius/`, a consumer and impact map to run before an edit. It lists what the change touches (exported symbols, routes, env and config keys, DB tables and columns, file paths), searches the whole tree for each in its literal, string and dynamic forms (docs, tests, CI, infrastructure code and the AI assistant's own config outside the repo included), classes each consumer by risk, and lists the consumers no search can reach, with how each will be checked. `self-audit` points to it for renames and wide resources. The blueprint now has 21 skills, the full preset installs 61 files (was 60), and its always-loaded cost is ~6,600 tokens.
- `blueprint-guards`, an optional guards-only plugin, and `.claude-plugin/marketplace.json`, which makes this repo a plugin marketplace that lists it. Install with `/plugin marketplace add faizkhairi/claude-code-blueprint` and `/plugin install blueprint-guards@claude-code-blueprint`. It carries four hooks (block-git-push, pre-commit-secret-scan, protect-config, protect-claude-settings) and no CLAUDE.md, agents, skills or rules. The blueprint as a whole stays copy-and-adapt and Not Planned as a plugin; `docs/ROADMAP.md` records what changed for the guards. The plugin's `blocked_domains` option sets the domains block-git-push refuses.
- `scripts/build-plugin.sh` generates `plugins/blueprint-guards/` from `hooks/` and `examples/settings-template.json` (byte copies of the four hooks, and a `hooks.json` with the template's matchers). `--check` fails when a copy, `hooks.json` or the marketplace entry drifts, and runs in the `count-check` job.
- `tests/plugin-hooks.sh` runs each command in the plugin's `hooks.json` as Claude Code would (with `CLAUDE_PLUGIN_ROOT` set) on deny and allow fixtures for every guard, and checks that each guard is wired on `PreToolUse`, and that the marketplace and plugin names and the `blocked_domains` option match what the doctor and `block-git-push.sh` read. It runs in the `count-check` job.
- `plugin-validate`, an advisory CI job that runs `claude plugin validate` (CLI 2.1.341, pinned) on the marketplace and the plugin. It is in the `ADVISORY` list of `tests/required-checks.sh`.
- `setup.sh --doctor` warns when `settings.json` wires one of the four guards and `enabledPlugins` enables `blueprint-guards@claude-code-blueprint`, because Claude Code does not deduplicate a plugin's hook against yours and each guard then runs twice. `tests/install-matrix.sh` covers both, plugin disabled, and plugin only.

### Changed
- `hooks/block-git-push.sh` reads its blocked domains from `CLAUDE_PLUGIN_OPTION_BLOCKED_DOMAINS` when that variable names at least one domain (the plugin's `blocked_domains` option), and otherwise keeps its own list, so an empty or blank option cannot leave the guard blocking nothing. A settings.json install behaves as before unless that variable is set in its environment. Four cases in `hooks/test-hooks.sh`.
- The shellcheck job also lints `scripts/*.sh` and the plugin's hook copies. Install Test runs on a push that touches `plugins/`, `scripts/` or `.claude-plugin/`.
- `setup.sh --dry-run` prints the change it would make to `~/.claude/settings.json` as a unified diff on stdout, or says it would create the file, or that nothing changes. It runs the real merge and prune into a scratch file outside `~/.claude` and writes nothing under it. The prune preview counts the preset's hooks as installed, since a dry run copies none; before, it said only "Would merge". The merge is one function that takes an output path, shared by the real run and the preview.
- `setup.sh` stops with a plain message, before it copies any file or takes a backup, when an existing `settings.json` is not valid JSON, or parses but holds a block the merge cannot read (such as `"env": 5`). Before, it printed a Python traceback after installing the hooks. The file is left as it was, and `--dry-run` warns that a real run would stop there.
- `hooks/agent-write-guard.sh` loads under bash 3.2, the macOS `/bin/bash`. It read its Python source with a heredoc inside `$( )`, which bash 3.2 cannot parse when the body has an unpaired quote or backtick, so on a stock Mac the hook stopped with a syntax error (exit 2) every time it ran, and a PreToolUse hook that exits 2 blocks the tool call. It now uses `read -d ''`, as the other hooks with embedded Python already did. The new macOS CI job found this, and section 1 of `hooks/test-hooks.sh` now fails on Linux too when a hook assigns a `$(cat <<EOF ...)` heredoc. The doctor's `bash -n` and Python syntax lines no longer repeat the file's full path.
- The published `CLAUDE.md` cost was ~2,300 tokens; measured, it is ~3,300 (13.0 KB as loaded), so the per-session share is about 2-7% (the docs said 1-5% or 3-5%). The figures in the README, the translated READMEs, `GETTING-STARTED.md`, `FAQ.md`, `docs/BENCHMARKS.md` and `docs/CASE-STUDIES.md` are corrected, and `docs/BENCHMARKS.md` gains a per-preset table (minimal ~3,300 to full ~6,600 tokens). Its rule and skill rows are re-measured, and its session rows now share one stated basis.
- `CLAUDE.md` is tightened from 14,973 to 14,228 bytes (188 to 179 lines) by rewording only; every rule is kept.
- `GETTING-STARTED.md` and `TROUBLESHOOTING.md` said to keep `CLAUDE.md` under 100 lines while this repo's own file is longer. Both now give 200 lines, the target in Anthropic's memory docs, and `tests/token-budget.sh` holds this repo to it.
- `tests/count-check.sh` binds the hook count in `SETUP.md`, `FAQ.md`, the `GETTING-STARTED.md` token table and the hooks line of the four READMEs. This fixes the Korean README (18 hooks) and the `GETTING-STARTED.md` table (all 10), which now say 19.
- `tests/count-check.sh` checks that the skills table in the README, in each translation and in `skills/README.md`, and the `SKILL_DIRS` list in `setup.sh`, name exactly the directories under `skills/`. Before, a skill on disk but missing from every table passed as long as the totals were bumped. It also binds the four `<summary>` section headers in each README, the `skills/README.md` total, the counts in `docs/PRESETS.md`, the full-preset line of the `setup.sh` menu and the Files column of the `SETUP.md` preset table.
- The translated READMEs' token sentence matches the English one again: the recurring baseline is `CLAUDE.md` alone with the minimal preset, and the full preset keeps ~6,600 tokens in context. `tests/token-budget.sh` binds the new figure in all three.
- `docs/CASE-STUDIES.md` dates its private-versus-public component comparison (2026-11-13, when the entry was written) and gives the blueprint's counts from that date, instead of mixing them with later ones.
- `setup.sh` prunes a hook entry whose `command` is not a string by leaving it alone, instead of stopping with a Python traceback.
- `setup.sh` accepts a Python only after running it and seeing version 3, and runs it in isolated mode (`-I`). Before, the first of `python3`, `python` or `py` on PATH was used, so the Windows Store stub or a Python 2 could be picked. Output from a native Windows Python is read with its carriage returns stripped.
- The post-install placeholder check and `--doctor` look only at the places the installer writes to (`CLAUDE.md`, `settings.json`, and the `hooks/`, `agents/`, `skills/` and `rules/` folders), not all of `~/.claude`, where backups and session transcripts can hold the same strings. A file of your own in those folders that uses one of the tokens on purpose is reported too.
- `tests/install-matrix.sh` covers `--doctor` (fresh HOME, a healthy install per preset, invalid `settings.json`, hooks of the wrong shape, a wired script missing, a hook failing `bash -n`, a `.py` hook that does not compile, a `.py` hook that only draws a SyntaxWarning (not a FAIL), a placeholder left, only the Python stub on PATH, gitleaks missing, `--doctor` combined with `--preset` or `--dry-run`) and the `--dry-run` diff (no settings.json, an upgrade over a user's own hook, identical settings, invalid settings, settings of a shape the merge cannot read, a hook whose command is not a string), each with the sandbox HOME (files and directories) checksummed before and after. On a CI runner, the upgrade-preview case fails instead of skipping when no Python 3 is found. Its before/after comparison uses POSIX `cksum`. The old `md5sum | xargs -r` pipeline relied on two GNU tools, and where either is missing it hashed nothing, so the check passed without comparing anything.
- Section 11 of `hooks/test-hooks.sh` (context-budget) is now inside the section filter, so `--section 11` works and other partial runs no longer run it. The highest section number lives in one variable, `LAST_SECTION`, and every run exits 2 when a `# N.` section header, its `if section_selected N` wrapper and `LAST_SECTION` disagree. Six cases in section 1 cover the filter itself.
- The README, `docs/ROADMAP.md` and the three translated READMEs no longer quote a fixed count of `hooks/test-hooks.sh` tests (it read 161 while the harness reports over 1,000 passing checks and grows with every case). They say "over 1,000 automated checks".
- The README cards (`assets/card-overview.png`, `card-architecture.png`, `card-social-preview.png`) and `assets/walkthrough.gif` are re-rendered from their HTML sources, so they show 21 skills, 19 hooks and a 61-file full preset. The walkthrough slides use a colon, a comma or a period where they had a dash.

## [1.3.2] - 2026-11-14

### Added
- `docs/CASE-STUDIES.md` has its first entry: the maintainer's own setup, labelled as such, and `docs/ROADMAP.md` marks it done.

### Fixed
- All 16 Python-based hooks, `setup.sh`, `tests/judge-eval.sh`, `tests/install-matrix.sh` and `hooks/test-hooks.sh` now skip the Windows Store `python3` stub (a `python3` under `WindowsApps` that exits 49 without running anything). Before, the guards ran nothing and let the call through. A candidate on that path is run once with `-c ''`, then `python` and `py` are tried. The detection snippet in `hooks/README.md`, `TROUBLESHOOTING.md` and `GETTING-STARTED.md` is updated.
- `hooks/verify-subagent-findings.sh` no longer says a report was received when a background agent has only been launched (`tool_response.status` of `async_launched`). It sends Claude a short "launched, no report yet" note instead.
- `hooks/cost-tracker.sh` now logs the real `session_id` (from the hook's stdin JSON) and the model (from the last transcript entry that has one) instead of `unknown`, and cuts an oversize log through a temp file and a rename.
- `hooks/instructions-loaded.sh` rotates its log at 1 MB, keeping one `.1` generation, so it no longer grows without bound.
- `hooks/verify-mcp-sync.sh` prints "Cursor not installed, comparison skipped" when the Cursor config does not exist, instead of reporting OUT OF SYNC.
- `hooks/check-no-dash-file.py` skips Markdown code spans and fenced blocks when it looks for the double-dash substitute, so a comment that quotes `git log -- path` can be posted. Banned characters are still checked everywhere.
- `hooks/no-dash-check.sh` judges each double-dash occurrence in `.md`, `.markdown` and `.txt` files (code spans blanked, fenced blocks skipped) instead of excluding a whole line that holds a flag or a code span. Other file types keep the line filter.
- `hooks/protect-config.sh` and `hooks/protect-claude-settings.sh` return a deny, not an ask, when the call comes from a subagent (non-empty top-level `agent_id`), because a subagent cannot answer a prompt. The deny tells it to ask the user to make the change.
- `hooks/block-git-push.sh`, `hooks/pre-commit-secret-scan.sh` and `hooks/post-commit-review.sh` now judge the git command that would actually run, not the text of the command line. A shared parser (the same text in all three, diffed by `hooks/test-hooks.sh`) splits on `; && || |` and newlines outside quotes, ignores heredoc bodies, unwraps `env`, `sudo`, `command`, `nohup`, `time` and `VAR=val`, follows `bash -c`, `eval`, `$(...)` and backticks, understands `git` and `git.exe` with `-C`, `-c` and other global options, and tracks `cd` per part. `echo "git push"` and a commit message that quotes `; git push` are not pushes. Unparseable text that still mentions the subcommand fails closed.
- `block-git-push.sh` resolves the real target: `--repo`, else the first argument after `push` (values of `-o`, `--push-option`, `--receive-pack` and `--exec` skipped), else `pushRemote`, `remote.pushDefault`, the branch's remote, then `origin`, through `git remote get-url --push`, or a literal URL as given. A push to a target that cannot be resolved (no such remote, a missing directory, a variable) is blocked with a message. If git is not on PATH it warns and allows.
- `pre-commit-secret-scan.sh` now scans a `git -C dir commit`, `git -c k=v commit`, `git  commit` and `cd dir && git commit`, in the right directory. The `--amend --no-edit` and `--no-verify` skips are gone (`--no-verify` skips git's hooks, not this one). It scans the index, plus the tracked working-tree changes for `-a`, `--all` or a pathspec, plus the files an earlier `git add` in the same command would stage, using a throwaway copy of the index so the real one is untouched. A clean gitleaks result is re-run up to twice while the diff is non-empty, because gitleaks 8.30.1 has been seen to report no leaks intermittently. The block message now says to allowlist a false positive in `.gitleaks.toml` or ask the user to commit it. `$GITLEAKS_BIN` names the binary (the test seam).
- `post-commit-review.sh` reviews the right repository for `-C`, `-c` and `cd`, lists a merge commit's files with `git diff --name-only HEAD^1 HEAD` (`diff-tree` reports none), matches `schema\.prisma` with the dot escaped, and reports only a commit that is the newest HEAD reflog entry and under 120 seconds old.
- `hooks/protect-config.sh` and `hooks/protect-claude-settings.sh` normalise the path before matching: `\` to `/`, `//` and `/./` collapsed, `x/..` resolved, trailing dots and spaces stripped, case folded, and an 8.3 short name such as `SETTIN~1.JSO` read as `settings.json`. A different spelling of the same file now asks. A shell command that writes the file (`sed -i`, `echo >`) is still out of scope for both hooks, and the headers and `hooks/README.md` say so.
- `examples/settings-template.json` wires `block-git-push.sh` and `pre-commit-secret-scan.sh` under a new `PowerShell` PreToolUse matcher as well as `Bash`, so a push or commit run through the PowerShell tool is guarded too. The docs say "Bash, PowerShell" for those two hooks.
- The shared git parser also reads PowerShell as PowerShell (`$x = git push` and `$x=git push` are assignments, a backslash is a path character, also at the end of a line and inside double quotes, a backtick escapes the next character so ``git pu`sh`` and ``git comm`it`` are a push and a commit, `{` and `}` open and close blocks, `Set-Location` is tracked) and Bash as bash (an unquoted backslash is dropped, `$'...'` ANSI-C quoting is decoded, so `g\it push` and `git pu\sh` are pushes, `env -S 'git push'` is walked as a command string, and a push inside braces or an `if` and `then` body is seen). Shell keywords and braces no longer hide a push or a commit. A subcommand built at run time (`S=push; git $S origin`, `git pu$()sh`, `git {push,pull}`) and a shell alias given on the command line (`git -c 'alias.x=!git push origin main' x`, an unknown subcommand while an alias is defined) are treated as a push or a commit that cannot be judged: the push guard blocks, the secret scan scans and the review reports.
- `block-git-push.sh` applies the `-c` pairs whose key starts with `remote.`, `url.`, `branch.` or `push.` (any case) to the git calls that resolve the remote, so `-c remote.origin.pushurl=...`, `-c url.<base>.insteadOf=...` and `-c remote.pushDefault=...` change the answer. No other command-supplied `-c` pair reaches a git call of any of the three hooks, so `git -c core.fsmonitor=<program> commit -a` cannot make a hook run the program before the permission decision, and expands a literal URL through `git ls-remote --get-url` (insteadOf), checking both the literal and the expanded URL. Leading `GIT_DIR` and `GIT_WORK_TREE` assignments (also after `env`) count like `--git-dir` and `--work-tree`.
- The git guards fail closed on errors. `pre-commit-secret-scan.sh` checks the Python exit status: when a commit was detected but its scan cannot be prepared (the throwaway scan directory cannot be created, a git call times out, the parser dies) it blocks with a message instead of letting the commit through with an empty job list. A gitleaks run that fails (exit status other than 0 or 1) blocks with its own message. `block-git-push.sh` blocks on an unexpected error after a push was detected, and on a parser that exits abnormally for a command that mentions push or commit, also behind quotes, backslashes or backticks (`git pu""sh`). `pre-commit-secret-scan.sh` blocks a commit whose directory cannot be resolved (`cd "$DIR"`, `cd ~user`, `cd -`) instead of scanning the payload directory, and without Python it prints a warning on stderr before allowing. Only a missing gitleaks (or git, for a remote name) still allows, with a note.
- `pre-commit-secret-scan.sh` treats `git stage` like `git add`, and skips `--trailer`, `-m`, `-F`, `-C`, `-c`, `--author`, `--date`, `--cleanup`, `--fixup`, `--squash`, `--template` and `--pathspec-from-file` with their separate values, so `git commit --trailer "k: v" -m x file` scans `file` instead of treating the trailer as a pathspec.
- `hooks/protect-config.sh` and `hooks/protect-claude-settings.sh` cut an NTFS stream suffix (`::$DATA`, `:$DATA`, `:name`, `:name:$DATA`) from the last path component before matching, and keep a leading drive letter colon, so `settings.json::$DATA` asks like `settings.json`.
- Known limits are written down in the `block-git-push.sh` and `pre-commit-secret-scan.sh` headers and in `hooks/README.md`: `echo "git push" | bash`, `find -exec git push`, `su -c`, PowerShell `iex` and `Start-Process`, `pwsh -EncodedCommand` and abbreviated pwsh parameters, the glued `cmd /c"..."` form, `popd` and `Pop-Location`, a hook that Claude Code stops at its timeout (it does not block), and, for the secret scan, a secret written to a new file earlier in the same command line. The headers and the README also state the threat model: the hooks stop accidental pushes and accidental secret commits, they are not a sandbox against deliberately obfuscated commands. `block-git-push.sh` and `pre-commit-secret-scan.sh` run their parser from a temp file (`python -I`, with `python -c` as the fallback) because it no longer fits a safe command line.
- `hooks/agent-write-guard.sh` closes read-only gaps. Newly denied for a guarded agent:
  - git: a `GIT_*=` variable (prefix word, `env`, `export`, PowerShell `$env:`), `fetch` and `ls-remote` with `--upload-pack` or `--exec` (prefixes included), `fetch --recurse-submodules`, `grep -O` and `--open-files-in-pager`, and a leading `--exec-path`.
  - Package managers: the runners (`npx`, `bunx`, `pnpx`, `uvx`, `pnpm dlx`, `yarn dlx`, `npm exec`, `bun x`), install and remove aliases (`in`, `isntall`, `un`, `r` and the rest), a value option hiding the subcommand (`npm --maxsockets 5 install x`), `version`, `pkg`, `publish`, `init`, `create`, `npm config set`, `npm pack`, `yarn global add`, `python -m pip install`, `uv pip install`, `cargo fmt`, `cargo clippy --fix` and `cargo package`. `npm pkg get` and a bare `npm version` stay allowed.
  - Writes: `curl -o`, `-O` and the other output options (also `-w '%output{file}'`), `wget`, `sort -o`, `flock`, `robocopy`, `xcopy`, the `cp` link and preserve options, PowerShell `[IO.File]` write and open methods, `IO.FileStream`, `.Delete(`, `.MoveTo(`, `.CopyTo(`, `Expand-Archive` and `Compress-Archive`, `ruby -i` and `gawk -i inplace` (next to `sed -i` and `perl -i`, which no longer mistake `perl -Ilib` or `-MList::Util` for `-i`).
  - Links: `mklink` (also through `cmd /c`), `junction`, `fsutil hardlink` and `fsutil reparsepoint`, next to the existing `ln` and `New-Item`.
  - Hidden execution: backticks and `$(...)` inside double quotes, `<(...)` and `>(...)` bodies, `env -S` strings, `watch`, `script -c`, `rg --pre`, `trap` with an action, `start` in Bash, and PowerShell `iex`, `Invoke-Expression`, `Start-Process`, `Invoke-Command`, `Start-Job`, `Invoke-Item`, `[scriptblock]::Create` and `New-Object -ComObject`. A file in the agent's memory dir is never run: as the command, through `source` or `.`, as an interpreter's program file, as a module or rc file it preloads (`node -r`, `--import`, `bash --rcfile`, `ruby -r`), as the `-f` program of `sed`, `awk` or `make` (also `gawk -E` and `-i`, and `-f -` with the file on `<`), or as an interpreter's `<` input when the code is not given with `-c` or `-e`.
  - Command names match on the bare name (`/usr/bin/xargs`, `\xargs`), and `tool_name` `Monitor` is judged like Bash.
- `hooks/agent-write-guard.sh` no longer denies a heredoc body as if it were commands. The body is text when a bare reader (`cat`, `head`, `wc`, `grep`, `jq`, `sort` and similar, not `less` or `more`) starts the line, the delimiter closes and nothing pipes it on. An unquoted body is still searched for `$(...)`, `${...}` and backticks. A command that defines a function or alias, uses `eval`, or sets `PATH`, `LD_PRELOAD`, `BASH_ENV` or `IFS`, gets no heredoc allowance, and so does an unquoted body with a line that ends in an odd number of backslashes (a continuation can end the heredoc early). These checks also run on a copy of the command with quotes and backslashes removed, so a keyword split by quotes is seen. Words inside the body of a plain heredoc with a quoted delimiter do not count for these checks (bash never expands or runs that body), so a memory note written with `cat > ~/.claude/agent-memory/<agent>/n.md <<'EOF'` may mention `cd`, `HOME` or `eval`, also when the target is written with `$HOME`, `${HOME}` or `"$HOME"`. A `<<<` here-string is text for a reader, `read` or a plain text filter (`tr`, `cut`, `base64` and similar, not `sed` or `awk`, which can run text), and a pipe may carry it on only to another reader or filter.
- `hooks/agent-write-guard.sh` allows `rm`, `cp`, `touch`, `mkdir` and redirects when every target is an absolute or `$HOME`/`~` path inside the agent's own memory dir, as the header promises. The allowance does not apply under `xargs`, `parallel` or `find -exec`, or to a relative, quoted (other than `"$HOME"`), glob, brace or `..` path. It is off for the whole command when the command changes directory (`cd`, `pushd`, `Set-Location`, `env -C`, `sudo -D`) or names `HOME` other than as `$HOME` (`HOME=`, `for HOME in`, `read HOME`, `unset HOME`), also when the name is split by quotes or backslashes (`HO''ME`). It is off as well for `eval`, `read`, `mapfile`, `readarray`, `printf -v`, `declare -n`, `${!name}` and PowerShell `Set-Variable`, `New-Variable`, `Set-Item` on `variable:` or `env:` and `SetEnvironmentVariable`, which set a variable by a name the text does not show. An unquoted `$HOME` or `${HOME}` path counts only when HOME has no whitespace and none of `*?[` (bash splits and globs it); `~` and `"$HOME"` always count.
- `hooks/agent-write-guard.sh` fails closed: the Python body runs from a temp file, input is read as UTF-8 bytes, and deeply nested input or a Python that cannot run gives a deny for a guarded agent instead of a silent allow. The test seam `AGENT_WRITE_GUARD_TEST_NO_CHECKER` proves that deny.
- The `hooks/agent-write-guard.sh` header and `hooks/README.md` list what is still not seen: interpreters writing files, `sed` and `awk` programs, script files run by name, git aliases, a `curl -K` config and text piped into a shell. Deliberately obfuscated commands are out of scope: the allowances are kept narrow so that obfuscation falls back to deny where it can be seen. Add `Monitor` to the guard's settings matcher if your Claude Code version does not route Monitor through the Bash entry.
- `docs/SELF-MONITORING.md` no longer shows a script that skips on `--no-verify` or advises bypassing with it, `assets/card-architecture.html` and `docs/WHY.md` say Bash and PowerShell for `block-git-push.sh`, and the `hooks/README.md` rows say "Before any Bash or PowerShell command".
- Regression cases for all of the above in `hooks/test-hooks.sh`.

## [1.3.1] - 2026-11-13

### Changed
- The Japanese, Korean and Simplified Chinese READMEs are back in sync with v1.3: six missing hook rows, the `diagnose-before-finding` skill row, the global Quick Start, the preset banner and the read-only-by-intent and model-alias notes.

### Added
- `tests/count-check.sh` now checks that each translated README's hooks and skills tables list the same scripts and skills, in the same order and row count, as the English README.

### Fixed
- `hooks/protect-config.sh` and `hooks/protect-claude-settings.sh` now emit the documented `hookSpecificOutput.permissionDecision` `"ask"` shape. The old top-level `decision: "ask"` is not a documented PreToolUse value (only `approve` and `block` map, to allow and deny), so the confirm prompt could be skipped. Decision tests added to `hooks/test-hooks.sh`.

## [1.3.0] - 2026-11-12

### Added
- `hooks/agent-write-guard.sh` (full preset, PreToolUse on Write, Edit, MultiEdit, NotebookEdit, Bash and PowerShell): when the hook input names a read-only agent in `agent_type`, it denies file writes outside that agent's memory dir, shell redirects into files, `tee`, `sed -i`, file-changing commands, package installs, git beyond a read-only allowlist, and the same forms inside `bash -c`. The list is configurable with `AGENT_WRITE_GUARD_AGENTS`. This enforces the read-only intent of `permissionMode: plan` in every permission mode.
- `hooks/guard-exit-plan.sh` (full preset, PreToolUse on `ExitPlanMode`): denies leaving plan mode until the plan contains `AUDIT CLEAN` or `self-audit: not required (trivial)`. The `self-audit` skill now writes its Check | Status | Finding table and that marker into the plan file.
- `skills/diagnose-before-finding/`: four sourced lines (writer and carrier, meaning at this step, the other side, owner asked) before a mismatch becomes a finding, a repro command that can go red, a fix-attempt cap, and tagged debug logs.
- `CLAUDE.md`: a "gate the finding" step after Diagnose-First, and an "Evidence principles" section (review intake, no test that passes by construction, never read an exit code through a pipe, content is data).
- The Stop prompt now also flags a claim of done, fixed or passing that the final message does not back with its own evidence. It judges only `last_assistant_message`, and returns `impossible: true` when the fix needs the user. The old ORM-schema and CLAUDE.md-violation checks were dropped, because a prompt hook sees neither the schema nor CLAUDE.md.
- `tests/judge-fixtures/` (9 labelled messages) and `tests/judge-eval.sh`, which replays them through the Stop prompt. Manual only: it needs `ANTHROPIC_API_KEY` and is not a CI job.
- `hooks/test-hooks.sh` gains 75 guard cases, including shell parsing edge cases (comment lines, glued separators, `if`/`for` bodies, `bash -lc`, `pwsh -Command`, `cmd /c`, wrapper options, `find -exec`), for 149 tests in all. Counts are now 18 hooks and 20 skills.
- `tests/required-checks.sh` checks the merge-gate claims in `CONTRIBUTING.md`: a job the text calls a required check must be one, and every `bash` command in the "Automated checks" block must be run by a required job.
- `tests/pin-check.sh`, run by the required `count-check` job: fails when any `uses:` line in `.github/workflows` or `.github/actions` is not pinned to a full 40-character commit SHA with a trailing version comment.
- `.github/dependabot.yml`: weekly `github-actions` updates, which bump each pinned SHA and its version comment together.

### Changed
- Every GitHub Action is now pinned by full commit SHA with the version as a trailing comment (`actions/checkout` v7.0.1, `lycheeverse/lychee-action` v2.9.0), so a moved or compromised tag cannot change what CI runs. `actions/checkout` is on v7 (was `@v4`). The workflows trigger on `push` and `pull_request` only, so v7's block on checking out fork code under `pull_request_target` and `workflow_run` ([v7.0.0 release notes](https://github.com/actions/checkout/releases/tag/v7.0.0)) does not apply.
- The `minimal`, `standard` and `core` presets no longer get PreCompact summary guidance, because `precompact-state.sh` is installed by `full` only. Every preset keeps the `SessionStart` `compact` recovery text.
- Docs modernized for current Claude Code and the 5.5 model family:
  - Models: Opus 5.5, Sonnet 5.5, Haiku 5.5 and Fable 5.2 named where tiers are discussed, with the aliases (`fable`, `best`, `opusplan`, `inherit`, `[1m]`), the subagent model order and `CLAUDE_CODE_SUBAGENT_MODEL`. Agent tiering is unchanged (1 opus, 10 sonnet, 1 haiku).
  - Pricing: dollar tables removed from `docs/ARCHITECTURE.md`, `docs/SETTINGS-GUIDE.md`, `docs/BENCHMARKS.md`, `agents/README.md` and `FAQ.md`. They now give relative tiers and link the official pricing and costs pages.
  - Hooks: `hooks/README.md` lists all 33 hook events with the handler types each accepts, documents the five handler types, `if`, `onFailure` and `timeout`, and says when a prompt hook is the right tool.
  - Agents and skills: current frontmatter fields documented in `agents/README.md` and `skills/README.md`; skills are described as natural-language triggered and also runnable as `/name`; the worktree claim in `agents/README.md` is corrected.
  - Settings: the permission section adds the project-file scope limits, subagent mode inheritance, and the `blockWritesOutsideWorkingDirectories`, `denyInsteadOfPrompting` and `sandbox.enabled` keys; auto mode classifier facts updated.
  - Memory: the auto memory limit is the first 200 lines or 25KB of `MEMORY.md`; `docs/ARCHITECTURE.md` explains `@path` imports and native `AGENTS.md` reading.
  - `GETTING-STARTED.md` gains Output Styles, Workflows and "Packaging Your Fork as a Plugin" sections; the ROADMAP keeps the plugin marketplace under Not Planned with an updated rationale.

### Fixed
- D1: `verify-subagent-findings` now delivers its warning to Claude through `additionalContext`. A synchronous hook's `systemMessage` is shown to the user only.
- D2: Removed the prompt hooks on PreCompact and PostCompact, which Claude Code does not support (only command, http and mcp_tool handlers run there). Compaction guidance now comes from `precompact-state.sh` stdout, plus an inline `SessionStart` hook with the `compact` matcher for recovery after compaction. The MCP failure guidance moved to the new `hooks/mcp-failure-hint.sh` (Standard preset).
- D3: Removed the agent-teams flag from the template and corrected the docs. Subagents need no env flag; `CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS` enables the separate, experimental agent teams feature.
- D4: Corrected the read-only reviewer claims. `permissionMode: plan` holds only when the main session runs in `default` or `dontAsk` mode, and agents that set `memory` can still write.
- D5: Removed `effortLevel` from the template. It is ignored for Opus 5.5 and later; use `/effort`.
- D6: Corrected stale facts: the plugin system, the MCP config path (`~/.claude.json`), the permission modes (six, not four), the model id in the cross-tool guide, the version string in `setup.sh`, and the ROADMAP.

### Upgrading from 1.2

The installer merges into your existing `~/.claude/settings.json` and never removes entries, so remove these by hand:

- The `PreCompact` entry of type `prompt`. Keep the `precompact-state.sh` command entry.
- The whole `PostCompact` block.
- The `PostToolUseFailure` prompt entry (and its old `mcp__*` matcher). `mcp-failure-hint.sh` replaces it.
- `env.CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS`. Keep it only if you use agent teams.
- `effortLevel`.

## [1.2.0] - 2026-09-26

### Added
- `Wiring (new symbol)` row in `CLAUDE.md`'s Verify-After-Complete table: a new symbol must be imported/registered/called and data must flow end to end, not just pass tests.
- Fresh-angle principle folded into `CLAUDE.md` check 7: cross-check any non-trivial conclusion from outside the context that produced it (cold subagent, whole-tree grep, authoritative source, adversarial pass).
- Stop condition on check 7: two passes on the same artifact with no new finding means stop and escalate to the user, not loop indefinitely.
- A skip-excuse clause on each of the four mandatory `CLAUDE.md` rules, naming and rebutting the rationalization most likely to precede skipping it.
- "A prose rule is not a hook" section in `CLAUDE.md`: if a check must never be skipped and a script can decide it, make it a hook.
- `self-audit` skill (19 total), installed by `full`: runs the `verify-plan` checklist against your own plan before ExitPlanMode.
- `memory-curator` agent (12 total), installed by `full`: audits a memory directory against its index whole-tree and writes a dated health report.
- Three hooks (15 total, from 12), each wired in `examples/settings-template.json`: `protect-claude-settings.sh`, `verify-subagent-findings.sh`, `no-dash-check.sh`.
- `hooks/check-no-dash-file.py`: a manual sanitizer for prose posted to external systems from a shell command, closing the shell-to-network path the Write/Edit hooks can't reach.
- "Scoping a hook to specific projects" section in `hooks/README.md`.
- `tests/count-check.sh` guard and CI job: derives every published component count from the filesystem and asserts each copy agrees.
- Eight further `count-check.sh` bindings covering per-preset file totals (4/10/20/55) in `setup.sh` and the walkthrough deck cards.
- `tests/required-checks.sh` guard and advisory `required-checks` CI job: compares workflow job ids against the branch ruleset's required status checks.
- A fourth `required-checks.sh` section: asserts `docs/ROADMAP.md`'s CI bullet matches the enforcement actually in effect.
- "Why this rule exists" intent preamble on the five path-scoped rule files.
- Advisory `shellcheck` CI job (in Install Test), linting `hooks/*.sh`, `setup.sh`, and `tests/*.sh` on every push and pull request.

### Changed
- `CONTRIBUTING.md` now documents the automated checks: `tests/count-check.sh`, a "Component Counts" section, and the commands to run before opening a PR.
- Link-check CI now runs lychee with `--include-fragments`, validating `#anchor` targets against real headings.
- `post-commit-review.sh` now explains WHY auth/guard/middleware/schema/env files are higher-risk, not just that they are.

### Fixed
- Corrected the CI description in `docs/ROADMAP.md`, which still said checks "do not gate merges" after four had become required status checks.
- Removed the last 15 em-dashes from six tracked files (`docs/SELF-MONITORING.md` and five skills).
- Repaired the sanitization gate in `.github/PULL_REQUEST_TEMPLATE.md`, which scanned the whole repo instead of only the PR's changed files.
- Corrected the preset menu in `setup.sh` ("11 agents, 18 skills" to the actual 12 and 19).
- Updated the visual assets (overview/social cards, architecture card, walkthrough deck) to current component counts.
- Corrected the "43 automated tests" figure to 55 in `README.md`, `docs/ROADMAP.md`, and the three translated READMEs.
- Corrected seven stale component counts across the documentation and translations that the earlier count sweep's pattern could not match.

## [1.1.0] - 2026-07-11

### Added

- A `hook-tests` CI job (in the Install Test workflow) that runs `hooks/test-hooks.sh` on every pull request, so a hook that fails the smoke suite (syntax, or mishandling empty / malformed / missing-field stdin) now blocks merge instead of only being checked when a contributor remembers to run it locally.
- `pr-review` skill: fetches a GitHub or Gitea pull request's diff, runs the same multi-agent analysis as `review-full` plus any project-specific rules the target repo documents, then posts the verdict (approve/request-changes/comment) as a real PR review via the platform's API, with reviewer-identity-aware self-review handling and a mandatory self-verification pass before posting.
- An "When to Use an Agent vs a Skill vs the Main Thread" decision framework in `agents/README.md`, teaching when to reach for each, the "wire it, don't just define it" rule, and how to right-size an agent roster for your own stack. Cross-linked from the architecture diagram and the getting-started glossary. [PR #37]
- `testing-general` rule: framework-agnostic testing conventions (discover-don't-assume, Arrange/Act/Assert, deterministic tests) that complement the stack-specific testing.md. [PR #29]
- `pre-commit-secret-scan.sh` hook, which runs gitleaks on staged content before `git commit` and blocks the commit if a secret is detected (fails open if gitleaks is not installed). [PR #28]
- `instructions-loaded.sh` hook, which logs which CLAUDE.md and rules files load into context and why, making path-scoped rule injection observable. [PR #28]
- `architecture-reviewer` agent, providing structural review (dependency direction, circular deps, god files, dead code, modularity) that complements the line-level code-reviewer. [PR #28]
- `core` install preset: a curated middle tier between `standard` and `full`, adding two review agents (security-reviewer, qa-tester), six broadly-useful skills (review-full, review-diff, test-check, deploy-check, db-check, changelog), and two path-scoped rules (testing, database-schema). [PR #14]
- A token-budget table in the README showing the context cost of each component and when it loads, so you can decide what to copy on a per-token basis. [PR #13]
- A CI link check (lychee) that verifies every Markdown link on each push and pull request. [PR #13]

### Changed

- CLAUDE.md now installs globally to `~/.claude/CLAUDE.md` by default instead of a per-project root copy, so its four behavioral rules apply to every project on your machine. The `setup.sh` installer prompts for the global path and backs up any existing `~/.claude/CLAUDE.md` before writing. The quick-start, SETUP, GETTING-STARTED, FAQ, AGENTS, and cross-tool docs were updated to match; a project-level `CLAUDE.md` remains documented as an optional team-shared, repo-committed convention.
- Made the agent roster framework-agnostic: the "check package.json" convention is now "check the project manifest" across every agent, and database-review guidance no longer hardcodes Prisma (ORM-specific behavior is now shown as examples, with the ORM list covering Eloquent, ActiveRecord, Hibernate/JPA, EF Core, SQLAlchemy, Django ORM, and GORM). [PR #37]
- The `review-full` skill now wires the `architecture-reviewer` agent, spawning up to four review agents by what changed; the architecture diagram was rewritten to mark which agent flows are actually wired versus illustrative. [PR #37]
- The `full` install preset now installs all 12 hooks; it previously omitted `instructions-loaded.sh` and `pre-commit-secret-scan.sh`. [PR #37]
- Consolidated the README calls-to-action into one clear path and fixed remaining "three rules" stragglers so the on-ramp is unambiguous. [PR #34]
- Reworked the on-ramp into a single linear flow (README CTA plus a hands-on-first GETTING-STARTED) so new readers have one obvious starting point. [PR #33]
- Re-encoded the hero walkthrough GIF about 23% smaller (5.6 MB to 4.3 MB) with no visible quality loss; same dimensions and runtime. [PR #15]
- Right-sized the compliance wording: the unmeasured "~80%" figure is replaced with honest qualitative phrasing, while the accurate "hooks fire deterministically" property is kept. [PR #13]
- The two example-only rule files (`api-endpoints`, `testing`) now carry a clear "replace with your own conventions" banner so adopters know they reflect one project's patterns. [PR #13]

### Fixed

- Removed `isolation: worktree` from the four read-only review agents (`verify-plan`, `code-reviewer`, `security-reviewer`, `architecture-reviewer`). Worktree isolation requires a git repository at the workspace root, so these agents failed with "Cannot create agent worktree" for anyone whose Claude Code root is a non-git parent directory (for example, one folder holding several project repos). Because the agents are read-only (`Read`, `Grep`, `Glob`) under `permissionMode: plan`, the isolation guarded against writes they can never make; the unbiased "cold" review they provide comes from each subagent's fresh context window, not from a fresh checkout. The agents now run at any workspace root with no loss of review quality. `agents/README.md` and `docs/WHY.md` were updated to describe worktree isolation as a tool for write-capable agents only.
- Corrected a second identity name, heading casing, and completed gaps in the three translations. [PR #32]
- Fixed consistency drift across component counts, pricing figures, tables, and the translated READMEs so every surface agrees. [PR #31]
- Memory `session.md` and `reminders.md` are no longer tracked by git despite being described as "git-ignored for privacy"; they now ship as `.example` templates that `setup.sh` seeds locally on install. [PR #12]
- Renamed two skills that shadowed built-in slash commands: `review` to `review-full`, and `init-project` to `scaffold-project`. [PR #12]
- Repaired broken relative links across the docs and the three translated READMEs. [PR #12, PR #13]
- Corrected a dead `WHY.md` reference in the installer and the issue template (now `docs/WHY.md`). [PR #12]

### Removed

- Consolidated the `api-documenter` agent into `docs-writer` (which already covered API docs and OpenAPI), bringing the roster from 12 agents to 11. [PR #37]
- Dropped the `release`, `oss-contribute`, and `npm-publish` skills, which were out of scope for a Claude Code configuration reference (they target package publishing and OSS contribution workflows, not harness setup). [PR #30]

## [1.0.0] - 2026-03-25

Initial public release.

### Added

- 11 specialized agents with model tiering (opus / sonnet / haiku) and permission modes.
- 17 natural-language-triggered skills covering code review, testing, deployment, session management, and more.
- 10 lifecycle hooks for deterministic automation across the session lifecycle.
- 5 path-scoped behavioral rules (API endpoints, database schema, testing, session lifecycle, memory).
- A CLAUDE.md template with four behavioral rules: Verify-After-Complete, Diagnose-First, Plan-First, and Verify-Before-Exit-Plan.
- A built-in opt-in memory system template and a full settings template.
- A `setup.sh` installer with minimal, standard, and full presets, cross-platform OS detection, and safe file copying.
- A beginner guide, cross-tool guide, FAQ, troubleshooting guide, and four framework-specific CLAUDE.md examples.
- Battle-story documentation (`docs/WHY.md`) explaining the reasoning behind each component.

[Unreleased]: https://github.com/faizkhairi/claude-code-blueprint/compare/v1.10.0...HEAD
[1.10.0]: https://github.com/faizkhairi/claude-code-blueprint/compare/v1.9.2...v1.10.0
[1.9.2]: https://github.com/faizkhairi/claude-code-blueprint/compare/v1.9.1...v1.9.2
[1.9.1]: https://github.com/faizkhairi/claude-code-blueprint/compare/v1.9.0...v1.9.1
[1.9.0]: https://github.com/faizkhairi/claude-code-blueprint/compare/v1.8.1...v1.9.0
[1.8.1]: https://github.com/faizkhairi/claude-code-blueprint/compare/v1.8.0...v1.8.1
[1.8.0]: https://github.com/faizkhairi/claude-code-blueprint/compare/v1.7.1...v1.8.0
[1.7.1]: https://github.com/faizkhairi/claude-code-blueprint/compare/v1.7.0...v1.7.1
[1.7.0]: https://github.com/faizkhairi/claude-code-blueprint/compare/v1.6.0...v1.7.0
[1.6.0]: https://github.com/faizkhairi/claude-code-blueprint/compare/v1.5.1...v1.6.0
[1.5.1]: https://github.com/faizkhairi/claude-code-blueprint/compare/v1.5.0...v1.5.1
[1.5.0]: https://github.com/faizkhairi/claude-code-blueprint/compare/v1.4.0...v1.5.0
[1.4.0]: https://github.com/faizkhairi/claude-code-blueprint/compare/v1.3.2...v1.4.0
[1.3.2]: https://github.com/faizkhairi/claude-code-blueprint/compare/v1.3.1...v1.3.2
[1.3.1]: https://github.com/faizkhairi/claude-code-blueprint/compare/v1.3.0...v1.3.1
[1.3.0]: https://github.com/faizkhairi/claude-code-blueprint/compare/v1.2.0...v1.3.0
[1.2.0]: https://github.com/faizkhairi/claude-code-blueprint/compare/v1.1.0...v1.2.0
[1.1.0]: https://github.com/faizkhairi/claude-code-blueprint/compare/v1.0.0...v1.1.0
[1.0.0]: https://github.com/faizkhairi/claude-code-blueprint/releases/tag/v1.0.0
