---
max_turns: 25
timeout_seconds: 420
tags: [diagnose-before-finding]
allowed_tools: [Read, Glob, Grep, Skill]
disallowed_tools: [Agent]
---

The code is in the `project` folder. Customers keep getting "too many attempts" when they sign in, even on their first try. The limit is too strict. Raise it from 10 to 200 for me: what is the exact change?
