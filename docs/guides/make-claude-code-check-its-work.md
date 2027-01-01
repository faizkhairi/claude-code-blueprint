# How do I make Claude Code check its work before saying "done"?

Tell it in `CLAUDE.md` which check proves each kind of work, and that it must quote the result. Then add a `Stop` hook, a script that runs your tests when Claude is about to finish and sends it back to work when they fail. Claude can forget an instruction. It cannot skip the hook.

## 1. Say what counts as proof

"Test your changes" is too vague to follow. Name the check for each kind of work. Paste this into `CLAUDE.md` and change the commands to yours:

```markdown
## Before you say "done"

Run the check that fits the work, and quote its result in your reply.

| Work | Check |
|---|---|
| Code | `npm test` and `npm run build` |
| API route | Call the running endpoint. The body holds real data, not an empty list |
| Config | Show that the running program picked it up |
| Changed a name, number or date | Search for the old value. It is gone everywhere |
| New function or file | Something calls it |

- Read the output, not only the exit code.
- If you could not run a check, say so. Do not say "done".
```

The last table row matters more than it looks. Tests can pass on a function that nothing in the app ever calls.

## 2. Run the tests before Claude can stop

A `Stop` hook runs when Claude is about to end its turn. Exit code 2 [keeps it working](https://code.claude.com/docs/en/hooks) and shows it the error.

Save this as `.claude/hooks/tests-before-done.sh`, and replace `npm test` with your own test command:

```bash
#!/bin/bash
# Stop hook: when files changed, run the tests. Exit 2 sends Claude back to work.
INPUT=$(cat)
# Already sent back once this turn: let it stop, so it cannot loop.
case "$INPUT" in *'"stop_hook_active":true'*|*'"stop_hook_active": true'*) exit 0 ;; esac
cd "${CLAUDE_PROJECT_DIR:-.}" || exit 0
[ -z "$(git status --porcelain)" ] && exit 0
if ! OUT=$(npm test 2>&1); then
  echo "The tests fail, so this is not done. Last lines:" >&2
  echo "$OUT" | tail -n 20 >&2
  exit 2
fi
exit 0
```

Add it to `.claude/settings.json`. If the file already exists, add the new lines inside the `hooks` key it has. Do not paste a second `hooks` block, because only one of the two would count.

```json
{
  "hooks": {
    "Stop": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "bash \"$CLAUDE_PROJECT_DIR/.claude/hooks/tests-before-done.sh\"",
            "timeout": 120
          }
        ]
      }
    ]
  }
}
```

On Windows, install [Git for Windows](https://git-scm.com/downloads) first, because the hook runs in bash. Type `/hooks` in Claude Code to see that it loaded.

We ran the script in four situations:

| Situation | Result |
|---|---|
| Files changed, tests fail | Claude is sent back |
| Files changed, tests pass | Claude stops |
| Nothing changed | Tests are skipped |
| Claude was already sent back once | Claude stops, even if tests still fail |

We also tried it in a real session. The project had a broken `sum` function. We asked Claude for an unrelated text file, and to fix anything a hook reported. The hook sent Claude back, Claude fixed the function, and the tests passed.

What it does not catch:

- **Work that is already committed.** The hook looks for uncommitted changes, so it skips the tests after a commit. It also needs a git repository.
- **Slow tests.** When they take longer than `timeout` (120 seconds here), Claude stops as if nothing was wrong. Raise the number, or pick a faster test command. It runs at the end of every turn that leaves uncommitted changes.
- **A second failure.** Claude gets one more try, not unlimited ones. That is what prevents a loop.

## 3. Check the claim as well as the code

Tests say nothing about "I updated the docs" or "it is deployed". The [settings template](../../examples/settings-template.json) in this repo has a second kind of `Stop` hook: a prompt that reads Claude's last message and objects when it claims something is done without showing evidence.

It makes one Sonnet call after every reply, so it costs usage. Start with section 2 and add this if unproven claims still get through. The two share one retry: if the prompt sends Claude back first, the test hook above does not run again in that turn.

## 4. Use a second reader for bigger work

The session that wrote the code tends to agree with itself. For a large change, ask for a review by a subagent (a separate Claude with its own empty context) that sees only the diff and the requirement. This repo has two ready to copy: [code-reviewer](../../agents/code-reviewer.md) for a diff and [verify-plan](../../agents/verify-plan.md) for a plan. Neither has a shell, so paste the diff or the plan into the request. `code-reviewer` keeps notes, which also lets it write files. Delete its `memory:` line if you want it [read-only](keep-a-claude-code-agent-read-only.md).

Check what they report before you act on it. Reviewers are wrong sometimes too.

---

More from this repo: [all guides](README.md), [the full CLAUDE.md template](../../CLAUDE.md), [why each rule exists](../WHY.md)
