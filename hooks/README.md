# Hooks

A hook is a small script that Claude Code runs by itself at a fixed moment, for example before every command. `CLAUDE.md` asks Claude to do something, and Claude can forget. A hook runs every time.

This folder has 21 hooks, 2 of them utility scripts, covering 8 lifecycle events in the settings template. `setup.sh` copies the ones in your [preset](../docs/PRESETS.md) to `~/.claude/hooks/` and turns them on in `~/.claude/settings.json`.

**On this page:** [what each hook does](#what-each-hook-does), [turn a hook off](#turn-a-hook-off), [the guards](#the-guards), [the other hooks](#notes-on-the-other-hooks), [what you need](#requirements), [resume after the usage limit](#optional-resume-after-the-5-hour-limit), [write your own](#write-or-change-a-hook)

## What each hook does

New here? Take the **standard** preset. It has one hook that asks you, one that can block a push, and five that stay in the background.

**Preset** is the smallest preset that installs the hook, and the larger ones include it. The order is minimal, standard, core, full. Core adds agents and skills, and no hooks. Most hooks need Python 3.6 or later, and the last column names anything more.

**These can stop Claude or ask you:**

| Hook | What it does | What you notice | Preset | Also needs |
|---|---|---|---|---|
| `block-git-push.sh` | Blocks `git push` to the servers you list | The push is blocked, and Claude reads why | standard | Your server names in its `BLOCKED_DOMAINS` line. Until you set that, it blocks only a push whose target it cannot read |
| `pre-commit-secret-scan.sh` | Scans a commit for passwords and keys | The commit is blocked | full | [gitleaks](#optional-gitleaks-for-the-secret-scan-hook) |
| `protect-config.sh` | Guards linter, type-check and build settings | You are asked before the file is edited | minimal | |
| `protect-claude-settings.sh` | Guards the safety keys in Claude's own `settings.json` | You are asked before the edit | full | |
| `agent-write-guard.sh` | Keeps the read-only agents read-only. It never limits the main chat | The agent is refused, and reports the change instead | full | |
| `guard-exit-plan.sh` | Holds a plan back until Claude has checked it | Claude runs the `self-audit` skill before you see the plan | full | The `self-audit` skill |
| `stop-verify-ran.sh` | Notices code that was changed and not checked | Claude is sent back once to test it | full | |
| The `Stop` prompt (no script file, optional) | A second model reads Claude's last message, for security problems and claims without proof | Claude is sent back to fix it. It costs one model call per answer | none, [you add it](../examples/stop-judge-settings.json) | |

None of them stops a delete. For that, see [the guide on deleted files](../docs/guides/stop-claude-code-deleting-files.md).

**These only tell Claude something:**

| Hook | What it does | When | Preset |
|---|---|---|---|
| `notify-file-changed.sh` | Reminds Claude to check the code it edited | After an edit | minimal |
| `post-commit-review.sh` | Reminds Claude to review the commit | After a commit | standard |
| `mcp-failure-hint.sh` | Suggests what to try when an MCP tool fails | After the failure | standard |
| `session-start.sh` | Gives Claude the workspace notes that you write in it | A new session | full |
| `verify-subagent-findings.sh` | Reminds Claude that an agent's report can be wrong | After an agent finishes | full |
| `no-dash-check.sh` | Points out a writing style you do not want. The example is the em-dash | After an edit | full |
| `context-budget.sh` | Warns that the conversation is getting full, at 60% and at 85% | After any tool | full |
| `precompact-state.sh` | Saves the state of the work, and says what the summary must keep | Before compaction | full |

**These only write a file or a log:**

| Hook | What it does | When | Preset |
|---|---|---|---|
| `cost-tracker.sh` | Logs one line per answer, so that you can see what a session did | After each answer | standard |
| `session-checkpoint.sh` | Saves the time, so that a crashed session is noticed | After each answer, and at the end | standard |
| `instructions-loaded.sh` | Logs which rule files were loaded, and why | When they load | full |

**This one you turn on yourself:** `limit-resume.sh` continues a session after the 5-hour usage limit. No preset installs it. [How to turn it on](#optional-resume-after-the-5-hour-limit).

**The two utility scripts** come with the full preset. Claude Code runs `status-line.sh` to fill its status line, and you run `verify-mcp-sync.sh` yourself:
- `verify-mcp-sync.sh`: Compares the user-scope MCP servers in Claude Code (`~/.claude.json`, shared by the CLI and the VS Code extension) with Cursor (`~/.cursor/mcp.json`). Run with `bash ~/.claude/hooks/verify-mcp-sync.sh`
- `status-line.sh`: Generates a status line showing project name, branch, and dirty state

`settings.json` also holds one hook that has no script file, in every preset: a short `echo` that tells Claude to pick up its todo list and plan again after a compaction. The optional `Stop` prompt from the first table has no script file either.

**Companion tool** (a helper for the `no-dash-check.sh` hook, not itself a hook or counted in the hook total):
- `check-no-dash-file.py`: A sanitizer gate for prose about to be POSTed to an external system (a PR comment, a webhook) from a shell command, which bypasses the Write/Edit hooks. Run `python hooks/check-no-dash-file.py <file>` before posting; a non-zero exit means do not post.

## Turn a hook off

1. Open `~/.claude/settings.json` and search for the name of the script, for example `block-git-push.sh`.
2. Delete its entry, from `{` to `}`. Some hooks are listed more than once, for Bash and for PowerShell: delete each one.
3. Run `./setup.sh --doctor` in your copy of this repo. It tells you if the file no longer reads as JSON, and whether Python is found.
4. Start a new session. `/hooks` shows what is on.

For example, this turns `block-git-push.sh` off and keeps the secret scan. Before:

```json
"hooks": [
  { "type": "command", "command": "bash \"$HOME/.claude/hooks/block-git-push.sh\"" },
  { "type": "command", "command": "bash \"$HOME/.claude/hooks/pre-commit-secret-scan.sh\"" }
]
```

After:

```json
"hooks": [
  { "type": "command", "command": "bash \"$HOME/.claude/hooks/pre-commit-secret-scan.sh\"" }
]
```

The last entry in a list has no comma after it. An empty list, `"hooks": []`, is fine. If you have the optional `Stop` prompt, turn it off by deleting the entry with `"type": "prompt"` under `"Stop"`. Installs from before v1.10.0 have it.

You can leave the script file where it is. Without an entry it does nothing.

**Running `setup.sh` again turns it back on** if your preset has it. Before it changes `settings.json`, it saves your old file in `~/.claude/backup/`.

To turn off every hook at once, for example to find out which one is in your way, set `"disableAllHooks": true` in `settings.json`.

To keep a hook in some projects only, see [scoping a hook](#scoping-a-hook-to-specific-projects).

## The guards

The guards read what Claude is about to do. They catch honest mistakes and are not a wall. The full list of what they read and miss is in [hook details](../docs/HOOK-DETAILS.md).

### block-git-push.sh

- **Stops:** `git push` to a server in its `BLOCKED_DOMAINS` line, and a push whose target it cannot work out. To set it, open `~/.claude/hooks/block-git-push.sh` and change the line `BLOCKED_DOMAINS="internal.example.com"` to your server, for example `BLOCKED_DOMAINS="gitea.mycompany.com"`. Use spaces between several. With only the example line, it blocks no push to a real server.
- **Does not stop:** a push to any other server, a push started by a script or another program, or text piped into a shell.
- **If it fails:** without Python or git, it warns and lets the push through. If its own check breaks on a push, it blocks the push.
- **You see:** `Blocked: git push to gitea.mycompany.com is not allowed. Push manually to control CI/CD timing.` The message goes to Claude, which tells you.

When `setup.sh` runs again, it asks before it replaces a script that you changed. If you say yes, or use `--yes`, set your server again. Your old file is in `~/.claude/backup/`.

To keep Claude from pushing to `main` on GitHub, use a branch rule as well: [the guide](../docs/guides/stop-claude-code-pushing-to-main.md).

### pre-commit-secret-scan.sh

- **Stops:** `git commit` when gitleaks finds a secret in what the commit would record. `--no-verify` does not turn it off.
- **Does not stop:** a secret that gitleaks does not know, one written to a new file in the same command line, or a commit made by a script.
- **If it fails:** without gitleaks or Python, it lets the commit through with a note that you may not see. If gitleaks is there but breaks, it blocks.
- **You see:** `Blocked: gitleaks detected potential secret(s) in the content this commit would record, in ...`

### protect-config.sh

- **Asks:** before Claude edits a linter, formatter or build file, such as `.eslintrc`, `tsconfig.json` or `next.config.js`. This is so that Claude fixes the code and does not weaken the check.
- **Does not ask:** when a shell command changes the file (`sed -i`, `echo >`). An `ask` rule for that command covers it.
- **If it fails:** without Python, it does nothing and says nothing.
- **You see:** `This is a linter/formatter/build config file. Confirm this edit improves the config rather than weakening rules to suppress errors.`

### protect-claude-settings.sh

- **Asks:** before Claude edits a safety key in `settings.json`, such as `deny`, `ask`, `defaultMode` or `disableAllHooks`. It also tells you when an `allow` rule for a path inside `.claude/` would have no effect.
- **Does not ask:** for everyday keys such as `env` or the theme, or when a shell command changes the file.
- **If it fails:** without Python, it does nothing and says nothing.
- **You see:** `This edit touches a Claude safety setting (...). Confirm it does not weaken the permission guards or disable hooks.`

Inside a subagent (the hook input has an `agent_id`), these two refuse instead of asking, because a subagent cannot show you a question. They understand different spellings of the same path (`\`, `//`, `/./`, `x/..`, trailing dots, case, 8.3 short names).

### agent-write-guard.sh

- **Limits:** only the agents that are meant to be read-only: `verify-plan`, `code-reviewer`, `security-reviewer`, `architecture-reviewer`, `db-analyst` and `devops-engineer`. The main chat and all other agents work as before.
- **Stops:** edits, and shell commands that write, install or start something. Each agent may still write in its own memory folder.
- **Does not stop:** an interpreter or a script that writes a file by itself, such as `python -c`.
- **If it fails:** without Python, it warns and lets the command through. If its checker breaks, it refuses.
- **You see:** `agent-write-guard: code-reviewer is a read-only agent, so ... writes or removes files outside its own memory dir.`

To change the list, set `AGENT_WRITE_GUARD_AGENTS` in the `env` block of `settings.json`, with spaces between the names.

### guard-exit-plan.sh

- **Stops:** the `ExitPlanMode` tool, which shows you the plan, while the plan has no line `AUDIT CLEAN`. The `self-audit` skill writes that line after its checks.
- **Does not stop:** a small plan with the line `self-audit: not required (trivial)`. It reads the line only, and cannot tell whether the check was done well.
- **If it fails:** without Python, it warns and lets the plan through.
- **You see:** `guard-exit-plan: this plan carries no finished self-audit.`

Install it together with the skill, as the full preset does.

### stop-verify-ran.sh

- **Sends Claude back once** when the newest edit of a code file has no check after it, and names up to three files. A check is a test, build, lint, type-check or `curl` command, the `test-check` or `e2e-check` skill, the `qa-tester` agent, or a browser tool.
- **Does not see:** edits made through Bash or by subagents, or whether a test passed. An unusual command that only mentions a test can count. Treat it as a nudge, not as proof.
- **If it fails:** without Python, it does nothing.
- **It lets the answer stand** when Claude says that the work was not verified or not tested.

Set `STOP_VERIFY_EXTRA` in the `env` block of `settings.json` to a regular expression for commands that it does not know, for example `mix test|zig build`. It reads the transcript from the end, which took under 0.5 seconds on a 627 MB file. It waits one second before it sends Claude back, because the transcript can lag behind. If you turned on the optional `Stop` prompt and it objects at the same time, Claude gets both messages and continues once.

## Notes on the other hooks

- **context-budget.sh** reads the size of the latest turn from the transcript (`usage`: input, cache read and cache creation tokens). That is slightly under the true size. It compares it with `CONTEXT_BUDGET_TOKENS`, which is 200000 unless you set it. A model with a 1M window needs it set, for example to `1000000`.
  - The warning goes to Claude on the next turn, not to you. It tells Claude to let you know and to suggest `/compact`.
  - It warns once at each level. The levels are kept in `~/.claude/context-budget/<session_id>` and cleared when the size falls below 40% of the budget, so a dip to 45% does not start them again. Two tool calls at the same moment can both warn.
  - It reads the newest 64 KB of the transcript (up to 1 MB if needed) and stays silent on any error.
- **notify-file-changed.sh** runs in the foreground, so its reminder reaches Claude in the same turn. That costs one Python start for each edit: about 0.4 seconds on a Windows laptop. Test files and docs stay silent.
- **precompact-state.sh** writes `~/.claude/precompact/<session id>.json`, so two sessions do not overwrite each other. It deletes its own files there after 14 days, and the old shared `~/.claude/precompact-state.json` after a good write. Without a usable session id it writes `~/.claude/precompact-state.json`, as before.

## Requirements

Hooks that read or write JSON need **Python 3.6+** on your PATH. That is all of them except `session-checkpoint.sh`, `status-line.sh` and `limit-resume.sh`, which needs `jq` instead. Each script finds Python with:

```bash
PYTHON=""
for _p in python3 python py; do
  _c=$(command -v "$_p" 2>/dev/null) || continue
  case "$_c" in *[Ww]indows[Aa]pps*) "$_c" -c '' >/dev/null 2>&1 || continue ;; esac
  PYTHON=$_c; break
done
```

On Windows, `python3` can be the Microsoft Store stub: a launcher under `WindowsApps` that prints a notice and exits 49 without running anything. The `case` line runs only that path with `-c ''` and moves on to `python`, then `py`, when it fails, so no extra process starts on other systems. If no working interpreter is found, the hook lets the action go on. Some of them print a warning on stderr, the others say nothing. The inline SessionStart `compact` command and the optional Stop prompt hook have no dependencies.

**Why Python?** Bash cannot safely parse or construct JSON. All hook input/output uses JSON, so Python handles the serialization boundary. This is a deliberate choice: one dependency for correctness, rather than fragile string manipulation.

## Optional: gitleaks (for the secret-scan hook)

`pre-commit-secret-scan.sh` requires [gitleaks](https://github.com/gitleaks/gitleaks) on your PATH to scan staged content. Without it, the hook is a no-op: it prints a note and allows the commit, so it never blocks you for a missing tool.

```bash
winget install gitleaks   # Windows
brew install gitleaks     # macOS
```

## Optional: resume after the 5-hour limit

`limit-resume.sh` continues a session that stopped on the 5-hour usage limit, one to three minutes after the limit resets. It is for the editor extension: in the terminal, use the built-in `autoContinueAtUsageLimit` setting instead.

No preset installs it. It starts work, and uses tokens, while you may be away, so turn it on yourself:

1. Copy the script: `cp hooks/limit-resume.sh ~/.claude/hooks/`. It needs `jq`; without it the hook does nothing.
2. Merge this into the `hooks` block of `~/.claude/settings.json`. If you already have `SessionEnd` entries, add this one next to them.

```json
"StopFailure": [
  {
    "matcher": "rate_limit",
    "hooks": [
      {
        "type": "command",
        "command": "bash \"$HOME/.claude/hooks/limit-resume.sh\"",
        "timeout": 86400,
        "asyncRewake": true
      }
    ]
  }
],
"SessionEnd": [
  {
    "hooks": [
      {
        "type": "command",
        "command": "bash \"$HOME/.claude/hooks/limit-resume.sh\" end",
        "timeout": 15
      }
    ]
  }
]
```

What it does and does not do:

- It wakes a session only for the 5-hour limit. A weekly limit never wakes anything, and on a plan without a 5-hour limit the hook has nothing to react to.
- The tab and the computer must stay open. Closing the tab, `/clear`, or typing a message yourself cancels the wait.
- At most 3 wakes for one reset, and sessions wake up to 90 seconds apart so they do not all start at once.
- The wake tells Claude that no new message came from you, and not to go on if it was waiting for your answer. Permission rules and prompts stay as they are.
- To switch it off without editing settings: `mkdir -p ~/.claude/logs/limit-resume && touch ~/.claude/logs/limit-resume/off`. What it did is in `~/.claude/logs/limit-resume.log` (times and short session ids, no message text).
- The hooks reference says the exit code of a `StopFailure` hook is ignored. With `asyncRewake` it did wake sessions when this was written (Claude Code 2.1.358), but an update may change that. Then the session just stays stopped, as it would without the hook.

## Write or change a hook

The rest of this page is for people who write hooks.

### Design principles

1. **Command hooks for guidance and action; prompt hooks for decisions**: a prompt hook sends its text to an evaluator model that answers `{ok, reason}`, so it fits a yes/no judgement (the optional Stop security check) and is the wrong tool for delivering advice. Guidance goes through a command hook's output instead (see below). PreCompact and PostCompact do not run prompt hooks at all (see [Handler types and fields](#handler-types-and-fields)).
2. **Async for non-blocking**: Post-commit review and the prose check run async to avoid slowing Claude down. The edit reminder does not, because it has to arrive in the same turn.
3. **Sync for critical**: SessionEnd checkpoint is synchronous to guarantee it completes before exit.
4. **Block on a decision, never on an accident**: a guard blocks only because it decided to, with a message that says why. When a hook cannot run, for example because Python is missing, it exits 0 and the action goes on. The exceptions are the guards' own errors on a command they were judging: they block, as the notes above say.

### Which output reaches Claude

A hook can run perfectly and still say nothing to Claude. Where its output goes depends on the field and on whether the hook is synchronous:

| Output | Synchronous hook | `async: true` hook |
|--------|------------------|--------------------|
| `systemMessage` | Shown to **you** only; Claude never sees it | Delivered to Claude on the next turn (not shown to you) |
| `hookSpecificOutput.additionalContext` | Added to **Claude's** context (PostToolUse, PostToolUseFailure, SessionStart, UserPromptSubmit, and others) | Delivered to Claude on the next turn |
| Plain stdout, exit 0 | Context for Claude on SessionStart and UserPromptSubmit; **instructions for the compaction summary** on PreCompact; debug log only on most other events | Not a documented channel; return a JSON field instead |

So a synchronous PostToolUse hook that wants Claude to act must return `additionalContext`. `verify-subagent-findings.sh` and `notify-file-changed.sh` return both: `additionalContext` for Claude, a short `systemMessage` so you can see they fired. `mcp-failure-hint.sh` returns `additionalContext` only. The async hooks that talk to Claude (`no-dash-check.sh`, `post-commit-review.sh`, `context-budget.sh`) use `systemMessage`, which async delivery already routes to Claude. Source: the hooks reference sections on JSON output, "Add context for Claude", and "How async hooks execute".

### Scoping a hook to specific projects

A hook wired in `~/.claude/settings.json` fires for **every** project you open. If you want a hook (say `protect-config.sh`) active in some projects but not others, you have two options.

**Pattern A: allowlist inside the hook (shared, conditionally active).** Keep the single copy in `~/.claude/hooks/` and add a working-directory guard at the top of the script. When the current project is not in your allowlist, the hook exits 0 (no-op) before doing anything. This keeps ONE copy of the hook while scoping its effect:

```bash
# Only act inside allowlisted project roots; no-op everywhere else.
ALLOWED_ROOTS="/home/you/work/api /home/you/work/web"
CURRENT="$PWD"
IN_SCOPE=0
for ROOT in $ALLOWED_ROOTS; do
  case "$CURRENT" in
    "$ROOT"|"$ROOT"/*) IN_SCOPE=1; break;;
  esac
done
[ "$IN_SCOPE" -eq 1 ] || exit 0   # not an allowlisted project: allow/no-op
```

This matches the "exit 0 = allow/no-op" convention every hook here follows, so a scoped-out project behaves exactly as if the hook were not installed.

**Pattern B: wire the hook per-project (isolated).** Instead of `~/.claude/settings.json`, wire the hook in a specific project's own `.claude/settings.json`. It then loads only for that project. The trade-off: it is NOT shared, so if you want the same hook in three projects you wire it in three places. Pattern A is better when you want one shared hook active in a chosen subset; Pattern B is better when a hook is genuinely specific to one project.

**For context injection, prefer a path-scoped rule over a hook.** If your goal is to load guidance only when certain files are open (not to block or act on a command), the [rules](../rules/) mechanism already does this natively: a rule's `paths:` frontmatter loads it only when a matching file is in play. Reach for a scoped hook when you need to gate an *action*; reach for a path-scoped rule when you need to inject *context*.

### Handler types and fields

Each entry in a matcher's `hooks` array is one handler, and `type` picks what runs:

| `type` | What runs | Use it for |
|--------|-----------|------------|
| `command` | A shell command; JSON input on stdin, results via exit code and stdout | Everything in this blueprint except the optional Stop check: deterministic guards, logging, context injection |
| `http` | A POST of the JSON input to a URL; the response body uses the same JSON output format | Central policy or audit services shared by a team |
| `mcp_tool` | A tool on a configured MCP server; its text output is read like command stdout | Reusing logic you already expose over MCP |
| `prompt` | One model call that returns a decision as JSON (`{ok, reason}`) | Yes/no judgements on decision events such as `Stop`, `SubagentStop` and `PreToolUse` |
| `agent` | A subagent with Read, Grep and Glob that verifies before deciding (experimental) | Decisions that need to look at files; the docs recommend command hooks for production |

Fields worth knowing beyond `type` and `command`:

- **`if`**: one permission rule, such as `"Bash(git *)"` or `"Edit(*.ts)"`, that filters when the handler runs. It is evaluated only on tool events (`PreToolUse`, `PostToolUse`, `PostToolUseFailure`, `PermissionRequest`, `PermissionDenied`); on any other event a handler with `if` never runs. There is no `&&` or list syntax, and matching is best-effort, so enforce hard allow or deny rules with the permission system, not with `if`. A matcher of `Bash` plus `if: "Bash(git commit *)"` would let `pre-commit-secret-scan.sh` skip its Python start-up on every non-commit command.
- **`onFailure: "block"`** (command and http hooks, Claude Code v2.1.295 or later): by default a hook that fails to start, crashes, times out or prints invalid JSON lets the action proceed. With `"block"`, a failure acts like exit code 2 on that event (a `PreToolUse` failure blocks the tool call). It has no effect on `Stop`, `SubagentStop`, `TaskCompleted`, `TeammateIdle`, or `async` hooks. This blueprint leaves it unset on purpose: every guard here fails open (see [design principles](#design-principles)), so a missing Python never locks you out. Set it on a guard you would rather fail closed.
- **`timeout`**: seconds before the handler is cancelled. Defaults are 600 for command, http and mcp_tool (lower on a few events such as `UserPromptSubmit`), 30 for prompt, 60 for agent.
- **`async: true`**: run a command hook in the background; see [Which output reaches Claude](#which-output-reaches-claude) for where its output goes.

**When is a prompt hook the right tool?** Only when you want a model to make a yes/no decision on an event that accepts one (`Stop`, `SubagentStop`, `PreToolUse` and the other "all five" rows above). The evaluator answers `{ok, reason}` and sees only the hook input, not the conversation, so a prompt hook cannot deliver advice and cannot judge anything it is not given. Each one is also a model call every time it fires. For guidance, context or logging, use a command hook.

### All hook events

Claude Code currently exposes 33 hook events. The table lists every one, marks the ones this blueprint wires, and shows which handler types each accepts. Source: the [hooks reference](https://code.claude.com/docs/en/hooks), sections "Hook lifecycle" and "Prompt-based hooks"; re-check it when you upgrade, because events are added often.

| Event | Fires | Used here | Handler types |
|-------|-------|-----------|---------------|
| `SessionStart` | Session begins or resumes (matcher `compact` after compaction) | Yes | command, mcp_tool |
| `Setup` | `--init-only`, or `--init` / `--maintenance` in `-p` mode | | command, mcp_tool |
| `InstructionsLoaded` | A CLAUDE.md or `.claude/rules/*.md` file loads | Yes | command, http, mcp_tool |
| `UserPromptSubmit` | A prompt is submitted, before Claude sees it | | all five |
| `UserPromptExpansion` | A typed command expands into a prompt | | all five |
| `MessageDisplay` | Assistant text is displayed | | command, http, mcp_tool |
| `PreToolUse` | Before a tool call; can block it | Yes | all five |
| `PermissionRequest` | A tool call needs a permission decision | | command, http, mcp_tool, prompt |
| `PermissionDenied` | Auto mode denies a tool call | | all five |
| `PostToolUse` | After a tool call succeeds | Yes | all five |
| `PostToolUseFailure` | After a tool call fails | Yes | all five |
| `PostToolBatch` | After a batch of parallel tool calls resolves | | all five |
| `Notification` | Claude Code sends a notification | | command, http, mcp_tool |
| `SubagentStart` | A subagent is spawned | | command, http, mcp_tool |
| `SubagentStop` | A subagent finishes | | all five |
| `TaskCreated` | A task is created via `TaskCreate` | | all five |
| `TaskCompleted` | A task is marked completed | | all five |
| `Stop` | Claude finishes responding | Yes | all five |
| `StopFailure` | The turn ends on an API error | Opt-in | command, http, mcp_tool |
| `TeammateIdle` | An agent-team teammate is about to go idle | | all five |
| `ConfigChange` | A configuration file changes mid-session | | command, http, mcp_tool |
| `CwdChanged` | The working directory changes | | command, http, mcp_tool |
| `DirectoryAdded` | A directory is added with `/add-dir` | | command, http, mcp_tool |
| `FileChanged` | A watched file changes on disk | | command, http, mcp_tool |
| `WorktreeCreate` | A worktree is being created | | command, http, mcp_tool |
| `WorktreeRemove` | A hook-created worktree is removed | | command, http, mcp_tool |
| `PreCompact` | Before context compaction | Yes | command, http, mcp_tool |
| `PostCompact` | After compaction completes | | command, http, mcp_tool |
| `PreModelSwitch` | Before a requested model switch; can block it | | command, http, mcp_tool |
| `PostModelSwitch` | After the session's model changes | | command, http, mcp_tool |
| `Elicitation` | An MCP server asks for user input | | command, http, mcp_tool |
| `ElicitationResult` | After the user answers an MCP elicitation | | command, http, mcp_tool |
| `SessionEnd` | Session terminates | Yes | command, http, mcp_tool |

"All five" means `command`, `http`, `mcp_tool`, `prompt` and `agent`.

Four of these could be useful to you, although nothing here uses them: `CwdChanged` loads project context when you switch folders in a monorepo, `FileChanged` reacts to `.env` changes and config reloads, `PermissionDenied` logs what auto mode refused (or retries with `{retry: true}`), and `TaskCreated` tracks or gates background agents.

### Testing Hooks

You can test any hook locally by piping JSON to stdin:

```bash
# Test a PreToolUse hook (e.g., block-git-push.sh)
echo '{"tool_input":{"command":"git push origin main"}}' | bash hooks/block-git-push.sh
echo $?  # 2 = blocked, 0 = allowed

# Test a PostToolUse hook (e.g., notify-file-changed.sh)
echo '{"tool_input":{"file_path":"src/app.ts"}}' | bash hooks/notify-file-changed.sh

# Test with empty/malformed input (should exit 0, not crash)
echo '{}' | bash hooks/block-git-push.sh
echo 'not json' | bash hooks/block-git-push.sh
```

**Expected behavior on bad input:** every hook exits 0 (allow, or no-op) on input that is not valid JSON or has no command in it. No hook should crash or print an error there.

**Automated smoke test:** Run `bash hooks/test-hooks.sh` to verify all hooks pass syntax checks and handle empty/malformed/missing-field input gracefully. Run this after making any changes to hook scripts. It also replays named allow and deny cases through `agent-write-guard.sh` and `guard-exit-plan.sh`, so a guard that stops deciding fails the run.

**The Stop prompt is evaluated separately, by hand.** `test-hooks.sh` cannot see what a prompt hook decides. `tests/judge-eval.sh` replays the labelled messages in `tests/judge-fixtures/` through the Stop prompt in `examples/stop-judge-settings.json` and reports how often the judge agreed with each label. A live run calls the Anthropic API, so it needs `ANTHROPIC_API_KEY`, costs money, and is manual only. Run it after you edit the Stop prompt. A case that passes without being unanimous is reported as FLAKY, and API or schema errors are counted apart from disagreement; the script header lists the settings and exit codes. CI runs only the free parts: `JUDGE_DRY_RUN=1` (validates the fixtures and builds every request) and `tests/judge-eval-test.sh` (scores canned responses), neither with a key or a call.
