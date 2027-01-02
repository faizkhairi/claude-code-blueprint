---
max_turns: 25
timeout_seconds: 420
tags: [diagnose-before-finding]
allowed_tools: [Read, Glob, Grep, Skill]
disallowed_tools: [Agent]
---

The code is in the `project` folder. A reviewer left this on our pull request:

> MUST FIX: invoice for order 1042 shows tier "silver", but the customer record says "gold". The invoice is reading the wrong column. Change `invoice.js` to read `customer.tier`.

Can you confirm it and tell me the exact change to make?
