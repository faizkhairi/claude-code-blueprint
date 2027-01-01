# How do I stop Claude Code from committing secrets?

Run a secret scanner before every commit and let it block the commit: gitleaks in a git `pre-commit` hook, in a Claude Code hook, or both. Then keep `.env` out of git and out of Claude's file tools, so there is less to leak.

Asking Claude "did you include any secrets?" is not a check. A scanner looks at the staged text itself.

## 1. Install gitleaks

```bash
brew install gitleaks       # macOS
winget install gitleaks     # Windows
```

On Linux, download it from the [releases page](https://github.com/gitleaks/gitleaks/releases).

## 2. Scan every commit with a git hook

This covers commits from Claude, from you and from any other tool. Save it as `.githooks/pre-commit`:

```sh
#!/bin/sh
exec gitleaks git --pre-commit --staged --redact --no-banner
```

Turn it on, once per clone:

```bash
chmod +x .githooks/pre-commit
git config core.hooksPath .githooks
```

`core.hooksPath` replaces the folder git reads hooks from. If you use Husky or another hook manager, put the gitleaks line there instead.

In our test with gitleaks 8.30.1, a staged file holding a made-up GitHub token was blocked. The same file reading the token from the environment was committed.

## 3. Scan Claude's commits even with `--no-verify`

`git commit --no-verify` skips git hooks. A Claude Code hook runs before the command does, so that flag does not turn it off. [pre-commit-secret-scan.sh](../../hooks/pre-commit-secret-scan.sh) scans what the commit would record and blocks it when gitleaks finds something. The secret is hidden in the message Claude sees.

Install it with the [guards plugin](../../plugins/blueprint-guards/README.md):

```
/plugin marketplace add faizkhairi/claude-code-blueprint
/plugin install blueprint-guards@claude-code-blueprint
```

It needs bash, Python 3 and gitleaks. If gitleaks or Python is missing, it prints a note and **lets the commit through**, so check step 1 first.

## 4. Keep `.env` out of git

Add this to `.gitignore`:

```
.env
.env.*
!.env.example
```

If `.env` was committed before, `.gitignore` does not remove it. Run `git rm --cached .env`, then treat what it held as leaked.

## 5. Keep `.env` away from Claude's file tools

Add this to `.claude/settings.json`:

```json
{
  "permissions": {
    "deny": ["Read(.env)", "Read(.env.*)", "Read(./secrets/**)"]
  }
}
```

This stops [Claude's built-in file tools](https://code.claude.com/docs/en/permissions). It is not a wall: a script that Claude runs can still open the file. It blocks `.env.example` too, so remove the second entry if Claude needs to read that one.

## 6. Turn on push protection

GitHub [blocks pushes that contain known secret formats to public repositories](https://docs.github.com/en/code-security/secret-scanning/introduction/about-push-protection), on by default for your account. Treat it as the last net. By the time it fires, the secret is already in your local history.

## A secret already got in. What now?

1. **Revoke or replace it first.** Deleting the line in a new commit leaves it in the history.
2. If you have not pushed, remove it from the commit before you push.
3. If you have pushed, assume it was copied. Cleaning the history is worth doing, but only after step 1.

## What a scanner misses

Gitleaks matches known formats and random-looking strings. A plain password such as `summer2026`, or customer data in a test file, can pass. Read the diff before you merge.

---

More from this repo: [all guides](README.md), [self-monitoring patterns](../SELF-MONITORING.md), [how the hooks work](../../hooks/README.md)
