# Troubleshooting

Common issues and fixes. Search this page (Ctrl+F) for your error message or symptom, or use the quick triage below to jump to the right section.

## Run the doctor first

If you installed with `setup.sh`, start with its health check. It reads your install and changes nothing:

```bash
cd claude-code-blueprint
./setup.sh --doctor
```

It prints one line per check and exits 1 if any line says `[FAIL]`:

| Line | Meaning | Fix |
|---|---|---|
| `[FAIL] No working Python 3` | The hooks that parse JSON need Python 3. A `python3` under `WindowsApps` that does not run is the Windows Store stub. | Install Python 3 (see "python: command not found" below) |
| `[FAIL] settings.json is not valid JSON` | Claude Code cannot load your hooks or permissions. | Fix the line and column it names, or restore a copy from `~/.claude/backup/` |
| `[FAIL] settings.json: ... a script that does not exist` | A hook in settings.json runs a file that is not there, so that hook fails every time it fires. | Re-run `./setup.sh` with your preset, or remove that hook entry |
| `[FAIL] ... fails bash -n` | An installed hook script has a syntax error. | Re-copy it from `hooks/`, or fix your edit |
| `[FAIL] Unreplaced placeholder` | A file in `CLAUDE.md`, `settings.json` or the hooks, agents, skills or rules folders still holds `{USER_NAME}`, `{PROJECTS_ROOT}`, `{CLAUDE_CONFIG_PATH}` or `{MEMORY_MD_PATH}`. A file of your own that uses one on purpose shows here too. | Replace it by hand, or re-run `./setup.sh` and accept the placeholder prompt |
| `[FAIL] settings.json: ... not a list` (or `not an object`) | The `hooks` block does not have the shape Claude Code expects (an event maps to a list of matcher blocks, each with a list of hooks). | Compare it with `examples/settings-template.json`, or restore a copy from `~/.claude/backup/` |
| `[WARN] settings.json starts with a UTF-8 byte order mark` | Some editors on Windows save one. `setup.sh` reads it; other JSON readers may not. | Save the file as UTF-8 without a BOM |
| `[WARN] gitleaks not found` | `pre-commit-secret-scan.sh` is installed but lets every commit through without it. | Install gitleaks, or ignore if you do not want the scan |
| `[WARN] The enabled blueprint-guards plugin ships ..., which settings.json also wires` | The guards are installed twice: once by `setup.sh` in `~/.claude/settings.json`, once by the plugin. Claude Code does not deduplicate a plugin's hook against yours, so each guard runs twice. | Pick one path: remove those hooks from `settings.json`, or disable the plugin with `/plugin disable blueprint-guards@claude-code-blueprint` |
| `[WARN] The enabled faizkhairi-claude-code-blueprint plugin (blueprint-skills in v1.7.0) ships ..., which is also in ~/.claude/skills` | A skill is installed twice: once by `setup.sh` in `~/.claude/skills`, once by the plugin. Claude Code lists both. | Keep one: delete that skill's folder in `~/.claude/skills`, or, if you changed your copy, keep it and disable the plugin with `/plugin disable faizkhairi-claude-code-blueprint@claude-code-blueprint`. The doctor reads `~/.claude/settings.json` only, so check a plugin enabled for one project yourself |

On a machine where `setup.sh` never ran, it reports "not installed" and exits 0, unless a prerequisite check (such as Python 3) fails. To see what a run would change before you make it, use `./setup.sh --preset=<preset> --dry-run`: it prints the settings.json change as a unified diff and writes nothing.

## Quick triage

```
What is going wrong?
|
|-- A hook does not run, runs but does nothing, or blocks everything
|     -> Hooks
|
|-- An agent will not spawn, fails, edits the wrong files, or stops early
|     -> Agents  (also: Agents (continued))
|
|-- An MCP server crashes, or its tools do not appear
|     -> MCP Servers
|
|-- Claude ignores CLAUDE.md, or path-scoped rules do not load
|     -> Rules and CLAUDE.md
|
|-- A setting has no effect, or permissions behave unexpectedly
|     -> Settings
|
|-- Sessions cost more than expected
|     -> Cost
|
|-- "command not found", "permission denied", or path/tilde issues
|     -> Windows-Specific  (and: Hooks work on Mac but not Windows)
|
|-- Skills report "file not found" for ./memory
|     -> Skills and Memory
|
|-- Files were created in the project instead of ~/.claude/
|     -> Configuration
|
|-- You use Fish/Zsh, or cloned the full git history
|     -> Shell Compatibility
|
|-- A deprecated permission wildcard syntax warning
      -> Syntax Changes
```

Each branch maps to a section below. Ctrl+F the section name if a link does not jump.

---

## Hooks

### "Hooks aren't firing"

**Symptoms:** You configured a hook in `settings.json` but Claude doesn't mention it running, and the expected behavior doesn't happen.

**Causes and fixes:**

1. **Wrong file path in settings.json.** The `"command"` field must point to the actual script location. Check that the path resolves correctly:
   ```bash
   # Test it directly
   bash ~/.claude/hooks/protect-config.sh
   ```
   If the file isn't found, correct the path. On Windows, see [Windows Notes](GETTING-STARTED.md#windows-notes) for path format differences.

2. **Hook file doesn't exist at the expected location.** If you copied hooks from this blueprint, verify they're in `~/.claude/hooks/` (or wherever your settings.json points).

3. **Wrong matcher.** The `"matcher"` field must match the tool name exactly. Common mistakes:
   - `"bash"` (lowercase) won't match; use `"Bash"`
   - `"write"` won't match; use `"Write|Edit"` for file operations
   - For MCP tools, use `"mcp__*"` as the matcher

4. **JSON syntax error in settings.json.** A trailing comma, missing quote, or unclosed bracket silently breaks the entire hooks config. Validate your JSON:
   ```bash
   python -c "import json; json.load(open('$HOME/.claude/settings.json'))"
   ```

### "Hook runs but has no effect"

**Symptoms:** The hook fires but doesn't block or modify behavior.

**Causes and fixes:**

1. **Exit code is always 0.** For PreToolUse hooks that should block actions, the script must return exit code 2 (deny). Exit code 0 means "allow." Check that your error paths use `exit 2`, not `exit 1` (which means "error" and shows a warning but doesn't block).

2. **Output goes to stdout instead of stderr.** Hook messages to the user must go to stderr (`>&2`). Messages to stdout are consumed by Claude as tool input.

### "Hook blocks everything"

**Symptoms:** A PreToolUse hook blocks more actions than intended.

**Causes and fixes:**

1. **Matcher is too broad.** `"matcher": "Bash"` fires on *every* shell command. If your hook logic doesn't filter properly, it blocks everything. Add specific command filtering inside the script (e.g., check for `git push` before blocking).

### "A guard fires twice" / "I see the same block message twice"

**Symptoms:** One `git push` or one config edit shows the same guard message twice, or a guard seems slow.

**Cause and fix:** the guard is installed two ways. `setup.sh` wired it into `~/.claude/settings.json`, and the optional `blueprint-guards` plugin is also enabled. Plugin hooks merge with your own and are not deduplicated against them, so both copies run. `./setup.sh --doctor` names the guards it finds in both places. Keep one: remove those hook entries from `settings.json`, or disable the plugin (`/plugin disable blueprint-guards@claude-code-blueprint`).

---

## Agents

### "Agents keep failing" / "Agent tool not available"

**Symptoms:** Claude says it can't spawn agents, or agent invocations fail with errors about missing tools.

**Causes and fixes:**

1. **Model not available to you.** If your organization's `availableModels` allowlist blocks an agent's `model: opus`, Claude Code runs it on the newest Opus the allowlist permits, or on the main conversation's model when none is permitted. On a cloud provider (Amazon Bedrock, Google Cloud's Agent Platform, Microsoft Foundry) the alias can resolve to an older version or fail if that model is not enabled in your account. Fix it by enabling the model, or change the agent's frontmatter to `model: sonnet` or `model: inherit`. See [sub-agents](https://code.claude.com/docs/en/sub-agents) and [model configuration](https://code.claude.com/docs/en/model-config).

2. **Agent .md file not found.** Custom agents must be in `.claude/agents/` (project-level) or `~/.claude/agents/` (global). Claude Code won't find agents in other locations.

3. **Agent teams are on.** Subagents need no env flag. If `CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS` is set, a subagent Claude names launches as a teammate instead. Remove the flag and restart Claude Code. See [SETTINGS-GUIDE.md](docs/SETTINGS-GUIDE.md#claude_code_experimental_agent_teams) for details.

### "Agent modifies files it shouldn't"

**Symptoms:** An analysis-only agent (like verify-plan or db-analyst) writes to files or runs shell commands.

**Fix:** Check the agent's frontmatter for `permissionMode: plan`, which is meant to keep the agent read-only. A subagent inherits the main conversation's permission mode: when your session runs in `bypassPermissions`, `acceptEdits`, or `auto` mode, the agent runs in that mode and its own `permissionMode` is ignored. The setting only applies in `default` or `dontAsk` mode. An agent that sets `memory` also gets Read, Write and Edit automatically. To enforce read-only in every mode, install `hooks/agent-write-guard.sh` (full preset). See [agents/README.md](agents/README.md) for the permission mode table.

---

## MCP Servers

### "MCP server crashes" / "MCP tool call failed"

**Symptoms:** Tools like `mcp__playwright__browser_navigate` or `mcp__context7__query-docs` fail with connection errors.

**Causes and fixes:**

1. **Docker not running (Docker MCP).** The Docker MCP server requires Docker Desktop to be running. Start Docker Desktop, then restart Claude Code.

2. **npx cache stale.** MCP servers installed via `npx -y` can use a stale cached version. Clear the cache:
   ```bash
   npx clear-npx-cache
   ```
   Then restart Claude Code to reinstall the MCP server.

3. **Port conflict.** Some MCP servers bind to specific ports. If another process occupies the port, the server crashes on startup. Check with `netstat -an | grep <port>` or `lsof -i :<port>`.

4. **One-time flake.** MCP servers are external processes that occasionally crash. The blueprint includes a `PostToolUseFailure` hook for MCP tools that instructs Claude to retry once. If it still fails, Claude falls back to non-MCP alternatives (e.g., `curl` instead of Playwright).

### "MCP tools not appearing"

**Symptoms:** You added an MCP server to `.mcp.json` (or `~/.claude.json`) but the tools don't show up.

**Causes and fixes:**

1. **Wrong config file location.** Project-level MCP config goes in `.mcp.json` in the project root (not `.claude.json` or `.claude/settings.json`). User-level MCP config goes in `~/.claude.json`. Verify what's registered with `claude mcp list`.

2. **Tools not in the permissions allow list.** After adding an MCP server, its tools must be listed in `settings.json` under `permissions.allow`:
   ```json
   "mcp__context7__resolve-library-id",
   "mcp__context7__query-docs"
   ```
   Or let Claude ask for permission each time (don't add to the list).

3. **Restart required.** MCP servers are loaded at startup. After changing `.mcp.json` or `~/.claude.json`, restart Claude Code.

---

## Rules and CLAUDE.md

### "Claude ignores my rules"

**Symptoms:** You wrote specific instructions in CLAUDE.md but Claude doesn't follow them.

**Causes and fixes:**

1. **CLAUDE.md is too long.** Claude Code loads CLAUDE.md into the context window. Very long files (200+ lines) dilute attention, and rules at the bottom get less weight. Keep CLAUDE.md under 200 lines, the target in [Anthropic's memory docs](https://code.claude.com/docs/en/memory), and extract details into topic files or [path-scoped rules](rules/). This repo's own CLAUDE.md is held under that line count, and under a byte ceiling, by `tests/token-budget.sh` in CI.

2. **Conflicting plugin instructions.** Plugins can inject their own instructions that compete with yours. Audit installed plugins and disable any that override CLAUDE.md or inject prompts on SessionStart. See [README.md](README.md).

3. **Rule is guidance, not enforcement.** CLAUDE.md rules are followed most of the time, but they're guidelines, not guarantees. If something MUST happen, make it a [hook](hooks/). Hooks fire deterministically, every time.

### "Path-scoped rules not loading"

**Symptoms:** A rule file in `.claude/rules/` doesn't seem to take effect when editing relevant files.

**Fix:** Check the `paths:` frontmatter in the rule file. The glob pattern must match the files you're editing. For example:
```yaml
---
paths:
  - "server/**/*.ts"
  - "prisma/**"
---
```
This rule only loads when Claude is working with files under `server/` or `prisma/`.

---

## Settings

### "Settings not taking effect"

**Symptoms:** You changed `settings.json` but Claude's behavior doesn't change.

**Causes and fixes:**

1. **Wrong file location.** Claude Code reads settings from multiple locations with a precedence order:
   - `~/.claude/settings.json`: global (user-level)
   - `.claude/settings.json`: project-level (in project root)
   Make sure you're editing the right one. Check which settings are active:
   ```bash
   claude config list
   ```

2. **JSON syntax error.** A single syntax error (trailing comma, missing quote) silently breaks the entire file. Validate:
   ```bash
   python -c "import json; json.load(open('$HOME/.claude/settings.json'))"
   ```

3. **Restart required.** Some settings (especially `env` variables and MCP configurations) are only read at startup. Restart Claude Code after changing them.

### "Permissions not working as expected"

**Symptoms:** Claude either asks for permission when it shouldn't, or doesn't ask when it should.

**Fix:** Check the interaction between `defaultMode` and the `allow` list:
- `"defaultMode": "dontAsk"` + tool in `allow` list = executes silently
- `"defaultMode": "dontAsk"` + tool NOT in `allow` list = still blocked
- Default mode (no `defaultMode` set) = asks for everything not in `allow` list
- `claude -p` with `CLAUDE_CODE_SUBPROCESS_ENV_SCRUB` set = default mode, whatever `defaultMode` says. The template no longer sets it, but installs from before v1.10.0 still have it ([details](docs/SETTINGS-GUIDE.md#claude_code_subprocess_env_scrub))

See [SETTINGS-GUIDE.md](docs/SETTINGS-GUIDE.md#defaultmode) for the full explanation.

### Auto mode classifier blocks legitimate actions

**Symptom:** Claude says "the classifier blocked this action" for something you expected to work.

**Fixes:**
1. **Add the command to your allow list**: allow-listed commands bypass the classifier entirely
2. **Add context to `autoMode.environment`**: tell the classifier about your trusted infrastructure (e.g., your GitHub org, internal domains)
3. **Check `claude auto-mode config`**: see what rules the classifier is applying
4. **Classifier fallback:** After 3 consecutive blocks, Claude will prompt you directly. Approve it once and the pattern is learned

---

## Cost

### "Cost is higher than expected"

**Symptoms:** Your Anthropic bill is larger than anticipated.

**Causes and how to reduce:**

1. **The Stop judge runs Sonnet on every response.** This applies only if you turned it on, or installed before v1.10.0. In a 50-response session, that's 50 extra Sonnet calls. To stop it, delete the entry with `"type": "prompt"` under `"Stop"` in `settings.json`.

2. **Parallel agent spawns.** Skills like `review-full` spawn up to 4 agents simultaneously, each with its own context window and token budget. Modify the skill to spawn fewer agents for lower-risk changes.

3. **Always-thinking + high effort.** `alwaysThinkingEnabled: true` with a high effort level maximizes reasoning depth but also token usage. Lower the level with `/effort` or disable always-thinking for routine tasks.

4. **Agent teams.** Agent teams use about 7x more tokens than standard sessions when teammates run in plan mode ([costs page](https://code.claude.com/docs/en/costs)).

**How to track:** The [cost-tracker.sh](hooks/cost-tracker.sh) hook logs session costs to `~/.claude/metrics/costs.jsonl`. Review this file to see which sessions cost the most.

See [SETTINGS-GUIDE.md](docs/SETTINGS-GUIDE.md#cost-implications) for the cost drivers and model tiers, and the [API pricing page](https://platform.claude.com/docs/en/about-claude/pricing) for current rates. `/usage` shows a session's token usage.

---

## Windows-Specific

### "bash: command not found"

**Symptoms:** Hook scripts fail because `bash` isn't recognized.

**Fix:** Claude Code hooks require a bash-compatible shell. On Windows:
- **Git Bash** (recommended): Installs automatically with [Git for Windows](https://git-scm.com/download/win). After installation, `bash` is available in Git Bash terminals and in VS Code's integrated terminal (select "Git Bash" as the shell).
- **WSL**: Works but the file system bridge between Windows and WSL adds latency for hook scripts.

See [GETTING-STARTED.md](GETTING-STARTED.md#windows-notes) for the full Windows setup guide.

### "python: command not found" or "python3: command not found"

**Symptoms:** Hook scripts fail because Python isn't found on PATH.

**Background:** All hooks auto-detect Python by trying `python3`, then `python`, then `py` (`command -v` on each). On Windows, `python3` is often the Microsoft Store stub under `WindowsApps`, which exits 49 without running anything; a candidate on that path is run once with `-c ''` and skipped when it fails. You need one working interpreter on your PATH. If none is found, hooks print a warning to stderr and exit cleanly (no blocking).

**Fixes:**
1. **Windows:** Install Python: `winget install Python.Python.3` or download from [python.org](https://python.org). The installer adds `python` to PATH.
2. **macOS:** Python 3 is typically pre-installed as `python3`. If not: `brew install python`
3. **Linux:** Install via your package manager: `sudo apt install python3` (Debian/Ubuntu) or `sudo dnf install python3` (Fedora)
4. **Verify:** Run `python --version` or `python3 --version` to confirm

### "Permission denied" on hook scripts

**Symptoms:** Running a hook script shows "Permission denied."

**Fix:** On Windows, Unix file permissions (`chmod +x`) are a no-op. Hook scripts run via `bash "path/to/script.sh"` in the settings.json `command` field, which doesn't require execute permission. If you're getting this error, check that:
1. The file path is correct
2. You're running via `bash "path"`, not trying to execute the script directly

### "Hook path not found" / tilde expansion issues

**Symptoms:** Settings.json references `~/.claude/hooks/script.sh` but the hook isn't found.

**Fix:** Tilde (`~`) expansion depends on the shell. In Git Bash, `~` expands to `/c/Users/YourUser`. If hooks aren't found:
1. Try an absolute path: `"command": "bash \"/c/Users/YourUser/.claude/hooks/script.sh\""`
2. Or use the `$HOME` variable: `"command": "bash \"$HOME/.claude/hooks/script.sh\""`

---

## Skills and Memory

### "Skills show 'file not found' for ./memory"

**Symptoms:** A skill like load-session or save-session fails with an error such as `./memory/core/session.md not found`.

**Cause:** `./memory/` is the built-in opt-in memory folder, not a placeholder. The error means memory was not enabled (so the folder was never created), or you are running Claude from a directory that has no `./memory/` folder. Memory paths are relative to your current working directory.

**Fix:**
1. Enable memory: run `./setup.sh` and choose Yes at the memory prompt. This creates `./memory/` and removes the `~/.claude/.memory-disabled` marker.
2. Run Claude from the directory that holds your `./memory/` folder (memory is per-project / per-cwd).

This is separate from the `{...}` placeholder variables (`{CLAUDE_CONFIG_PATH}`, `{PROJECTS_ROOT}`, `{MEMORY_MD_PATH}`). To check for those, see [skills/README.md](skills/README.md#required-replace-placeholder-variables).

---

## Agents (continued)

### "Agent generates analysis but won't modify files"

**Symptoms:** You asked an agent to fix something, but it only analyzes and reports. It never actually edits files or runs commands.

**Cause:** The agent has `permissionMode: plan` in its frontmatter, which keeps it read-only when your main session runs in `default` (Manual) or `dontAsk` mode. In `bypassPermissions`, `acceptEdits`, or `auto` mode the agent inherits that mode and can write, and an agent that sets `memory` can always write.

**These agents are read-only by intent:**
- `verify-plan`: plan verification
- `code-reviewer`: code review
- `security-reviewer`: security audit
- `db-analyst`: database schema analysis
- `devops-engineer`: infrastructure review

**Fix:** If you need code changes, use an agent with write access (e.g., `backend-specialist`, `frontend-specialist`, `qa-tester`). If you want to give a read-only agent write access, change `permissionMode: plan` to remove it in your copy of the agent file, but be aware this removes a safety guardrail. For an enforced guard that does not depend on the session mode, install `hooks/agent-write-guard.sh` (full preset): a PreToolUse hook keyed on `agent_type` that denies writes from the read-only agents in every permission mode.

### "Agent stopped before finishing"

**Symptoms:** An agent was mid-task and suddenly stopped. No error message, just incomplete work.

**Cause:** The agent hit its `maxTurns` limit. Each agent has a maximum number of turns (tool calls + responses) defined in its frontmatter. When reached, the agent stops gracefully.

**Fix:**
1. Check what was completed: `git diff` to see changes made, `git status` for uncommitted work
2. To continue: spawn a new agent of the same type with a prompt like "Continue the work from the previous agent. Here's what was already done: [summary]"
3. Or continue manually in the main session

See [agents/README.md](agents/README.md#what-happens-when-maxturns-is-reached) for each agent's maxTurns value.

---

## Configuration

### "Config was created in project directory instead of ~/.claude/"

**Symptoms:** After asking Claude to set up the blueprint, you find hooks, settings, or permissions were written to `.claude/` in your project directory instead of `~/.claude/` (your home directory).

**Why this matters:** Project-level config (`.claude/`) is shared with your team via git. Personal hooks, permissions, and settings should be in `~/.claude/` so they don't affect teammates.

**Fix:**
1. Check what was created: `ls -la .claude/` in your project
2. Move personal files to user-level:
   ```bash
   # Move hooks (if any were created in project)
   mv .claude/hooks/* ~/.claude/hooks/ 2>/dev/null
   # Move settings (merge manually, don't overwrite)
   # Compare .claude/settings.json with ~/.claude/settings.json
   ```
3. Remove the project-level files that should be personal: `rm -rf .claude/hooks/ .claude/settings.json`
4. Keep only shared config in `.claude/`: agents, skills, and rules that the whole team should use

**Prevention:** When asking Claude to set up the blueprint, always specify: "Install hooks and settings in my user-level config at `~/.claude/`, not in the project directory." See [GETTING-STARTED.md](GETTING-STARTED.md#where-config-belongs-project-vs-personal) for the full placement guide.

### "Hooks work on Mac but not Windows"

**Symptoms:** Hook scripts that work on macOS or Linux fail silently or produce errors on Windows.

**5-Point Checklist:**

1. **Bash is installed:** Hooks require bash. Install [Git for Windows](https://git-scm.com/download/win) which includes Git Bash. Verify: `bash --version`

2. **Line endings are LF:** Hook scripts must use LF (Unix) line endings, not CRLF (Windows). Check with `file hooks/*.sh` and look for "CRLF" in the output. Fix with:
   ```bash
   git config --global core.autocrlf input
   ```
   Or add `*.sh text eol=lf` to your `.gitattributes`.

3. **Python is on PATH:** Run `python --version` or `python3 --version`. If neither works, install Python: `winget install Python.Python.3`

4. **Path format:** In `settings.json`, use `$HOME` or a forward-slash absolute path for hook commands:
   - Works: `bash "$HOME/.claude/hooks/protect-config.sh"`
   - Works: `bash "/c/Users/YourUser/.claude/hooks/protect-config.sh"`
   - Fails: `bash "~/.claude/hooks/protect-config.sh"` (a quoted `~` is a literal character; it does not expand)
   - Fails: `bash "C:\Users\YourUser\.claude\hooks\protect-config.sh"`

5. **Tilde expansion:** A `~` inside double quotes is NOT expanded by the shell, so `bash "~/.claude/..."` fails to find the file. Use `$HOME` (expands inside double quotes) or an absolute forward-slash path: `bash "$HOME/.claude/hooks/script.sh"`

---

## Shell Compatibility

### "I use Fish / Zsh / another shell: will hooks work?"

Hook scripts use `#!/bin/bash` and are invoked via `bash "path/to/hook.sh"` in settings.json. **Your default shell does not matter.** Claude Code always runs hooks through bash explicitly. The hooks do not depend on your login shell, shell aliases, or shell-specific syntax.

However, if you write custom hooks that source your shell profile (`~/.bashrc`, `~/.zshrc`), those will not be loaded during hook execution. Keep hooks self-contained.

### "I cloned the repo and got the full git history"

If you `git clone` (instead of fork or cherry-pick), you get the blueprint's entire git history. This is harmless; it just adds ~1MB to your `.git/` directory. If you want a clean start:

```bash
# Remove blueprint history, keep only files
rm -rf .git
git init
git add .
git commit -m "Initial setup from claude-code-blueprint"
```

---

## Syntax Changes

### Deprecated colon wildcard syntax

**Symptom:** Old permission entries like `Bash(npm:*)` stop matching commands.

**Fix:** Replace colons with spaces in wildcard patterns:

```
Before: "Bash(npm:*)"     -- deprecated
After:  "Bash(npm *)"     -- current syntax
```

The legacy colon syntax still works in most versions but may be removed in future releases. The space syntax is the documented standard.
