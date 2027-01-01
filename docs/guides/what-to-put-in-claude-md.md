# What should I put in CLAUDE.md?

Put in what Claude cannot work out from the code: your commands, the rules your team follows, and the mistakes it has already made in this project. Keep it [under 200 lines](https://code.claude.com/docs/en/memory), because a longer file uses more context and is followed less well.

## A starter you can paste

Save this as `CLAUDE.md` in your project root and replace every line with your own.

- **Already have a `CLAUDE.md`?** Add the sections you are missing. Do not overwrite it.
- **Already have an `AGENTS.md`?** Put `@AGENTS.md` on the first line of the new file. Without that line, [Claude reads only `CLAUDE.md`](https://code.claude.com/docs/en/memory) once both exist.

```markdown
# Project

Online shop. TypeScript API in `api/`, React app in `web/`, PostgreSQL.

## Commands
- Install: `pnpm install`
- Test one file: `pnpm vitest run path/to/file.test.ts`
- All tests: `pnpm test`
- Build: `pnpm build`

## Rules
- Use `apiClient` from `web/src/lib/api.ts` for requests. Do not call `fetch` directly.
- Never delete rows. Set `deleted_at` instead.
- Migrations: create a new file. Never edit one that is already merged.

## Before you say "done"
- Run the tests for what you changed and quote the result.
- If you could not run a check, say so.

## Known traps
- `orders.total` is in cents, not in dollars.
- The dev server does not reload after a change in `api/config/`. Restart it.
```

To check that Claude loads it, start a new session, type `/context all` and look for the file under **Memory files**.

## What earns a line

Ask one question about each line: **would Claude get this wrong without it?**

| Put in | Leave out |
|---|---|
| Commands that are not the obvious ones | A list of every folder |
| A rule with a name or path in it | "Write clean code" |
| A trap that cost you an hour | How the framework works |
| What must never happen, and what to do instead | Anything your linter already checks |
| A pointer to where secrets are kept | Passwords, keys and customer names |

Write each line so that you can check whether Claude followed it. "Use 2-space indentation" works. "Format code properly" does not.

## Where the rest goes

| What you have | Where to put it |
|---|---|
| A rule for the whole team | `CLAUDE.md` in the repository |
| Your own preferences, every project | `~/.claude/CLAUDE.md` |
| Your own notes, this project only | `CLAUDE.local.md`, listed in `.gitignore` |
| A rule for some files only | `.claude/rules/`, with `paths:` at the top |
| A procedure with several steps | A skill: a folder in `.claude/skills/` with a `SKILL.md` file, which Claude opens when the task needs it |
| Something that must never happen | A hook (a script that can block an action) or a permission rule |

The last row is the one people miss. Claude treats `CLAUDE.md` as [context, not as enforced configuration](https://code.claude.com/docs/en/memory). If breaking a rule would hurt, back it with something that blocks. See [stopping a push to main](stop-claude-code-pushing-to-main.md) and [stopping a committed secret](stop-claude-code-committing-secrets.md).

A rule for some files only looks like this. Save it as `.claude/rules/api.md`, and it loads when Claude works with a matching file:

```markdown
---
paths:
  - "api/**/*.ts"
---

Every new endpoint needs a permission check and a test for the refused case.
```

## How to keep it useful

Start with ten lines. When Claude makes the same mistake twice, add one line about it. When a line has not mattered for months, delete it. Two rules that contradict each other are worse than none, because Claude may follow either one.

Do not copy a whole template, including ours, without reading it. The [CLAUDE.md in this repo](../../CLAUDE.md) is a set of working habits for any project (diagnose first, plan, verify). Take the parts you want and add your own commands and rules.

---

More from this repo: [all guides](README.md), [example rules](../../rules/), [presets for solo, team and CI](../PRESETS.md)
