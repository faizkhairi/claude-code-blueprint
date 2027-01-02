# How do I stop Claude Code from pushing to main?

Protect `main` on GitHub with a ruleset (a set of branch rules) that requires a pull request, and leave its bypass list empty. Then add a `pre-push` hook or an `ask` rule on your machine, so Claude is stopped before the push leaves your laptop.

A line in `CLAUDE.md` such as "never push to main" helps, but [Claude reads it as context, not as an enforced setting](https://code.claude.com/docs/en/memory). Use it along with the steps below, not in place of them.

## 1. Protect the branch on GitHub

GitHub refuses the push itself, so this holds for every direct push, from any tool on any machine.

1. Open your repository, then **Settings**, **Rules**, **Rulesets**, **New ruleset**, **New branch ruleset**.
2. Set enforcement to **Active** and add the default branch as the target.
3. Turn on **Require a pull request before merging** and **Block force pushes**.
4. Leave the bypass list empty. Claude pushes with your login, so a bypass for you is a bypass for Claude.
5. Give it a name and click **Create**.

Rulesets work in public repositories on GitHub Free. A private repository needs [GitHub Pro, Team or Enterprise Cloud](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/about-rulesets). Without one of those, use sections 2 and 3 below.

This stops direct pushes, not merges. Claude works with your login, so it could still open a pull request and merge it. If someone else can review, require one approval. If you work alone, you cannot approve your own pull request, so leave that off and add the merge rule in section 3. It makes Claude ask before `gh pr merge`, but not before other ways of merging.

## 2. Add a git hook that refuses main

Git runs this hook for every push from this clone, whichever tool starts it, unless the command says `--no-verify`. Save it as `.githooks/pre-push`:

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

First check whether the project already uses git hooks:

```bash
git config core.hooksPath   # prints a path if a hook manager such as Husky is set up
ls .git/hooks               # files without .sample are hooks in use
```

**If you see neither**, turn it on, once per clone:

```bash
chmod +x .githooks/pre-push
git config core.hooksPath .githooks
```

**If you see either**, skip those two commands, because they would turn the old hooks off. Use the folder you already have:

- **Husky** prints `.husky/_`. Leave that folder alone, since Husky writes it again on each install. Use `.husky/pre-push`, one level up.
- **The folder has no `pre-push` yet:** save the script there, then run `chmod +x` on it.
- **It already has a `pre-push`:** do not paste this one into it. Git sends the list of branches once, and the first command that reads it uses it up (Git LFS does this). Use section 1 or 3 instead.

We ran these against a test remote:

| Command | Result |
|---|---|
| `git push origin main` | blocked |
| `git -C . push origin main` | blocked |
| `git push origin HEAD:main` | blocked |
| `git push origin feature:main` | blocked |
| `git push origin feature` | goes through |
| `git push --no-verify origin feature:main` | **goes through**: `--no-verify` skips git hooks |

Claude can also edit the hook file or change `core.hooksPath`. This hook stops mistakes, not a determined attempt.

## 3. Make Claude Code ask before any push

Add this to `.claude/settings.json` in the project, or to `~/.claude/settings.json` for every project:

```json
{
  "permissions": {
    "ask": [
      "Bash(git push *)",
      "PowerShell(git push *)",
      "Bash(gh pr merge *)",
      "PowerShell(gh pr merge *)"
    ]
  }
}
```

If the file already has a `permissions` key or an `ask` list, add only the new lines inside it. Never write the same key twice, because only one of the two would count. Type `/permissions` in Claude Code to see that the rules loaded.

An `ask` rule prompts [even in bypass permissions mode](https://code.claude.com/docs/en/permission-modes), the mode that skips most prompts.

We tested the push rule in a session where every Bash command was allowed and nobody was there to answer. Without the rule, the push went through. With it, nothing was pushed.

Use `deny` in place of `ask` to refuse the usual push commands outright. Either way, a rule matches the text of the command, so it cannot reliably say "main only" and it misses unusual forms. The docs give an example: `Bash(git push *)` stops `git push origin main` but [not `git -C . push origin main`](https://code.claude.com/docs/en/permissions).

## 4. Block a whole server or repository

Some remotes should never get a push from Claude, for example a server where each push starts a deploy. [block-git-push.sh](../../hooks/block-git-push.sh) is a Claude Code hook for that: a script Claude Code runs before each command. It works out where a push really goes, including through `git -C`, `cd` and `bash -c`, and blocks it when the remote's address contains text on your list. The list ships with the example `internal.example.com`, so it blocks no push to a real server until you add your own address.

Install it with the [guards plugin](../../plugins/blueprint-guards/README.md), which brings three other guards with it. Skip this if you already ran this repo's `setup.sh`, and edit the `BLOCKED_DOMAINS` line in `~/.claude/hooks/block-git-push.sh` instead:

```
/plugin marketplace add faizkhairi/claude-code-blueprint
/plugin install blueprint-guards@claude-code-blueprint
/plugin configure blueprint-guards@claude-code-blueprint
```

At the last step, enter a server (`git.example.com`) or a repository (`acme/shop`). Three things to know:

- It blocks **every** branch of that remote, not only `main`.
- It looks for your text anywhere in the address, so `acme/shop` also blocks `acme/shop-api`.
- It needs bash and Python 3. Without Python it lets the push through, and you may not see any message. So test it: ask Claude to run `git push --dry-run origin main`, with the name of the blocked remote in place of `origin`. A dry run changes nothing even if the hook fails. It works if you see `Blocked: git push to`.

## Which ones do I need?

Use section 1 if your plan allows it, plus section 2 or 3.

- **The git hook (2)** knows which branch is being pushed, but `--no-verify` skips it.
- **The ask rule (3)** catches the usual `git push --no-verify`, but it asks for every branch and misses unusual forms.
- **The ruleset (1)** refuses any direct push the other two miss. An admin login can still change or delete the ruleset, so keep admin tokens away from Claude where you can.

---

More from this repo: [all guides](README.md), [how the hooks work](../../hooks/README.md), [why each one exists](../WHY.md)
