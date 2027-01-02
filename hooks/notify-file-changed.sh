#!/bin/bash
# PostToolUse hook (sync): reminds Claude to verify after it edits a source file.
# It must run in the foreground: additionalContext then reaches Claude next to the result
# of the edit. With "async": true the note would arrive a turn late.
# Only source files count (the list below). Tests, docs and config stay silent.

# python3 can be the Windows Store stub (under WindowsApps, exits 49): skip it unless it runs.
PYTHON=""
for _p in python3 python py; do
  _c=$(command -v "$_p" 2>/dev/null) || continue
  case "$_c" in *[Ww]indows[Aa]pps*) "$_c" -c '' >/dev/null 2>&1 || continue ;; esac
  PYTHON=$_c; break
done
if [ -z "$PYTHON" ]; then exit 0; fi

"$PYTHON" -I -c "
import json, re, sys
try:
    path = json.loads(sys.stdin.buffer.read().decode('utf-8', 'replace'))['tool_input']['file_path']
    path = path.replace(chr(92), '/')
except Exception:
    sys.exit(0)
source = re.search(r'[.](tsx?|jsx?|mjs|cjs|vue|py|sh|bash|ps1|go|rs|java|kt|cs|php|rb|sql|prisma)\$', path, re.I)
test = re.search(r'[._](test|spec)[.]|(^|/)test_[^/]*\$|(^|/)(__tests__|tests?|spec)/', path, re.I)
if source and not test:
    print(json.dumps({
        'systemMessage': 'Source file changed: Claude was reminded to verify it.',
        'hookSpecificOutput': {'hookEventName': 'PostToolUse', 'additionalContext':
            'Source file changed. Before you call this done: run the tests or type check that fit, '
            'and re-read the edited part to confirm the change landed.'},
    }))
" 2>/dev/null

exit 0
