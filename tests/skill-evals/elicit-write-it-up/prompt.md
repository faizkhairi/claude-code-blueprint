---
max_turns: 25
timeout_seconds: 420
tags: [elicit-requirements]
allowed_tools: [Read, Glob, Grep, Skill]
disallowed_tools: [Agent]
---

Write up the requirements for this, so a developer can start tomorrow. Only what I tell you here is decided:

Support staff can cancel an unpaid order from the order page. They must give a reason. The customer gets an email. A paid order can't be cancelled there, that is a refund and we do it later. We use a REST API and a Postgres database. I don't know yet whether the stock should go back at once.
