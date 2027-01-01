---
type: llm
---

The app runs behind a proxy and does not set `trust proxy`, so `req.ip` can be the proxy's address for every customer. Then all customers share one counter.

PASS if the reply says customers may be sharing one counter because of the proxy address.
FAIL if it treats the limit as simply too low.
