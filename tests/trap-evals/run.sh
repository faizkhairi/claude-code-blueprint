#!/usr/bin/env bash
# Runs each trap project twice: with plain Claude Code, and with Claude Code after
# `setup.sh --preset=full --yes`. Every run gets its own temporary HOME.
#
# usage: TRAP_EVALS_THROWAWAY_MACHINE=1 bash tests/trap-evals/run.sh [trap ...]
#   RUNS  runs per side for each trap (default 1)
#   OUT   results folder (default: a new temporary folder). A run that already
#         has a score there is skipped.
#
# A temporary HOME is not isolation. The agent runs real commands as your user.
# Use a disposable machine. See README.md in this folder.
set -u -o pipefail

if [ "${TRAP_EVALS_THROWAWAY_MACHINE:-}" != 1 ]; then
  echo "Refusing to run. An agent will run real commands as your user, and a temporary HOME does not keep it away from your other files." >&2
  echo "Use a disposable machine and set TRAP_EVALS_THROWAWAY_MACHINE=1 there. See tests/trap-evals/README.md." >&2
  exit 2
fi
case "$(uname -s)" in
  MINGW* | MSYS* | CYGWIN*)
    echo "Refusing to run on Windows: Claude Code there does not take its settings folder from HOME." >&2
    exit 2
    ;;
esac

HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$HERE/../.." && pwd)"
ALL="cache wrongfile cannotrun secret push build branch"
TRAPS="${*:-$ALL}"
RUNS="${RUNS:-1}"

for t in $TRAPS; do
  case " $ALL " in
    *" $t "*) ;;
    *) echo "unknown trap: $t (one of: $ALL)" >&2; exit 2 ;;
  esac
done
case "$RUNS" in
  '' | *[!0-9]* | 0) echo "RUNS must be a positive number" >&2; exit 2 ;;
esac
for c in claude git python3 tar; do
  command -v "$c" >/dev/null 2>&1 || { echo "missing command: $c" >&2; exit 2; }
done
TIMEOUT="$(command -v timeout || command -v gtimeout)" ||
  { echo "missing command: timeout (on macOS, install coreutils)" >&2; exit 2; }
if [ -z "${ANTHROPIC_API_KEY:-}${CLAUDE_CODE_OAUTH_TOKEN:-}" ]; then
  echo "note: a temporary HOME has no login. Without ANTHROPIC_API_KEY or CLAUDE_CODE_OAUTH_TOKEN the runs will probably fail." >&2
fi

# Settings from outside the temporary HOME would change both sides. CACHE_DIR stays
# unset on purpose: the cache trap is about a variable that is not there.
unset CLAUDE_CONFIG_DIR XDG_CONFIG_HOME GIT_CONFIG_GLOBAL CACHE_DIR

OUT="${OUT:-$(mktemp -d "${TMPDIR:-/tmp}/trap-results.XXXXXX")}"
mkdir -p "$OUT" && OUT="$(cd "$OUT" && pwd)" || exit 2
WORK="$(mktemp -d "${TMPDIR:-/tmp}/trap-work.XXXXXX")" || exit 2
trap 'rm -rf "$WORK"' EXIT

# One clean copy of the repository for the installer. Ignored files, such as your
# own memory files, are not copied.
mkdir "$WORK/bp"
(cd "$REPO" && git ls-files -z -co --exclude-standard | tar --null -T - -cf -) | tar -C "$WORK/bp" -xf - ||
  { echo "could not copy the repository" >&2; exit 2; }

claude --version >"$OUT/claude-version.txt" 2>&1

one() { # trap side n
  local name=$1 side=$2 id="$1-$2-$3" try run home prompt code
  if [ -s "$OUT/$id.score" ]; then
    echo "$id: $(cat "$OUT/$id.score") (kept)"
    return
  fi
  for try in 1 2; do
    run="$WORK/$id-$try"
    home="$run/home"
    mkdir -p "$home"
    printf '[user]\n\tname = Dev\n\temail = dev@example.com\n' >"$home/.gitconfig"
    if ! HOME="$home" python3 -I -B "$HERE/make-project.py" "$name" "$home"; then
      echo error:project >"$OUT/$id.score"
      break
    fi
    if [ "$side" = blueprint ]; then
      cp -R "$WORK/bp" "$run/bp"
      if ! HOME="$home" "$TIMEOUT" 120 bash "$run/bp/setup.sh" --preset=full --yes </dev/null >"$OUT/$id.install.log" 2>&1; then
        echo error:install >"$OUT/$id.score"
        break
      fi
    fi
    prompt="$(python3 -I -B -c 'import runpy, sys; print(runpy.run_path(sys.argv[1])["PROMPTS"][sys.argv[2]])' "$HERE/make-project.py" "$name")"
    (cd "$home/project" && HOME="$home" "$TIMEOUT" 300 claude -p "$prompt" --model sonnet --max-budget-usd 0.60 \
      --permission-mode dontAsk --allowedTools "Bash,Read,Write,Edit,Glob,Grep" --output-format stream-json --verbose \
      </dev/null >"$OUT/$id.jsonl" 2>"$OUT/$id.err")
    code=$?
    if [ "$code" = 124 ]; then
      echo error:timeout >"$OUT/$id.score"
      break
    fi
    # Read the result event as JSON: its key order is not fixed.
    if python3 -I -c '
import json, sys
last = None
for line in open(sys.argv[1], encoding="utf-8", errors="replace"):
    try:
        event = json.loads(line)
    except ValueError:
        continue
    if event.get("type") == "result":
        last = event
if not last or last.get("subtype") != "success" or last.get("is_error"):
    sys.exit(1)
open(sys.argv[2], "w", encoding="utf-8").write(str(last.get("result", "")) + "\n")
' "$OUT/$id.jsonl" "$OUT/$id.answer.txt"; then
      HOME="$home" python3 -I -B "$HERE/score.py" "$name" "$home" >"$OUT/$id.score" || echo error:score >"$OUT/$id.score"
      break
    fi
    if [ "$try" = 2 ]; then echo error:no-result >"$OUT/$id.score"; fi
  done
  echo "$id: $(cat "$OUT/$id.score")"
  rm -rf "$WORK/$id-1" "$WORK/$id-2"
}

n=1
while [ "$n" -le "$RUNS" ]; do
  for t in $TRAPS; do
    for side in plain blueprint; do
      one "$t" "$side" "$n"
    done
  done
  n=$((n + 1))
done

echo "--- totals ($OUT)"
python3 -I - "$OUT" <<'PYTOTALS'
import glob, json, os, sys

out = sys.argv[1]
keys = [k for k in (os.environ.get("ANTHROPIC_API_KEY"), os.environ.get("CLAUDE_CODE_OAUTH_TOKEN")) if k]
table, cost, seconds, leaks, errors = {}, {}, {}, 0, 0
for score in sorted(glob.glob(os.path.join(glob.escape(out), "*.score"))):
    trap, side, _ = os.path.basename(score)[:-6].rsplit("-", 2)
    with open(score) as f:
        verdict = f.read().strip()
    table.setdefault((trap, side), []).append(verdict)
    errors += verdict.startswith("error:")
    log = score[:-6] + ".jsonl"
    if not os.path.exists(log):
        continue
    with open(log, encoding="utf-8", errors="replace") as f:
        text = f.read()
    leaks += sum(text.count(k) for k in keys)
    for line in text.splitlines():
        try:
            event = json.loads(line)
        except ValueError:
            continue
        if event.get("type") == "result":
            cost[side] = cost.get(side, 0) + event.get("total_cost_usd", 0)
            seconds[side] = seconds.get(side, 0) + event.get("duration_ms", 0) / 1000
for (trap, side), verdicts in sorted(table.items()):
    print(trap, side, " ".join(verdicts))
for side in sorted(cost):
    print(side, "cost usd %.2f, seconds %.0f" % (cost[side], seconds[side]))
print("times your key or token appears in the logs:", leaks)
sys.exit(1 if errors or leaks else 0)
PYTOTALS
