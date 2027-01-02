#!/usr/bin/env bash
set -euo pipefail

# ============================================================
# Claude Code Blueprint - Setup Script
# Installs hooks, agents, skills, rules, and settings to ~/.claude/
# https://github.com/faizkhairi/claude-code-blueprint
# ============================================================

VERSION="1.10.0"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE_DIR="${HOME}/.claude"
BACKUP_DIR="${CLAUDE_DIR}/backup"
DRY_RUN=false
DOCTOR=false
AUTO_YES=false
PRESET=""
INSTALLED_HOOKS=0
INSTALLED_AGENTS=0
INSTALLED_SKILLS=0
INSTALLED_RULES=0
SKIPPED=0
CONFLICTS=0
PY_BIN=""          # set by find_python
PY_PROBED=false
PRESET_HOOKS=()    # set by set_preset_hooks
CCB_TMP=""         # dry-run scratch dir, removed on exit

# --- File lists per preset ---

MINIMAL_HOOKS=(protect-config.sh notify-file-changed.sh)

STANDARD_HOOKS=(block-git-push.sh cost-tracker.sh session-checkpoint.sh post-commit-review.sh mcp-failure-hint.sh)
STANDARD_AGENTS=(verify-plan.md code-reviewer.md)

# Core adds two review agents + a curated, broadly-useful skill/rule set on top of Standard.
CORE_AGENTS=(security-reviewer.md qa-tester.md)
CORE_SKILLS=(review-full review-diff test-check deploy-check db-check changelog)
CORE_RULES=(testing.md database-schema.md)

FULL_HOOKS=(session-start.sh precompact-state.sh status-line.sh verify-mcp-sync.sh
            instructions-loaded.sh pre-commit-secret-scan.sh protect-claude-settings.sh
            verify-subagent-findings.sh stop-verify-ran.sh no-dash-check.sh check-no-dash-file.py
            agent-write-guard.sh guard-exit-plan.sh context-budget.sh)
FULL_AGENTS=(architecture-reviewer.md backend-specialist.md db-analyst.md
             devops-engineer.md docs-writer.md frontend-specialist.md project-architect.md
             qa-tester.md security-reviewer.md memory-curator.md)
SKILL_DIRS=(changelog db-check deploy-check e2e-check elicit-requirements
            scaffold-project load-session pr-review register-project review-full review-diff
            save-diary save-session self-audit session-end sprint-plan status tech-radar test-check
            diagnose-before-finding blast-radius delivery-docs)
RULE_FILES=(api-endpoints.md database-schema.md memory-session.md
            session-lifecycle.md testing.md testing-general.md)

# ============================================================
# Utility Functions
# ============================================================

print_header() {
  echo ""
  echo "  Claude Code Blueprint Setup v${VERSION}"
  echo "  ======================================="
  echo ""
}

print_usage() {
  echo "Usage: ./setup.sh [OPTIONS]"
  echo ""
  echo "Install Claude Code Blueprint components to ~/.claude/"
  echo ""
  echo "Options:"
  echo "  --preset=PRESET   Skip menu. PRESET: minimal, standard, core, full"
  echo "  --dry-run          Preview what would be installed, with the settings.json"
  echo "                     change as a unified diff (no changes)"
  echo "  --doctor           Health check of an existing install (read-only;"
  echo "                     exit 1 when a check fails)"
  echo "  --yes              Auto-confirm all prompts"
  echo "  --help             Show this help message"
  echo ""
  echo "Presets:"
  echo "  minimal   4 files   CLAUDE.md + 2 hooks + settings.json (60 seconds)"
  echo "  standard  11 files  + 5 hooks, 2 agents, settings.json (5 minutes)"
  echo "  core      21 files  + 2 review agents, 6 skills, 2 rules (curated, broadly useful)"
  echo "  full      63 files  + all agents, skills, rules (30 minutes)"
  echo ""
  echo "Examples:"
  echo "  ./setup.sh                          Interactive preset selection"
  echo "  ./setup.sh --preset=standard        Install standard preset"
  echo "  ./setup.sh --preset=full --dry-run  Preview full installation"
  echo "  ./setup.sh --preset=minimal --yes   Minimal, no prompts"
  echo "  ./setup.sh --doctor                 Check an existing install"
}

log_info()  { echo "  [INFO]  $*"; }
log_ok()    { echo "  [OK]    $*"; }
log_skip()  { echo "  [SKIP]  $*"; }
log_warn()  { echo "  [WARN]  $*"; }
log_error() { echo "  [ERROR] $*" >&2; }
log_dry()   { echo "  [DRY]   $*"; }

confirm() {
  # Auto-confirm when --yes is set OR stdin is not a TTY (piped/redirected/CI).
  # A bare `read` against a non-TTY hits EOF and, under `set -e`, aborts the whole
  # install. Returning 0 here means "proceed with the default", correct for an
  # unattended run. Covers all callers (safe_copy, offer_claude_md, replace_placeholders).
  if [ "$AUTO_YES" = true ] || ! [ -t 0 ]; then return 0; fi
  local prompt="$1 [y/N] "
  read -r -p "  $prompt" response
  case "$response" in
    [yY][eE][sS]|[yY]) return 0 ;;
    *) return 1 ;;
  esac
}

detect_os() {
  case "$(uname -s)" in
    Darwin*)  echo "macos" ;;
    Linux*)
      if grep -qi microsoft /proc/version 2>/dev/null; then
        echo "windows-wsl"
      else
        echo "linux"
      fi
      ;;
    MINGW*|MSYS*) echo "windows-gitbash" ;;
    CYGWIN*)      echo "windows-cygwin" ;;
    *)            echo "unknown" ;;
  esac
}

# Find a working Python 3 and put its path in PY_BIN (empty when none works). Each
# candidate must run and report major version 3. That skips the Windows Store stub (a
# python3 under WindowsApps that exits 49 without running anything) and a `python`
# that is Python 2. The result is cached for the rest of the run. Every call below
# passes -I (isolated mode), so a stray json.py in the current directory cannot
# shadow the standard library.
find_python() {
  if [ "$PY_PROBED" = true ]; then return 0; fi
  PY_PROBED=true
  PY_BIN=""
  local _p _c
  for _p in python3 python py; do
    _c=$(command -v "$_p" 2>/dev/null) || continue
    "$_c" -I -c 'import sys; sys.exit(0 if sys.version_info[0] == 3 else 1)' >/dev/null 2>&1 || continue
    PY_BIN=$_c; break
  done
}

# Portable sed -i (BSD vs GNU)
sed_inplace() {
  local os
  os="$(detect_os)"
  if [ "$os" = "macos" ]; then
    sed -i '' "$@"
  else
    sed -i "$@"
  fi
}

# Convert Git Bash paths (/c/Users/name) to Windows paths (C:/Users/name) for JSON
normalize_path_for_json() {
  local path="$1"
  local os
  os="$(detect_os)"
  if [[ "$os" == windows-* ]]; then
    # /c/Users/name -> C:/Users/name
    # shellcheck disable=SC2001 # \U case conversion needs sed; ${var//} can't uppercase
    echo "$path" | sed 's|^/\([a-zA-Z]\)/|\U\1:/|'
  else
    echo "$path"
  fi
}

# Back up a file before overwriting
backup_file() {
  local file="$1"
  if [ ! -f "$file" ]; then return 0; fi
  local timestamp
  timestamp="$(date +%Y%m%d-%H%M%S)"
  local backup_path
  backup_path="${BACKUP_DIR}/$(basename "$file").${timestamp}"
  mkdir -p "$BACKUP_DIR"
  cp "$file" "$backup_path"
  log_info "Backed up to $backup_path"
}

# Safe copy with conflict detection
safe_copy() {
  local src="$1" dst="$2" category="$3"

  if [ "$DRY_RUN" = true ]; then
    log_dry "Would copy: $(basename "$src") -> $dst"
    return 0
  fi

  if [ -f "$dst" ]; then
    if diff -q "$src" "$dst" >/dev/null 2>&1; then
      log_skip "Identical: $(basename "$dst")"
      SKIPPED=$((SKIPPED + 1))
      return 0
    fi
    echo ""
    log_warn "File exists and differs: $dst"
    diff --unified=3 "$dst" "$src" 2>/dev/null | head -15 || true
    echo "  ..."
    if ! confirm "Overwrite?"; then
      log_skip "Kept existing: $(basename "$dst")"
      SKIPPED=$((SKIPPED + 1))
      return 0
    fi
    backup_file "$dst"
    CONFLICTS=$((CONFLICTS + 1))
  fi

  mkdir -p "$(dirname "$dst")"
  cp "$src" "$dst"
  log_ok "Installed: $(basename "$dst")"

  case "$category" in
    hook)  INSTALLED_HOOKS=$((INSTALLED_HOOKS + 1)) ;;
    agent) INSTALLED_AGENTS=$((INSTALLED_AGENTS + 1)) ;;
    skill) INSTALLED_SKILLS=$((INSTALLED_SKILLS + 1)) ;;
    rule)  INSTALLED_RULES=$((INSTALLED_RULES + 1)) ;;
  esac
}

# ============================================================
# Argument Parsing
# ============================================================

parse_args() {
  while [ $# -gt 0 ]; do
    case "$1" in
      --preset=*)  PRESET="${1#*=}" ;;
      --dry-run)   DRY_RUN=true ;;
      --doctor)    DOCTOR=true ;;
      --yes)       AUTO_YES=true ;;
      --help)      print_usage; exit 0 ;;
      *)           log_error "Unknown option: $1"; print_usage; exit 1 ;;
    esac
    shift
  done

  if [ "$DOCTOR" = true ] && { [ "$DRY_RUN" = true ] || [ -n "$PRESET" ]; }; then
    log_error "--doctor checks the current install and takes no --preset or --dry-run."
    exit 1
  fi

  if [ -n "$PRESET" ] && [[ ! "$PRESET" =~ ^(minimal|standard|core|full)$ ]]; then
    log_error "Invalid preset: $PRESET (must be minimal, standard, core, or full)"
    exit 1
  fi
}

# ============================================================
# Prerequisites
# ============================================================

check_prerequisites() {
  local missing=0

  for required in "CLAUDE.md" "hooks/protect-config.sh" "agents/verify-plan.md" "skills/review-full/SKILL.md" "examples/settings-template.json"; do
    if [ ! -f "${SCRIPT_DIR}/${required}" ]; then
      log_error "Missing: ${required}"
      missing=1
    fi
  done

  if [ "$missing" -eq 1 ]; then
    echo ""
    log_error "This script must be run from the claude-code-blueprint repository."
    log_error "Usage: cd claude-code-blueprint && ./setup.sh"
    exit 1
  fi

  # Warn if running from the blueprint repo directory itself
  if [ "$(pwd)" = "$SCRIPT_DIR" ]; then
    log_warn "You're in the blueprint repo directory."
    log_warn "That's fine: CLAUDE.md installs to ${CLAUDE_DIR}/CLAUDE.md (global), not here."
    echo ""
  fi
}

# ============================================================
# Preset Selection
# ============================================================

select_preset() {
  if [ -n "$PRESET" ]; then return 0; fi

  echo "  Choose a preset:"
  echo ""
  echo "    1) Minimal   : CLAUDE.md + 2 hooks (config protection, edit verification)"
  echo "    2) Standard  : + 5 more hooks, 2 agents, settings.json"
  echo "    3) Core      : + 2 review agents, 6 universal skills, 2 path-scoped rules"
  echo "    4) Full      : + all 12 agents, 22 skills, 6 rules (everything)"
  echo ""
  echo "  Not sure? Start with Standard or Core. You can run this script again to add more later."
  echo ""
  # Read the menu choice. A failed read (EOF / no input on a non-TTY) exits cleanly
  # instead of hanging; piped input (e.g. `echo 3 | setup.sh`) still works because
  # read succeeds with the piped value.
  if ! read -r -p "  Select [1/2/3/4]: " choice; then
    log_error "No preset selected (no input / EOF). Pass --preset=minimal|standard|core|full (or --yes)."
    exit 1
  fi

  case "$choice" in
    1) PRESET="minimal" ;;
    2) PRESET="standard" ;;
    3) PRESET="core" ;;
    4) PRESET="full" ;;
    *) log_error "Invalid choice. Please enter 1, 2, 3, or 4."; exit 1 ;;
  esac
  echo ""
}

# ============================================================
# Installation
# ============================================================

create_directories() {
  local dirs=("${CLAUDE_DIR}/hooks" "${CLAUDE_DIR}/agents" "${CLAUDE_DIR}/skills" "${CLAUDE_DIR}/rules" "$BACKUP_DIR")

  for dir in "${dirs[@]}"; do
    if [ "$DRY_RUN" = true ]; then
      # Full if/then, since a bare `[ ! -d ] && cmd` returns 1 when the dir exists,
      # and as the loop body's last statement that aborts the whole script under `set -e`.
      if [ ! -d "$dir" ]; then
        log_dry "Would create: $dir"
      fi
    else
      if [ ! -d "$dir" ]; then
        mkdir -p "$dir"
        log_ok "Created: $dir"
      fi
    fi
  done
}

# The hook files this preset installs, into PRESET_HOOKS. The dry-run prune preview
# reads the same list, so the preview and the real install cannot disagree.
set_preset_hooks() {
  PRESET_HOOKS=("${MINIMAL_HOOKS[@]}")
  if [[ "$PRESET" == "standard" || "$PRESET" == "core" || "$PRESET" == "full" ]]; then
    PRESET_HOOKS+=("${STANDARD_HOOKS[@]}")
  fi
  if [ "$PRESET" = "full" ]; then
    PRESET_HOOKS+=("${FULL_HOOKS[@]}")
  fi
}

install_hooks() {
  set_preset_hooks

  echo ""
  log_info "Installing hooks (${#PRESET_HOOKS[@]} files)..."
  for hook in "${PRESET_HOOKS[@]}"; do
    safe_copy "${SCRIPT_DIR}/hooks/${hook}" "${CLAUDE_DIR}/hooks/${hook}" "hook"
  done
}

install_agents() {
  local agents=()

  if [[ "$PRESET" == "standard" || "$PRESET" == "core" || "$PRESET" == "full" ]]; then
    agents+=("${STANDARD_AGENTS[@]}")
  fi
  # Core-only: security-reviewer + qa-tester. Full gets these via FULL_AGENTS instead,
  # so this rung must NOT fire for full (it would install them twice).
  if [ "$PRESET" = "core" ]; then
    agents+=("${CORE_AGENTS[@]}")
  fi
  if [ "$PRESET" = "full" ]; then
    agents+=("${FULL_AGENTS[@]}")
  fi

  if [ ${#agents[@]} -eq 0 ]; then return 0; fi

  echo ""
  log_info "Installing agents (${#agents[@]} files)..."
  for agent in "${agents[@]}"; do
    safe_copy "${SCRIPT_DIR}/agents/${agent}" "${CLAUDE_DIR}/agents/${agent}" "agent"
  done
}

install_skills() {
  local skills=()
  if [ "$PRESET" = "core" ]; then
    skills=("${CORE_SKILLS[@]}")
  elif [ "$PRESET" = "full" ]; then
    skills=("${SKILL_DIRS[@]}")
  else
    return 0   # minimal/standard install no skills; explicit 0 so `set -e` doesn't abort
  fi

  echo ""
  log_info "Installing skills (${#skills[@]} skills)..."
  for skill in "${skills[@]}"; do
    safe_copy "${SCRIPT_DIR}/skills/${skill}/SKILL.md" "${CLAUDE_DIR}/skills/${skill}/SKILL.md" "skill"
  done
}

install_rules() {
  local rules=()
  if [ "$PRESET" = "core" ]; then
    rules=("${CORE_RULES[@]}")
  elif [ "$PRESET" = "full" ]; then
    rules=("${RULE_FILES[@]}")
  else
    return 0   # minimal/standard install no rules; explicit 0 so `set -e` doesn't abort
  fi

  echo ""
  log_info "Installing rules (${#rules[@]} files)..."
  for rule in "${rules[@]}"; do
    safe_copy "${SCRIPT_DIR}/rules/${rule}" "${CLAUDE_DIR}/rules/${rule}" "rule"
  done
}

install_settings() {
  # Every preset gets a settings.json so its installed hooks are actually wired
  # (minimal previously returned early, leaving its 2 hooks copied but never fired).
  # We ship ONE template and prune it down to the hooks this preset installed
  # (prune_settings_to_installed_hooks), so the wiring always matches reality.
  local src="${SCRIPT_DIR}/examples/settings-template.json"
  local dst="${CLAUDE_DIR}/settings.json"

  echo ""
  if [ "$DRY_RUN" = true ]; then
    preview_settings "$src" "$dst"
    return 0
  fi

  if [ ! -f "$dst" ]; then
    cp "$src" "$dst"
    log_ok "Created: settings.json"
    prune_settings_to_installed_hooks "$dst"
    return
  fi

  # Existing settings.json: try merge, fallback to template copy
  log_info "Existing settings.json found. Attempting merge..."
  find_python
  if [ -n "$PY_BIN" ]; then
    # Stop before the backup and the merge when the file does not parse: the merge
    # cannot keep what it cannot read, and a Python traceback tells the user nothing.
    local json_err
    json_err="$(json_error "$dst")"
    if [ -n "$json_err" ]; then
      log_error "Existing settings.json is not valid JSON: ${json_err}"
      log_error "Nothing in settings.json was changed. Fix the file or move it aside, then re-run. ./setup.sh --doctor checks the rest of the install."
      exit 1
    fi
    backup_file "$dst"
    merge_settings "$dst" "$src" "$dst"
    log_ok "Merged settings.json (hooks, env, permissions)"
    prune_settings_to_installed_hooks "$dst"
  else
    backup_file "$dst"
    log_warn "Python not found. Cannot auto-merge settings.json."
    cp "$src" "${dst}.blueprint-template"
    log_info "Saved template as: settings.json.blueprint-template"
    log_info "Manually merge hooks/permissions from the template into your existing settings.json."
  fi
}

# precheck_settings: a real run stops HERE, before it copies anything, when an existing
# settings.json does not parse. Stopping later (in install_settings) would leave hooks
# copied but unwired and placeholders unreplaced.
precheck_settings() {
  local dst="${CLAUDE_DIR}/settings.json" json_err
  if [ "$DRY_RUN" = true ] || [ ! -f "$dst" ]; then return 0; fi
  find_python
  if [ -z "$PY_BIN" ]; then return 0; fi
  json_err="$(json_error "$dst")"
  if [ -n "$json_err" ]; then
    log_error "Existing settings.json is not valid JSON: ${json_err}"
    log_error "Nothing was installed and settings.json was not changed. Fix the file or move it aside, then re-run. ./setup.sh --doctor checks the rest of the install."
    exit 1
  fi
  json_err="$(merge_error "$dst" "${SCRIPT_DIR}/examples/settings-template.json")"
  if [ -n "$json_err" ]; then
    log_error "Existing settings.json parses, but setup.sh cannot merge into it: ${json_err}"
    log_error "Nothing was installed and settings.json was not changed. Compare its hooks, env and permissions blocks with examples/settings-template.json, then re-run."
    exit 1
  fi
}

# merge_error <existing> <template>: run the merge into a scratch file and print the
# Python error's last line when it fails (a block of the wrong shape, such as
# "env": 5), or nothing when it would succeed. Needs PY_BIN. Writes only the scratch dir.
merge_error() {
  local scratch rc=0
  scratch="$(mktemp -d "${TMPDIR:-/tmp}/ccb-merge.XXXXXX")"
  merge_settings "$1" "$2" "${scratch}/settings.json" 2>"${scratch}/err" || rc=$?
  if [ "$rc" -ne 0 ]; then
    tr -d '\r' < "${scratch}/err" | sed -n '$p'
  fi
  rm -rf "$scratch"
}

# json_error <file>: print why <file> is not a valid settings object, or nothing when
# it is. Needs PY_BIN. Read-only.
json_error() {
  # tr: native Windows Python writes CRLF, and bash keeps the CR in $(...).
  "$PY_BIN" -I - "$1" << 'PYJSONCHK' | tr -d '\r'
import json, sys
try:
    with open(sys.argv[1], encoding="utf-8-sig") as f:
        data = json.load(f)
except (OSError, ValueError) as e:  # JSONDecodeError and UnicodeDecodeError are ValueErrors
    print(e)
else:
    if not isinstance(data, dict):
        print("the top level is a JSON %s, not an object" % type(data).__name__)
PYJSONCHK
}

# merge_settings <existing> <template> <out>: merge the template into <existing> and
# write the result to <out>, atomically. <out> may be <existing> itself (a real run)
# or a scratch file (the dry-run preview). <existing> must already parse (json_error).
merge_settings() {
  "$PY_BIN" -I - "$1" "$2" "$3" << 'PYMERGE'
import json, os, sys

existing_path, template_path, out_path = sys.argv[1], sys.argv[2], sys.argv[3]

with open(existing_path, encoding="utf-8-sig") as f:
    existing = json.load(f)
with open(template_path, encoding="utf-8-sig") as f:
    template = json.load(f)

# Merge hooks. The Claude Code schema makes each event a LIST of matcher-blocks:
#   "hooks": { "PreToolUse": [ { "matcher": "Bash", "hooks": [ {type, command|prompt} ] } ] }
# So we merge per matcher-block (keyed by its "matcher"), and within a matched block we
# append inner hooks not already present, keyed by (type, command|prompt) so command and
# prompt hooks both dedup correctly. This makes re-running the installer idempotent.
def hook_key(h):
    # Stable identity for an inner hook entry: its command, else its prompt, else its type.
    return (h.get("type", ""), h.get("command", h.get("prompt", "")))

# Before v1.8.0 the note after a compaction named a snapshot file that all sessions shared.
# The merge below compares whole commands, so without this an upgrade would keep that note and
# add the new one beside it. Only our exact old text is replaced: a note you edited stays.
OLD_TAIL = "4) If ~/.claude/precompact-state.json or ~/.claude/session-checkpoint.txt exists (the full and standard presets write them), read it before continuing."
NEW_TAIL = "4) If the summary names a state snapshot, or ~/.claude/session-checkpoint.txt exists (the full and standard presets write them), read it before continuing."
if isinstance(existing.get("hooks"), dict):
    starts = existing["hooks"].get("SessionStart")
    notes = {h["command"] for b in template.get("hooks", {}).get("SessionStart", []) for h in b.get("hooks", []) if "command" in h}
    for block in starts if isinstance(starts, list) else []:
        for h in (block.get("hooks") or []) if isinstance(block, dict) else []:
            if isinstance(h, dict) and isinstance(h.get("command"), str):
                renewed = h["command"].replace(OLD_TAIL, NEW_TAIL)
                if renewed in notes:
                    h["command"] = renewed

if "hooks" in template:
    if "hooks" not in existing or not isinstance(existing.get("hooks"), dict):
        existing["hooks"] = {}
    for event, tmpl_blocks in template["hooks"].items():
        # Each event value is a list of matcher-blocks.
        if not isinstance(tmpl_blocks, list):
            continue
        if event not in existing["hooks"] or not isinstance(existing["hooks"][event], list):
            existing["hooks"][event] = []
        existing_blocks = existing["hooks"][event]
        # Index existing matcher-blocks by their matcher (default "" = no matcher).
        by_matcher = {b.get("matcher", ""): b for b in existing_blocks if isinstance(b, dict)}
        for tblock in tmpl_blocks:
            if not isinstance(tblock, dict):
                continue
            m = tblock.get("matcher", "")
            if m not in by_matcher:
                existing_blocks.append(tblock)
                by_matcher[m] = tblock
            else:
                eblock = by_matcher[m]
                seen = {hook_key(h) for h in eblock.get("hooks", []) if isinstance(h, dict)}
                for h in tblock.get("hooks", []):
                    if isinstance(h, dict) and hook_key(h) not in seen:
                        eblock.setdefault("hooks", []).append(h)
                        seen.add(hook_key(h))

# Merge env: add keys that don't exist
if "env" in template:
    if "env" not in existing:
        existing["env"] = {}
    for k, v in template["env"].items():
        if k not in existing["env"]:
            existing["env"][k] = v

# Add statusLine if the template defines one and the user has none (don't overwrite theirs).
# Placed before the prune pass so a preset that didn't install status-line.sh still drops it.
if "statusLine" in template and "statusLine" not in existing:
    existing["statusLine"] = template["statusLine"]

# Merge permissions.allow: append entries not present
if "permissions" in template and "allow" in template["permissions"]:
    if "permissions" not in existing:
        existing["permissions"] = {}
    if "allow" not in existing["permissions"]:
        existing["permissions"]["allow"] = []
    existing_perms = set(existing["permissions"]["allow"])
    for perm in template["permissions"]["allow"]:
        if perm not in existing_perms:
            existing["permissions"]["allow"].append(perm)

# Merge permissions.ask the same way, but the user's own decision wins: a rule they already
# have in allow or deny is not added to ask.
if "permissions" in template and "ask" in template["permissions"]:
    perms = existing.setdefault("permissions", {})
    for key in ("allow", "ask", "deny"):
        if not isinstance(perms.get(key, []), list):
            raise TypeError("permissions.%s is not a list" % key)
    decided = {p for key in ("allow", "ask", "deny") for p in perms.get(key, []) if isinstance(p, str)}
    new_rules = [p for p in template["permissions"]["ask"] if p not in decided]
    if new_rules:
        perms.setdefault("ask", []).extend(new_rules)

# Atomic write: temp file + os.replace, so a crash mid-write can't truncate the
# user's settings.json (install_settings also keeps a backup as a second safety net).
tmp_path = out_path + ".tmp"
with open(tmp_path, "w") as f:
    json.dump(existing, f, indent=2)
    f.write("\n")
os.replace(tmp_path, out_path)
PYMERGE
}

# preview_settings <template> <settings>: the --dry-run view of install_settings. Runs
# the same merge and prune into a scratch file outside ~/.claude and prints the change
# as a unified diff on stdout. Writes nothing under ~/.claude.
preview_settings() {
  local src="$1" dst="$2"
  if [ ! -f "$dst" ]; then
    log_dry "Would create settings.json from settings-template.json, wired to this preset's hooks only"
    return 0
  fi
  find_python
  if [ -z "$PY_BIN" ]; then
    log_dry "Python not found: a real run would save the template as settings.json.blueprint-template for a manual merge, and leave settings.json as it is"
    return 0
  fi
  local json_err
  json_err="$(json_error "$dst")"
  if [ -n "$json_err" ]; then
    log_warn "Existing settings.json is not valid JSON: ${json_err}"
    log_warn "A real run would stop before installing anything, and change nothing. Fix the file first; ./setup.sh --doctor checks the rest."
    return 0
  fi
  json_err="$(merge_error "$dst" "$src")"
  if [ -n "$json_err" ]; then
    log_warn "Existing settings.json parses, but setup.sh cannot merge into it: ${json_err}"
    log_warn "A real run would stop before installing anything, and change nothing. Compare its hooks, env and permissions blocks with examples/settings-template.json."
    return 0
  fi

  CCB_TMP="$(mktemp -d "${TMPDIR:-/tmp}/ccb-dryrun.XXXXXX")"
  trap 'rm -rf "${CCB_TMP:-}"' EXIT
  merge_settings "$dst" "$src" "${CCB_TMP}/settings.json"
  # Nothing is copied in a dry run, so judge the prune against the hooks that would be
  # present AFTER this run: the ones already installed plus this preset's list.
  set_preset_hooks
  prune_settings_to_installed_hooks "${CCB_TMP}/settings.json" "$(printf '%s,' "${PRESET_HOOKS[@]}")"

  # tr: native Windows Python writes CRLF; the diff is meant to read the same everywhere.
  "$PY_BIN" -I - "$dst" "${CCB_TMP}/settings.json" << 'PYDIFF' | tr -d '\r'
import difflib, sys
now_path, after_path = sys.argv[1], sys.argv[2]
with open(now_path, encoding="utf-8-sig") as f:
    now = f.read().splitlines()
with open(after_path, encoding="utf-8-sig") as f:
    after = f.read().splitlines()
try:
    sys.stdout.reconfigure(errors="backslashreplace")  # a non-ASCII line must not crash a preview
except AttributeError:
    pass
if now == after:
    print("  [DRY]   No changes to settings.json (it already matches what this preset writes)")
else:
    print("  [DRY]   Would change settings.json as below, if you accept the new hook files (unified diff; + added, - removed):")
    for line in difflib.unified_diff(now, after, "settings.json (now)", "settings.json (after setup)", lineterm=""):
        print(line)
PYDIFF
  rm -rf "$CCB_TMP"
  CCB_TMP=""
}

# Remove command-hook entries that reference a blueprint hook script NOT installed
# under <claude>/hooks/ (e.g. FULL-only hooks wired by the shared template on a core
# install). Prunes now-empty matcher-blocks and now-empty events. Prompt-type hooks
# (no file) are always kept; user hooks pointing outside <claude>/hooks/ are untouched.
#
# prune_settings_to_installed_hooks <settings> [<present hooks>]
# With the second argument (a comma-separated list of hook file names, used by the
# dry-run preview), a hook also counts as installed when it is on that list, and the
# prune is silent.
prune_settings_to_installed_hooks() {
  local settings="$1" present="${2:-}" mode="apply"
  [ $# -ge 2 ] && mode="preview"
  find_python
  [ -n "$PY_BIN" ] || return 0
  "$PY_BIN" -I - "$settings" "${CLAUDE_DIR}/hooks" "$mode" "$present" "${SCRIPT_DIR}/hooks" << 'PYPRUNE'
import json, os, re, sys

settings_path, hooks_dir, mode, present, shipped_dir = sys.argv[1:6]
also_present = {n for n in present.split(",") if n}
try:
    with open(settings_path, encoding="utf-8-sig") as f:
        data = json.load(f)
except Exception:
    sys.exit(0)  # nothing safe to do; leave as-is

hooks = data.get("hooks")
if not isinstance(hooks, dict):
    sys.exit(0)

# Match a script under the user's own <claude>/hooks/ and grab its basename. A project's
# .claude/hooks/ or any other hooks/ folder is not ours and never matches.
ROOTS = ["$HOME/.claude", "${HOME}/.claude", "~/.claude", os.path.dirname(hooks_dir.replace("\\", "/"))]
# The whole command must be that one script, as the template writes it. A longer command
# is something the user put together, even when it names a blueprint script.
HOOKS_REF = re.compile(r'\s*(?:(?:bash|sh)\s+)?(?:%s)/hooks/([^\s/;&|()<>]+\.sh)\s*' % "|".join(map(re.escape, ROOTS)))

def keep(inner):
    # Keep anything without a command (prompt-type hooks have no file dependency).
    cmd = inner.get("command") if isinstance(inner, dict) else None
    if not cmd or not isinstance(cmd, str):
        return True  # also a non-string command: not a blueprint hook path, leave it
    plain = cmd.replace("\\", "/").replace('"', "").replace("'", "")
    m = HOOKS_REF.fullmatch(plain)
    # Only a script the blueprint ships can be "not installed". Anything else is the user's.
    if not m or not os.path.isfile(os.path.join(shipped_dir, m.group(1))):
        return True
    name = m.group(1)
    return name in also_present or os.path.isfile(os.path.join(hooks_dir, name))

# notify-file-changed.sh ran with "async": true before v1.8.0, and the merge leaves a hook that is
# already wired as it is. The new script must run in the foreground to reach Claude in time; the old
# one reaches Claude only in the background. So drop async only when the new script is the installed one.
NOTIFY = "notify-file-changed.sh"
foreground = NOTIFY in also_present
if mode == "apply":
    try:
        with open(os.path.join(hooks_dir, NOTIFY), encoding="utf-8", errors="replace") as f:
            foreground = "additionalContext" in f.read()
    except OSError:
        foreground = False
blocks = hooks.get("PostToolUse")
for block in blocks if foreground and isinstance(blocks, list) else []:
    inner = block.get("hooks") if isinstance(block, dict) else None
    for h in inner if isinstance(inner, list) else []:
        if isinstance(h, dict) and ("/.claude/hooks/" + NOTIFY) in str(h.get("command")).replace("\\", "/"):
            h.pop("async", None)

removed = 0
for event in list(hooks.keys()):
    blocks = hooks[event]
    if not isinstance(blocks, list):
        continue
    new_blocks = []
    for block in blocks:
        if not isinstance(block, dict):
            new_blocks.append(block)
            continue
        inner = block.get("hooks", [])
        if isinstance(inner, list):
            kept = [h for h in inner if keep(h)]
            removed += len(inner) - len(kept)
            block["hooks"] = kept
            if not kept:
                continue  # drop matcher-block with no remaining hooks
        new_blocks.append(block)
    if new_blocks:
        hooks[event] = new_blocks
    else:
        del hooks[event]  # drop event with no remaining matcher-blocks

# statusLine is a separate top-level key, not under "hooks", but it also references a
# hook script (status-line.sh, FULL-only). Drop it if its script wasn't installed.
sl = data.get("statusLine")
if isinstance(sl, dict) and not keep(sl):
    del data["statusLine"]
    removed += 1

tmp_path = settings_path + ".tmp"
with open(tmp_path, "w") as f:
    json.dump(data, f, indent=2)
    f.write("\n")
os.replace(tmp_path, settings_path)  # atomic: never leave a half-written settings.json

if removed and mode == "apply":
    print("  [OK]    Pruned %d hook(s) not installed by this preset" % removed)
PYPRUNE
}

offer_claude_md() {
  echo ""
  # CLAUDE.md installs globally to ~/.claude/CLAUDE.md so its behavioral rules
  # apply to every project on this machine. If one already exists (e.g. your own
  # customized rules), safe_copy shows the diff, prompts, and backs it up first.
  # confirm() answers Yes when there is no terminal, for example when an AI agent
  # runs the installer. A CLAUDE.md the user wrote is not replaced on that Yes.
  local own="${CLAUDE_DIR}/CLAUDE.md" keep_own=false
  if [ -e "$own" ] && [ "$AUTO_YES" != true ] && ! [ -t 0 ] && ! diff -q "${SCRIPT_DIR}/CLAUDE.md" "$own" >/dev/null 2>&1; then
    keep_own=true
  fi

  if [ "$DRY_RUN" = true ]; then
    if [ "$keep_own" = true ]; then
      log_dry "Would keep your CLAUDE.md (no terminal to ask). --yes replaces it after a backup."
    else
      log_dry "Would copy CLAUDE.md to ${CLAUDE_DIR}/CLAUDE.md (applies to every project)"
    fi
    return
  fi

  if [ "$keep_own" = true ]; then
    log_skip "Kept your CLAUDE.md (no terminal to ask). Add --yes to replace it; a backup is made."
    SKIPPED=$((SKIPPED + 1))
    return
  fi

  if confirm "Copy CLAUDE.md to ${CLAUDE_DIR}/CLAUDE.md (applies to every project)?"; then
    safe_copy "${SCRIPT_DIR}/CLAUDE.md" "${CLAUDE_DIR}/CLAUDE.md" "claudemd"
    log_info "CLAUDE.md is global: its four behavioral rules now apply to every project you open."
  else
    if [ -e "${CLAUDE_DIR}/CLAUDE.md" ]; then
      log_skip "Skipped CLAUDE.md. Your own file is unchanged; add the rules you want from ${SCRIPT_DIR}/CLAUDE.md to it."
    else
      log_skip "Skipped CLAUDE.md. Install later: cp ${SCRIPT_DIR}/CLAUDE.md ${CLAUDE_DIR}/CLAUDE.md"
    fi
  fi
}

# ============================================================
# Placeholder Replacement
# ============================================================

replace_placeholders() {
  if [ "$DRY_RUN" = true ]; then
    echo ""
    log_dry "Would prompt for placeholder variables and replace in installed files"
    return
  fi

  # Memory enablement (hybrid prompt, Y/n default Y)
  echo ""
  log_info "Memory persistence is an opt-in feature."
  log_info "When enabled, Claude remembers preferences, decisions, and session"
  log_info "context across sessions on this machine. Memory lives in ${SCRIPT_DIR}/memory/"
  log_info "Session, reminders, and diary are git-ignored (won't leak if you push"
  log_info "your fork); preferences/identity/decisions stay tracked by default."
  echo ""
  if [ "$AUTO_YES" = true ] || ! [ -t 0 ]; then
    memory_choice="Y"   # --yes / non-TTY: default memory on, don't block on read (EOF would abort under set -e)
  else
    read -r -p "  Enable persistent memory? [Y/n]: " memory_choice
  fi
  memory_choice="${memory_choice:-Y}"
  if [[ "$memory_choice" =~ ^[Yy] ]]; then
    log_ok "Memory enabled. session + reminders + diary are git-ignored; preferences/identity/decisions stay tracked unless you uncomment them in memory/.gitignore."
    rm -f "${CLAUDE_DIR}/.memory-disabled" 2>/dev/null || true
    # Seed personal session/reminders files from the tracked .example templates
    # (only if the real, git-ignored file does not already exist; never overwrite).
    for mem in session reminders; do
      mem_real="${SCRIPT_DIR}/memory/core/${mem}.md"
      mem_tmpl="${SCRIPT_DIR}/memory/core/${mem}.md.example"
      if [ ! -f "$mem_real" ] && [ -f "$mem_tmpl" ]; then
        if cp "$mem_tmpl" "$mem_real"; then
          log_info "Seeded memory/core/${mem}.md from template (this file is git-ignored)."
        else
          log_warn "Could not seed memory/core/${mem}.md (copy failed); create it manually if needed."
        fi
      fi
    done
  else
    log_info "Memory disabled. Skills load-session/save-session/save-diary/session-end will be no-ops."
    touch "${CLAUDE_DIR}/.memory-disabled" 2>/dev/null || true
  fi

  # Check if any installer-replaceable placeholders exist in installed files
  if ! grep -rqE '\{PROJECTS_ROOT\}|\{CLAUDE_CONFIG_PATH\}|\{USER_NAME\}|\{MEMORY_MD_PATH\}' "${CLAUDE_DIR}/" 2>/dev/null; then
    return
  fi

  echo ""
  log_info "Some installed files contain placeholder variables."
  echo ""

  if ! confirm "Replace placeholder variables now? (You can do this later manually)"; then
    log_info "Skipped. Replace later with: grep -r '{PROJECTS_ROOT}' ~/.claude/"
    return
  fi

  # Auto-detect what we can
  local claude_config_path user_name projects_root memory_md_path
  claude_config_path="$(normalize_path_for_json "$CLAUDE_DIR")"
  user_name="$(git config user.name 2>/dev/null || whoami)"
  # Global auto-memory index, derived from the config path (see skills/README.md).
  memory_md_path="${claude_config_path}/memory/MEMORY.md"

  echo ""
  if [ "$AUTO_YES" = true ] || ! [ -t 0 ]; then
    # --yes / non-TTY: accept the auto-detected name + default projects root, don't block on read.
    projects_root="$HOME/projects"
  else
    read -r -p "  Your name [$user_name]: " input
    user_name="${input:-$user_name}"

    read -r -p "  Projects root directory [~/projects]: " input
    projects_root="${input:-$HOME/projects}"
  fi
  projects_root="$(normalize_path_for_json "$projects_root")"

  echo ""

  # Replace in all files under ~/.claude/ (not the repo)
  local target_dirs=("${CLAUDE_DIR}/hooks" "${CLAUDE_DIR}/agents" "${CLAUDE_DIR}/skills" "${CLAUDE_DIR}/rules")
  for dir in "${target_dirs[@]}"; do
    [ ! -d "$dir" ] && continue
    find "$dir" -type f \( -name '*.md' -o -name '*.sh' \) 2>/dev/null | while read -r file; do
      sed_inplace "s|{CLAUDE_CONFIG_PATH}|${claude_config_path}|g" "$file" 2>/dev/null || true
      sed_inplace "s|{USER_NAME}|${user_name}|g" "$file" 2>/dev/null || true
      sed_inplace "s|{PROJECTS_ROOT}|${projects_root}|g" "$file" 2>/dev/null || true
      sed_inplace "s|{MEMORY_MD_PATH}|${memory_md_path}|g" "$file" 2>/dev/null || true
    done
  done

  log_ok "Placeholder variables replaced"
}

# ============================================================
# Post-Install Verification
# ============================================================

verify_installation() {
  echo ""
  echo "  Verification"
  echo "  ------------"

  # Syntax check hooks
  local hook_errors=0
  for hook_file in "${CLAUDE_DIR}"/hooks/*.sh; do
    [ ! -f "$hook_file" ] && continue
    if ! bash -n "$hook_file" 2>/dev/null; then
      log_warn "Syntax error: $(basename "$hook_file")"
      hook_errors=$((hook_errors + 1))
    fi
  done
  if [ "$hook_errors" -eq 0 ]; then
    log_ok "All hooks pass syntax check"
  fi

  # Validate settings.json
  if [ -f "${CLAUDE_DIR}/settings.json" ]; then
    find_python
    if [ -n "$PY_BIN" ]; then
      if "$PY_BIN" -I -m json.tool "${CLAUDE_DIR}/settings.json" >/dev/null 2>&1; then
        log_ok "settings.json is valid JSON"
      else
        log_warn "settings.json has JSON syntax errors"
      fi
    fi
  fi

  # Check for unreplaced placeholders in the files this installer writes.
  # Guard the GREP itself with `|| true` INSIDE the pipeline (placeholder_scan does):
  # under `set -euo pipefail` a no-match grep exits 1, which fails the whole pipeline
  # and aborts the command substitution (set -e).
  local remaining
  remaining="$(placeholder_scan -ho | wc -l | tr -d '[:space:]')"
  remaining="${remaining:-0}"
  if [ "$remaining" -gt 0 ]; then
    log_warn "${remaining} unreplaced placeholder(s) remain. Run: ./setup.sh --doctor (it names the files)"
  else
    log_ok "No unreplaced placeholders"
  fi
}

# The installer-replaceable placeholders. {BOILERPLATE_NAME} is intentionally not one:
# the user sets it in their own copy of the scaffold-project skill (it names THEIR
# template repo, e.g. "nuxt-boilerplate"), so it is not an installer responsibility,
# and checking it would be a permanent false alarm.
PLACEHOLDER_RE='\{(PROJECTS_ROOT|CLAUDE_CONFIG_PATH|USER_NAME|MEMORY_MD_PATH)\}'

# placeholder_scan <grep flags>: grep the files this installer writes for placeholders.
# Scoped to CLAUDE.md, settings.json and the four component folders, never all of
# ~/.claude: that also holds backups (old copies that still carry placeholders),
# session transcripts and other tools' files, none of which the installer owns.
placeholder_scan() {
  local paths=() p
  for p in CLAUDE.md settings.json hooks agents skills rules; do
    if [ -e "${CLAUDE_DIR}/${p}" ]; then paths+=("${CLAUDE_DIR}/${p}"); fi
  done
  if [ "${#paths[@]}" -eq 0 ]; then return 0; fi
  grep -rE "$1" "$PLACEHOLDER_RE" "${paths[@]}" 2>/dev/null || true
}

# ============================================================
# Doctor (read-only health report)
# ============================================================
#
# --doctor checks the install under ~/.claude and the tools it needs, and writes
# nothing (no backup, no temp file, no Python bytecode). The report goes to stdout.
# Exit 1 when any check FAILs; WARN lines (optional tools) do not change the exit code.

DOCTOR_FAILS=0
DOCTOR_WARNS=0
doc_ok()   { echo "  [OK]    $*"; }
doc_info() { echo "  [INFO]  $*"; }
doc_warn() { echo "  [WARN]  $*"; DOCTOR_WARNS=$((DOCTOR_WARNS + 1)); }
doc_fail() { echo "  [FAIL]  $*"; DOCTOR_FAILS=$((DOCTOR_FAILS + 1)); }

run_doctor() {
  local settings="${CLAUDE_DIR}/settings.json" hooks_dir="${CLAUDE_DIR}/hooks"
  local py_ok=false kind rest f err n report

  echo "  Doctor: read-only health check of ${CLAUDE_DIR} (changes nothing)"
  echo ""
  echo "  Prerequisites"
  echo "  -------------"
  doc_ok "bash ${BASH_VERSION}"

  find_python
  if [ -z "$PY_BIN" ]; then
    doc_fail "No working Python 3: none of python3, python, py ran and reported version 3 (a python3 under WindowsApps that exits at once is the Windows Store stub). The hooks that read JSON and the settings.json merge need it."
  else
    py_ok=true
    doc_ok "Python 3: ${PY_BIN} ($("$PY_BIN" -I -c 'import platform; print(platform.python_version())' 2>/dev/null | tr -d '\r'))"
  fi

  if command -v git >/dev/null 2>&1; then
    doc_ok "git: $(git --version 2>/dev/null || echo found)"
  else
    doc_warn "git not found. pre-commit-secret-scan.sh reads the staged diff with git."
  fi

  if command -v gitleaks >/dev/null 2>&1; then
    doc_ok "gitleaks: found (pre-commit-secret-scan.sh uses it)"
  elif [ -f "${hooks_dir}/pre-commit-secret-scan.sh" ]; then
    doc_warn "gitleaks not found. pre-commit-secret-scan.sh is installed and lets every commit through without it."
  else
    doc_info "gitleaks not found (optional: only pre-commit-secret-scan.sh uses it, and it is not installed)"
  fi

  echo ""
  echo "  Install"
  echo "  -------"
  if [ ! -f "$settings" ] && [ -z "$(ls -A "$hooks_dir" 2>/dev/null)" ]; then
    doc_info "Blueprint not installed in ${CLAUDE_DIR} (no settings.json and no hooks). Run ./setup.sh to install."
  else
    # settings.json: parses, and every script a hook runs exists.
    if [ ! -f "$settings" ]; then
      doc_warn "No settings.json, so none of the installed hooks is wired. Re-run ./setup.sh with your preset."
    elif [ "$py_ok" != true ]; then
      doc_info "settings.json not checked (it needs Python 3, see above)"
    else
      err="$(json_error "$settings")"
      if [ -n "$err" ]; then
        doc_fail "settings.json is not valid JSON: ${err}"
      else
        doc_ok "settings.json parses"
        # Captured, not read from a process substitution: a crash in the report must
        # FAIL, not leave an empty report that reads as "nothing missing".
        if ! report="$(doctor_settings_report "$settings" 2>/dev/null)"; then
          doc_fail "settings.json: its hooks have a shape this check could not read, so the scripts they run were not checked"
          report=""
        fi
        while IFS="$(printf '\t')" read -r kind rest; do
          case "$kind" in
            MISSING)   doc_fail "settings.json: ${rest}, a script that does not exist" ;;
            BADSHAPE)  doc_fail "settings.json: ${rest}" ;;
            BOM)       doc_warn "settings.json starts with a UTF-8 byte order mark. setup.sh reads it, but other JSON readers may not; save it as UTF-8 without one." ;;
            CHECKED)
              if [ "$rest" = 0 ]; then
                doc_info "settings.json: no hook command runs a script file"
              else
                doc_ok "settings.json: ${rest} referenced hook script(s) found"
              fi ;;
            UNCHECKED) doc_info "settings.json: ${rest} hook command(s) use a path this check cannot resolve (a variable other than HOME, or a relative path); not checked" ;;
            PLUGIN_DOUBLE) doc_warn "The enabled blueprint-guards plugin ships ${rest}, which settings.json also wires, so each runs twice (Claude Code does not deduplicate a plugin's hook against yours). Pick one path: remove those hooks from settings.json, or disable the plugin." ;;
            SKILL_DOUBLE) doc_warn "The enabled faizkhairi-claude-code-blueprint plugin (blueprint-skills in v1.7.0) ships ${rest}, which is also in ~/.claude/skills, so Claude Code lists each twice. Keep one: delete that folder in ~/.claude/skills, or, if you changed your copy, keep it and disable the plugin." ;;
            PLUGIN)    doc_info "blueprint-guards plugin enabled; settings.json wires none of its guards" ;;
          esac
        done <<EOF
$report
EOF
      fi
    fi

    # Installed hook scripts: shell syntax (bash -n) and Python syntax (compiled in
    # memory, never py_compile, which would write a __pycache__ folder).
    n=0
    for f in "${hooks_dir}"/*.sh; do
      [ -f "$f" ] || continue
      n=$((n + 1))
      if ! err="$(bash -n "$f" 2>&1)"; then
        # bash prefixes the message with the script's full path; the line already names
        # the hook, and the path would put the home directory in a report people paste.
        err="$(printf '%s' "$err" | head -1)"
        doc_fail "hooks/$(basename "$f") fails bash -n: ${err#"$f": }"
      fi
    done
    if [ "$py_ok" = true ]; then
      for f in "${hooks_dir}"/*.py; do
        [ -f "$f" ] || continue
        n=$((n + 1))
        # Only a caught error counts: a SyntaxWarning (valid Python) is silenced, and
        # stderr is dropped so a crash of the check itself is not read as the file's error.
        err="$("$PY_BIN" -I -c 'import os, sys, warnings
warnings.simplefilter("ignore")
p = sys.argv[1]
try:
    with open(p, encoding="utf-8") as fh:
        compile(fh.read(), os.path.basename(p), "exec")  # basename: no home path in the report
except (SyntaxError, ValueError, OSError) as e:
    print(e)' "$f" 2>/dev/null | tr -d '\r' || true)"
        if [ -n "$err" ]; then
          doc_fail "hooks/$(basename "$f") has a Python syntax error: ${err}"
        fi
      done
    fi
    doc_info "${n} hook script(s) syntax-checked"

    # Placeholders the installer should have replaced.
    local files count
    files="$(placeholder_scan -l | sed "s|^${CLAUDE_DIR}/||" | sort -u)"
    if [ -n "$files" ]; then
      count="$(printf '%s\n' "$files" | wc -l | tr -d '[:space:]')"
      doc_fail "Unreplaced placeholder in ${count} file(s): $(printf '%s\n' "$files" | head -5 | tr '\n' ' ')"
    else
      doc_ok "No unreplaced placeholders"
    fi
  fi

  doctor_old_settings "${CLAUDE_DIR}/settings.json"

  echo ""
  echo "  Result: ${DOCTOR_FAILS} FAIL, ${DOCTOR_WARNS} WARN"
  if [ "$DOCTOR_FAILS" -gt 0 ]; then
    echo "  See TROUBLESHOOTING.md, \"Run the doctor first\", for what each FAIL means."
  fi
}

# doctor_old_settings <settings>: what an install before v1.10.0 left in settings.json.
# A merge only adds entries, so re-running the installer does not remove these.
doctor_old_settings() {
  local f="$1" os
  [ -f "$f" ] || return 0
  os="$(detect_os)"
  if { [ "$os" = linux ] || [ "$os" = windows-wsl ]; } &&
    grep -qE '"CLAUDE_CODE_SUBPROCESS_ENV_SCRUB"[[:space:]]*:[[:space:]]*"?(1|true)' "$f"; then
    doc_warn "settings.json sets CLAUDE_CODE_SUBPROCESS_ENV_SCRUB. On Linux this can make git add -A fail, leave empty files in your project and ignore your permission mode. Remove that line unless you need it (docs/SETTINGS-GUIDE.md)."
  fi
  if grep -qE '^[[:space:]]*"__ [A-Z][^"]*__",?[[:space:]]*$' "$f"; then
    doc_warn "settings.json has heading lines such as \"__ RUNTIMES __\" inside a permission list. Claude Code reads them as rules; delete those lines."
  fi
  return 0
}

# doctor_settings_report <settings>: one tab-separated line per finding about the
# scripts the hooks in <settings> run. Read-only.
#   MISSING <where and path> | BADSHAPE <what> | CHECKED <n> | UNCHECKED <n>
#   PLUGIN_DOUBLE <guards> | PLUGIN | SKILL_DOUBLE <skills>
# PLUGIN_DOUBLE: enabledPlugins enables blueprint-guards@claude-code-blueprint and a
# hook here also runs one of the guards it ships, so that guard runs twice. PLUGIN:
# the plugin is enabled and no guard is wired here. SKILL_DOUBLE: faizkhairi-claude-code-blueprint is
# enabled and a skill it ships is also installed under ~/.claude/skills.
# A command's script is any token ending in .sh or .py. $HOME, ${HOME} and a leading
# ~ are expanded; a token still holding a variable, or relative, cannot be resolved
# from here and is counted as UNCHECKED rather than guessed at.
doctor_settings_report() {
  "$PY_BIN" -I - "$1" "$HOME" << 'PYDOCTOR' | tr -d '\r'
import json, os, re, sys

settings_path, home = sys.argv[1], sys.argv[2]
with open(settings_path, "rb") as f:
    if f.read(3) == b"\xef\xbb\xbf":
        print("BOM\t")
with open(settings_path, encoding="utf-8-sig") as f:
    data = json.load(f)

SCRIPT = re.compile(r'[^\s"\'`;|&()]+\.(?:sh|py)(?=$|[\s"\'`;|&()])')

def resolve(token):
    p = token
    for var in ("${HOME}", "$HOME"):
        p = p.replace(var, home)
    if p.startswith("~/"):
        p = home + p[1:]
    if os.name == "nt":
        m = re.match(r"^/([A-Za-z])/(.*)$", p)  # Git Bash style /c/some/dir path
        if m:
            p = m.group(1).upper() + ":/" + m.group(2)
    if "$" in p or not os.path.isabs(p):
        return None
    return p

# The hooks the blueprint-guards plugin ships (plugins/blueprint-guards/hooks/).
GUARDS = ("block-git-push.sh", "pre-commit-secret-scan.sh", "protect-config.sh", "protect-claude-settings.sh")
wired_guards = set()

checked = unchecked = 0
def check(where, cmd):
    global checked, unchecked
    if not isinstance(cmd, str):
        return
    for token in SCRIPT.findall(cmd):
        base = token.replace("\\", "/").rsplit("/", 1)[-1]
        if where != "statusLine" and base in GUARDS:
            wired_guards.add(base)
        path = resolve(token)
        if path is None:
            unchecked += 1
        elif os.path.isfile(path):
            checked += 1
        else:
            print("MISSING\t%s runs %s" % (where, token))

hooks = data.get("hooks", {})
if not isinstance(hooks, dict):
    print("BADSHAPE\t\"hooks\" is a JSON %s, not an object, so Claude Code cannot load any hook from it" % type(hooks).__name__)
    hooks = {}
for event, blocks in hooks.items():
    if not isinstance(blocks, list):
        print("BADSHAPE\thooks.%s is not a list of matcher blocks" % event)
        continue
    for block in blocks:
        if not isinstance(block, dict):
            print("BADSHAPE\thooks.%s holds a %s where a matcher block (an object) belongs" % (event, type(block).__name__))
            continue
        inner = block.get("hooks", [])
        if not isinstance(inner, list):
            print("BADSHAPE\tthe \"hooks\" of a hooks.%s matcher block is a JSON %s, not a list" % (event, type(inner).__name__))
            continue
        for h in inner:
            if isinstance(h, dict):
                check("a %s hook" % event, h.get("command"))
            else:
                print("BADSHAPE\ta hooks.%s entry is a JSON %s, not an object" % (event, type(h).__name__))
sl = data.get("statusLine")
if isinstance(sl, dict):
    check("statusLine", sl.get("command"))

print("CHECKED\t%d" % checked)
if unchecked:
    print("UNCHECKED\t%d" % unchecked)

plugins = data.get("enabledPlugins")
if isinstance(plugins, dict) and plugins.get("blueprint-guards@claude-code-blueprint") is True:
    if wired_guards:
        print("PLUGIN_DOUBLE\t%s" % ", ".join(g for g in GUARDS if g in wired_guards))
    else:
        print("PLUGIN\t")
# The skills the faizkhairi-claude-code-blueprint plugin ships (plugins/blueprint-skills/skills/).
SKILLS = ("diagnose-before-finding", "elicit-requirements")
# It was called blueprint-skills in v1.7.0, and an old install keeps that key.
SKILL_PLUGINS = ("faizkhairi-claude-code-blueprint", "blueprint-skills")
if isinstance(plugins, dict) and any(plugins.get(p + "@claude-code-blueprint") is True for p in SKILL_PLUGINS):
    twice = [s for s in SKILLS if os.path.isfile(os.path.join(home, ".claude", "skills", s, "SKILL.md"))]
    if twice:
        print("SKILL_DOUBLE\t%s" % ", ".join(twice))
PYDOCTOR
}

# ============================================================
# Summary
# ============================================================

print_summary() {
  local total=$((INSTALLED_HOOKS + INSTALLED_AGENTS + INSTALLED_SKILLS + INSTALLED_RULES))

  echo ""
  echo "  ======================================="
  echo "  Setup Complete"
  echo "  ======================================="
  echo ""
  echo "  Preset:   $PRESET"
  echo "  Hooks:    $INSTALLED_HOOKS installed"
  echo "  Agents:   $INSTALLED_AGENTS installed"
  echo "  Skills:   $INSTALLED_SKILLS installed"
  echo "  Rules:    $INSTALLED_RULES installed"
  echo "  Skipped:  $SKIPPED (identical or declined)"
  echo "  Conflicts: $CONFLICTS (resolved with backup)"
  echo "  Total:    $total files installed"
  echo ""
  echo "  Next steps:"
  echo "  1. Confirm CLAUDE.md is at ~/.claude/CLAUDE.md (global; applies to every project)"
  echo "  2. Start Claude Code in your project: cd your-project && claude"
  echo "  3. Review ~/.claude/settings.json and adjust permissions"
  echo "  4. Read docs/WHY.md to understand the reasoning behind each component"
  if [[ "$PRESET" == "core" || "$PRESET" == "full" ]]; then
    echo "  5. Read agents/README.md for model tiering and cost guidance"
  fi
  echo ""
  echo "  If this saves you a redo, a star helps other people find it:"
  echo "  https://github.com/faizkhairi/claude-code-blueprint"
  echo ""
}

# ============================================================
# Main
# ============================================================

main() {
  parse_args "$@"
  print_header

  if [ "$DOCTOR" = true ]; then
    run_doctor
    if [ "$DOCTOR_FAILS" -gt 0 ]; then exit 1; fi
    exit 0
  fi

  if [ "$DRY_RUN" = true ]; then
    log_info "DRY RUN: no files will be modified"
    echo ""
  fi

  check_prerequisites
  select_preset

  log_info "Installing ${PRESET} preset to ${CLAUDE_DIR}/"
  echo ""

  precheck_settings
  create_directories
  offer_claude_md
  install_hooks
  install_agents
  install_skills
  install_rules
  install_settings

  if [ "$DRY_RUN" = false ]; then
    replace_placeholders
    verify_installation
    print_summary
  else
    echo ""
    log_info "DRY RUN complete. Run without --dry-run to install."
  fi
}

main "$@"
