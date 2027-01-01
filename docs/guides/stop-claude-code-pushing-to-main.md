# How do I stop Claude Code from pushing to main?

Protect `main` on the server with a GitHub ruleset that requires a pull request, and leave its bypass list empty. Then add a `pre-push` hook or an `ask` rule on your machine, so Claude is stopped before the push leaves your laptop.

A line in `CLAUDE.md` such as "never push to main" helps, but [Claude reads it as context, not as an enforced setting](https://code.claude.com/docs/en/memory). Use it along with the steps below, not in place of them.

## 1. Protect the branch on GitHub

This is the only step that no command on your machine can skip.

1. Open your repository, then **Settings**, **Rules**, **Rulesets**, **New ruleset**, **New branch ruleset**.
2. Set enforcement to **Active** and add the default branch as the target.
3. Turn on **Require a pull request before merging** and **Block force pushes**.
4. Leave the bypass list empty. Claude pushes with your login, so a bypass for you is a bypass for Claude.

Rulesets work in public repositories on GitHub Free. A private repository needs [GitHub Pro, Team or Enterprise Cloud](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/about-rulesets). Without one of those, steps 2 and 3 are what you have.

## 2. Add a git hook that refuses main

Git runs this hook for every push from this clone, whichever tool starts it. Save it as `.githooks/pre-push`:

```sh
#!/bin/sh
# Refuse any push that would change main or master on the remote.
while read -r local_ref local_sha remote_ref remote_sha; do
  case "$remote_ref" in
    refs/heads/main|refs/heads/master)
      echo "Blocked: open a pull request instead of pushing to ${remote_ref#refs/heads/}." >&2
      exit 1 ;;
  esac
done
exit 0
```

Turn it on, once per clone:

```bash
chmod +x .githooks/pre-push
git config core.hooksPath .githooks
```

`core.hooksPath` replaces the folder git reads hooks from. If you use Husky or another hook manager, add the script there instead.

We ran these against a test remote:

| Command | Result |
|---|---|
| `git push origin main` | blocked |
| `git -C . push origin main` | blocked |
| `git push origin HEAD:main` | blocked |
| `git push origin feature:main` | blocked |
| `git push origin feature` | goes through |
| `git push --no-verify origin feature:main` | **goes through**: `--no-verify` skips git hooks |

## 3. Make Claude Code ask before any push

Add this to `.claude/settings.json` in the project, or to `~/.claude/settings.json` for every project:

```json
{
  "permissions": {
    "ask": ["Bash(git push *)", "PowerShell(git push *)"]
  }
}
```

An `ask` rule [still prompts in bypass permissions mode](https://code.claude.com/docs/en/permission-modes). We ran the same push twice in a session where Bash was already allowed, with nobody there to answer a prompt. Without this rule it went through. With it, nothing was pushed.

Use `deny` in place of `ask` if Claude should never push at all. A rule cannot say "main only" reliably, because it matches the text of the command. The docs give the gap themselves: `Bash(git push *)` stops `git push origin main` but [not `git -C . push origin main`](https://code.claude.com/docs/en/permissions).

## 4. Block a whole server or repository

Some remotes should never get a push from Claude, for example a server where each push starts a deploy. [block-git-push.sh](../../hooks/block-git-push.sh) is a Claude Code hook for that. It works out where a push really goes, including through `git -C`, `cd` and `bash -c`, and blocks it when the remote's address contains text on your list.

Install it with the [guards plugin](../../plugins/blueprint-guards/README.md):

```
/plugin marketplace add faizkhairi/claude-code-blueprint
/plugin install blueprint-guards@claude-code-blueprint
/plugin configure blueprint-guards@claude-code-blueprint
```

At the last step, enter a server (`git.example.com`) or a repository (`acme/shop`). Three things to know:

- It blocks **every** branch of that remote, not only `main`.
- It looks for your text anywhere in the address, so `acme/shop` also blocks `acme/shop-api`.
- It needs bash and Python 3. Without Python it prints a warning and lets the push through.

## Which ones do I need?

Step 1 if your plan allows it, plus step 2 or 3. Step 2 knows which branch is being pushed, but `--no-verify` skips it. Step 3 covers the usual `git push --no-verify`, but it asks on every branch and misses unusual forms. Together they cover each other's common gaps, and the ruleset catches the rest.

---

More from this repo: [all guides](README.md), [how the hooks work](../../hooks/README.md), [why each one exists](../WHY.md)
