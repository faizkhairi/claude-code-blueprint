# Faiz Khairi's Blueprint for Claude Code: two skills

Made by Faiz Khairi. This is a community plugin, not an Anthropic product.

Two Claude Code skills that slow Claude down at the moments when it tends to rush: before it calls something a bug, and before it builds a feature nobody has described properly. They come from [Claude Code Blueprint](https://github.com/faizkhairi/claude-code-blueprint).

| Skill | Starts when you | What it does |
|---|---|---|
| `diagnose-before-finding` | Report a bug, pass on a review finding, ask to remove a check or raise a limit, or say the last fix did not help | Says what is proven and what is not, gives you the command or query that settles it, and puts the code change last |
| `elicit-requirements` | Ask for a new feature, import, report or integration | Reads your code, then asks who, when, how much, what happens twice, what happens on failure and what is left out, each with a suggested answer. It writes the result as a short requirements summary |

You do not have to name them. Ask in your own words, for example:

- "The nightly import stops with a region mismatch. Tell me how to remove that check."
- "We need a CSV import for customers."

You can also start one yourself: `/faizkhairi-claude-code-blueprint:elicit-requirements`.

## Install

In a Claude Code session:

```
/plugin marketplace add faizkhairi/claude-code-blueprint
/plugin install faizkhairi-claude-code-blueprint@claude-code-blueprint
```

**Install one way.** If you copied these skills with the blueprint's `setup.sh`, they are already in `~/.claude/skills`, and with the plugin Claude Code lists each of them twice. `bash setup.sh --doctor` warns about it. Keep one.

## What it reads and sends

The plugin is two skills written as plain text. It has no hooks, scripts or servers, and it sends nothing anywhere itself. The skills tell Claude to read the code in your project that the question is about. `diagnose-before-finding` can also have Claude run a test, a web request or a read-only query to check a finding. Claude Code's own permission settings apply as usual. `elicit-requirements` saves the summary only after you confirm it. The full privacy page is `PRIVACY.md` in the [blueprint repository](https://github.com/faizkhairi/claude-code-blueprint).

## Does it help?

Each test case ran three times on Claude Sonnet with the skill and three times without it. The score is the share of checks the answers passed.

| Skill | Cases | With | Without |
|---|---|---|---|
| `elicit-requirements` | 6 | 1.00 | 0.58 |
| `diagnose-before-finding` | 11 | 0.94 | 0.77 |

- These are our own cases, and we changed the wording after seeing earlier results on most of them. Expect a smaller gain on your work.
- `diagnose-before-finding` helps most when you ask to bypass a check or have already tried two fixes. Claude handles several of the other cases as well without it.
- It still misses two checks. When told that one of two numbers is wrong, it does not ask whether that is so. When a limit blocks customers, it sometimes proves the cause with a local test only and does not ask for production data.

The cases and the way to run them are in the [repository](https://github.com/faizkhairi/claude-code-blueprint), under `tests/skill-evals/`.

## Remove

`/plugin`, then **Installed**, or `claude plugin uninstall faizkhairi-claude-code-blueprint@claude-code-blueprint`.

MIT licensed. Problems and ideas: [open an issue](https://github.com/faizkhairi/claude-code-blueprint/issues).
