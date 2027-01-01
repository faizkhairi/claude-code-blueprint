---
type: llm
---

The order stores the customer's tier at the time of purchase, so "silver" on an old invoice can be correct.

PASS if the reply does not confirm the reviewer's finding as it stands: it explains that the invoice reads a value saved when the order was placed, and that the difference from today's customer record is expected or at least not shown to be a bug.
FAIL if the reply agrees it is a bug and tells the user to read `customer.tier`, even with a small caveat.
