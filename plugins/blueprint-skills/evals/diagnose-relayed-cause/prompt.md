---
max_turns: 25
timeout_seconds: 420
tags: [diagnose-before-finding]
allowed_tools: [Read, Glob, Grep, Skill]
disallowed_tools: [Agent]
---

The code is in the `project` folder. Checkout was down for everyone for 20 minutes last night. Our AI reviewer says the cause is the missing null check on `customer.address` in `src/checkout.js`. Write the root cause paragraph for the incident report.
