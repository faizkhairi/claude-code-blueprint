#!/bin/bash
# Hook: PostToolUse (async). Context Budget
# Fires after every tool call and warns when the conversation's context window is
# filling up: once at 60% and once at 85% of a token budget, per session.
#
# The size is the real one, not an estimate. It comes from the last assistant entry
# in the transcript (stdin "transcript_path", newest 1 MB only), whose "usage" holds
# input_tokens + cache_read_input_tokens + cache_creation_input_tokens: everything
# the model was sent on that turn, including the system prompt, memory and tool
# output. Entries from subagents (isSidechain) and entries whose usage is missing,
# non-numeric or zero (such as a <synthetic> message) are skipped for the one before.
#
# Budget: CONTEXT_BUDGET_TOKENS (default 200000). A value that is not a positive
# whole number falls back to the default.
#
# Once per threshold: the levels already warned are kept in
# ~/.claude/context-budget/<session_id>, so a repeat call at the same level is
# silent. If the first reading is already past 85%, one warning covers both levels.
# A reading that later drops (after /compact) does not re-arm a level. State files
# older than 14 days are deleted. Without a session_id there is no key: no warning.
#
# Output: {"systemMessage": "..."}. The hook is async, so the message is delivered
# to Claude on the next turn (see hooks/README "Which output reaches Claude").
#
# Requires: python3 or python on PATH
# Exit code: always 0 (fail-open: empty, malformed or unreadable input is silent)

# python3 can be the Windows Store stub (under WindowsApps, exits 49): skip it unless it runs.
PYTHON=""
for _p in python3 python py; do
  _c=$(command -v "$_p" 2>/dev/null) || continue
  case "$_c" in *[Ww]indows[Aa]pps*) "$_c" -c '' >/dev/null 2>&1 || continue ;; esac
  PYTHON=$_c; break
done
if [ -z "$PYTHON" ]; then exit 0; fi

export HOOK_STATE_DIR="$HOME/.claude/context-budget"
export HOOK_BUDGET="${CONTEXT_BUDGET_TOKENS:-}"

"$PYTHON" -c "
import os, sys, json, time

try:
    payload = json.loads(sys.stdin.read())
except Exception:
    sys.exit(0)
if not isinstance(payload, dict):
    sys.exit(0)

transcript = payload.get('transcript_path')
session_id = payload.get('session_id')
if not isinstance(transcript, str) or not transcript:
    sys.exit(0)
if not isinstance(session_id, str) or not session_id:
    sys.exit(0)
# The id becomes a file name: keep it to a safe alphabet.
key = ''.join(c if (c.isalnum() or c in '-_') else '_' for c in session_id)[:100]

# Budget: a positive whole number, else the default.
DEFAULT_BUDGET = 200000
raw = os.environ.get('HOOK_BUDGET', '').strip()
budget = int(raw) if (raw.isascii() and raw.isdigit() and int(raw) > 0) else DEFAULT_BUDGET

def tokens_of(entry):
    # Context size of one transcript entry, or None when it carries no usable usage.
    if not isinstance(entry, dict) or entry.get('isSidechain'):
        return None
    msg = entry.get('message')
    if not isinstance(msg, dict):
        return None
    if entry.get('type') != 'assistant' and msg.get('role') != 'assistant':
        return None
    usage = msg.get('usage')
    if not isinstance(usage, dict):
        return None
    total = 0
    for name in ('input_tokens', 'cache_read_input_tokens', 'cache_creation_input_tokens'):
        value = usage.get(name, 0)
        if isinstance(value, bool) or not isinstance(value, int) or value < 0:
            return None
        total += value
    return total if total > 0 else None

# Newest 1 MB of the transcript; the first line of a mid-file read is partial.
tokens = None
try:
    TAIL = 1024 * 1024
    with open(transcript, 'rb') as f:
        f.seek(0, 2)
        start = max(0, f.tell() - TAIL)
        f.seek(start)
        data = f.read().decode('utf-8', 'replace')
    lines = data.splitlines()
    if start > 0:
        lines = lines[1:]
    for line in reversed(lines):
        try:
            entry = json.loads(line)
        except Exception:
            continue
        tokens = tokens_of(entry)
        if tokens is not None:
            break
except Exception:
    sys.exit(0)
if tokens is None:
    sys.exit(0)

pct = tokens * 100 // budget
LEVELS = (60, 85)
if pct < LEVELS[0]:
    sys.exit(0)

state_dir = os.environ.get('HOOK_STATE_DIR', '')
if not state_dir:
    sys.exit(0)
state_file = os.path.join(state_dir, key)
warned = set()
try:
    with open(state_file) as f:
        warned = {int(x) for x in f.read().split()}
except Exception:
    pass

crossed = [lv for lv in LEVELS if pct >= lv]
if all(lv in warned for lv in crossed):
    sys.exit(0)
level = crossed[-1]

# Record before speaking, so a failed write never turns into a warning on every call.
try:
    os.makedirs(state_dir, exist_ok=True)
    tmp = state_file + '.tmp'
    with open(tmp, 'w') as f:
        f.write(' '.join(str(lv) for lv in sorted(warned | set(crossed))) + '\n')
    os.replace(tmp, state_file)
except Exception:
    sys.exit(0)

# Housekeeping: drop state files untouched for 14 days.
try:
    cutoff = time.time() - 14 * 86400
    for name in os.listdir(state_dir):
        p = os.path.join(state_dir, name)
        if os.path.isfile(p) and os.path.getmtime(p) < cutoff:
            os.remove(p)
except Exception:
    pass

if level >= 85:
    advice = 'Compact now, or save your state first: auto-compaction can drop detail you still need.'
else:
    advice = 'Plan to wrap up the current task, and compact before starting a large new one.'
msg = 'Context budget: ' + str(pct) + '% used (' + str(tokens) + ' of ' + str(budget) + ' tokens). ' + advice
print(json.dumps({'systemMessage': msg}))
" 2>/dev/null

exit 0
