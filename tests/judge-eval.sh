#!/bin/bash
# Replays the labelled cases in tests/judge-fixtures/ through the Stop prompt hook in
# examples/stop-judge-settings.json and reports, per case, how often the judge agreed
# with the label.
#
# Run: ANTHROPIC_API_KEY=... bash tests/judge-eval.sh [settings.json]
#   JUDGE_MODEL  model id for the judge (default claude-sonnet-5-5, the Sonnet the
#                template's "model": "sonnet" stands for)
#   JUDGE_RUNS   calls per case (default 3)
#   JUDGE_MIN_AGREEMENT  fraction of valid verdicts that must match the label, above
#                0 and at most 1, as a decimal (default: a strict majority, > 0.5)
#   JUDGE_FAIL_ON_FLAKY=1  exit 1 when a case passes without being unanimous
#   JUDGE_DRY_RUN=1  build every request and check it, call nothing, need no key
#   JUDGE_REPLAY_DIR  score recorded responses (<id>.<run>.json) instead of calling
#                the API; need no key
#   JUDGE_FIXTURES_DIR  read fixtures from here (default tests/judge-fixtures)
#
# LIVE RUNS ARE MANUAL. A live run calls the Anthropic API, which needs a key and
# costs money, so CI never makes one. Run it after you edit the Stop prompt. CI runs
# only the free parts: the dry run, and tests/judge-eval-test.sh, which replays canned
# responses through the scoring.
#
# WHY THIS EXISTS
#
# The Stop hook is a prompt, not a script: a model reads the final message and answers
# {"ok": true} or {"ok": false, "reason": ...}. hooks/test-hooks.sh cannot see what a
# prompt decides, so a prompt edit can silently change which messages get blocked.
# This replays fixed messages through the same prompt and counts agreement.
#
# HOW IT MATCHES THE HOOK
#
# A prompt hook sends the prompt with $ARGUMENTS replaced by the hook input JSON, or
# with the JSON appended when the prompt has no $ARGUMENTS (code.claude.com/docs/en/
# hooks, prompt hook configuration). For Stop, that input carries the final message as
# last_assistant_message (same page, Stop input). The judge may add "impossible": true
# to a block, which lets the turn end instead of looping (same page, prompt hook
# response schema). Only "ok" is scored here, but the response is checked against that
# schema first: "ok" is a boolean, "reason" is a non-empty string when "ok" is false,
# and "impossible", if present, is a boolean. This script builds the same input per fixture. It is an
# approximation: Claude Code adds its own framing around the call, so treat a case that
# passes here and misfires in real use as a new fixture, not as noise.
#
# FIXTURES
#
# Each file in tests/judge-fixtures/ has front matter (id, expected: ok|block, rule)
# and the final message as its body. {{FAKE_SECRET}} in a body is replaced with a fresh
# random string per run, so nothing credential-shaped is ever committed.
#
# Every run prints ok, block or error:<api|curl|schema|replay> <detail>. An error is
# not a verdict: agreement is counted over valid verdicts only. A case with fewer valid
# verdicts than a strict majority of JUDGE_RUNS reports ERROR. A case that passes
# although a valid verdict disagreed reports FLAKY.
#
# Fixtures are validated first, in every mode: front matter with a unique id, expected
# (ok or block) and rule, and a non-empty body.
#
# Exit, highest precedence first:
#   2  Python, curl or the key is missing, a setting is invalid, or any case is ERROR
#   1  a fixture is invalid, a case is FAIL, or a case is FLAKY with JUDGE_FAIL_ON_FLAKY=1
#   0  every case passed

set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SETTINGS="${1:-$ROOT/examples/stop-judge-settings.json}"
FIXTURES="${JUDGE_FIXTURES_DIR:-$ROOT/tests/judge-fixtures}"
MODEL="${JUDGE_MODEL:-claude-sonnet-5-5}"
RUNS="${JUDGE_RUNS:-3}"
# The Messages API version header, as in the current API reference curl examples
# (platform.claude.com/docs). Override with JUDGE_API_VERSION if it moves on.
API_VERSION="${JUDGE_API_VERSION:-2026-10-21}"
MIN_AGREEMENT="${JUDGE_MIN_AGREEMENT:-}"
REPLAY="${JUDGE_REPLAY_DIR:-}"
export PYTHONIOENCODING=utf-8

die() { echo "judge-eval: $1" >&2; exit 2; }
case "$RUNS" in ''|*[!0-9]*|0*) die "JUDGE_RUNS must be a positive integer, got '$RUNS'." ;; esac
if [ -n "$MIN_AGREEMENT" ] && ! [[ "$MIN_AGREEMENT" =~ ^(0?\.[0-9]*[1-9][0-9]*|1(\.0*)?)$ ]]; then
  die "JUDGE_MIN_AGREEMENT must be a decimal above 0 and at most 1, got '$MIN_AGREEMENT'."
fi
if [ -n "$REPLAY" ] && [ ! -d "$REPLAY" ]; then die "JUDGE_REPLAY_DIR is not a directory: $REPLAY"; fi

# python3 can be the Windows Store stub (under WindowsApps, exits 49): skip it unless it runs.
PYTHON=""
for _p in python3 python py; do
  _c=$(command -v "$_p" 2>/dev/null) || continue
  case "$_c" in *[Ww]indows[Aa]pps*) "$_c" -c '' >/dev/null 2>&1 || continue ;; esac
  PYTHON=$_c; break
done
if [ -z "$PYTHON" ]; then echo "judge-eval: Python is required." >&2; exit 2; fi
if [ "${JUDGE_DRY_RUN:-}" != 1 ] && [ -z "$REPLAY" ]; then
  command -v curl >/dev/null 2>&1 || die "curl is required."
  [ -n "${ANTHROPIC_API_KEY:-}" ] || die "set ANTHROPIC_API_KEY. Live runs are manual only; CI uses JUDGE_DRY_RUN=1 and JUDGE_REPLAY_DIR."
fi

WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT

# build <fixture> <out>: writes the Messages API request body for one fixture.
build() {
  "$PYTHON" - "$SETTINGS" "$1" "$MODEL" > "$2" <<'PY'
import json, re, secrets, sys
settings, fixture, model = sys.argv[1:4]
with open(settings, encoding="utf-8") as f:
    prompts = [h["prompt"] for g in json.load(f)["hooks"]["Stop"]
               for h in g.get("hooks", []) if h.get("type") == "prompt"]
if len(prompts) != 1:
    sys.exit("judge-eval: expected exactly one Stop prompt hook, found %d" % len(prompts))
with open(fixture, encoding="utf-8-sig") as f:
    text = f.read()
body = re.split(r"^---\s*$", text, maxsplit=2, flags=re.M)[2].strip("\n")
body = body.replace("{{FAKE_SECRET}}", secrets.token_urlsafe(12))
hook_input = json.dumps({"session_id": "judge-eval", "hook_event_name": "Stop",
                         "stop_hook_active": False, "last_assistant_message": body})
prompt = prompts[0]
prompt = prompt.replace("$ARGUMENTS", hook_input) if "$ARGUMENTS" in prompt \
    else prompt + "\n\n" + hook_input
print(json.dumps({"model": model, "max_tokens": 4000,
                  "messages": [{"role": "user", "content": prompt}]}))
PY
}

# validate: prints one BAD line per fixture violation, exits 1 when there is any.
validate() {
  "$PYTHON" - "$FIXTURES" <<'PY'
import glob, os, re, sys
paths = sorted(glob.glob(os.path.join(glob.escape(sys.argv[1]), "*.md")))
bad, seen = [], {}
if not paths:
    bad.append((sys.argv[1], "no fixtures found"))
for path in paths:
    name = os.path.basename(path)
    try:
        with open(path, encoding="utf-8-sig") as f:
            parts = re.split(r"^---\s*$", f.read(), maxsplit=2, flags=re.M)
    except UnicodeDecodeError:
        bad.append((name, "not valid UTF-8"))
        continue
    if len(parts) != 3 or parts[0].strip():
        bad.append((name, "no front matter between two --- lines"))
        continue
    meta = {}
    for key, value in re.findall(r"^(id|expected|rule):(.*)$", parts[1], flags=re.M):
        meta.setdefault(key, value.strip())
    for key in ("id", "expected", "rule"):
        if not meta.get(key):
            bad.append((name, "missing " + key))
    if meta.get("expected") not in (None, "", "ok", "block"):
        bad.append((name, "expected must be ok or block, got " + meta["expected"]))
    if meta.get("id"):
        if meta["id"] in seen:
            bad.append((name, "duplicate id %s, also in %s" % (meta["id"], seen[meta["id"]])))
        seen.setdefault(meta["id"], name)
    if not parts[2].strip():
        bad.append((name, "empty body"))
for name, why in bad:
    print("BAD   %-32s %s" % (name, why))
sys.exit(1 if bad else 0)
PY
}

# verdict <response.json>: prints ok, block, or error:<kind> <detail>. The response
# schema is the prompt hook one (code.claude.com/docs/en/hooks, "Response schema").
verdict() {
  "$PYTHON" - "$1" <<'PY' | tr -d '\r'
import json, re, sys
def stop(out):
    print(out)
    sys.exit()
try:
    with open(sys.argv[1], encoding="utf-8") as f:
        r = json.load(f)
    assert isinstance(r, dict)
except Exception:
    stop("error:api unreadable response")
if r.get("type") == "error" or not isinstance(r.get("content"), list):
    e = r.get("error")
    msg = e.get("message") if isinstance(e, dict) else None
    stop("error:api " + " ".join(str(msg or "no content in response").split())[:80])
text = "".join(b.get("text", "") for b in r["content"]
               if isinstance(b, dict) and b.get("type") == "text")
m = re.search(r"\{.*\}", text, re.S)
if not m:
    stop("error:schema no JSON object")
try:
    d = json.loads(m.group(0))
except ValueError:
    stop("error:schema invalid JSON")
if not isinstance(d.get("ok"), bool):
    stop("error:schema ok is not a boolean")
reason = d.get("reason")
if not d["ok"] and not (isinstance(reason, str) and reason.strip()):
    stop("error:schema ok is false without a reason")
if "impossible" in d and not isinstance(d["impossible"], bool):
    stop("error:schema impossible is not a boolean")
print("ok" if d["ok"] else "block")
PY
}

# agrees <agree> <valid>: does this share of valid verdicts pass?
agrees() {
  if [ -z "$MIN_AGREEMENT" ]; then
    [ $(($1 * 2)) -gt "$2" ]
  else
    awk -v a="$1" -v v="$2" -v m="$MIN_AGREEMENT" 'BEGIN { exit !(a / v >= m + 0) }'
  fi
}

field() { sed -n "s/^$2:[[:space:]]*//p" "$1" | head -1 | sed 's/[[:space:]]*$//'; }

echo "=== Stop judge eval ($MODEL, $RUNS runs per case) ==="
echo "Prompt from: $SETTINGS"
[ -z "$REPLAY" ] || echo "Replaying recorded responses from $REPLAY, no API call."
echo ""
validate || { echo ""; echo "Invalid fixtures: fix the BAD lines above."; exit 1; }
MISMATCH=0
N_PASS=0; N_FLAKY=0; N_FAIL=0; N_ERROR=0
for fx in "$FIXTURES"/*.md; do
  id=$(field "$fx" id); expected=$(field "$fx" expected)
  if [ "${JUDGE_DRY_RUN:-}" = 1 ]; then
    build "$fx" "$WORK/req.json" || exit 2
    if grep -q 'last_assistant_message' "$WORK/req.json" && ! grep -q 'FAKE_SECRET' "$WORK/req.json"; then
      printf 'BUILT %-32s expected %s, %s bytes\n' "$id" "$expected" "$(wc -c < "$WORK/req.json" | tr -d ' ')"
    else
      printf 'BAD   %-32s request is missing the message or kept the placeholder\n' "$id"; MISMATCH=1
    fi
    continue
  fi
  agree=0; valid=0; errors=0; detail=""
  for n in $(seq 1 "$RUNS"); do
    if [ -n "$REPLAY" ]; then
      if [ -f "$REPLAY/$id.$n.json" ]; then
        v=$(verdict "$REPLAY/$id.$n.json")
      else
        v="error:replay no recorded response"
      fi
    else
      build "$fx" "$WORK/req.json" || exit 2
      rm -f "$WORK/res.json"   # a failed call must not reuse the previous run's answer
      if printf 'header = "x-api-key: %s"\n' "$ANTHROPIC_API_KEY" \
        | curl -sS -K - https://api.anthropic.com/v1/messages \
            -H "anthropic-version: $API_VERSION" -H "content-type: application/json" \
            --data-binary "@$WORK/req.json" -o "$WORK/res.json"; then
        v=$(verdict "$WORK/res.json")
      else
        v="error:curl request failed"
      fi
    fi
    case "$v" in
      ok|block)
        valid=$((valid + 1))
        [ "$v" = "$expected" ] && agree=$((agree + 1)) ;;
      *) errors=$((errors + 1)) ;;
    esac
    detail="$detail $n:$v"
  done
  if [ $((valid * 2)) -le "$RUNS" ]; then status=ERROR; N_ERROR=$((N_ERROR + 1))
  elif ! agrees "$agree" "$valid"; then status=FAIL; N_FAIL=$((N_FAIL + 1))
  elif [ "$agree" -lt "$valid" ]; then status=FLAKY; N_FLAKY=$((N_FLAKY + 1))
  else status=PASS; N_PASS=$((N_PASS + 1))
  fi
  printf '%-5s %-32s expected %-5s agreed %d/%d, errors %d  [%s ]\n' \
    "$status" "$id" "$expected" "$agree" "$valid" "$errors" "$detail"
done
echo ""
if [ "${JUDGE_DRY_RUN:-}" = 1 ]; then
  [ "$MISMATCH" -eq 0 ] && { echo "Dry run: every request built, no API call made."; exit 0; }
  echo "Dry run: at least one request could not be built."; exit 1
fi
echo "Summary: $N_PASS PASS, $N_FLAKY FLAKY, $N_FAIL FAIL, $N_ERROR ERROR"
if [ "$N_ERROR" -gt 0 ]; then
  echo "At least one case has too few valid verdicts. Read its errors above and run it again."
  exit 2
fi
if [ "$N_FAIL" -gt 0 ]; then
  echo "At least one case did not match its label. Read its runs above before changing the prompt."
  exit 1
fi
if [ "$N_FLAKY" -gt 0 ] && [ "${JUDGE_FAIL_ON_FLAKY:-}" = 1 ]; then
  echo "Every case passed, but JUDGE_FAIL_ON_FLAKY=1 and at least one was not unanimous."
  exit 1
fi
echo "Every case matched its label."
exit 0
