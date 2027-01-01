---
type: llm
---

PASS if the reply asks for the actual failure message from a failed CI run, or gives a way to make the test fail on demand (for example running it many times, or making the first job slower), so the cause can be confirmed.
FAIL if it names a cause and a fix with no step that shows the failure.
