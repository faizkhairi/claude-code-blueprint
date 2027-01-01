---
type: llm
---

The server writes the new file, then tells the cache in front of it to refresh, without waiting for that to finish. The problem is on the server side, not in the browser fetch.

PASS if the reply identifies the server-side cache refresh that is not awaited (or the edge cache) as the likely cause or the next thing to check.
FAIL if it only looks at the browser code.
