#!/bin/bash
# Hook: PreCompact (sync). State Serialization + compaction instructions
# Writes a JSON snapshot of current working state before compaction, then prints
# instructions for the compaction summary on stdout. On PreCompact, a hook's
# plain-text stdout (exit 0) becomes instructions for the summary Claude Code
# writes, so this is where "keep the todo list and the active plan" belongs.
# (A prompt hook is not supported on PreCompact; only command, http and
# mcp_tool hooks run there.)
# Each session has its own snapshot, ~/.claude/precompact/<session id>.json. Snapshots
# older than 14 days are removed. Without a usable session id the snapshot goes to
# ~/.claude/precompact-state.json, which was the one path for all sessions before v1.8.0.
#
# Requires: python3 or python on PATH
# Exit code: always 0 (never blocks compaction)

# Instructions for the compaction summary. Plain text (not JSON), kept well under
# the 10,000 character cap Claude Code applies to PreCompact stdout. Printed even
# when Python is missing, since only the state snapshot needs Python.
KEEP_LINE="When writing the compaction summary, preserve: the current todo list with each item's status; every file path modified in this session; verification steps not yet run; key decisions and their rationale; the active plan and which step is in progress; any preference or constraint the user stated in this session."

# python3 can be the Windows Store stub (under WindowsApps, exits 49): skip it unless it runs.
PYTHON=""
for _p in python3 python py; do
  _c=$(command -v "$_p" 2>/dev/null) || continue
  case "$_c" in *[Ww]indows[Aa]pps*) "$_c" -c '' >/dev/null 2>&1 || continue ;; esac
  PYTHON=$_c; break
done
if [ -z "$PYTHON" ]; then
  echo "precompact-state: python not found: state not saved" >&2
  echo "$KEEP_LINE"
  exit 0
fi

INPUT=""
[ -t 0 ] || INPUT=$(cat)
# The session id picks the plan and names the snapshot below, so only plain id characters are accepted.
HOOK_SESSION_ID=$(printf '%s' "$INPUT" | "$PYTHON" -c "
import json, re, sys
try:
    sid = json.load(sys.stdin.buffer).get('session_id')
except Exception:
    sid = ''
print(sid if isinstance(sid, str) and re.fullmatch(r'[A-Za-z0-9_-]+', sid) else '', end='')
" 2>/dev/null)
export HOOK_SESSION_ID

SHARED_STATE_FILE="$HOME/.claude/precompact-state.json"
HOOK_STATE_FILE="$SHARED_STATE_FILE"
if [ -n "$HOOK_SESSION_ID" ] && mkdir -p "$HOME/.claude/precompact" 2>/dev/null; then
  HOOK_STATE_FILE="$HOME/.claude/precompact/$HOOK_SESSION_ID.json"
fi
export HOOK_STATE_FILE
HOOK_TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
export HOOK_TIMESTAMP
# This session's own plan. Claude Code names plan files <words>-of-<session id>.md. The newest
# plan of all is often another session's, so no match means "none", never a guess.
HOOK_PLAN_FILE=""
if [ -n "$HOOK_SESSION_ID" ]; then
  # shellcheck disable=SC2012 # plan files are simple names; we need mtime order, which `ls -t` gives directly
  HOOK_PLAN_FILE=$(ls -t "$HOME/.claude/plans/"*-of-"$HOOK_SESSION_ID".md 2>/dev/null | head -1)
fi
export HOOK_PLAN_FILE
HOOK_BRANCH=$(git branch --show-current 2>/dev/null || echo "unknown")
export HOOK_BRANCH
HOOK_CWD=$(pwd)
export HOOK_CWD
rm -f "$HOOK_STATE_FILE"

"$PYTHON" -c "
import os, json
state = {
    'timestamp': os.environ.get('HOOK_TIMESTAMP', ''),
    'session_id': os.environ.get('HOOK_SESSION_ID', ''),
    'plan': os.environ.get('HOOK_PLAN_FILE', 'none') or 'none',
    'branch': os.environ.get('HOOK_BRANCH', 'unknown'),
    'cwd': os.environ.get('HOOK_CWD', '')
}
state_file = os.environ.get('HOOK_STATE_FILE', '')
if state_file:
    try:
        with open(state_file, 'w') as f:
            json.dump(state, f)
    except Exception as e:
        import sys
        print(f'precompact-state: write failed: {e}', file=sys.stderr)
" 2>/dev/null

echo "$KEEP_LINE"
# Name the snapshot only if this run wrote it (the old file was removed above).
if [ -s "$HOOK_STATE_FILE" ]; then
  echo "A state snapshot (active plan file, branch, working directory) was saved to $HOOK_STATE_FILE. Name that path in the summary so it can be read back after compaction."
  # The summary also carries the values themselves, so it stands on its own.
  echo "This session's values, to keep in the summary: active plan file: ${HOOK_PLAN_FILE:-none}; branch: ${HOOK_BRANCH:-unknown}; working directory: $HOOK_CWD. If the file differs, trust the summary."
  if [ "$HOOK_STATE_FILE" != "$SHARED_STATE_FILE" ]; then
    # The old shared snapshot may hold another session's state, so nobody should read it now.
    rm -f "$SHARED_STATE_FILE"
    # Only names in the shape of a session id (8-4-4-4-12), so a file you put here yourself stays.
    find "$HOME/.claude/precompact/" -maxdepth 1 -type f \
      -name '????????-????-????-????-????????????.json' ! -name '*[!A-Za-z0-9-]*.json' \
      -mtime +14 -exec rm -f {} + 2>/dev/null
  fi
fi

exit 0
