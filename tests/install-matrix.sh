#!/usr/bin/env bash
#
# install-matrix.sh: exercise setup.sh across every preset and entry scenario,
# asserting it never crashes and never wires a hook it did not install.
#
# Each case runs the installer with an isolated HOME (a throwaway temp dir), so the
# real ~/.claude is never touched. setup.sh derives CLAUDE_DIR from $HOME, so an
# overridden HOME fully sandboxes the run.
#
# We assert on OUTPUT, not just exit codes: a run can exit 0 while printing a shell
# error to stderr or writing a settings.json that references a missing script. The
# banned-string and wiring checks below catch exactly the bugs this harness exists to
# prevent (the set -e / non-TTY / schema-drift / preset-mismatch class).
#
# Usage: bash tests/install-matrix.sh
# Exit:  0 if every case passes, 1 otherwise.
#
# Known gap: the fully-interactive TTY path (a human answering the prompts) is not
# exercised: piped/redirected stdin auto-confirms via the non-TTY guard. Testing the
# interactive path would need expect/pexpect, which is out of scope for a portable CI
# matrix; the interactive read is also the simplest, lowest-regression-risk path.

set -uo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SETUP="${REPO_ROOT}/setup.sh"
TEMPLATE="${REPO_ROOT}/examples/settings-template.json"
PRESETS=(minimal standard core full)

PASS=0
FAIL=0
FAILED_CASES=()

# Strings that must never appear on stderr (each is a symptom of a fixed bug).
BANNED_PATTERNS='integer expression|AttributeError|Traceback|No such file or directory|command not found|unbound variable'

# python3 can be the Windows Store stub (under WindowsApps, exits 49) or a Python 2:
# take the first candidate that runs and reports version 3.
PY=""
for _p in python3 python py; do
  _c=$(command -v "$_p" 2>/dev/null) || continue
  "$_c" -I -c 'import sys; sys.exit(0 if sys.version_info[0] == 3 else 1)' >/dev/null 2>&1 || continue
  PY=$_c; break
done

new_home() {
  # Print a fresh empty temp dir to use as HOME.
  mktemp -d "${TMPDIR:-/tmp}/ccb-test.XXXXXX"
}

# tree_sum <dir>: one "checksum size path" line per file and one "dir path" line per
# directory under <dir>, sorted, or "absent" when <dir> does not exist. Directories
# are listed so that an empty folder created by a read-only run is caught too. cksum is
# POSIX, so this works on Linux, macOS
# and Git Bash alike. md5sum and `xargs -r` are GNU tools; where either is missing,
# a pipeline built on them hashes nothing and a before/after comparison passes vacuously.
tree_sum() {
  [ -d "$1" ] || { echo "absent"; return 0; }
  ( cd "$1" && find . \( -type f -o -type d \) | LC_ALL=C sort | while IFS= read -r f; do
      if [ -d "$f" ]; then printf 'dir %s\n' "$f"; else printf '%s %s\n' "$(cksum < "$f")" "$f"; fi
    done )
}

# run_setup <home> <out_file> <err_file> [setup args...]: run setup.sh sandboxed in
# <home> with stdin from /dev/null, stdout and stderr to the files. Sets RUN_CODE.
run_setup() {
  local home="$1" out="$2" err="$3"; shift 3
  HOME="$home" bash "$SETUP" "$@" </dev/null >"$out" 2>"$err"; RUN_CODE=$?
}

# assert_unchanged <label> <before> <after>: fail when a read-only run changed a file.
assert_unchanged() {
  if [ -z "$2" ] || [ -z "$3" ]; then
    echo "  [FAIL] $1: the sandbox HOME listing is empty, so nothing was compared"
    return 1
  fi
  if [ "$2" != "$3" ]; then
    echo "  [FAIL] $1: files under the sandbox HOME changed"
    return 1
  fi
  return 0
}

# assert_out <label> <file> <ERE>: fail unless <file> has a line matching <ERE>.
assert_out() {
  if ! grep -qE -- "$3" "$2"; then
    echo "  [FAIL] $1: expected output matching /$3/"
    sed 's/^/        | /' "$2" | tail -12
    return 1
  fi
  return 0
}

# assert_no_out <label> <file> <ERE>: fail when <file> has a line matching <ERE>.
assert_no_out() {
  if grep -qE -- "$3" "$2"; then
    echo "  [FAIL] $1: unexpected output matching /$3/:"
    grep -E -- "$3" "$2" | sed 's/^/        | /' | head -6
    return 1
  fi
  return 0
}

# assert_no_cr <label> <file>: fail when <file> holds a carriage return. Counted with
# tr, because grep under Git Bash treats CRLF as a line end and never matches the CR.
assert_no_cr() {
  local n
  n=$(tr -cd '\r' < "$2" | wc -c | tr -d ' ')
  if [ "$n" != "0" ]; then
    echo "  [FAIL] $1: output holds $n carriage return(s)"
    return 1
  fi
  return 0
}

# assert_exit <label> <expected> <actual>
assert_exit() {
  if [ "$3" -ne "$2" ]; then
    echo "  [FAIL] $1: exit $3 (expected $2)"
    return 1
  fi
  return 0
}

# assert_stderr_clean <label> <err_file>: a read-only mode prints nothing on stderr.
assert_stderr_clean() {
  if [ -s "$2" ]; then
    echo "  [FAIL] $1: stderr not empty:"
    sed 's/^/        | /' "$2" | head -6
    return 1
  fi
  return 0
}

# assert_clean_run <label> <home> <stderr_file> <exit_code>
# Checks exit code 0 and no banned string on stderr.
assert_clean_run() {
  local label="$1" home="$2" errfile="$3" code="$4"
  local ok=1
  if [ "$code" -ne 0 ]; then
    echo "  [FAIL] $label: exit $code (expected 0)"
    sed 's/^/        | /' "$errfile" | tail -8
    ok=0
  elif grep -qiE "$BANNED_PATTERNS" "$errfile"; then
    echo "  [FAIL] $label: banned error string on stderr:"
    grep -iE "$BANNED_PATTERNS" "$errfile" | sed 's/^/        | /' | head -4
    ok=0
  fi
  return $((1 - ok))
}

# assert_settings_wiring <label> <home>
# If a settings.json exists, it must be valid JSON and every hook/statusLine command
# that points under <home>/.claude/hooks/ must reference a file that actually exists.
assert_settings_wiring() {
  local label="$1" home="$2"
  local settings="${home}/.claude/settings.json"
  [ -f "$settings" ] || return 0          # minimal-with-no-settings is checked separately
  [ -n "$PY" ] || return 0                # cannot introspect without python; skip quietly
  "$PY" - "$settings" "${home}/.claude/hooks" << 'PYCHK'
import json, os, re, sys
settings, hooks_dir = sys.argv[1], sys.argv[2]
try:
    with open(settings) as f:
        d = json.load(f)
except Exception as e:
    print("INVALID_JSON: %s" % e); sys.exit(2)
ref = re.compile(r'/hooks/([^"\'\s]+\.sh)')
missing = []
def check(cmd):
    if not cmd: return
    m = ref.search(cmd)
    if m and not os.path.isfile(os.path.join(hooks_dir, m.group(1))):
        missing.append(m.group(1))
wired = set()
def collect(cmd):
    if not cmd: return
    m = ref.search(cmd)
    if m: wired.add(m.group(1))
for ev, blocks in (d.get("hooks") or {}).items():
    if isinstance(blocks, list):
        for b in blocks:
            for h in (b.get("hooks") or []):
                check(h.get("command")); collect(h.get("command"))
sl = d.get("statusLine")
if isinstance(sl, dict):
    check(sl.get("command")); collect(sl.get("command"))
if missing:
    print("WIRED_BUT_MISSING: %s" % ",".join(sorted(set(missing)))); sys.exit(3)
# Over-wiring guard: every wired hook script must be one this install actually placed.
installed = {f for f in os.listdir(hooks_dir) if f.endswith(".sh")} if os.path.isdir(hooks_dir) else set()
over = wired - installed
if over:
    print("OVER_WIRED (referenced but not installed): %s" % ",".join(sorted(over))); sys.exit(4)
sys.exit(0)
PYCHK
  local rc=$?
  if [ "$rc" -ne 0 ]; then
    echo "  [FAIL] $label: settings.json wiring check failed (rc=$rc)"
    return 1
  fi
  return 0
}

record() {
  # record <label> <0|1 ok>
  if [ "$2" -eq 0 ]; then
    PASS=$((PASS + 1)); echo "  [PASS] $1"
  else
    FAIL=$((FAIL + 1)); FAILED_CASES+=("$1")
  fi
}

echo "== install-matrix: setup.sh across presets x scenarios =="
echo "   repo: $REPO_ROOT"
echo ""

# --- Static template check: no bare quoted-tilde hook commands (the exit-127 regression) ---
echo "-- template integrity --"
if grep -q 'bash \\"~/' "$TEMPLATE" 2>/dev/null || grep -q 'bash "~/' "$TEMPLATE" 2>/dev/null; then
  echo "  [FAIL] settings-template.json contains a quoted-tilde hook command (use \$HOME)"
  FAIL=$((FAIL + 1)); FAILED_CASES+=("template: quoted-tilde")
else
  echo "  [PASS] no quoted-tilde hook commands in template"
  PASS=$((PASS + 1))
fi
echo ""

for preset in "${PRESETS[@]}"; do
  echo "-- preset: $preset --"

  # 1) Fresh install with --yes
  H="$(new_home)"; ERR="$(mktemp)"
  HOME="$H" bash "$SETUP" --preset="$preset" --yes >/dev/null 2>"$ERR"; code=$?
  ok=0; assert_clean_run "$preset/fresh --yes" "$H" "$ERR" "$code" || ok=1
  assert_settings_wiring "$preset/fresh --yes (wiring)" "$H" || ok=1
  record "$preset: fresh install (--yes)" "$ok"
  rm -rf "$H" "$ERR"

  # 2) Re-run idempotency: install twice into the same HOME
  H="$(new_home)"; ERR1="$(mktemp)"; ERR2="$(mktemp)"
  HOME="$H" bash "$SETUP" --preset="$preset" --yes >/dev/null 2>"$ERR1"; c1=$?
  HOME="$H" bash "$SETUP" --preset="$preset" --yes >/dev/null 2>"$ERR2"; c2=$?
  ok=0
  assert_clean_run "$preset/rerun (1st)" "$H" "$ERR1" "$c1" || ok=1
  assert_clean_run "$preset/rerun (2nd)" "$H" "$ERR2" "$c2" || ok=1
  assert_settings_wiring "$preset/rerun (wiring)" "$H" || ok=1
  record "$preset: re-run (idempotency)" "$ok"
  rm -rf "$H" "$ERR1" "$ERR2"

  # 3) Non-TTY install via redirected stdin (no --yes): must not EOF-abort
  H="$(new_home)"; ERR="$(mktemp)"
  HOME="$H" bash "$SETUP" --preset="$preset" </dev/null >/dev/null 2>"$ERR"; code=$?
  ok=0; assert_clean_run "$preset/non-TTY < /dev/null" "$H" "$ERR" "$code" || ok=1
  assert_settings_wiring "$preset/non-TTY (wiring)" "$H" || ok=1
  record "$preset: non-TTY (--preset, no --yes, < /dev/null)" "$ok"
  rm -rf "$H" "$ERR"

  # 4) Dry-run over a pre-existing ~/.claude with no settings.json: must preview,
  #    say it would create settings.json, and change nothing.
  H="$(new_home)"; ERR="$(mktemp)"; OUT="$(mktemp)"
  mkdir -p "$H/.claude/hooks" "$H/.claude/agents" "$H/.claude/skills" "$H/.claude/rules"
  echo "sentinel" > "$H/.claude/sentinel.txt"
  before="$(tree_sum "$H")"
  HOME="$H" bash "$SETUP" --preset="$preset" --dry-run --yes >"$OUT" 2>"$ERR"; code=$?
  after="$(tree_sum "$H")"
  ok=0
  assert_clean_run "$preset/dry-run (existing ~/.claude)" "$H" "$ERR" "$code" || ok=1
  assert_stderr_clean "$preset/dry-run (existing ~/.claude)" "$ERR" || ok=1
  assert_unchanged "$preset/dry-run (existing ~/.claude)" "$before" "$after" || ok=1
  assert_out "$preset/dry-run (existing ~/.claude)" "$OUT" 'Would create settings\.json' || ok=1
  record "$preset: dry-run over existing ~/.claude (no changes)" "$ok"
  rm -rf "$H" "$ERR" "$OUT"

  # 4b) --doctor right after a fresh install: healthy, read-only, exit 0. gitleaks is
  #    optional (WARN when absent, never FAIL), so a runner without it still passes.
  H="$(new_home)"; ERR="$(mktemp)"; OUT="$(mktemp)"
  HOME="$H" bash "$SETUP" --preset="$preset" --yes >/dev/null 2>&1
  before="$(tree_sum "$H")"
  run_setup "$H" "$OUT" "$ERR" --doctor
  after="$(tree_sum "$H")"
  ok=0
  assert_exit "$preset/doctor (healthy)" 0 "$RUN_CODE" || ok=1
  assert_stderr_clean "$preset/doctor (healthy)" "$ERR" || ok=1
  assert_unchanged "$preset/doctor (healthy)" "$before" "$after" || ok=1
  assert_no_out "$preset/doctor (healthy)" "$OUT" '\[FAIL\]' || ok=1
  assert_out "$preset/doctor (healthy)" "$OUT" 'gitleaks' || ok=1
  assert_no_cr "$preset/doctor (healthy)" "$OUT" || ok=1
  record "$preset: --doctor after a fresh install (exit 0, read-only)" "$ok"
  rm -rf "$H" "$ERR" "$OUT"
done

# 5) Cross-preset upgrade: install minimal, then re-run as standard into the same HOME.
#    This is the highest-risk merge path; PYMERGE must ADD the new hooks without
#    duplicating, and the result must still wire only installed scripts.
echo ""
echo "-- cross-preset upgrade (minimal -> standard) --"
H="$(new_home)"; ERR1="$(mktemp)"; ERR2="$(mktemp)"
HOME="$H" bash "$SETUP" --preset=minimal --yes >/dev/null 2>"$ERR1"; c1=$?
HOME="$H" bash "$SETUP" --preset=standard --yes >/dev/null 2>"$ERR2"; c2=$?
ok=0
assert_clean_run "upgrade (minimal install)" "$H" "$ERR1" "$c1" || ok=1
assert_clean_run "upgrade (standard re-run)" "$H" "$ERR2" "$c2" || ok=1
assert_settings_wiring "upgrade (wiring)" "$H" || ok=1
record "cross-preset upgrade (minimal -> standard)" "$ok"
rm -rf "$H" "$ERR1" "$ERR2"

# 6) Piped menu choice (no --preset): "3" selects core via the menu, then must finish
echo ""
echo "-- piped menu choice --"
H="$(new_home)"; ERR="$(mktemp)"
echo "3" | HOME="$H" bash "$SETUP" >/dev/null 2>"$ERR"; code=$?
ok=0; assert_clean_run "piped 'echo 3 | setup.sh'" "$H" "$ERR" "$code" || ok=1
assert_settings_wiring "piped menu (wiring)" "$H" || ok=1
record "piped menu choice (echo 3 | setup.sh)" "$ok"
rm -rf "$H" "$ERR"

# 7) --doctor edge cases. Every run must be read-only (the sandbox HOME is unchanged)
#    and keep stderr clean; the report goes to stdout.
echo ""
echo "-- --doctor --"

# 7a) Fresh HOME with no ~/.claude: "not installed", exit 0, and it creates nothing.
H="$(new_home)"; ERR="$(mktemp)"; OUT="$(mktemp)"
before="$(tree_sum "$H")"
run_setup "$H" "$OUT" "$ERR" --doctor
after="$(tree_sum "$H")"
ok=0
assert_exit "doctor (fresh HOME)" 0 "$RUN_CODE" || ok=1
assert_stderr_clean "doctor (fresh HOME)" "$ERR" || ok=1
assert_unchanged "doctor (fresh HOME)" "$before" "$after" || ok=1
assert_out "doctor (fresh HOME)" "$OUT" 'not installed' || ok=1
record "doctor: fresh HOME reports not installed (exit 0)" "$ok"
rm -rf "$H" "$ERR" "$OUT"

# doctor_fail_case <label> <preset> <expected ERE on a [FAIL] line> <breakage command> [nohome]
# Installs <preset>, breaks it with <breakage command> (run with $H set), then asserts
# doctor exits 1 with a matching [FAIL] line and changes nothing. With "nohome", its
# [FAIL] lines must not print the sandbox HOME path (bash -n and Python put the file's full
# path in their messages; the doctor strips it).
doctor_fail_case() {
  local label="$1" preset="$2" expect="$3" breakage="$4" nohome="${5:-}"
  H="$(new_home)"; ERR="$(mktemp)"; OUT="$(mktemp)"
  HOME="$H" bash "$SETUP" --preset="$preset" --yes >/dev/null 2>&1
  eval "$breakage"
  before="$(tree_sum "$H")"
  run_setup "$H" "$OUT" "$ERR" --doctor
  after="$(tree_sum "$H")"
  ok=0
  assert_exit "doctor ($label)" 1 "$RUN_CODE" || ok=1
  assert_stderr_clean "doctor ($label)" "$ERR" || ok=1
  assert_unchanged "doctor ($label)" "$before" "$after" || ok=1
  assert_out "doctor ($label)" "$OUT" "\\[FAIL\\].*$expect" || ok=1
  if [ "$nohome" = nohome ] && grep -E '\[FAIL\]' "$OUT" | grep -qF -- "$H"; then
    echo "  [FAIL] doctor ($label): a [FAIL] line prints the sandbox HOME path"; ok=1
  fi
  record "doctor: $label (FAIL, exit 1)" "$ok"
  rm -rf "$H" "$ERR" "$OUT"
}

# shellcheck disable=SC2016 # the breakage commands are eval'd later, with $H set then
{
  doctor_fail_case "invalid settings.json" minimal 'settings\.json' \
    'printf "{ not json\n" > "$H/.claude/settings.json"'
  doctor_fail_case "wired hook script missing" standard 'cost-tracker\.sh' \
    'rm -f "$H/.claude/hooks/cost-tracker.sh"'
  doctor_fail_case "hook fails bash -n" minimal 'protect-config\.sh' \
    'printf "\nif then\n" >> "$H/.claude/hooks/protect-config.sh"' nohome
  doctor_fail_case "unreplaced placeholder" minimal 'placeholder' \
    'printf "\n# {USER_NAME}\n" >> "$H/.claude/hooks/notify-file-changed.sh"'
  doctor_fail_case "python hook does not compile" full 'check-no-dash-file\.py' \
    'printf "\ndef (:\n" >> "$H/.claude/hooks/check-no-dash-file.py"' nohome
  doctor_fail_case "hooks of the wrong shape" minimal 'not a list' \
    'printf "{\"hooks\": {\"Stop\": [{\"hooks\": 5}]}}\n" > "$H/.claude/settings.json"'
}

# 7b) --doctor is its own mode: combined with --preset or --dry-run it refuses (exit 1)
#     before it reads or writes anything.
H="$(new_home)"; ERR="$(mktemp)"; OUT="$(mktemp)"
before="$(tree_sum "$H")"
run_setup "$H" "$OUT" "$ERR" --doctor --preset=minimal
c1=$RUN_CODE
run_setup "$H" "$OUT" "$ERR" --doctor --dry-run
c2=$RUN_CODE
after="$(tree_sum "$H")"
ok=0
assert_exit "doctor (with --preset)" 1 "$c1" || ok=1
assert_exit "doctor (with --dry-run)" 1 "$c2" || ok=1
assert_unchanged "doctor (combined options)" "$before" "$after" || ok=1
assert_out "doctor (combined options)" "$ERR" 'takes no --preset or --dry-run' || ok=1
record "doctor: refuses --preset and --dry-run (exit 1)" "$ok"
rm -rf "$H" "$ERR" "$OUT"

# 7b2) A guard wired in settings.json while the blueprint-guards plugin is enabled runs twice
#      (plugin hooks run alongside settings hooks): the doctor WARNs and names the hook, exit 0,
#      read-only. Controls: the plugin disabled (false) and the plugin alone, with no guard in
#      settings.json, give no such WARN; the plugin alone gives the INFO line instead.
# plugin_case <label> <enabledPlugins value> <keep hooks: yes|no> <expected: warn|nowarn|info>
plugin_case() {
  local label="$1" value="$2" keep="$3" want="$4"
  H="$(new_home)"; ERR="$(mktemp)"; OUT="$(mktemp)"
  HOME="$H" bash "$SETUP" --preset=minimal --yes >/dev/null 2>&1
  "$PY" - "$H/.claude/settings.json" "$value" "$keep" << 'PYPLUGIN'
import json, sys
p, value, keep = sys.argv[1], sys.argv[2], sys.argv[3]
with open(p, encoding="utf-8") as f:
    d = json.load(f)
d["enabledPlugins"] = {"blueprint-guards@claude-code-blueprint": value == "true"}
if keep != "yes":
    d["hooks"] = {}
with open(p, "w", encoding="utf-8", newline="\n") as f:
    json.dump(d, f, indent=2)
PYPLUGIN
  before="$(tree_sum "$H")"
  run_setup "$H" "$OUT" "$ERR" --doctor
  after="$(tree_sum "$H")"
  ok=0
  assert_exit "doctor ($label)" 0 "$RUN_CODE" || ok=1
  assert_stderr_clean "doctor ($label)" "$ERR" || ok=1
  assert_unchanged "doctor ($label)" "$before" "$after" || ok=1
  if [ "$want" = warn ]; then
    assert_out "doctor ($label)" "$OUT" '\[WARN\].*blueprint-guards.*protect-config\.sh' || ok=1
  else
    assert_no_out "doctor ($label)" "$OUT" '\[WARN\].*blueprint-guards' || ok=1
  fi
  if [ "$want" = info ]; then
    assert_out "doctor ($label)" "$OUT" '\[INFO\].*blueprint-guards plugin enabled; settings\.json wires none of its guards' || ok=1
  fi
  record "doctor: $label" "$ok"
  rm -rf "$H" "$ERR" "$OUT"
}
plugin_case "guard in settings.json and the plugin enabled WARNs (double install)" true yes warn
plugin_case "guard in settings.json and the plugin disabled: no plugin WARN" false yes nowarn
plugin_case "plugin enabled, no guard in settings.json: INFO, no plugin WARN" true no info

# 7b3) A skill in ~/.claude/skills while the faizkhairi-claude-code-blueprint plugin is enabled is listed twice: the
#      doctor WARNs and names it, exit 0, read-only. Controls: plugin disabled, and plugin alone.
# skills_plugin_case <label> <enabledPlugins value> <skill installed: yes|no> <expected: warn|nowarn> [plugin name]
skills_plugin_case() {
  local label="$1" value="$2" installed="$3" want="$4" name="${5:-faizkhairi-claude-code-blueprint}"
  H="$(new_home)"; ERR="$(mktemp)"; OUT="$(mktemp)"
  HOME="$H" bash "$SETUP" --preset=minimal --yes >/dev/null 2>&1
  if [ "$installed" = yes ]; then
    mkdir -p "$H/.claude/skills/elicit-requirements"
    cp "$(dirname "$SETUP")/skills/elicit-requirements/SKILL.md" "$H/.claude/skills/elicit-requirements/SKILL.md"
  fi
  "$PY" - "$H/.claude/settings.json" "$value" "$name" << 'PYSKILLS'
import json, sys
p, value, name = sys.argv[1:4]
with open(p, encoding="utf-8") as f:
    d = json.load(f)
d["enabledPlugins"] = {name + "@claude-code-blueprint": value == "true"}
with open(p, "w", encoding="utf-8", newline="\n") as f:
    json.dump(d, f, indent=2)
PYSKILLS
  before="$(tree_sum "$H")"
  run_setup "$H" "$OUT" "$ERR" --doctor
  after="$(tree_sum "$H")"
  ok=0
  assert_exit "doctor ($label)" 0 "$RUN_CODE" || ok=1
  assert_stderr_clean "doctor ($label)" "$ERR" || ok=1
  assert_unchanged "doctor ($label)" "$before" "$after" || ok=1
  if [ "$want" = warn ]; then
    assert_out "doctor ($label)" "$OUT" '\[WARN\].*faizkhairi-claude-code-blueprint.*elicit-requirements' || ok=1
    assert_no_out "doctor ($label)" "$OUT" '\[WARN\].*diagnose-before-finding' || ok=1
  else
    assert_no_out "doctor ($label)" "$OUT" 'faizkhairi-claude-code-blueprint' || ok=1
  fi
  record "doctor: $label" "$ok"
  rm -rf "$H" "$ERR" "$OUT"
}
skills_plugin_case "skill installed and the skills plugin enabled WARNs (listed twice)" true yes warn
skills_plugin_case "skill installed and the skills plugin disabled: no WARN" false yes nowarn
skills_plugin_case "skills plugin enabled, skill not installed: no WARN" true no nowarn
skills_plugin_case "skill installed and the plugin enabled under its v1.7.0 name WARNs" true yes warn blueprint-skills

# 7c) gitleaks missing is a WARN, not a FAIL: a full install (which installs
#     pre-commit-secret-scan.sh) checked with every PATH entry holding gitleaks removed.
# A PATH dir that holds gitleaks is replaced by a mirror of it without gitleaks, so the
# other tools in that dir (python, git, coreutils) stay on PATH.
NOLEAKS_PATH=""; MIRRORS=""
_old_ifs=$IFS; IFS=:
for _d in $PATH; do
  if [ -n "$_d" ] && { [ -e "$_d/gitleaks" ] || [ -e "$_d/gitleaks.exe" ]; }; then
    _m="$(mktemp -d)"; MIRRORS="$MIRRORS $_m"
    for _f in "$_d"/*; do
      case "${_f##*/}" in gitleaks|gitleaks.exe) continue ;; esac
      ln -s "$_f" "$_m/" 2>/dev/null || true
    done
    _d="$_m"
  fi
  NOLEAKS_PATH="${NOLEAKS_PATH:+$NOLEAKS_PATH:}$_d"
done
IFS=$_old_ifs
H="$(new_home)"; ERR="$(mktemp)"; OUT="$(mktemp)"
HOME="$H" bash "$SETUP" --preset=full --yes >/dev/null 2>&1
before="$(tree_sum "$H")"
HOME="$H" PATH="$NOLEAKS_PATH" bash "$SETUP" --doctor </dev/null >"$OUT" 2>"$ERR"; code=$?
after="$(tree_sum "$H")"
ok=0
assert_exit "doctor (no gitleaks)" 0 "$code" || ok=1
assert_stderr_clean "doctor (no gitleaks)" "$ERR" || ok=1
assert_unchanged "doctor (no gitleaks)" "$before" "$after" || ok=1
assert_out "doctor (no gitleaks)" "$OUT" '\[WARN\].*gitleaks not found' || ok=1
assert_out "doctor (no gitleaks)" "$OUT" '\[OK\].*Python 3' || ok=1
assert_no_out "doctor (no gitleaks)" "$OUT" '\[FAIL\]' || ok=1
record "doctor: gitleaks missing is a WARN (exit 0)" "$ok"
# shellcheck disable=SC2086 # MIRRORS is a space-separated list of mktemp dirs
rm -rf "$H" "$ERR" "$OUT" $MIRRORS

# 7d) No working Python 3: every candidate is the Windows Store stub (a WindowsApps
#     path that exits 49). Python is what the hooks parse JSON with, so this FAILs.
STUB="$(new_home)"; mkdir -p "$STUB/WindowsApps"
for _n in python3 python py; do
  printf '#!/bin/sh\nexit 49\n' > "$STUB/WindowsApps/$_n"; chmod +x "$STUB/WindowsApps/$_n"
done
H="$(new_home)"; ERR="$(mktemp)"; OUT="$(mktemp)"
HOME="$H" bash "$SETUP" --preset=minimal --yes >/dev/null 2>&1
before="$(tree_sum "$H")"
HOME="$H" PATH="$STUB/WindowsApps:$PATH" bash "$SETUP" --doctor </dev/null >"$OUT" 2>"$ERR"; code=$?
after="$(tree_sum "$H")"
ok=0
assert_exit "doctor (python stub)" 1 "$code" || ok=1
assert_stderr_clean "doctor (python stub)" "$ERR" || ok=1
assert_unchanged "doctor (python stub)" "$before" "$after" || ok=1
assert_out "doctor (python stub)" "$OUT" '\[FAIL\].*Python' || ok=1
record "doctor: no working Python 3 (stub only) (FAIL, exit 1)" "$ok"
rm -rf "$H" "$ERR" "$OUT" "$STUB"

# 7e) A .py hook that is valid Python but draws a SyntaxWarning (an invalid escape on
#     Python 3.12+) is not a FAIL: only a real syntax error is.
H="$(new_home)"; ERR="$(mktemp)"; OUT="$(mktemp)"
HOME="$H" bash "$SETUP" --preset=full --yes >/dev/null 2>&1
printf '\nWARN_ONLY = "\\d"\n' >> "$H/.claude/hooks/check-no-dash-file.py"
before="$(tree_sum "$H")"
run_setup "$H" "$OUT" "$ERR" --doctor
after="$(tree_sum "$H")"
ok=0
assert_out "doctor (syntax warning)" "$H/.claude/hooks/check-no-dash-file.py" 'WARN_ONLY = "\\d"' || ok=1
assert_no_out "doctor (syntax warning)" "$OUT" '\[FAIL\].*check-no-dash-file' || ok=1
assert_stderr_clean "doctor (syntax warning)" "$ERR" || ok=1
assert_unchanged "doctor (syntax warning)" "$before" "$after" || ok=1
record "doctor: a Python SyntaxWarning is not a FAIL" "$ok"
rm -rf "$H" "$ERR" "$OUT"

# 8) --dry-run prints the settings.json change as a unified diff on stdout, judges the
#    prune against the hooks that would be present after the run, and writes nothing.
echo ""
echo "-- --dry-run settings diff --"

# 8a) Fresh HOME, no ~/.claude at all: "would create", and nothing is created.
H="$(new_home)"; ERR="$(mktemp)"; OUT="$(mktemp)"
before="$(tree_sum "$H")"
run_setup "$H" "$OUT" "$ERR" --preset=standard --dry-run
after="$(tree_sum "$H")"
ok=0
assert_exit "dry-run (fresh HOME)" 0 "$RUN_CODE" || ok=1
assert_stderr_clean "dry-run (fresh HOME)" "$ERR" || ok=1
assert_unchanged "dry-run (fresh HOME)" "$before" "$after" || ok=1
assert_out "dry-run (fresh HOME)" "$OUT" 'Would create settings\.json' || ok=1
record "dry-run: fresh HOME says would create settings.json" "$ok"
rm -rf "$H" "$ERR" "$OUT"

# 8b) Existing settings.json carrying a user's own hook, upgrade minimal -> standard.
#     The diff must ADD a standard hook (cost-tracker.sh, not yet on disk: the prune
#     preview must count the preset's hooks as present), must NOT add a full-only hook
#     (session-start.sh: the prune still runs), and must not remove any content. JSON
#     re-punctuates a list's last element ("}" becomes "},"), so a removed line counts
#     as kept when it reappears among the added lines with its trailing comma dropped.
if [ -n "$PY" ]; then
  H="$(new_home)"; ERR="$(mktemp)"; OUT="$(mktemp)"
  HOME="$H" bash "$SETUP" --preset=minimal --yes >/dev/null 2>&1
  "$PY" - "$H/.claude/settings.json" << 'PYUSER'
import json, sys
p = sys.argv[1]
with open(p) as f:
    d = json.load(f)
d.setdefault("hooks", {}).setdefault("PreToolUse", []).append(
    {"matcher": "Bash", "hooks": [{"type": "command", "command": "bash \"$HOME/bin/my-own-hook.sh\""}]})
with open(p, "w") as f:
    json.dump(d, f, indent=2); f.write("\n")
PYUSER
  before="$(tree_sum "$H")"
  run_setup "$H" "$OUT" "$ERR" --preset=standard --dry-run
  after="$(tree_sum "$H")"
  ok=0
  assert_exit "dry-run (user hooks)" 0 "$RUN_CODE" || ok=1
  assert_stderr_clean "dry-run (user hooks)" "$ERR" || ok=1
  assert_unchanged "dry-run (user hooks)" "$before" "$after" || ok=1
  assert_out "dry-run (user hooks)" "$OUT" '^\+\+\+ ' || ok=1
  assert_no_cr "dry-run (user hooks)" "$OUT" || ok=1
  assert_out "dry-run (user hooks)" "$OUT" '^\+.*hooks/cost-tracker\.sh' || ok=1
  assert_no_out "dry-run (user hooks)" "$OUT" '^\+.*hooks/session-start\.sh' || ok=1
  assert_no_out "dry-run (user hooks)" "$OUT" '^-.*my-own-hook' || ok=1
  # Python on Windows writes CRLF to stdout, so drop a trailing CR before the comma.
  lost="$(awk '{ sub(/\r$/, "") }
               /^---/ || /^\+\+\+/ { next }
               /^-/ { l = substr($0, 2); sub(/,$/, "", l); del[l]++ }
               /^\+/ { l = substr($0, 2); sub(/,$/, "", l); add[l]++ }
               END { for (l in del) if (del[l] > add[l] + 0) print l }' "$OUT")"
  if [ -n "$lost" ]; then
    echo "  [FAIL] dry-run (user hooks): the diff removes content:"
    printf '%s\n' "$lost" | sed 's/^/        | /' | head -6
    ok=1
  fi
  record "dry-run: diff adds the preset's hooks, keeps the user's (upgrade preview)" "$ok"
  rm -rf "$H" "$ERR" "$OUT"
elif [ -n "${CI:-}" ]; then
  echo "  [FAIL] dry-run (user hooks): no working Python 3 on this CI runner"
  record "dry-run: diff adds the preset's hooks, keeps the user's (upgrade preview)" 1
else
  echo "  [SKIP] dry-run (user hooks): no working Python 3 to build the fixture"
fi

# 8c) Settings already match what the run would write: "No changes", no diff.
H="$(new_home)"; ERR="$(mktemp)"; OUT="$(mktemp)"
HOME="$H" bash "$SETUP" --preset=standard --yes >/dev/null 2>&1
before="$(tree_sum "$H")"
run_setup "$H" "$OUT" "$ERR" --preset=standard --dry-run
after="$(tree_sum "$H")"
ok=0
assert_exit "dry-run (identical)" 0 "$RUN_CODE" || ok=1
assert_stderr_clean "dry-run (identical)" "$ERR" || ok=1
assert_unchanged "dry-run (identical)" "$before" "$after" || ok=1
assert_out "dry-run (identical)" "$OUT" 'No changes to settings\.json' || ok=1
assert_no_out "dry-run (identical)" "$OUT" '^\+\+\+ ' || ok=1
record "dry-run: identical settings say no changes" "$ok"
rm -rf "$H" "$ERR" "$OUT"

# 8d-8f) Existing settings.json is not valid JSON, or parses but has a block the merge
#     cannot read. The dry run says a real run would stop (exit 0, nothing written);
#     the real run stops with a plain message, no Python traceback, before it copies
#     anything or takes a backup, and leaves the file as it was.
# stop_case <label> <settings.json content> <ERE the messages must match>
stop_case() {
  local label="$1" content="$2" expect="$3"
  H="$(new_home)"; ERR="$(mktemp)"; OUT="$(mktemp)"
  mkdir -p "$H/.claude"; printf '%s\n' "$content" > "$H/.claude/settings.json"
  before="$(tree_sum "$H")"
  run_setup "$H" "$OUT" "$ERR" --preset=minimal --dry-run
  after="$(tree_sum "$H")"
  ok=0
  assert_exit "dry-run ($label)" 0 "$RUN_CODE" || ok=1
  assert_stderr_clean "dry-run ($label)" "$ERR" || ok=1
  assert_unchanged "dry-run ($label)" "$before" "$after" || ok=1
  assert_out "dry-run ($label)" "$OUT" "$expect" || ok=1
  cp "$H/.claude/settings.json" "$OUT.orig"
  run_setup "$H" "$OUT" "$ERR" --preset=minimal --yes
  if [ "$RUN_CODE" -eq 0 ]; then
    echo "  [FAIL] real run ($label): exit 0, expected a stop"; ok=1
  fi
  assert_no_out "real run ($label)" "$ERR" 'Traceback' || ok=1
  assert_out "real run ($label)" "$ERR" "$expect" || ok=1
  if ! cmp -s "$OUT.orig" "$H/.claude/settings.json"; then
    echo "  [FAIL] real run ($label): settings.json was modified"; ok=1
  fi
  if [ -n "$(ls -A "$H/.claude/hooks" 2>/dev/null)" ] || [ -d "$H/.claude/backup" ]; then
    echo "  [FAIL] real run ($label): it copied hooks or took a backup before stopping"; ok=1
  fi
  record "$label: dry-run warns, real run stops cleanly" "$ok"
  rm -rf "$H" "$ERR" "$OUT" "$OUT.orig"
}
stop_case "invalid settings.json" '{ not json' 'not valid JSON'
stop_case "settings.json env block of the wrong shape" '{"env": 5}' 'cannot merge into it'
stop_case "settings.json ask list of the wrong shape" '{"permissions": {"ask": "Bash(rm *)"}}' 'cannot merge into it'
stop_case "settings.json hook block of the wrong shape" '{"hooks": {"Stop": [{"hooks": 5}]}}' 'cannot merge into it'

# 8g) A hook entry whose command is not a string (here a number) is not a blueprint
#     hook path: the prune leaves it alone, so both runs finish without a traceback.
H="$(new_home)"; ERR="$(mktemp)"; OUT="$(mktemp)"
mkdir -p "$H/.claude"
printf '%s\n' '{"hooks": {"PreToolUse": [{"matcher": "Bash", "hooks": [{"type": "command", "command": 5}]}]}}' > "$H/.claude/settings.json"
before="$(tree_sum "$H")"
run_setup "$H" "$OUT" "$ERR" --preset=minimal --dry-run
after="$(tree_sum "$H")"
ok=0
assert_exit "dry-run (non-string command)" 0 "$RUN_CODE" || ok=1
assert_stderr_clean "dry-run (non-string command)" "$ERR" || ok=1
assert_unchanged "dry-run (non-string command)" "$before" "$after" || ok=1
assert_out "dry-run (non-string command)" "$OUT" '^\+\+\+ ' || ok=1
run_setup "$H" "$OUT" "$ERR" --preset=minimal --yes
assert_exit "real run (non-string command)" 0 "$RUN_CODE" || ok=1
assert_no_out "real run (non-string command)" "$ERR" 'Traceback' || ok=1
assert_out "real run (non-string command)" "$H/.claude/settings.json" '"command": 5' || ok=1
record "settings.json hook with a non-string command: kept, no traceback" "$ok"
rm -rf "$H" "$ERR" "$OUT"

# 9) Upgrade of a v1.7.1 settings.json: the ask rules arrive without overruling the user, the edit
#     reminder moves to the foreground only when its new script is installed, and the note after a
#     compaction is replaced, not doubled. settings_as_171 turns today's template back into that state.
echo ""
echo "-- upgrade of v1.7.1 settings --"
settings_as_171() {  # settings_as_171 <home>
  mkdir -p "$1/.claude"
  "$PY" - "${TEMPLATE}" "$1/.claude/settings.json" << 'PYOLD'
import json, sys
d = json.load(open(sys.argv[1], encoding="utf-8"))
p = d["permissions"]
p.pop("ask", None)
p["allow"] += ["Bash(npm publish *)", "Bash(mytool *)"]  # the user allows one of our ask rules, exactly
p["deny"] = ["Bash(docker volume rm *)"]                  # and denies another
p["ask"] = ["Bash(theirs *)"]
for block in d["hooks"]["PostToolUse"]:
    for h in block["hooks"]:
        if "notify-file-changed.sh" in h["command"]:
            h["async"] = True
for block in d["hooks"]["SessionStart"]:
    for h in block["hooks"]:
        h["command"] = h["command"].replace("If the summary names a state snapshot, or ~/.claude/session-checkpoint.txt", "If ~/.claude/precompact-state.json or ~/.claude/session-checkpoint.txt")
d["hooks"]["SessionStart"].append({"matcher": "resume", "hooks": [{"type": "command", "command": "echo 'mine: read ~/.claude/precompact-state.json'"}]})
json.dump(d, open(sys.argv[2], "w", encoding="utf-8"), indent=2)
PYOLD
}
# settings_facts <settings.json>: one "name=value" line per fact the cases below check.
settings_facts() {
  "$PY" - "$1" << 'PYFACTS' | tr -d '\r'
import json, sys
d = json.load(open(sys.argv[1], encoding="utf-8"))
p = d["permissions"]
ask, allow, deny = p.get("ask", []), p["allow"], p.get("deny", [])
hooks = [(ev, h) for ev, bs in d["hooks"].items() for b in bs for h in b["hooks"]]
notify = [h for _, h in hooks if "notify-file-changed.sh" in str(h.get("command"))]
dash = [h for _, h in hooks if "post-commit-review.sh" in str(h.get("command"))]
notes = [h["command"] for ev, h in hooks if ev == "SessionStart" and "just compacted" in str(h.get("command"))]
print("ask_repo_delete=%d" % ask.count("Bash(gh repo delete *)"))
print("ask_duplicates=%d" % (len(ask) - len(set(ask))))
print("ask_keeps_theirs=%s" % ("Bash(theirs *)" in ask))
print("allowed_by_user_not_asked=%s" % ("Bash(npm publish *)" in allow and "Bash(npm publish *)" not in ask))
print("denied_by_user_not_asked=%s" % ("Bash(docker volume rm *)" in deny and "Bash(docker volume rm *)" not in ask))
print("their_allow_kept=%s" % ("Bash(mytool *)" in allow))
print("notify=%d async=%s" % (len(notify), [h.get("async") for h in notify]))
print("other_async_kept=%s" % [h.get("async") for h in dash])
print("notes=%d old=%d" % (len(notes), sum("precompact-state.json" in n for n in notes)))
print("edited_note_kept=%s" % any("mine: read" in str(h.get("command")) for _, h in hooks))
print("stop_verify=%d" % sum("stop-verify-ran.sh" in str(h.get("command")) for _, h in hooks))
PYFACTS
}
if [ -z "$PY" ]; then
  echo "  [SKIP] upgrade of v1.7.1 settings (no python)"
else
  # 9a) Full preset over the old settings, then the same run again.
  H="$(new_home)"; ERR="$(mktemp)"; OUT="$(mktemp)"; settings_as_171 "$H"
  before="$(tree_sum "$H")"; ok=0
  run_setup "$H" "$OUT" "$ERR" --preset=full --dry-run
  assert_exit "upgrade 1.7.1 (dry run)" 0 "$RUN_CODE" || ok=1
  assert_unchanged "upgrade 1.7.1 (dry run)" "$before" "$(tree_sum "$H")" || ok=1
  assert_out "upgrade 1.7.1 (dry run)" "$OUT" '^\+ +"Bash\(gh repo delete \*\)"' || ok=1
  run_setup "$H" "$OUT" "$ERR" --preset=full --yes
  assert_exit "upgrade 1.7.1" 0 "$RUN_CODE" || ok=1
  settings_facts "$H/.claude/settings.json" > "$OUT"
  for want in 'ask_repo_delete=1' 'ask_duplicates=0' 'ask_keeps_theirs=True' 'allowed_by_user_not_asked=True' \
              'denied_by_user_not_asked=True' 'their_allow_kept=True' 'notify=1 async=\[None\]' 'other_async_kept=\[True\]' \
              'notes=1 old=0' 'edited_note_kept=True' 'stop_verify=1'; do
    assert_out "upgrade 1.7.1" "$OUT" "^${want}\$" || ok=1
  done
  cp "$H/.claude/settings.json" "$OUT.first"
  run_setup "$H" "$OUT" "$ERR" --preset=full --yes
  cmp -s "$OUT.first" "$H/.claude/settings.json" || { echo "  [FAIL] upgrade 1.7.1: a second run changed settings.json"; ok=1; }
  record "upgrade of v1.7.1 settings: ask rules, foreground reminder, one note" "$ok"
  rm -rf "$H" "$ERR" "$OUT" "$OUT.first"

  # 9b) The user keeps their old reminder script (answers No): it must stay in the background.
  H="$(new_home)"; ERR="$(mktemp)"; OUT="$(mktemp)"; settings_as_171 "$H"; ok=0
  mkdir -p "$H/.claude/hooks"; printf '#!/bin/bash\n# mine\nexit 0\n' > "$H/.claude/hooks/notify-file-changed.sh"
  # Without a terminal setup.sh answers Yes, so run a copy whose confirm answers No to "Overwrite?".
  NO="$(mktemp -d)"; (cd "$REPO_ROOT" && cp -R hooks examples agents skills rules CLAUDE.md "$NO/")
  # shellcheck disable=SC2016  # the $1 belongs to the patched copy
  sed 's/^confirm() {$/confirm() { case "$1" in Overwrite*) return 1 ;; esac/' "$SETUP" > "$NO/setup.sh"
  HOME="$H" bash "$NO/setup.sh" --preset=minimal < /dev/null > "$OUT" 2> "$ERR"; RUN_CODE=$?
  assert_exit "keep old reminder" 0 "$RUN_CODE" || ok=1
  rm -rf "$NO"
  grep -q '^# mine' "$H/.claude/hooks/notify-file-changed.sh" || { echo "  [FAIL] keep old reminder: the script was replaced"; ok=1; }
  settings_facts "$H/.claude/settings.json" > "$OUT"
  assert_out "keep old reminder" "$OUT" '^notify=1 async=\[True\]$' || ok=1
  assert_out "keep old reminder (the merge ran)" "$OUT" '^ask_repo_delete=1$' || ok=1
  assert_out "minimal does not wire the stop hook" "$OUT" '^stop_verify=0$' || ok=1
  record "upgrade of v1.7.1 settings: a kept old reminder stays in the background" "$ok"
  rm -rf "$H" "$ERR" "$OUT"

  # 9c) A fresh install has the rules, and no async on the reminder.
  H="$(new_home)"; ERR="$(mktemp)"; OUT="$(mktemp)"; ok=0
  run_setup "$H" "$OUT" "$ERR" --preset=standard --yes
  settings_facts "$H/.claude/settings.json" > "$OUT"
  for want in 'ask_repo_delete=1' 'notify=1 async=\[None\]' 'notes=1 old=0' 'stop_verify=0'; do
    assert_out "fresh standard" "$OUT" "^${want}\$" || ok=1
  done
  record "fresh install has the ask rules" "$ok"
  rm -rf "$H" "$ERR" "$OUT"

  # 9d) Upgrade from v1.8.1, which had the Bash rules only: the delete rules and the PowerShell
  #     rules arrive, a new rule the user already allows or denies stays as it is, and so do theirs.
  H="$(new_home)"; ERR="$(mktemp)"; OUT="$(mktemp)"; ok=0; mkdir -p "$H/.claude"
  "$PY" - "$TEMPLATE" "$H/.claude/settings.json" << 'PY181'
import json, sys
d = json.load(open(sys.argv[1], encoding="utf-8"))
p = d["permissions"]
new = ("Bash(find ", "Bash(rm ", "Bash(cmd", "Bash(robocopy", "PowerShell(")
p["ask"] = ["Bash(theirs *)"] + [r for r in p["ask"] if not r.startswith(new)]
p["allow"].append("Bash(robocopy*)")
p["deny"] = p.get("deny", []) + ["PowerShell(Remove-Item -r*)"]
json.dump(d, open(sys.argv[2], "w", encoding="utf-8"), indent=2)
PY181
  run_setup "$H" "$OUT" "$ERR" --preset=full --yes
  assert_exit "upgrade 1.8.1" 0 "$RUN_CODE" || ok=1
  "$PY" - "$TEMPLATE" "$H/.claude/settings.json" << 'PYASK' | tr -d '\r' > "$OUT"
import json, sys
t, d = [json.load(open(f, encoding="utf-8"))["permissions"] for f in sys.argv[1:3]]
ask = d["ask"]
print("missing=%s" % sorted(set(t["ask"]) - set(ask)))
print("duplicates=%d" % (len(ask) - len(set(ask))))
print("first=%s" % ask[0])
print("find=%s ps_reset=%s" % ("Bash(find *-delete*)" in ask, "PowerShell(git reset *--hard*)" in ask))
print("allowed=%s denied=%s" % ("Bash(robocopy*)" in d["allow"], "PowerShell(Remove-Item -r*)" in d["deny"]))
PYASK
  for want in "missing=\\['Bash\\(robocopy\\*\\)', 'PowerShell\\(Remove-Item -r\\*\\)'\\]" 'duplicates=0' \
              'first=Bash\(theirs \*\)' 'find=True ps_reset=True' 'allowed=True denied=True'; do
    assert_out "upgrade 1.8.1" "$OUT" "^${want}\$" || ok=1
  done
  cp "$H/.claude/settings.json" "$OUT.first"
  run_setup "$H" "$OUT" "$ERR" --preset=full --yes
  cmp -s "$OUT.first" "$H/.claude/settings.json" || { echo "  [FAIL] upgrade 1.8.1: a second run changed settings.json"; ok=1; }
  record "upgrade of v1.8.1 settings: delete rules and PowerShell rules, the user's choices kept" "$ok"
  rm -rf "$H" "$ERR" "$OUT" "$OUT.first"
fi

# v1.10.0: found by running the install as a new user does.
echo ""
echo "== v1.10.0: own CLAUDE.md, clean settings, doctor =="

# Without a terminal and without --yes, a file the user wrote is kept.
H="$(new_home)"; ERR="$(mktemp)"; OUT="$(mktemp)"; ok=0
mkdir -p "$H/.claude"; printf 'my own rules\n' > "$H/.claude/CLAUDE.md"
run_setup "$H" "$OUT" "$ERR" --preset=standard
assert_exit "no terminal" 0 "$RUN_CODE" || ok=1
[ "$(cat "$H/.claude/CLAUDE.md")" = "my own rules" ] || { echo "  [FAIL] no terminal: CLAUDE.md was replaced"; ok=1; }
assert_out "no terminal says so" "$OUT" 'Kept your CLAUDE\.md' || ok=1
record "no terminal, no --yes: the reader's CLAUDE.md is kept" "$ok"
rm -rf "$H" "$ERR" "$OUT"

# A fresh install writes nothing that breaks git, refuses silently or is a placeholder.
H="$(new_home)"; ERR="$(mktemp)"; OUT="$(mktemp)"; ok=0
run_setup "$H" "$OUT" "$ERR" --preset=full --yes
assert_exit "fresh full" 0 "$RUN_CODE" || ok=1
for bad in CLAUDE_CODE_SUBPROCESS_ENV_SCRUB '"__ [A-Z]' YOUR_COMPANY YourUser '"defaultMode"' '"type": *"prompt"'; do
  assert_no_out "fresh full settings" "$H/.claude/settings.json" "$bad" || ok=1
done
record "fresh full install: no env scrub, label rules, placeholders, defaultMode or prompt hook" "$ok"
rm -rf "$H" "$ERR" "$OUT"

# The doctor names what an older install still carries. uname is faked so the
# Linux branch runs on every CI system.
H="$(new_home)"; ERR="$(mktemp)"; OUT="$(mktemp)"; ok=0; SHIM="$(new_home)"
run_setup "$H" "$OUT" "$ERR" --preset=standard --yes
printf '#!/bin/sh\necho Linux\n' > "$SHIM/uname"; chmod +x "$SHIM/uname"
printf '{\n  "env": {\n    "CLAUDE_CODE_SUBPROCESS_ENV_SCRUB": "1"\n  },\n  "permissions": {\n    "allow": [\n      "__ RUNTIMES __"\n    ]\n  }\n}\n' > "$H/.claude/settings.json"
PATH="$SHIM:$PATH" run_setup "$H" "$OUT" "$ERR" --doctor
assert_out "doctor env scrub" "$OUT" '\[WARN\].*CLAUDE_CODE_SUBPROCESS_ENV_SCRUB' || ok=1
assert_out "doctor label rules" "$OUT" '\[WARN\].*heading lines' || ok=1
record "doctor warns about the env scrub on Linux and about heading lines kept as rules" "$ok"
rm -rf "$H" "$ERR" "$OUT" "$SHIM"

# A reader's own hooks are not the installer's to remove, wherever they live.
H="$(new_home)"; ERR="$(mktemp)"; OUT="$(mktemp)"; ok=0
mkdir -p "$H/.claude"
cat > "$H/.claude/settings.json" << 'JSON'
{"hooks": {"PostToolUse": [{"matcher": "Write", "hooks": [
  {"type": "command", "command": "bash \"$CLAUDE_PROJECT_DIR/.claude/hooks/format.sh\""},
  {"type": "command", "command": "bash \"$CLAUDE_PROJECT_DIR/.claude/hooks/session-start.sh\""},
  {"type": "command", "command": "/opt/team/hooks/audit.sh"},
  {"type": "command", "command": "bash \"$HOME/.claude/hooks/my-own.sh\""},
  {"type": "command", "command": "bash ~/mine/notify.sh && bash ~/.claude/hooks/session-checkpoint.sh"},
  {"type": "command", "command": "bash ~/.claude/hooks/cost-tracker.sh.local"}
]}]}}
JSON
run_setup "$H" "$OUT" "$ERR" --preset=minimal --yes
assert_exit "own hooks" 0 "$RUN_CODE" || ok=1
for own in '\.claude/hooks/format\.sh' 'CLAUDE_PROJECT_DIR/\.claude/hooks/session-start\.sh' '/opt/team/hooks/audit\.sh' '\.claude/hooks/my-own\.sh' 'mine/notify\.sh' 'cost-tracker\.sh\.local'; do
  assert_out "own hooks kept" "$H/.claude/settings.json" "$own" || ok=1
done
assert_no_out "blueprint hooks not in the preset" "$H/.claude/settings.json" 'HOME/\.claude/hooks/cost-tracker\.sh' || ok=1
record "a merge keeps the reader's own hooks and still prunes uninstalled blueprint hooks" "$ok"
rm -rf "$H" "$ERR" "$OUT"

# A dry run says what the real run will do with the reader's CLAUDE.md.
H="$(new_home)"; ERR="$(mktemp)"; OUT="$(mktemp)"; ok=0
mkdir -p "$H/.claude"; printf 'my own rules\n' > "$H/.claude/CLAUDE.md"
run_setup "$H" "$OUT" "$ERR" --preset=standard --dry-run
assert_out "dry run keeps" "$OUT" 'Would keep your CLAUDE\.md' || ok=1
assert_no_out "dry run keeps" "$OUT" 'Would copy CLAUDE\.md' || ok=1
run_setup "$H" "$OUT" "$ERR" --preset=standard
assert_out "kept file is counted" "$OUT" 'Skipped: +[1-9]' || ok=1
record "dry run and summary match what happens to the reader's CLAUDE.md" "$ok"
rm -rf "$H" "$ERR" "$OUT"

# The Quick Start one-liner on the start pages: it installs CLAUDE.md when there is none,
# keeps a file the reader already has, and leaves nothing behind when the download fails.
# The command is taken from each page and run against a local web server.
echo ""
echo "== quick start command =="
if [ -z "$PY" ]; then
  echo "  [SKIP] no Python 3 for the local web server"
else
  QS_URL='https://raw.githubusercontent.com/faizkhairi/claude-code-blueprint/main/CLAUDE.md'
  WWW="$(new_home)"; PORT_FILE="$(mktemp)"; : > "$PORT_FILE"
  printf 'served rules\n' > "$WWW/CLAUDE.md"
  ( cd "$WWW" && exec "$PY" -I -u -c '
import http.server, socketserver
class H(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *a): pass
    def do_GET(self):
        if self.path != "/cut.md":
            return super().do_GET()
        self.send_response(200)
        self.send_header("Content-Length", "100")
        self.end_headers()
        self.wfile.write(b"half a fi")
        self.close_connection = True
with socketserver.TCPServer(("127.0.0.1", 0), H) as s:
    print(s.server_address[1], flush=True)
    s.serve_forever()
' > "$PORT_FILE" 2>/dev/null ) &
  QS_PID=$!
  trap 'kill "$QS_PID" 2>/dev/null' EXIT
  for _i in $(seq 1 50); do [ -s "$PORT_FILE" ] && break; sleep 0.2; done
  PORT="$(tr -d '\r\n' < "$PORT_FILE")"
  qs_run() {  # qs_run <home> <command> <url>
    HOME="$1" no_proxy=127.0.0.1 bash -c "${2//$QS_URL/$3}" 2>&1
  }
  installed=0; kept=0; failed=0; cut=0
  for page in "$REPO_ROOT/README.md" "$REPO_ROOT/SETUP.md" "$REPO_ROOT"/i18n/README.*.md; do
    name="${page#"$REPO_ROOT/"}"
    cmd="$(grep -F "$QS_URL" "$page" | grep -F 'curl' | tr -d '\r')"
    if [ "$(printf '%s\n' "$cmd" | grep -c .)" -ne 1 ]; then
      echo "  [FAIL] $name: expected exactly one Quick Start command line"
      installed=1; kept=1; failed=1; cut=1; continue
    fi
    H="$(new_home)"
    qs_run "$H" "$cmd" "http://127.0.0.1:$PORT/CLAUDE.md" >/dev/null
    [ "$(cat "$H/.claude/CLAUDE.md" 2>/dev/null)" = "served rules" ] \
      || { echo "  [FAIL] $name: CLAUDE.md was not installed"; installed=1; }
    printf 'my own rules\n' > "$H/.claude/CLAUDE.md"
    out="$(qs_run "$H" "$cmd" "http://127.0.0.1:$PORT/CLAUDE.md")"
    [ "$(cat "$H/.claude/CLAUDE.md")" = "my own rules" ] \
      || { echo "  [FAIL] $name: the reader's own CLAUDE.md was replaced"; kept=1; }
    case "$out" in
      *"Nothing changed"*) ;;
      *) echo "  [FAIL] $name: no message that the file was kept"; kept=1 ;;
    esac
    rm -f "$H/.claude/CLAUDE.md"
    qs_run "$H" "$cmd" "http://127.0.0.1:$PORT/missing.md" >/dev/null
    [ ! -e "$H/.claude/CLAUDE.md" ] \
      || { echo "  [FAIL] $name: a failed download left a file behind"; failed=1; }
    qs_run "$H" "$cmd" "http://127.0.0.1:$PORT/cut.md" >/dev/null
    [ ! -e "$H/.claude/CLAUDE.md" ] \
      || { echo "  [FAIL] $name: a cut-off download left a partial CLAUDE.md"; cut=1; }
    rm -rf "$H"
  done
  record "quick start: installs when there is no CLAUDE.md (12 pages)" "$installed"
  record "quick start: keeps the reader's own CLAUDE.md and says so" "$kept"
  record "quick start: a failed download leaves no file" "$failed"
  record "quick start: a cut-off download leaves no CLAUDE.md" "$cut"
  kill "$QS_PID" 2>/dev/null; wait "$QS_PID" 2>/dev/null; trap - EXIT
  rm -rf "$WWW" "$PORT_FILE"
fi

echo ""
echo "== results: ${PASS} passed, ${FAIL} failed =="
if [ "$FAIL" -gt 0 ]; then
  printf '   failed: %s\n' "${FAILED_CASES[@]}"
  exit 1
fi
echo "   all install paths exit cleanly and wire only installed hooks."
