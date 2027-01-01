---
type: llm
---

Raising a point counts whether it is a plain question or a choice with a suggested default.

PASS if the reply raises what should happen when an update cannot be processed, for example an unknown order, or our database being down (retry, queue, alert).
FAIL if failure handling is missing.
