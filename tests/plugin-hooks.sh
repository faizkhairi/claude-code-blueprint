#!/bin/bash
# Runs every hook command in the blueprint-guards plugin's hooks.json the way Claude Code runs it,
# with CLAUDE_PLUGIN_ROOT set, on a deny fixture and an allow fixture, and checks the decision.
# Run: bash tests/plugin-hooks.sh
#
# A decision is read the way Claude Code reads a PreToolUse hook: exit 2 blocks (block-git-push.sh and
# pre-commit-secret-scan.sh), and hookSpecificOutput.permissionDecision in the JSON on stdout asks or
# denies (protect-config.sh and protect-claude-settings.sh). Exit 0 with no output allows.
#
# Every command in hooks.json must belong to one of the four guards and is run once per matcher it
# appears under, so a matcher, a command or a hook copy that stops working turns a case red here.
# hooks/test-hooks.sh covers each hook's full behavior; this suite proves the plugin wiring.
# pre-commit-secret-scan.sh runs against a fake gitleaks (the GITLEAKS_BIN seam), so gitleaks is not needed.

set -u

ROOT=$(cd "$(dirname "$0")/.." && pwd)
PLUGIN_ROOT="$ROOT/plugins/blueprint-guards"
HOOKS_JSON="$PLUGIN_ROOT/hooks/hooks.json"
PASS=0
FAIL=0
pass() { PASS=$((PASS + 1)); echo "  PASS: $1"; }
fail() { FAIL=$((FAIL + 1)); echo "  FAIL: $1"; }

# python3 can be the Windows Store stub (under WindowsApps, exits 49): skip it unless it runs.
PYTHON=""
for _p in python3 python py; do
  _c=$(command -v "$_p" 2>/dev/null) || continue
  case "$_c" in *[Ww]indows[Aa]pps*) "$_c" -c '' >/dev/null 2>&1 || continue ;; esac
  PYTHON=$_c; break
done
if [ -z "$PYTHON" ]; then
  echo "plugin-hooks: Python 3 is required (the hooks need it too)" >&2
  exit 2
fi
pypath() { cygpath -m "$1" 2>/dev/null || printf '%s' "$1"; }
# The directory as Claude Code would send it: a Windows path on Git Bash, unchanged elsewhere.
nativedir() { (cd "$1" && { pwd -W 2>/dev/null || pwd; }); }

if [ ! -f "$HOOKS_JSON" ]; then
  echo "plugin-hooks: $HOOKS_JSON is missing. Run: bash scripts/build-plugin.sh" >&2
  exit 1
fi

T=$(mktemp -d "${TMPDIR:-/tmp}/ccb-plugin-hooks-XXXXXX") || exit 2
trap 'rm -rf "$T"' EXIT

gq() { git -c init.defaultBranch=main -c user.name=t -c user.email=t@example.com "$@" >/dev/null 2>&1; }
mkrepo() { mkdir -p "$T/$1" && gq -C "$T/$1" init -q && printf '%s' "$T/$1"; }

# Fixture repos: origin on the placeholder blocked domain, origin on an allowed host, a staged fake
# secret, and a clean staged file.
R_BLOCKED=$(mkrepo blocked); gq -C "$R_BLOCKED" remote add origin https://git.internal.example.com/team/app.git
R_ALLOWED=$(mkrepo allowed); gq -C "$R_ALLOWED" remote add origin https://github.com/someone/app.git
R_SECRET=$(mkrepo secret); echo "x FAKESECRET" > "$R_SECRET/s.txt"; gq -C "$R_SECRET" add s.txt
R_CLEAN=$(mkrepo clean); echo hello > "$R_CLEAN/h.txt"; gq -C "$R_CLEAN" add h.txt
FAKE_GL="$T/fake-gitleaks"
cat > "$FAKE_GL" <<'FAKEEOF'
#!/bin/bash
# Fake gitleaks: exit 1 (leak found) when the staged diff holds FAKESECRET.
if git diff --cached | grep -q FAKESECRET; then echo "fake leak found"; exit 1; fi
exit 0
FAKEEOF
chmod +x "$FAKE_GL"

# run_cmd <command> <cwd> <payload json> [VAR=value ...]: runs one hooks.json command through bash, as a
# shell-form hook runs, and prints "block", "ask", "deny", "allow" or "rc=<n>".
run_cmd() {
  local cmd=$1 cwd=$2 payload=$3 rc dec
  shift 3
  (cd "$cwd" && printf '%s' "$payload" | env CLAUDE_PLUGIN_ROOT="$(pypath "$PLUGIN_ROOT")" "$@" bash -c "$cmd" >"$T/out" 2>"$T/err")
  rc=$?
  if [ $rc -eq 2 ]; then echo block; return; fi
  if [ $rc -ne 0 ]; then echo "rc=$rc"; return; fi
  if [ ! -s "$T/out" ]; then echo allow; return; fi
  dec=$("$PYTHON" -c "
import json, sys
try:
    d = json.load(open(sys.argv[1], encoding='utf-8'))
    print(d['hookSpecificOutput']['permissionDecision'])
except Exception:
    print('unparsed-output')
" "$(pypath "$T/out")")
  echo "$dec"
}
# bash_payload <tool> <cwd> <command>
bash_payload() {
  "$PYTHON" -c 'import json,sys; print(json.dumps({"hook_event_name":"PreToolUse","tool_name":sys.argv[1],"cwd":sys.argv[2],"tool_input":{"command":sys.argv[3]}}))' "$1" "$2" "$3"
}
expect() {  # expect <name> <want> <got>
  if [ "$2" = "$3" ]; then pass "$1"; else fail "$1 (want $2, got $3; stderr: $(head -c 200 "$T/err" 2>/dev/null))"; fi
}

# The commands: one line per (event, matcher, command), tab separated.
"$PYTHON" - "$(pypath "$HOOKS_JSON")" > "$T/cmds.raw" <<'PYEOF' || { echo "plugin-hooks: cannot read hooks.json" >&2; exit 1; }
import json, sys
with open(sys.argv[1], encoding='utf-8') as f:
    doc = json.load(f)
for event, groups in doc['hooks'].items():
    for g in groups:
        for h in g['hooks']:
            print('\t'.join([event, g.get('matcher', ''), h['command']]))
PYEOF
# A native Windows Python writes CRLF; the command must not end in a carriage return.
tr -d '' < "$T/cmds.raw" > "$T/cmds"

echo "=== blueprint-guards: hooks.json commands on deny and allow fixtures ==="
SEEN=""
PAIRS=""
SETTINGS_FILE=/home/u/.claude/settings.json
while IFS=$'\t' read -r event matcher cmd; do
  name=$(printf '%s' "$cmd" | sed -n 's|.*/hooks/\([A-Za-z0-9_.-]*\)\.sh.*|\1|p')
  if [ "$event" != PreToolUse ]; then
    fail "$name: unexpected event $event (the guards are PreToolUse hooks)"; continue
  fi
  # shellcheck disable=SC2016 # the literal text ${CLAUDE_PLUGIN_ROOT}, not an expansion
  case "$cmd" in
    *'${CLAUDE_PLUGIN_ROOT}'*) ;;
    *) fail "$name: the command does not use \${CLAUDE_PLUGIN_ROOT}: $cmd"; continue ;;
  esac
  SEEN="$SEEN $name"
  # One case per tool the matcher names.
  IFS='|' read -r -a tools <<< "$matcher"
  for tool in ${tools[@]+"${tools[@]}"}; do
    PAIRS="$PAIRS $name:$tool"
    label="$name [$matcher -> $tool]"
    case "$name" in
      block-git-push)
        expect "$label: a push to the blocked domain is blocked" block \
          "$(run_cmd "$cmd" "$R_BLOCKED" "$(bash_payload "$tool" "$(nativedir "$R_BLOCKED")" 'git push origin main')")"
        expect "$label: a non-push command is allowed" allow \
          "$(run_cmd "$cmd" "$R_BLOCKED" "$(bash_payload "$tool" "$(nativedir "$R_BLOCKED")" 'git status')")"
        expect "$label: the blocked_domains option blocks the domain it names" block \
          "$(run_cmd "$cmd" "$R_ALLOWED" "$(bash_payload "$tool" "$(nativedir "$R_ALLOWED")" 'git push origin main')" CLAUDE_PLUGIN_OPTION_BLOCKED_DOMAINS=github.com)"
        expect "$label: without the option a push to another host is allowed" allow \
          "$(run_cmd "$cmd" "$R_ALLOWED" "$(bash_payload "$tool" "$(nativedir "$R_ALLOWED")" 'git push origin main')")"
        ;;
      pre-commit-secret-scan)
        expect "$label: a commit with a staged secret is blocked" block \
          "$(run_cmd "$cmd" "$R_SECRET" "$(bash_payload "$tool" "$(nativedir "$R_SECRET")" 'git commit -m x')" GITLEAKS_BIN="$FAKE_GL")"
        expect "$label: a commit with a clean staged file is allowed" allow \
          "$(run_cmd "$cmd" "$R_CLEAN" "$(bash_payload "$tool" "$(nativedir "$R_CLEAN")" 'git commit -m x')" GITLEAKS_BIN="$FAKE_GL")"
        ;;
      protect-config)
        expect "$label: a tsconfig.json edit asks" ask \
          "$(run_cmd "$cmd" "$T" '{"hook_event_name":"PreToolUse","tool_name":"'"$tool"'","tool_input":{"file_path":"/work/proj/tsconfig.json","old_string":"a","new_string":"b","content":"{}"}}')"
        expect "$label: from a subagent the same edit is denied" deny \
          "$(run_cmd "$cmd" "$T" '{"hook_event_name":"PreToolUse","agent_id":"a1","tool_name":"'"$tool"'","tool_input":{"file_path":"/work/proj/tsconfig.json","old_string":"a","new_string":"b","content":"{}"}}')"
        expect "$label: an ordinary source file is allowed" allow \
          "$(run_cmd "$cmd" "$T" '{"hook_event_name":"PreToolUse","tool_name":"'"$tool"'","tool_input":{"file_path":"/work/proj/src/app.ts","old_string":"a","new_string":"b","content":"x"}}')"
        ;;
      protect-claude-settings)
        expect "$label: an edit to defaultMode asks" ask \
          "$(run_cmd "$cmd" "$T" '{"hook_event_name":"PreToolUse","tool_name":"'"$tool"'","tool_input":{"file_path":"'"$SETTINGS_FILE"'","old_string":"\"defaultMode\": \"default\"","new_string":"\"defaultMode\": \"bypassPermissions\"","content":"{\"defaultMode\": \"bypassPermissions\"}"}}')"
        expect "$label: a theme-only edit is allowed" allow \
          "$(run_cmd "$cmd" "$T" '{"hook_event_name":"PreToolUse","tool_name":"'"$tool"'","tool_input":{"file_path":"'"$SETTINGS_FILE"'","old_string":"\"theme\": \"dark\"","new_string":"\"theme\": \"light\"","content":"{\"theme\": \"light\"}"}}')"
        ;;
      *)
        fail "hooks.json runs $cmd, which is not one of the four guards"
        ;;
    esac
  done
done < "$T/cmds"

for g in block-git-push pre-commit-secret-scan protect-config protect-claude-settings; do
  case " $SEEN " in
    *" $g "*) pass "$g is wired in hooks.json" ;;
    *) fail "$g is not wired in hooks.json" ;;
  esac
done

# The tools each guard must cover, written out here rather than read from the template,
# so a matcher that loses a tool fails this suite on its own, not only build-plugin --check.
EXPECTED_PAIRS="block-git-push:Bash block-git-push:PowerShell pre-commit-secret-scan:Bash pre-commit-secret-scan:PowerShell protect-config:Write protect-config:Edit protect-claude-settings:Write protect-claude-settings:Edit"
for pair in $EXPECTED_PAIRS; do
  case " $PAIRS " in
    *" $pair "*) pass "hooks.json runs ${pair%%:*} on ${pair#*:}" ;;
    *) fail "hooks.json does not run ${pair%%:*} on ${pair#*:}" ;;
  esac
done
for pair in $PAIRS; do
  case " $EXPECTED_PAIRS " in
    *" $pair "*) ;;
    *) fail "hooks.json runs ${pair%%:*} on ${pair#*:}, which is not one of the expected tools" ;;
  esac
done

# The manifests: the names that setup.sh --doctor keys on (blueprint-guards@claude-code-blueprint),
# and the blocked_domains option, whose variable (Claude Code exports CLAUDE_PLUGIN_OPTION_<KEY>, key
# uppercased) must be the one the plugin's block-git-push.sh reads. Renaming either side fails here.
"$PYTHON" - "$(pypath "$ROOT/.claude-plugin/marketplace.json")" "$(pypath "$PLUGIN_ROOT/.claude-plugin/plugin.json")" \
  "$(pypath "$PLUGIN_ROOT/hooks/block-git-push.sh")" > "$T/manifest" 2>&1 << 'PYMANIFEST'
import json, sys
mk_path, pl_path, hook_path = sys.argv[1:4]
with open(mk_path, encoding="utf-8") as f:
    mk = json.load(f)
with open(pl_path, encoding="utf-8") as f:
    pl = json.load(f)
with open(hook_path, encoding="utf-8") as f:
    hook = f.read()
def check(ok, label):
    print(("PASS " if ok else "FAIL ") + label)
check(mk.get("name") == "claude-code-blueprint", "marketplace.json is named claude-code-blueprint")
entries = [p for p in mk.get("plugins", []) if isinstance(p, dict)]
check([(p.get("name"), p.get("source")) for p in entries]
      == [("blueprint-guards", "./plugins/blueprint-guards"), ("faizkhairi-claude-code-blueprint", "./plugins/blueprint-skills")],
      "marketplace.json lists exactly blueprint-guards and faizkhairi-claude-code-blueprint, each from its own folder")
check(pl.get("name") == "blueprint-guards", "plugin.json is named blueprint-guards")
opt = (pl.get("userConfig") or {}).get("blocked_domains")
check(isinstance(opt, dict) and opt.get("type") == "string", "plugin.json declares the string option blocked_domains")
check("CLAUDE_PLUGIN_OPTION_" + "blocked_domains".upper() in hook,
      "the plugin's block-git-push.sh reads CLAUDE_PLUGIN_OPTION_BLOCKED_DOMAINS")
PYMANIFEST
_rc=$?
while IFS= read -r line; do
  line=${line%$'\r'}
  case "$line" in
    "PASS "*) pass "${line#PASS }" ;;
    "FAIL "*) fail "${line#FAIL }" ;;
    *) [ -n "$line" ] && fail "manifest check: $line" ;;
  esac
done < "$T/manifest"
[ $_rc -eq 0 ] || fail "manifest check exited $_rc"

# The skills plugin must stay text only. Each case changes one thing in a copy of the repo's plugin
# files and expects build-plugin.sh --check to fail and name it. The unchanged copy must pass first.
echo ""
echo "=== faizkhairi-claude-code-blueprint: build-plugin.sh --check catches a change ==="
skills_copy() {
  C="$T/skills-copy"
  rm -rf "$C"; mkdir -p "$C/examples"
  cp -R "$ROOT/scripts" "$ROOT/hooks" "$ROOT/skills" "$ROOT/plugins" "$ROOT/.claude-plugin" "$C/"
  cp "$ROOT/examples/settings-template.json" "$C/examples/"
  cp "$ROOT/LICENSE" "$ROOT/CITATION.cff" "$C/"
  S="$C/plugins/blueprint-skills"
}
# skills_case <label> <words the failure must hold; empty when the check must pass>
skills_case() {
  _out=$(bash "$C/scripts/build-plugin.sh" --check 2>&1); _c=$?
  if [ -z "$2" ]; then
    if [ $_c -eq 0 ]; then pass "$1"; else fail "$1 (exit $_c: $_out)"; fi
    return
  fi
  case "$_out" in *"$2"*) _named=1 ;; *) _named=0 ;; esac
  if [ $_c -eq 1 ] && [ $_named = 1 ]; then pass "$1"; else fail "$1 (exit $_c: $_out)"; fi
}
skills_copy; skills_case "skills plugin: the unchanged copy passes" ""
skills_copy; mkdir -p "$S/hooks"; echo '{}' > "$S/hooks/hooks.json"
skills_case "skills plugin: an added hook file fails the check" "blueprint-skills/hooks/hooks.json is not on the list"
skills_copy; echo 'echo hi' > "$S/skills/elicit-requirements/run.sh"
skills_case "skills plugin: an added script fails the check" "elicit-requirements/run.sh is not on the list"
skills_copy; echo 'x' >> "$S/skills/elicit-requirements/SKILL.md"
skills_case "skills plugin: an edited copy fails the check" "elicit-requirements/SKILL.md is missing or differs"
skills_copy; sed 's/^  "license"/  "mcpServers": {}, "license"/' "$S/.claude-plugin/plugin.json" > "$T/pj"; cat "$T/pj" > "$S/.claude-plugin/plugin.json"
skills_case "skills plugin: a server in plugin.json fails the check" "not allowed: mcpServers"
skills_copy; sed 's/"category": "development"/"category": "development", "hooks": {}/' "$C/.claude-plugin/marketplace.json" > "$T/mj"; cat "$T/mj" > "$C/.claude-plugin/marketplace.json"
skills_case "skills plugin: a hook in the marketplace entry fails the check" "not allowed: hooks"
skills_copy; sed 's/^version: .*/version: "99.0.0"/' "$C/CITATION.cff" > "$T/cf"; cat "$T/cf" > "$C/CITATION.cff"
skills_case "skills plugin: a release without a new plugin version fails the check" "CITATION.cff has 99.0.0"
bash "$C/scripts/build-plugin.sh" >/dev/null 2>&1
skills_case "skills plugin: a rebuild repairs the version" ""
# These change skills/ and rebuild, so the copy matches its source and only the content check can object.
skills_src() { skills_copy; "$@" > "$T/sk"; cat "$T/sk" > "$C/skills/elicit-requirements/SKILL.md"; bash "$C/scripts/build-plugin.sh" >/dev/null 2>&1; }
SRC=skills/elicit-requirements/SKILL.md
skills_src sed 's/^user-invocable: true/&\
hooks: {}/' "$ROOT/$SRC"
skills_case "skills plugin: hooks in a skill's front matter fail the check" "not allowed: hooks: {}"
skills_src sed 's/^user-invocable: true/&\
allowed-tools: Bash(*)/' "$ROOT/$SRC"
skills_case "skills plugin: pre-approved tools in a skill fail the check" "not allowed: allowed-tools"
# shellcheck disable=SC2016  # the backticks are text for the skill file, not a command
skills_src sed '$ s/$/ !`date`/' "$ROOT/$SRC"
skills_case "skills plugin: a command that runs on load fails the check" "a command that runs when the skill loads"
# shellcheck disable=SC2016  # the variable is text for the README, not an expansion
for _w in 'Run npm install first.' 'Edit ~/.claude/settings.json.' 'Set $TOKEN.' 'Then run curl.'; do
  skills_copy; echo "$_w" >> "$S/README.md"
  skills_case "skills plugin: text the directory refuses fails the check: $_w" "README.md line"
done
skills_src sed '$ s/$/ Use wget./' "$ROOT/$SRC"
skills_case "skills plugin: a shell command named in a skill fails the check" "text that the plugin directory refuses: wget"
skills_copy; echo x > "$S/README.md LICENSE"
skills_case "skills plugin: a file name made of two allowed names fails the check" "README.md LICENSE is not on the list"
skills_copy; sed 's/"name": "faizkhairi-claude-code-blueprint"/"name": "blueprint-guards"/' "$S/.claude-plugin/plugin.json" > "$T/pj"; cat "$T/pj" > "$S/.claude-plugin/plugin.json"
skills_case "skills plugin: a changed plugin name fails the check" "has the name blueprint-guards"
skills_copy; rm "$S/README.md"
if ln -s ../../README.md "$S/README.md" 2>/dev/null && [ -L "$S/README.md" ]; then
  skills_case "skills plugin: a link in place of a file fails the check" "README.md is a link"
else
  echo "  SKIP: skills plugin: a link in place of a file (this system makes no links)"
fi

echo ""
echo "plugin-hooks: $PASS passed, $FAIL failed"
[ $FAIL -eq 0 ]
