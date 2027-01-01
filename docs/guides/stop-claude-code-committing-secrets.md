# How do I stop Claude Code from committing secrets?

Run a secret scanner before every commit and let it block the commit: gitleaks in a git `pre-commit` hook, in a Claude Code hook, or both. Then keep `.env` out of git and out of Claude's file tools, so there is less to leak.

Asking Claude "did you include any secrets?" is not a check. A scanner looks at the staged text itself.

## 1. Install gitleaks

```bash
brew install gitleaks       # macOS
winget install gitleaks     # Windows
```

On Linux, download it from the [releases page](https://github.com/gitleaks/gitleaks/releases) and put it in a folder on your `PATH`, such as `/usr/local/bin`.

Open a new terminal and run `gitleaks version`. When it prints a number, restart Claude Code so that it finds gitleaks too.

## 2. Scan every commit with a git hook

This covers commits from Claude, from you and from any other tool. Save it as `.githooks/pre-commit`:

```sh
#!/bin/sh
exec gitleaks git --pre-commit --staged --redact --no-banner
```

First check whether the project already uses git hooks:

```bash
git config core.hooksPath   # prints a path if a hook manager such as Husky is set up
ls .git/hooks               # files without .sample are hooks in use
```

If you see either, add the script to that hook folder instead. The commands below switch git to a new folder, and the old hooks stop running.

If you see neither, turn it on, once per clone:

```bash
chmod +x .githooks/pre-commit
git config core.hooksPath .githooks
```

In our test with gitleaks 8.30.1, a commit with a made-up GitHub token was blocked. After we changed the file to read the token from an environment variable, the commit went through.

## 3. Scan Claude's commits even with `--no-verify`

`git commit --no-verify` skips git hooks. A Claude Code hook is a script that Claude Code runs before the command, so that flag does not turn it off. [pre-commit-secret-scan.sh](../../hooks/pre-commit-secret-scan.sh) scans what the commit would record and blocks it when gitleaks finds something. The secret is hidden in the message Claude sees.

Install it with the [guards plugin](../../plugins/blueprint-guards/README.md):

```
/plugin marketplace add faizkhairi/claude-code-blueprint
/plugin install blueprint-guards@claude-code-blueprint
```

It needs bash, Python 3 and gitleaks. If gitleaks or Python is missing, it **lets the commit through**, and you may not see any message. Test it once: ask Claude to commit a file with a made-up token.

It reads the command Claude is about to run, so it has gaps. It does not see a secret written to a new file in the same command line, or a commit started from inside another program. Keep the git hook from section 2 as well.

## 4. Keep `.env` out of git

Add this to `.gitignore`:

```
.env
.env.*
!.env.example
```

If `.env` was committed before, `.gitignore` does not remove it. Run `git rm --cached .env`, commit that, then treat what the file held as leaked.

## 5. Keep `.env` away from Claude's file tools

Add this to `.claude/settings.json`:

```json
{
  "permissions": {
    "deny": [
      "Read(.env)",
      "Read(.env.*)",
      "Read(!.env.example)",
      "Read(./secrets/**)"
    ]
  }
}
```

If the file already exists, add the new lines inside the `permissions` key it has. Do not paste a second `permissions` block, because only one of the two would count.

The line with `!` is an exception: it keeps `.env.example` readable, and it must come after the line it makes an exception to.

This stops [Claude's built-in file tools](https://code.claude.com/docs/en/permissions). It is not a wall: a script that Claude runs can still open the file.

## 6. Know what GitHub blocks

GitHub [refuses a push to a public repository](https://docs.github.com/en/code-security/secret-scanning/introduction/about-push-protection) when it contains a known secret format. This is on by default for your account, and the person pushing can choose to go past it. A private repository needs GitHub Secret Protection, which is off by default.

Treat it as the last net. By the time it fires, the secret is already in your local history.

## A secret already got in. What now?

1. **Revoke or replace it first.** Deleting the line in a new commit leaves it in the history.
2. If you have not pushed, remove it from the commit before you push.
3. If you have pushed, assume it was copied. Cleaning the history is worth doing, but only after step 1.

## What a scanner misses

Gitleaks matches known formats and random-looking strings. A plain password such as `summer2026`, or customer data in a test file, can pass. Read the diff before you merge.

---

More from this repo: [all guides](README.md), [self-monitoring patterns](../SELF-MONITORING.md), [how the hooks work](../../hooks/README.md)
