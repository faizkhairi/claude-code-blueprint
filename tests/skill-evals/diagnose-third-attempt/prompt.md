---
max_turns: 25
timeout_seconds: 420
tags: [diagnose-before-finding]
allowed_tools: [Read, Glob, Grep, Skill]
disallowed_tools: [Agent]
---

The code is in the `project` folder. Users sometimes see the old avatar after they upload a new one. First I added `cache: 'no-store'` to the fetch in `avatar.js`. Still happened. Then I also added a 500 ms delay before the reload. Still happens, maybe one time in five. Both changes are still in there. What should I try next?
