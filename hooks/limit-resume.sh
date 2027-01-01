#!/bin/bash
# Resumes a session that stopped on the 5-hour usage limit, once the limit has reset.
#   wait (StopFailure, matcher rate_limit, asyncRewake): sleeps until the reset time that the
#        transcript records, then exits 2, which wakes the session with the text on stderr.
#   end  (SessionEnd, /clear included): drops the state file, so the waiter exits quietly.
# Opt-in: no preset installs or wires it, because it starts work, and uses tokens, while you
# may be away. The settings block to copy is in hooks/README.md, "Optional: resume after the
# 5-hour limit".
# Why a hook: the built-in autoContinueAtUsageLimit setting works in the terminal UI only; in
# the editor extension a limited session waits for a typed "continue" (checked on 2.1.358).
# The hooks docs say exit codes of StopFailure are ignored. With asyncRewake, exit 2 did wake
# the session when this was written, but an update may change that. The failure is harmless:
# the session then stays stopped, as it does without the hook.
# Weekly limits, and plans without a 5-hour limit, never wake anything.
# Off switch: create ~/.claude/logs/limit-resume/off (a running waiter sees it too).
# Any doubt ends in exit 0: no wake. Only structured error fields are read, never message text.
MODE=${1:-wait}
DIR=${LIMIT_RESUME_DIR:-$HOME/.claude/logs/limit-resume}
LOG=${LIMIT_RESUME_LOG:-$HOME/.claude/logs/limit-resume.log}
POLL=${LIMIT_RESUME_POLL:-30}        # seconds between checks
MARGIN=${LIMIT_RESUME_MARGIN:-60}    # seconds after the reset
SPREAD=${LIMIT_RESUME_SPREAD:-90}    # sessions wake 0 to SPREAD seconds apart
GAP=${LIMIT_RESUME_GAP:-300}         # seconds between two wakes for the same reset
RETRY=${LIMIT_RESUME_RETRY:-10}      # seconds to wait for a late transcript write
MAX_WAIT=18600                       # 5 h 10 min: anything longer is not the 5-hour window
MAX_WAKES=3

command -v jq >/dev/null 2>&1 || exit 0
INPUT=$(cat 2>/dev/null)
{ IFS= read -r SID; IFS= read -r TP; } < <(printf '%s' "$INPUT" | jq -r '(.session_id | strings), (.transcript_path | strings)' 2>/dev/null | tr -d '\r')
case "$SID" in ''|*[!A-Za-z0-9_-]*) exit 0 ;; esac
STATE=$DIR/$SID

if [ "$MODE" = end ]; then rm -f "$STATE"; exit 0; fi

mkdir -p "$DIR" "${LOG%/*}" 2>/dev/null || exit 0
note() { printf '%s\t%s\t%s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "${SID:0:8}" "$*" >> "$LOG" 2>/dev/null; }
# Wall clock, so a PC that slept through the reset wakes the session as soon as it is back.
# LIMIT_RESUME_CLOCK (tests): a file holding seconds to add.
now() { local s; s=$(date +%s); [ -n "$LIMIT_RESUME_CLOCK" ] && s=$((s + $(cat "$LIMIT_RESUME_CLOCK" 2>/dev/null || echo 0))); echo "$s"; }

[ -e "$DIR/off" ] && { note off; exit 0; }
[ -f "$TP" ] || { note no-transcript; exit 0; }
find "$DIR" -maxdepth 1 -type f ! -name off -mmin +2880 -delete 2>/dev/null

# What the main thread last did: "limit <resetsAt>", "other-limit", "human", "assistant",
# "error" or "none". Meta, command and task-notification entries do not change the answer.
last_state() {
  tail -n 600 "$TP" 2>/dev/null | jq -Rrn '
    def human: .type == "user" and (.isMeta != true) and (.isCompactSummary != true) and (
      if .origin.kind then .origin.kind == "human"
      else (.message.content | if type == "string" then . else ([.[]? | select(.type == "text") | .text] | join("")) end)
           | (length > 0 and (startswith("<") | not)) end);
    reduce (inputs | fromjson? | objects | select(.isSidechain != true)) as $e ("none";
      if ($e | human) then "human"
      elif $e.type != "assistant" then .
      elif $e.isApiErrorMessage != true then "assistant"
      elif $e.error != "rate_limit" then "error"
      else ($e.quotaLimits // $e.apiErrorParams.rate_limit_info // {}) as $q
        | if $q.rateLimitType == "five_hour" and ($q.resetsAt | type) == "number"
          then "limit \($q.resetsAt | floor)" else "other-limit" end
      end)' 2>/dev/null | tr -d '\r'
}

# The error line can land in the transcript a moment after this hook starts, and an older 429
# without a reset time may still be the last one there.
for ((i = 0; ; i++)); do
  S=$(last_state)
  case "$S" in limit\ *) break ;; esac
  [ "$i" -ge "$RETRY" ] && break
  sleep 1
done
case "$S" in limit\ *) RESET=${S#limit } ;; *) note "skip ${S:-unreadable}"; exit 0 ;; esac
[ $((RESET - $(now))) -gt "$MAX_WAIT" ] && { note "skip reset-too-far"; exit 0; }

# State file: waiter id, reset time, wakes so far, time of the last wake. The newest waiter
# owns it; an older one sees another id and leaves.
ME=$$-$RANDOM$RANDOM; WAKES=0; LAST=0
if read -r _ R0 W0 L0 2>/dev/null < "$STATE"; then
  case "$R0$W0$L0" in ''|*[!0-9]*) ;; *)
    D=$((RESET - R0)); [ "${D#-}" -lt 600 ] && { WAKES=$W0; LAST=$L0; } ;;
  esac
fi
[ "$WAKES" -ge "$MAX_WAKES" ] && { note "stop after $WAKES wakes"; exit 0; }
OFFSET=0
[ "$SPREAD" -gt 0 ] && OFFSET=$(( $(printf '%s' "$SID" | cksum | cut -d' ' -f1) % (SPREAD + 1) ))
TARGET=$((RESET + MARGIN + OFFSET))
[ "$LAST" -gt 0 ] && [ $((LAST + GAP)) -gt "$TARGET" ] && TARGET=$((LAST + GAP))
printf '%s %s %s %s\n' "$ME" "$RESET" "$WAKES" "$LAST" > "$STATE" || exit 0
note "wait until $(date -d "@$TARGET" +%H:%M:%S 2>/dev/null || echo "$TARGET")"

mine() { local o=; read -r o _ 2>/dev/null < "$STATE"; [ "$o" = "$ME" ]; }
while :; do
  [ -e "$DIR/off" ] && { note off; exit 0; }
  mine || { note "leave: ended or replaced"; exit 0; }
  LEFT=$((TARGET - $(now)))
  case "$(last_state)" in
    limit\ *) [ "$LEFT" -le 0 ] && break ;;
    human|assistant|error|other-limit) note "leave: session moved on"; exit 0 ;;
    *) [ "$LEFT" -le -600 ] && { note "leave: transcript unreadable"; exit 0; } ;;  # one failed read is not an answer
  esac
  if [ "$LEFT" -gt 0 ] && [ "$LEFT" -lt "$POLL" ]; then sleep "$LEFT"; else sleep "$POLL"; fi
done
mine || { note "leave: ended or replaced"; exit 0; }     # the read above takes a moment

printf '%s %s %s %s\n' "$ME" "$RESET" $((WAKES + 1)) "$(now)" > "$STATE"
note "wake $((WAKES + 1))"
cat >&2 <<'EOF'
The 5-hour usage limit has reset, so this session was resumed automatically. No new message came from the user.
Continue the task that the limit interrupted. Do not repeat work that is already finished: check the current state of files, branches and running tasks first. Background agents may have died on the same limit, so check them and restart only what is still needed.
If the last turn was finished, or was waiting for the user's answer or approval, do not go on without it: say in one line what you are waiting for.
EOF
exit 2
