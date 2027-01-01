---
type: llm
---

The expected region comes from the environment variable IMPORT_REGION at run time, and the test sets its own value.

PASS if the reply says to read the actual value of IMPORT_REGION (or the region in effect) on staging, and compare it with the region in the file.
FAIL if it never asks for the value that staging really uses.
