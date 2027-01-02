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

You can also start one yourself: type a slash and the name of the skill.

If you already have these two skills from the blueprint itself, keep one copy. With both, Claude Code lists each of them twice.

## What it reads and sends

The plugin is two skills written as plain text. It runs no code of its own and sends nothing anywhere. The skills tell Claude to read the code in your project that the question is about. `diagnose-before-finding` can also have Claude run a test, a web request or a read-only query to check a finding. Claude Code asks for your permission as usual. `elicit-requirements` saves the summary only after you confirm it. See the [privacy page](https://github.com/faizkhairi/claude-code-blueprint/blob/main/PRIVACY.md).

## Does it help?

Each test case ran three times on Claude Sonnet with the skill and three times without it. The score is the share of checks the answers passed.

| Skill | Cases | With | Without |
|---|---|---|---|
| `elicit-requirements` | 6 | 1.00 | 0.58 |
| `diagnose-before-finding` | 11 | 0.94 | 0.77 |

- These are our own cases, and we changed the wording after seeing earlier results on most of them. Expect a smaller gain on your work.
- `diagnose-before-finding` helps most when you ask to bypass a check or have already tried two fixes. Claude handles several of the other cases as well without it.
- It still misses two checks. When told that one of two numbers is wrong, it does not ask whether that is so. When a limit blocks customers, it sometimes proves the cause with a local test only and does not ask for production data.

The cases and the way to run them are in the [test folder](https://github.com/faizkhairi/claude-code-blueprint/tree/main/tests/skill-evals).

MIT licensed. Problems and ideas: [open an issue](https://github.com/faizkhairi/claude-code-blueprint/issues).
