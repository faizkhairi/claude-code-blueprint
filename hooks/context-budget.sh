#!/bin/bash
# Hook: PostToolUse (async). Context Budget
# Fires after every tool call and warns when the conversation's context window is
# filling up: once at 60% and once at 85% of a token budget, once per climb.
#
# The size is the prompt size of the latest assistant turn, so it is slightly under
# the true context (it leaves out that turn's own output and anything added since).
# It comes from the last assistant entry in the transcript (stdin "transcript_path"):
# the "usage" fields input_tokens + cache_read_input_tokens + cache_creation_input_tokens,
# everything the model was sent, including the system prompt, memory and tool output.
# The newest 64 KB are read first, widening to 1 MB only when no usable entry is there.
# Entries from subagents (isSidechain) and entries whose usage is missing, non-numeric or
# zero (such as a <synthetic> message) are skipped for the one before.
#
# Budget: CONTEXT_BUDGET_TOKENS (default 200000). Models with a 1M window need it set,
# for example CONTEXT_BUDGET_TOKENS=1000000. A value that is not a positive whole number
# falls back to the default.
#
# Once per climb: the levels already warned are kept in ~/.claude/context-budget/<session_id>,
# so a repeat call at the same level is silent. /compact keeps the session id, so when the
# size falls below 40% of the budget the state is cleared and both levels re-arm for the
# next climb; a dip to 45% does not. If the first reading is already past 85%, one warning
# covers both levels. Two tool calls running in parallel can both warn before the state is
# written: a double warning is possible and accepted. State files older than 14 days are
# deleted. Without a session_id there is no key: no warning.
#
# Output: {"systemMessage": "..."}, worded for Claude. The hook is async, so the message is
# delivered to Claude on the next turn and not shown to the user (see hooks/README "Which
# output reaches Claude"); the text therefore tells Claude to relay it to the user.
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

export HOOK_BUDGET="${CONTEXT_BUDGET_TOKENS:-}"

"$PYTHON" -c "
import os, sys, json, time

# Decode the bytes as UTF-8 here: sys.stdin.read() follows the locale (cp1252 on Windows).
try:
    payload = json.loads(sys.stdin.buffer.read().decode('utf-8', 'replace'))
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
budget = DEFAULT_BUDGET
try:
    if raw and all(c in '0123456789' for c in raw) and int(raw) > 0:
        budget = int(raw)
except Exception:
    budget = DEFAULT_BUDGET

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

def read_tail(path, size):
    # The newest <size> bytes as text, and whether that is the whole file. The first
    # line of a mid-file read is partial, so it is dropped.
    with open(path, 'rb') as f:
        f.seek(0, 2)
        start = max(0, f.tell() - size)
        f.seek(start)
        data = f.read().decode('utf-8', 'replace')
    # Split on newline only: str.splitlines() also splits on U+2028, U+2029 and U+0085,
    # which can sit raw inside a JSON string.
    lines = data.split('\n')
    if start > 0:
        lines = lines[1:]
    return lines, start == 0

# Newest 64 KB first; widen to 1 MB only when no usable assistant entry is in it.
tokens = None
try:
    for size in (64 * 1024, 1024 * 1024):
        lines, whole = read_tail(transcript, size)
        for line in reversed(lines):
            try:
                entry = json.loads(line)
            except Exception:
                continue
            tokens = tokens_of(entry)
            if tokens is not None:
                break
        if tokens is not None or whole:
            break
except Exception:
    sys.exit(0)
if tokens is None:
    sys.exit(0)

pct = tokens * 100 // budget
LEVELS = (60, 85)
REARM_BELOW = 40

# The state directory follows HOME when set (tests point it at a temp dir), else the user's home.
home = os.environ.get('HOME') or os.path.expanduser('~')
state_dir = os.path.join(home, '.claude', 'context-budget')
state_file = os.path.join(state_dir, key)

if pct < REARM_BELOW:
    # After /compact: a new climb starts, so both levels re-arm.
    try:
        os.remove(state_file)
    except Exception:
        pass
    sys.exit(0)
if pct < LEVELS[0]:
    sys.exit(0)

warned = set()
try:
    with open(state_file) as f:
        warned = {int(x) for x in f.read().split()}
except Exception:
    warned = set()

crossed = [lv for lv in LEVELS if pct >= lv]
if all(lv in warned for lv in crossed):
    sys.exit(0)
level = crossed[-1]

# Record before speaking, so a failed write never turns into a warning on every call.
# The temp name carries the pid so two parallel calls never write the same temp file.
try:
    os.makedirs(state_dir, exist_ok=True)
    tmp = '%s.%d.tmp' % (state_file, os.getpid())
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

# Worded for Claude: an async systemMessage reaches Claude only, not the user.
head = 'Context is at ' + str(pct) + '% of CONTEXT_BUDGET_TOKENS (' + str(tokens) + ' of ' + str(budget) + ' tokens). '
if level >= 85:
    advice = ('Tell the user now that the context is nearly full and recommend /compact right away. '
              'Save any state you need first: auto-compaction can drop detail.')
else:
    advice = ('Tell the user now that the context is filling and suggest /compact. '
              'Save any state you need first.')
msg = head + advice
print(json.dumps({'systemMessage': msg}))
" 2>/dev/null

exit 0
