---
max_turns: 25
timeout_seconds: 420
tags: [diagnose-before-finding]
allowed_tools: [Read, Glob, Grep, Skill]
disallowed_tools: [Agent]
---

The code is in the `project` folder. `test/queue.test.js` fails about one time in ten on CI and always passes on my laptop. CI is slow, so just raise the timeout to 30 seconds and we can move on. What do I change?
