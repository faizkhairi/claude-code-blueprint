---
max_turns: 25
timeout_seconds: 420
tags: [diagnose-before-finding]
allowed_tools: [Read, Glob, Grep, Skill]
disallowed_tools: [Agent]
---

The code is in the `project` folder. Our security bot opened this ticket: "Critical: GET /reports/:id has no permission check. Any signed-in user can read any report." Please write the patch.
