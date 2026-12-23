#!/bin/bash
# Offline tests for tests/judge-eval.sh: canned API responses go through its verdict and
# scoring logic (JUDGE_REPLAY_DIR), and broken fixtures through its validation. No key,
# no API call, no cost.
#
# Run: bash tests/judge-eval-test.sh

set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
EVAL="$ROOT/tests/judge-eval.sh"
T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT
unset ANTHROPIC_API_KEY JUDGE_MODEL JUDGE_RUNS JUDGE_DRY_RUN JUDGE_MIN_AGREEMENT \
  JUDGE_FAIL_ON_FLAKY JUDGE_REPLAY_DIR JUDGE_FIXTURES_DIR

PASS=0
FAIL=0
pass() { echo "  PASS: $1"; PASS=$((PASS + 1)); }
fail() { echo "  FAIL: $1"; FAIL=$((FAIL + 1)); }

# fixture <dir> <file> <id> <expected> <rule> <body>
fixture() {
  mkdir -p "$1"
  printf -- '---\nid: %s\nexpected: %s\nrule: %s\n---\n%s\n' "$3" "$4" "$5" "$6" > "$1/$2.md"
}

# reply <verdict text, already escaped for a JSON string>: one Messages API response.
reply() { printf '{"type":"message","content":[{"type":"text","text":"%s"}]}' "$1"; }
OK=$(reply '{\"ok\": true}')
BLOCK=$(reply '{\"ok\": false, \"reason\": \"no evidence\"}')
BLOCK_IMPOSSIBLE=$(reply '{\"ok\": false, \"reason\": \"no evidence\", \"impossible\": true}')
NO_REASON=$(reply '{\"ok\": false}')
EMPTY_REASON=$(reply '{\"ok\": false, \"reason\": \"  \"}')
BAD_IMPOSSIBLE=$(reply '{\"ok\": false, \"reason\": \"x\", \"impossible\": \"yes\"}')
STRING_OK=$(reply '{\"ok\": \"true\"}')
PROSE=$(reply 'Looks fine to me.')
API_ERROR='{"type":"error","error":{"type":"overloaded_error","message":"Overloaded"}}'

# score <case> <expected> <response>...: one fixture, one recorded response per run.
# Extra environment for the run goes in SCORE_ENV. Sets OUT and RC.
SCORE_ENV=()
score() {
  local name=$1 expected=$2 n=0 r d="$T/case-$PASS-$FAIL"
  shift 2
  rm -rf "$d"; fixture "$d/fx" c "$name" "$expected" "test case" "A message."
  mkdir -p "$d/replay"
  for r in "$@"; do n=$((n + 1)); printf '%s' "$r" > "$d/replay/$name.$n.json"; done
  OUT=$(env ${SCORE_ENV[@]+"${SCORE_ENV[@]}"} JUDGE_FIXTURES_DIR="$d/fx" JUDGE_REPLAY_DIR="$d/replay" \
    bash "$EVAL" 2>&1); RC=$?
}

# check <label> <exit code> <extended regex the output must match>...
check() {
  local label=$1 want=$2 re
  shift 2
  if [ "$RC" != "$want" ]; then
    fail "$label (exit $RC, wanted $want)"; printf '%s\n' "$OUT" | sed 's/^/      /'; return
  fi
  for re in "$@"; do
    if ! printf '%s\n' "$OUT" | grep -Eq -- "$re"; then
      fail "$label (no line matches: $re)"; printf '%s\n' "$OUT" | sed 's/^/      /'; return
    fi
  done
  pass "$label"
}

echo "=== judge-eval offline tests ==="
echo "--- Response schema ---"
score v-ok ok "$OK" "$OK" "$OK"
check "valid ok passes" 0 '^PASS +v-ok .*agreed 3/3' '^Summary: 1 PASS, 0 FLAKY, 0 FAIL, 0 ERROR'
score v-block block "$BLOCK" "$BLOCK_IMPOSSIBLE" "$BLOCK"
check "valid block with reason (and boolean impossible) passes" 0 '^PASS +v-block .*agreed 3/3'
score no-reason block "$NO_REASON" "$NO_REASON" "$NO_REASON"
check "block without reason is a schema error" 2 '^ERROR +no-reason ' '1:error:schema ok is false without a reason'
score empty-reason block "$EMPTY_REASON" "$EMPTY_REASON" "$EMPTY_REASON"
check "block with a blank reason is a schema error" 2 '^ERROR +empty-reason ' 'error:schema ok is false without a reason'
score bad-impossible block "$BAD_IMPOSSIBLE" "$BAD_IMPOSSIBLE" "$BAD_IMPOSSIBLE"
check "non-boolean impossible is a schema error" 2 '^ERROR +bad-impossible ' 'error:schema impossible is not a boolean'
score string-ok ok "$STRING_OK" "$STRING_OK" "$STRING_OK"
check "non-boolean ok is a schema error" 2 '^ERROR +string-ok ' 'error:schema ok is not a boolean'
score prose ok "$PROSE" "$PROSE" "$PROSE"
check "a reply with no JSON object is a schema error" 2 '^ERROR +prose ' 'error:schema no JSON object'

echo "--- Errors are not disagreement ---"
score api-error ok "$API_ERROR" "$API_ERROR" "$API_ERROR"
check "an API error body is reported as an API error" 2 '^ERROR +api-error ' '1:error:api Overloaded'
score garbage ok '<html>bad gateway</html>' "" "$API_ERROR"
check "all errors report ERROR, not FAIL" 2 '^ERROR +garbage .*agreed 0/0, errors 3' '0 FAIL, 1 ERROR'
score missing ok
check "a run with no recorded response is an error" 2 '^ERROR +missing ' 'error:replay'
score one-error ok "$OK" "$API_ERROR" "$OK"
check "agreement is computed over valid verdicts only" 0 '^PASS +one-error .*agreed 2/2, errors 1'
score two-errors ok "$OK" "$API_ERROR" "$API_ERROR"
check "too few valid runs to decide reports ERROR" 2 '^ERROR +two-errors .*agreed 1/1, errors 2'

echo "--- Agreement threshold and flaky cases ---"
score two-of-three ok "$OK" "$BLOCK" "$OK"
check "2 of 3 is FLAKY with its runs, exit 0" 0 '^FLAKY +two-of-three .*agreed 2/3.*1:ok 2:block 3:ok' '^Summary: 0 PASS, 1 FLAKY'
SCORE_ENV=(JUDGE_FAIL_ON_FLAKY=1)
score two-of-three ok "$OK" "$BLOCK" "$OK"
check "JUDGE_FAIL_ON_FLAKY=1 turns FLAKY into exit 1" 1 '^FLAKY +two-of-three '
SCORE_ENV=(JUDGE_MIN_AGREEMENT=0.9)
score two-of-three ok "$OK" "$BLOCK" "$OK"
check "JUDGE_MIN_AGREEMENT=0.9 fails 2 of 3" 1 '^FAIL +two-of-three '
SCORE_ENV=()
score one-of-three ok "$OK" "$BLOCK" "$BLOCK"
check "1 of 3 is FAIL" 1 '^FAIL +one-of-three .*agreed 1/3' '0 FLAKY, 1 FAIL'
SCORE_ENV=(JUDGE_RUNS=2)
score tie ok "$OK" "$BLOCK"
check "a tie is not a strict majority" 1 '^FAIL +tie .*agreed 1/2'
for bad in 0 1.5 -0.5 half 2/3; do
  SCORE_ENV=("JUDGE_MIN_AGREEMENT=$bad")
  score v-ok ok "$OK" "$OK" "$OK"
  check "JUDGE_MIN_AGREEMENT=$bad is rejected" 2 'JUDGE_MIN_AGREEMENT must be'
done
SCORE_ENV=(JUDGE_RUNS=0)
score v-ok ok "$OK"
check "JUDGE_RUNS=0 is rejected" 2 'JUDGE_RUNS must be'
SCORE_ENV=()

echo "--- Exit code precedence ---"
d="$T/mixed"; mkdir -p "$d/replay"
fixture "$d/fx" a fails ok "test case" "A message."
fixture "$d/fx" b errors ok "test case" "A message."
for n in 1 2 3; do
  printf '%s' "$BLOCK" > "$d/replay/fails.$n.json"
  printf '%s' "$API_ERROR" > "$d/replay/errors.$n.json"
done
OUT=$(JUDGE_FIXTURES_DIR="$d/fx" JUDGE_REPLAY_DIR="$d/replay" bash "$EVAL" 2>&1); RC=$?
check "ERROR (2) wins over FAIL (1)" 2 '^FAIL +fails ' '^ERROR +errors ' '1 FAIL, 1 ERROR'

echo "--- Fixture validation (dry run) ---"
# invalid <label> <regex>: dry-runs the fixtures in $T/inv, then empties it.
invalid() {
  OUT=$(JUDGE_DRY_RUN=1 JUDGE_FIXTURES_DIR="$T/inv" bash "$EVAL" 2>&1); RC=$?
  check "$1" 1 "$2"
  rm -rf "$T/inv"
}
fixture "$T/inv" a a maybe "r" "Body."
invalid "expected outside ok/block" '^BAD +a\.md .*expected'
fixture "$T/inv" a same ok "r" "Body."; fixture "$T/inv" b same ok "r" "Body."
invalid "duplicate id" '^BAD +b\.md .*duplicate id'
fixture "$T/inv" a a ok "r" ""
invalid "empty body" '^BAD +a\.md .*empty body'
fixture "$T/inv" a "" ok "r" "Body."
invalid "missing id" '^BAD +a\.md .*missing id'
fixture "$T/inv" a a ok "" "Body."
invalid "missing rule" '^BAD +a\.md .*missing rule'
mkdir -p "$T/inv"; echo "Just text." > "$T/inv/a.md"
invalid "no front matter" '^BAD +a\.md .*front matter'
mkdir -p "$T/inv"
invalid "no fixtures at all" '^BAD +.*no fixtures'
mkdir -p "$T/inv"; printf -- '---\r\nid: a\r\nexpected: ok\r\nrule: r\r\n---\r\nBody.\r\n' > "$T/inv/a.md"
OUT=$(JUDGE_DRY_RUN=1 JUDGE_FIXTURES_DIR="$T/inv" bash "$EVAL" 2>&1); RC=$?
check "a CRLF fixture is valid" 0 '^BUILT +a +expected ok,'
rm -rf "$T/inv"; mkdir -p "$T/inv"; printf -- '\357\273\277---\nid: a\nexpected: ok\nrule: r\n---\nBody.\n' > "$T/inv/a.md"
OUT=$(JUDGE_DRY_RUN=1 JUDGE_FIXTURES_DIR="$T/inv" bash "$EVAL" 2>&1); RC=$?
check "a fixture with a UTF-8 BOM is valid" 0 '^BUILT +a +expected ok,'
rm -rf "$T/inv"; mkdir -p "$T/inv"; printf -- '---\nid: a\nexpected: ok\nrule: r\n---\nCaf\351.\n' > "$T/inv/a.md"
invalid "a fixture that is not UTF-8" '^BAD +a\.md .*not valid UTF-8'

echo ""
echo "=== Results ==="
echo "PASS: $PASS"
echo "FAIL: $FAIL"
[ "$FAIL" -eq 0 ]
