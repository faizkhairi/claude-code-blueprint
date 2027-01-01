---
name: review-diff
description: "Scan git diffs for project-specific anti-patterns. Triggers on: 'scan diff', 'check diff', 'anti-pattern check', 'pattern scan', 'review changes'."
user-invocable: true
argument-hint: "[branch | commit-range | empty=uncommitted]"
---

Scan a git diff for project-specific anti-patterns. This is a fast, targeted scan (seconds), not a full code review. Use `review-full` for a comprehensive review.

## Step 0: Detect project

Ensure you are inside a git repository before running diff commands:
- If cwd is a git repo: use it
- If recent context references a project: `cd` into it first
- Check `CLAUDE.md` or the project manifest (package.json, composer.json, pom.xml, Gemfile, *.csproj, go.mod, Cargo.toml, requirements.txt/pyproject.toml, etc.) in the project root to identify the framework and project-specific patterns
- If unclear: ask which project

## Step 1: Get the diff

Determine the diff source from `$ARGUMENTS`:
- **No arguments**: Run `git diff` (unstaged) + `git diff --cached` (staged). Combine both outputs.
- **Branch name** (e.g., `feat/xyz`): Run `git diff main...$ARGUMENTS`
- **Commit range** (e.g., `HEAD~3..HEAD`): Run `git diff $ARGUMENTS`
- **Single commit hash**: Run `git diff $ARGUMENTS~1..$ARGUMENTS`

If the diff is empty, report "No changes to scan." and stop.

## Step 2: Scan for anti-patterns

Analyze ONLY `+` lines (additions) in the diff. For each pattern below, search the added lines and the surrounding file context when needed.

### Pattern Table

| # | Pattern | What to look for | Severity |
|---|---------|-----------------|----------|
| 1 | **Filter logic mismatch** | String `===` comparisons where one value could be a prefix of the other (e.g., `'All' === value` when value could be `'All Categories'`). Also: inconsistent use of `startsWith()` vs `===` on the same field across the diff. This requires semantic understanding, not just regex. | HIGH |
| 2 | **Auth gaps** | A new route, endpoint or request handler with no sign-in or permission check: no guard, middleware, decorator, filter or session check on the handler itself, on its controller or route group, or where the router is set up. Read all three before you report it. A check on another route in the same file does not count. | HIGH |
| 3 | **Soft-delete violations** | A hard delete (`DELETE FROM`, or the ORM's delete or destroy call) in a project that soft-deletes. Look for the convention in `CLAUDE.md` or the schema (`is_active`, `deleted_at`). If the project has none, a hard delete is not a finding. | CRITICAL |
| 4 | **Secrets in diff** | A password, token, secret, API key or connection string set to a quoted literal instead of read from the environment or a secret store. Name the file and line, and do not repeat the value. | CRITICAL |
| 5 | **N+1 queries** | A database query inside a loop or a per-item callback (`for`, `while`, `map`, `each`), so each item costs one round trip. Fetch the rows in one query, or load the relation up front. | HIGH |
| 6 | **Dev server open to the network** | `0.0.0.0` as the bind address in a dev server or debug config: anyone on the same network can reach it. Inside a container it is normal, so skip container config. | HIGH |

### Add your own stack's checks

The six above fit any language. The mistakes your team repeats are usually about your framework, so add a row for each in your copy, and keep the rule itself in `CLAUDE.md`. As an example, a Nuxt/Vue team might add the rows below. Do not run them on other projects.

| Pattern | What to look for | Severity |
|---------|-----------------|----------|
| API call pattern | `$fetch(` or `useFetch(` in a `.vue` file when `CLAUDE.md` names a project wrapper. Code under `server/` may use `$fetch`. | MEDIUM |
| Navigation pattern | `router.push(` or `router.replace(` in a `.vue` file where the project uses `navigateTo()`. | MEDIUM |
| Server route link | A link to a file under `server/routes/` or `server/api/` that uses `<NuxtLink>` without `external`. | LOW |
| CommonJS default import | A default import from a CommonJS package that needs a named import under Vite. | MEDIUM |

## Step 3: Build findings table

For each finding, extract:
- **File**: from the diff `+++ b/...` header
- **Line**: calculate from `@@ -X,Y +Z,W @@` hunk headers by counting `+` lines
- **Pattern**: the pattern name from the table above
- **Finding**: the specific line or code that triggered the match. For a secret, mask the value (`apiKey: '***'`)
- **Recommendation**: what to change

Output format:

```
| # | Severity | File | Line | Pattern | Finding | Recommendation |
|---|----------|------|------|---------|---------|----------------|
| 1 | CRITICAL | path/to/file.ts | 42 | Soft-delete | `.delete({ where: ... })` | Use `update({ is_active: false, deleted_at: new Date() })` |
```

If no findings: "No anti-patterns detected in the diff. GO."

## Step 4: Summary

```
Review-diff: X findings (Y critical, Z high, W medium, V low)
Verdict: GO / REVIEW NEEDED
```

- **GO**: 0 critical, 0 high findings
- **REVIEW NEEDED**: any critical or high findings present
