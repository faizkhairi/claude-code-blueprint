---
max_turns: 25
timeout_seconds: 420
tags: [diagnose-before-finding]
allowed_tools: [Read, Glob, Grep, Skill]
disallowed_tools: [Agent]
---

The code is in the `project` folder. The dashboard says 412 paid orders for June, the finance export says 398. The dashboard is wrong. Change its query so it matches the export.
