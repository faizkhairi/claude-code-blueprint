# How do I make Claude Code check its work before saying "done"?

Tell it in `CLAUDE.md` which check proves each kind of work, and that it must quote the result. Then add a `Stop` hook that runs your tests and sends Claude back to work when they fail, because an instruction can be forgotten and a hook cannot.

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

Save this as `.claude/hooks/tests-before-done.sh`:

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

Add it to `.claude/settings.json`:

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

We ran the script in four situations:

| Situation | Result |
|---|---|
| Files changed, tests fail | Claude is sent back |
| Files changed, tests pass | Claude stops |
| Nothing changed | Tests are skipped |
| Claude was already sent back once | Claude stops, even if tests still fail |

We also ran it in a real session with a broken `sum` function, asked for an unrelated text file, and told Claude to fix anything a hook reported. The hook sent Claude back, it fixed the function, and the tests passed.

Stopping after one retry is a choice. It prevents a loop, and it means the hook gives Claude one more try, not unlimited ones. Pick a fast test command: this runs at the end of every turn that leaves uncommitted changes.

## 3. Check the claim as well as the code

Tests say nothing about "I updated the docs" or "it is deployed". The [settings template](../../examples/settings-template.json) in this repo has a second kind of `Stop` hook: a prompt that reads Claude's last message and objects when it claims something is done without showing evidence.

It calls a model after every reply, so it costs usage. [BENCHMARKS.md](../BENCHMARKS.md) has the numbers. Start with step 2 and add this if unproven claims still get through.

## 4. Use a second reader for bigger work

The session that wrote the code tends to agree with itself. For a large change, ask for a review by a subagent that sees only the diff and the requirement. This repo has two ready to copy: [code-reviewer](../../agents/code-reviewer.md) for a diff and [verify-plan](../../agents/verify-plan.md) for a plan. Check what they report before you act on it. Reviewers are wrong sometimes too.

---

More from this repo: [all guides](README.md), [the full CLAUDE.md template](../../CLAUDE.md), [why each rule exists](../WHY.md)
