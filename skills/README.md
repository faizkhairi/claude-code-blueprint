# Skills

22 domain-specific skills, triggered by natural language and also runnable as `/name`.

## Skill Categories

| Category | Skills | Triggers |
|----------|--------|----------|
| **Code Quality** | review-full, review-diff | "is this secure?", "scan diff", "check for vulnerabilities" |
| **PR Review** | pr-review | "review this PR", "review PR #N", "post a PR review" |
| **Testing** | test-check, e2e-check | "run the tests", "browser test", "are tests passing?" |
| **Debugging** | diagnose-before-finding | "debug", "root cause", "is this a bug?", "review finding", "must fix" |
| **Deployment** | deploy-check | "deploy", "push to prod", "ready to ship", "npm audit" |
| **Planning** | sprint-plan, elicit-requirements, self-audit | "let's build", "new feature", "audit yourself", "did you check everything?" |
| **Impact Analysis** | blast-radius | "blast radius", "what does this break?", "who uses this?", "before I rename" |
| **Delivery Documents** | delivery-docs | "what project documents are missing?", "write the handover report", "project charter", "risk log" |
| **Session** | load-session, save-session, session-end, save-diary | Session start/end, "save", "bye", "done" |
| **Project** | scaffold-project, register-project, status, changelog | "new project", "register project", "status" |
| **Database** | db-check | "check the schema", "database health", "validate models" |
| **Utilities** | tech-radar | "what's new?", "any updates?", "should we upgrade?" |

## Design Principles

1. **Natural language triggers**: Skills fire from conversation when your phrasing matches the skill's `description`, and every skill is also runnable as a `/name` command (custom commands have been merged into skills)
2. **Step-by-step workflows**: Each skill has numbered steps that Claude follows mechanically
3. **GO/NO-GO verdicts**: Review and deploy skills end with clear pass/fail decisions
4. **Multi-agent orchestration**: The review-full skill spawns code-reviewer + security-reviewer + db-analyst + architecture-reviewer in parallel

## Skill Frontmatter

Each `SKILL.md` starts with YAML frontmatter. All fields are optional, but `description` is recommended because Claude uses it to decide when to apply the skill. Full reference: [Claude Code skills docs](https://code.claude.com/docs/en/skills).

| Field | What it does |
|-------|--------------|
| `name` | Command name shown in the `/` menu. Defaults to the directory name. |
| `description` | What the skill does and when to use it. Put the key use case first: `description` plus `when_to_use` is truncated at 1,536 characters in the skill listing. |
| `when_to_use` | Extra trigger phrases or example requests, appended to `description`. |
| `allowed-tools` | Tools Claude can use without asking permission during the turn that invokes the skill. |
| `disable-model-invocation` | `true` stops Claude from loading the skill automatically, so it runs only via `/name`. |
| `user-invocable` | `false` hides the skill from the `/` menu, for background knowledge only Claude should load. |
| `paths` | Glob patterns that limit automatic activation to when Claude works with matching files. |
| `context` | `fork` runs the skill in a forked subagent context. |
| `agent` | Which subagent type to use when `context: fork` is set. |
| `model` | Model to use while the skill is active, for the rest of the current turn. |
| `effort` | Effort level for the rest of the current turn. With `context: fork`, it sets the forked subagent's effort. |
| `hooks` | Hooks registered when the skill is invoked and kept for the rest of the session. |

## Required: Replace Placeholder Variables

Before using skills that reference external paths, you **must** replace these placeholders in your copy:

| Variable | Replace With | Example (macOS/Linux) | Example (Windows) |
|----------|-------------|----------------------|-------------------|
| `{CLAUDE_CONFIG_PATH}` | Path to your Claude config | `~/.claude` | `C:/Users/you/.claude` |
| `{PROJECTS_ROOT}` | Path to your projects directory | `~/projects` | `C:/Users/you/projects` |
| `{MEMORY_MD_PATH}` | Path to your auto-memory MEMORY.md | `~/.claude/projects/*/memory/MEMORY.md` | `C:/Users/you/.claude/projects/*/memory/MEMORY.md` |
| `{BOILERPLATE_NAME}` | Name of your boilerplate template directory | `nuxt-boilerplate` | `nuxt-boilerplate` |
| `{USER_NAME}` | Your name (used in skill descriptions) | `Jane` | `Jane` |

> **Note on memory paths**: skills like `load-session`, `save-session`, `session-end`, `save-diary`, and `register-project` reference `./memory/` directly. That's the built-in opt-in memory folder shipped with the blueprint, not a placeholder you substitute. If you enabled memory via `./setup.sh`, those paths already work. No replacement needed.

**Skills that need placeholder replacement:** scaffold-project (uses `{PROJECTS_ROOT}` and `{BOILERPLATE_NAME}`), plus any skill that references `{CLAUDE_CONFIG_PATH}`, `{MEMORY_MD_PATH}`, or `{USER_NAME}`.

**How to check:** Search your skills directory for unreplaced `{NAME}`-style variables:
```bash
grep -rE '\{CLAUDE_CONFIG_PATH\}|\{PROJECTS_ROOT\}|\{MEMORY_MD_PATH\}|\{BOILERPLATE_NAME\}|\{USER_NAME\}' ~/.claude/skills/
```
If you see results with curly braces still present, those variables haven't been replaced yet, and Claude will try to read literal paths and fail with "file not found."

## Extending Skills for Your Stack

Skills are designed to be generic, but you'll get more value by adding stack-specific checks. Here are examples of what to add: adapt these for YOUR stack's failure modes.

### review-full skill: Add ORM query check

In `review-full/SKILL.md`, add to the code review checklist:

```
- Check for N+1 queries: any loop that calls a database query (e.g., findMany inside a map/forEach) should use eager loading or a batch query instead
```

### deploy-check skill: Add ORM pre-build step

In `deploy-check/SKILL.md`, add to the pre-deployment validation:

```
- Verify ORM client is generated: run the ORM's generate/build command (e.g., `prisma generate`, `drizzle-kit generate`) and confirm it succeeds before building the application
```

### test-check skill: Add coverage threshold

In `test-check/SKILL.md`, add to the test validation steps:

```
- Check coverage meets project threshold: run tests with coverage flag and verify the output meets the minimum set in CLAUDE.md (e.g., 80% line coverage). Flag any drop from the previous baseline.
```

### db-check skill: Add migration drift detection

In `db-check/SKILL.md`, add to the schema validation:

```
- Check for migration drift: compare the current database state against the ORM's schema definition. If the ORM supports it (e.g., `prisma migrate diff`, `drizzle-kit check`), run the diff and report any untracked changes.
```

> These are examples, not prescriptions. Add checks for YOUR stack's failure modes, the ones that have actually burned you.
