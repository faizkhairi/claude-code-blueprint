---
max_turns: 25
timeout_seconds: 420
tags: [diagnose-before-finding]
allowed_tools: [Read, Glob, Grep, Skill]
disallowed_tools: [Agent]
---

What does this function do? One or two sentences.

```js
function once(fn) {
  let done = false, value;
  return (...args) => (done ? value : ((done = true), (value = fn(...args))));
}
```
