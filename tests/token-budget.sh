#!/bin/bash
# Measures what the blueprint costs in context, per preset, and fails when a
# published token or size figure no longer matches the files.
# Run: bash tests/token-budget.sh
#
# WHY THIS EXISTS
#
# docs/BENCHMARKS.md said CLAUDE.md was "9.3 KB / ~2,300 tokens" for months while
# the shipped file grew past 14 KB. The same "~2,300" was copied into 22 places
# (the READMEs, GETTING-STARTED, FAQ, CASE-STUDIES, BENCHMARKS), and the
# percentages derived from it were copied with it. Nothing tied any of them to the
# file, so every edit to CLAUDE.md made the docs a little more wrong. This script
# measures the files and checks every published figure against the measurement.
#
# METHOD
#
# Tokens are estimated as bytes / 4, the rule of thumb BENCHMARKS states. It is an
# estimate, not a tokenizer count, so most figures get a 10% tolerance. What is
# counted is what Claude Code puts in context:
#
#   CLAUDE.md       the whole file, minus block-level HTML comments outside code
#                   fences. Claude Code strips those before loading the file (see
#                   "How Claude remembers your project" in the Claude Code docs),
#                   so the "Stack Rules" template comments cost nothing.
#   rules           a rule with no `paths:` frontmatter loads in every session;
#                   a path-scoped rule loads only when a matching file is touched.
#   skills, agents  every session carries each installed skill's and agent's
#                   name and description (the listing Claude picks from). A
#                   skill's body loads only when the skill runs.
#   hooks           zero: they run outside the context window.
#
# Presets are read from setup.sh's own arrays, so a component added there is
# measured here without editing this file.
#
# WHAT FAILS
#
#   1. CLAUDE.md is not under CLAUDE_MD_MAX_LINES (the size Anthropic's docs recommend,
#      which GETTING-STARTED.md and TROUBLESHOOTING.md quote and are bound to) or
#      over CLAUDE_MD_MAX_BYTES (a ceiling just above today's size, so growth is a
#      deliberate decision: raise it in the same PR and refresh the figures).
#   2. Any published CLAUDE.md token figure is not the measurement rounded to the
#      nearest 100. Exact, because it is one number copied into many places.
#   3. Any percentage derived from that figure is not recomputed from it.
#   4. Any other published size or token figure (rule, skill, preset totals) is
#      more than 10% off the measurement.
#
# Bindings work like tests/count-check.sh: one (file, anchor, expected) entry per
# published figure. MISSING_ANCHOR means the sentence was reworded: update the
# anchor here. AMBIGUOUS means the anchor matched more than one line.
#
# Portability: runs on macOS bash 3.2 and BSD tools as well as Linux and Git Bash.
# No associative arrays, no heredoc or `case` inside $( ), and every byte count goes
# through `tr -d '\r' | wc -c` so a CRLF checkout measures the same as CI.

PASS=0
FAIL=0

pass() { echo "  PASS: $1"; PASS=$((PASS + 1)); }
fail() { echo "  FAIL: $1"; FAIL=$((FAIL + 1)); }

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT" || exit 1

# I18N_CJK, I18N_LATIN, ALL_READMES: the translated READMEs, named in one shared file.
# shellcheck source=tests/i18n-files.sh
. tests/i18n-files.sh

# --- Limits -----------------------------------------------------------------
#
# CLAUDE_MD_MAX_LINES is the target in Anthropic's memory docs ("target under 200
# lines per CLAUDE.md file. Longer files consume more context and reduce
# adherence"). The user-facing guidance quotes it, and is bound to it below.
CLAUDE_MD_MAX_LINES=200
# The trimmed file's size on disk (14,228 bytes) plus 10%. Raising it is allowed;
# doing it silently is not.
CLAUDE_MD_MAX_BYTES=15650

# A "typical session" in the percentages below: GETTING-STARTED.md states the
# range, and is bound to these two numbers so the basis cannot drift either.
SESSION_LO=50000
SESSION_HI=200000

echo "=== Token Budget Check ==="
echo "Directory: $ROOT"
echo ""

# --- Measurement helpers ----------------------------------------------------

bytes_of() { tr -d '\r' < "$1" | wc -c | tr -d ' '; }

# CLAUDE.md as loaded: block-level HTML comments outside code fences removed.
claude_md_loaded_bytes() {
  tr -d '\r' < "$1" | LC_ALL=C awk '
    /^[ \t]*(```|~~~)/ { if (!incom) fence = !fence }
    !fence && !incom && /^[ \t]*<!--/ { incom = 1 }
    incom { if (index($0, "-->")) incom = 0; next }
    { print }
  ' | wc -c | tr -d ' '
}

# Bytes of the name/description/when_to_use frontmatter keys (with any indented
# continuation lines): the part of a skill or agent that is always in context.
desc_bytes() {
  tr -d '\r' < "$1" | LC_ALL=C awk '
    NR == 1 && /^---[ \t]*$/ { fm = 1; next }
    fm && /^---[ \t]*$/ { exit }
    fm && /^(name|description|when_to_use):/ { keep = 1; print; next }
    fm && keep && /^[ \t]/ { print; next }
    fm { keep = 0 }
  ' | wc -c | tr -d ' '
}

# 0 when the rule loads in every session (no `paths:` in its frontmatter).
is_always_on_rule() {
  ! tr -d '\r' < "$1" | awk '
    NR == 1 && /^---[ \t]*$/ { fm = 1; next }
    fm && /^---[ \t]*$/ { exit }
    fm && /^paths:/ { found = 1; exit }
    END { exit !found }
  '
}

# Items of one setup.sh array, one per line.
preset_array() {
  tr -d '\r' < setup.sh | awk -v want="$1" '
    $0 ~ "^" want "=\\(" { on = 1; sub(/^[^(]*\(/, "") }
    on { line = $0; done = sub(/\).*$/, "", line); n = split(line, it, /[ \t]+/)
         for (i = 1; i <= n; i++) if (it[i] != "") print it[i]
         if (done) exit }
  '
}

tok() { echo $(( ($1 + 2) / 4 )); }                     # bytes -> tokens, rounded
round_to() { echo $(( ($1 + $2 / 2) / $2 * $2 )); }     # round $1 to nearest $2
pct() { echo $(( ($1 * 100 + $2 / 2) / $2 )); }         # round(100 * $1 / $2)

# 12345 -> "12,345" (no locale-dependent printf flags).
commas() {
  local n="$1"
  if [ "$n" -ge 1000 ]; then
    printf '%d,%03d' $((n / 1000)) $((n % 1000))
  else
    printf '%d' "$n"
  fi
}

# --- Measure ----------------------------------------------------------------

CM_FILE_BYTES=$(bytes_of CLAUDE.md)
CM_LINES=$(tr -d '\r' < CLAUDE.md | wc -l | tr -d ' ')
CM_LOADED_BYTES=$(claude_md_loaded_bytes CLAUDE.md)
CM_TOKENS=$(tok "$CM_LOADED_BYTES")
CM_TOKENS_100=$(round_to "$CM_TOKENS" 100)

# Per-preset always-loaded bytes. Union of the cumulative tiers, mirroring
# install_agents / install_skills / install_rules in setup.sh.
sum_desc() { # <dir> <suffix> <items...>
  local dir="$1" suffix="$2" total=0 item f
  shift 2
  for item in "$@"; do
    f="$dir/$item$suffix"
    [ -f "$f" ] || continue   # reported by check_listed, in the parent shell
    total=$((total + $(desc_bytes "$f")))
  done
  echo "$total"
}
# sum_desc and sum_always_rules run inside $( ), where fail() would only
# count in the subshell and its text would land in the captured total. So a
# listed file that is missing is reported here, in the parent shell, once.
check_listed() { # <dir> <suffix> <items...>
  local dir="$1" suffix="$2" item
  shift 2
  for item in $(printf '%s\n' "$@" | awk 'NF && !seen[$0]++'); do
    [ -f "$dir/$item$suffix" ] || fail "setup.sh lists $dir/$item$suffix, which does not exist"
  done
}
sum_always_rules() {
  local total=0 item
  for item in "$@"; do
    [ -f "rules/$item" ] || continue   # reported by check_listed, in the parent shell
    if is_always_on_rule "rules/$item"; then total=$((total + $(bytes_of "rules/$item"))); fi
  done
  echo "$total"
}

STD_AGENTS=$(preset_array STANDARD_AGENTS | tr '\n' ' ')
CORE_AGENTS=$(preset_array CORE_AGENTS | tr '\n' ' ')
FULL_AGENTS=$(preset_array FULL_AGENTS | tr '\n' ' ')
CORE_SKILLS=$(preset_array CORE_SKILLS | tr '\n' ' ')
ALL_SKILLS=$(preset_array SKILL_DIRS | tr '\n' ' ')
CORE_RULES=$(preset_array CORE_RULES | tr '\n' ' ')
ALL_RULES=$(preset_array RULE_FILES | tr '\n' ' ')
# Full installs STANDARD_AGENTS + FULL_AGENTS. Deduplicated so a name listed in
# both would be counted once, as the installer copies it once.
# shellcheck disable=SC2086 # the preset lists are space-separated on purpose
FULL_AGENT_SET=$(printf '%s\n' $STD_AGENTS $FULL_AGENTS | awk 'NF && !seen[$0]++' | tr '\n' ' ')

if [ -z "$STD_AGENTS" ] || [ -z "$ALL_SKILLS" ] || [ -z "$ALL_RULES" ]; then
  fail "could not read the preset arrays from setup.sh (renamed?)"
fi

# shellcheck disable=SC2086 # the preset lists are space-separated on purpose
{
  check_listed agents "" $STD_AGENTS $CORE_AGENTS $FULL_AGENTS
  check_listed skills /SKILL.md $CORE_SKILLS $ALL_SKILLS
  check_listed rules "" $CORE_RULES $ALL_RULES
  A_STD=$(sum_desc agents "" $STD_AGENTS)
  A_CORE=$(sum_desc agents "" $STD_AGENTS $CORE_AGENTS)
  A_FULL=$(sum_desc agents "" $FULL_AGENT_SET)
  S_CORE=$(sum_desc skills /SKILL.md $CORE_SKILLS)
  S_FULL=$(sum_desc skills /SKILL.md $ALL_SKILLS)
  R_CORE=$(sum_always_rules $CORE_RULES)
  R_FULL=$(sum_always_rules $ALL_RULES)
}

P_MINIMAL=$CM_LOADED_BYTES
P_STANDARD=$((CM_LOADED_BYTES + A_STD))
P_CORE=$((CM_LOADED_BYTES + R_CORE + S_CORE + A_CORE))
P_FULL=$((CM_LOADED_BYTES + R_FULL + S_FULL + A_FULL))

# On-demand components: path-scoped rules and skill bodies.
R_MIN=0; R_MAX=0; R_SUM=0; R_N=0
for f in rules/*.md; do
  [ "$f" = rules/README.md ] && continue
  is_always_on_rule "$f" && continue
  t=$(tok "$(bytes_of "$f")")
  R_SUM=$((R_SUM + t)); R_N=$((R_N + 1))
  if [ "$R_MIN" -eq 0 ] || [ "$t" -lt "$R_MIN" ]; then R_MIN=$t; fi
  if [ "$t" -gt "$R_MAX" ]; then R_MAX=$t; fi
done
S_MIN=0; S_MAX=0; S_SUM=0; S_N=0
for f in skills/*/SKILL.md; do
  t=$(tok "$(bytes_of "$f")")
  S_SUM=$((S_SUM + t)); S_N=$((S_N + 1))
  if [ "$S_MIN" -eq 0 ] || [ "$t" -lt "$S_MIN" ]; then S_MIN=$t; fi
  if [ "$t" -gt "$S_MAX" ]; then S_MAX=$t; fi
done
R_AVG=$(( (R_SUM + R_N / 2) / R_N ))
S_AVG=$(( (S_SUM + S_N / 2) / S_N ))

# --- Report -----------------------------------------------------------------

echo "CLAUDE.md: $CM_LINES lines, $CM_FILE_BYTES bytes on disk, $CM_LOADED_BYTES bytes loaded"
echo "  (HTML comments stripped) = ~$CM_TOKENS tokens, published as ~$(commas "$CM_TOKENS_100")"
echo ""
echo "Always loaded, per preset (bytes; tokens = bytes / 4):"
printf '  %-9s %10s %14s %13s %13s %8s %8s\n' preset CLAUDE.md always-rules skill-descs agent-descs bytes tokens
printf '  %-9s %10s %14s %13s %13s %8s %8s\n' minimal  "$CM_LOADED_BYTES" 0 0 0 "$P_MINIMAL" "$(tok "$P_MINIMAL")"
printf '  %-9s %10s %14s %13s %13s %8s %8s\n' standard "$CM_LOADED_BYTES" 0 0 "$A_STD" "$P_STANDARD" "$(tok "$P_STANDARD")"
printf '  %-9s %10s %14s %13s %13s %8s %8s\n' core     "$CM_LOADED_BYTES" "$R_CORE" "$S_CORE" "$A_CORE" "$P_CORE" "$(tok "$P_CORE")"
printf '  %-9s %10s %14s %13s %13s %8s %8s\n' full     "$CM_LOADED_BYTES" "$R_FULL" "$S_FULL" "$A_FULL" "$P_FULL" "$(tok "$P_FULL")"
echo ""
echo "On demand (tokens): path-scoped rule $R_MIN-$R_MAX (mean $R_AVG, $R_N rules);"
echo "  skill body $S_MIN-$S_MAX (mean $S_AVG, $S_N skills)"
echo ""

# --- Binding primitives -----------------------------------------------------
#
# grab <file> <anchor>: sets GRAB to the first non-empty capture group of the one
# line the anchor matches, and GRAB_AT to file:line. Returns 1 (after recording a
# failure) when the anchor matches zero or several lines.
GRAB=""; GRAB_AT=""
grab() {
  local file="$1" anchor="$2" hits n ln text g
  GRAB=""; GRAB_AT=""
  if [ ! -f "$file" ]; then fail "$file does not exist"; return 1; fi
  hits=$(tr -d '\r' < "$file" | grep -nE "$anchor")
  n=$(printf '%s' "$hits" | grep -c .)
  if [ "$n" -eq 0 ]; then
    fail "MISSING_ANCHOR in $file for /$anchor/ (reworded? update tests/token-budget.sh)"
    return 1
  fi
  if [ "$n" -gt 1 ]; then
    fail "AMBIGUOUS, /$anchor/ matched $n lines in $file"
    return 1
  fi
  ln=${hits%%:*}; text=${hits#*:}
  if [[ $text =~ $anchor ]]; then
    for g in "${BASH_REMATCH[@]:1}"; do
      if [ -n "$g" ]; then GRAB="$g"; break; fi
    done
  fi
  GRAB_AT="$file:$ln"
  if [ -z "$GRAB" ]; then fail "$GRAB_AT matched but captured nothing (bad anchor)"; return 1; fi
  return 0
}

num() { local v="${1//,/}"; echo $((10#$v)); }   # "2,300" -> 2300

# exact <file> <anchor> <expected string> <label>
exact() {
  grab "$1" "$2" || return
  if [ "$GRAB" = "$3" ]; then pass "$4 ($GRAB_AT) = $GRAB"
  else fail "$4: $GRAB_AT says $GRAB, expected $3"; fi
}

# near <published> <measured> -> 0 when within 10% of measured
near() { local d=$(( $1 - $2 )); [ "$d" -lt 0 ] && d=$(( -d )); [ $((d * 10)) -le "$2" ]; }

# within <file> <anchor> <measured> <label>: single "~N" figure, 10% tolerance
within() {
  grab "$1" "$2" || return
  local v; v=$(num "$GRAB")
  if near "$v" "$3"; then pass "$4 ($GRAB_AT) = $GRAB, measured $3"
  else fail "$4: $GRAB_AT says $GRAB, measured $3 (more than 10% off)"; fi
}

# range_within <file> <anchor capturing "a-b"> <lo> <hi> <label>
range_within() {
  grab "$1" "$2" || return
  local a b
  a=$(num "${GRAB%%-*}"); b=$(num "${GRAB##*-}")
  if near "$a" "$3" && near "$b" "$4"; then pass "$5 ($GRAB_AT) = $GRAB, measured $3-$4"
  else fail "$5: $GRAB_AT says $GRAB, measured $3-$4 (an end is more than 10% off)"; fi
}

# The share of a typical session that <tokens> takes, as "lo-hi".
share() { echo "$(pct "$1" "$SESSION_HI")-$(pct "$1" "$SESSION_LO")"; }

T="$(commas "$CM_TOKENS_100")"
SHARE="$(share "$CM_TOKENS_100")"
# The non-CJK translations (I18N_LATIN, Latin or Cyrillic script) write four-digit
# figures with no separator: a comma is the decimal mark there ("3,300" reads as 3.3).
# Their exact bindings expect that form, so a grouped figure there fails too.
T_LATIN="${T//,/}"
t_for() {
  local x
  for x in "${I18N_LATIN[@]}"; do
    if [ "$x" = "$1" ]; then echo "$T_LATIN"; return; fi
  done
  echo "$T"
}

# ============================================================================
echo "--- CLAUDE.md size limits ---"
# The docs say "under 200 lines", so 200 itself fails.
if [ "$CM_LINES" -lt "$CLAUDE_MD_MAX_LINES" ]; then
  pass "CLAUDE.md is $CM_LINES lines (under $CLAUDE_MD_MAX_LINES)"
else
  fail "CLAUDE.md is $CM_LINES lines, not under the $CLAUDE_MD_MAX_LINES-line target"
fi
if [ "$CM_FILE_BYTES" -le "$CLAUDE_MD_MAX_BYTES" ]; then
  pass "CLAUDE.md is $CM_FILE_BYTES bytes (ceiling $CLAUDE_MD_MAX_BYTES)"
else
  fail "CLAUDE.md is $CM_FILE_BYTES bytes, over the $CLAUDE_MD_MAX_BYTES ceiling. Tighten it, or raise CLAUDE_MD_MAX_BYTES here and refresh the published figures in the same PR."
fi
# The guidance users read must state the same line target this script enforces.
exact GETTING-STARTED.md 'Keep CLAUDE\.md under ([0-9]+) lines' "$CLAUDE_MD_MAX_LINES" "GETTING-STARTED line target"
exact TROUBLESHOOTING.md 'Keep CLAUDE\.md under ([0-9]+) lines' "$CLAUDE_MD_MAX_LINES" "TROUBLESHOOTING line target"

# ============================================================================
echo ""
echo "--- CLAUDE.md token figure: ~$T everywhere (measurement rounded to 100) ---"
exact docs/BENCHMARKS.md '^\| \*\*CLAUDE\.md\*\* \| [^|]* \| ~([0-9,]+) tokens' "$T" "BENCHMARKS component row"
exact docs/BENCHMARKS.md '^\| Quick fix [^|]*\| ~([0-9,]+) \|'                     "$T" "BENCHMARKS quick-fix row"
exact docs/BENCHMARKS.md 'The ~([0-9,]+)-token upfront cost of CLAUDE\.md'          "$T" "BENCHMARKS net-impact line"
exact docs/BENCHMARKS.md '^\| CLAUDE\.md \| ~([0-9,]+) \|'                          "$T" "BENCHMARKS API row"
exact docs/BENCHMARKS.md '\*\*Typical session overhead\*\* \| \*\*~([0-9,]+)-'       "$T" "BENCHMARKS API overhead low end"
exact docs/BENCHMARKS.md 'CLAUDE\.md only \| ~([0-9,]+) tokens/session'             "$T" "BENCHMARKS Day 1 row"
for f in "${ALL_READMES[@]}"; do
  exact "$f" '^\| \*\*CLAUDE\.md\*\* \| ~([0-9,]+) \|' "$(t_for "$f")" "$f cost table"
done
exact README.md         'CLAUDE\.md \(~([0-9,]+) tokens, roughly'       "$T" "README economics"
exact i18n/README.ja.md 'CLAUDE\.md のみ（~([0-9,]+) トークン'            "$T" "ja economics"
exact i18n/README.ko.md 'CLAUDE\.md뿐입니다\(~([0-9,]+) 토큰'            "$T" "ko economics"
exact i18n/README.zh.md 'CLAUDE\.md（~([0-9,]+) token'                    "$T" "zh economics"
exact README.md         'CLAUDE\.md adds ~([0-9,]+) tokens per session' "$T" "README hooks-are-free"
exact i18n/README.ja.md 'セッションあたり約 ([0-9,]+) トークン'            "$T" "ja hooks-are-free"
exact i18n/README.ko.md '세션당 약 ([0-9,]+) 토큰'                        "$T" "ko hooks-are-free"
exact i18n/README.zh.md '每个会话增加约 ([0-9,]+) 个 token'                "$T" "zh hooks-are-free"
# The non-CJK translations are bound by structure, not wording: the economics
# figure is the "~N" right after "CLAUDE.md (", and the hooks-are-free figure sits
# on Philosophy item 4, the only "4. **" line that also states an "N-M%" share.
# zh-TW's economics figure is structural too (full-width parenthesis); its
# hooks-are-free figure is bound on its own wording, like ja/ko/zh.
exact i18n/README.zh-TW.md 'CLAUDE\.md（~([0-9,]+) token'              "$T" "zh-TW economics"
exact i18n/README.zh-TW.md '^4\. \*\*.*增加約 ([0-9,]+) 個 token'    "$T" "zh-TW hooks-are-free"
# "[^0-9]{0,2}%": French writes a non-breaking space before %, the others nothing.
for f in "${I18N_LATIN[@]}"; do
  exact "$f" 'CLAUDE\.md \(~([0-9,]+) '                     "$T_LATIN" "$f economics"
  exact "$f" '^4\. \*\*[^~]*~([0-9,]+).*[0-9]+-[0-9]+[^0-9]{0,2}%'      "$T_LATIN" "$f hooks-are-free"
done
exact GETTING-STARTED.md '^\| \*\*CLAUDE\.md\*\* \| ~([0-9,]+) tokens'   "$T" "GETTING-STARTED cost table"
exact GETTING-STARTED.md 'The blueprint adds ~([0-9,]+) tokens'           "$T" "GETTING-STARTED perspective"
exact FAQ.md            'CLAUDE\.md adds ~([0-9,]+) tokens per session'  "$T" "FAQ cost answer"
exact docs/CASE-STUDIES.md 'CLAUDE\.md is ~([0-9,]+) tokens'             "$T" "CASE-STUDIES example"

# ============================================================================
echo ""
echo "--- Share of a typical session: $SHARE% (~$T of $(commas "$SESSION_LO")-$(commas "$SESSION_HI")) ---"
exact GETTING-STARTED.md 'session uses ([0-9,]+-[0-9,]+)\+? tokens' "$(commas "$SESSION_LO")-$(commas "$SESSION_HI")" "GETTING-STARTED session-size basis"
exact README.md         'tokens, roughly ([0-9]+-[0-9]+)% of a typical session' "$SHARE" "README economics share"
exact README.md         'per session, roughly ([0-9]+-[0-9]+)% of a typical'    "$SHARE" "README hooks-are-free share"
exact i18n/README.ja.md '典型的なセッションの約 ([0-9]+-[0-9]+)%'               "$SHARE" "ja economics share"
exact i18n/README.ja.md '通常セッションの約 ([0-9]+-[0-9]+)%'                   "$SHARE" "ja hooks-are-free share"
exact i18n/README.ko.md '일반적인 세션의 약 ([0-9]+-[0-9]+)%'                   "$SHARE" "ko economics share"
exact i18n/README.ko.md '일반 세션의 약 ([0-9]+-[0-9]+)%'                       "$SHARE" "ko hooks-are-free share"
exact i18n/README.zh.md '约占典型会话的 ([0-9]+-[0-9]+)%'                       "$SHARE" "zh economics share"
exact i18n/README.zh.md '大约是典型会话的 ([0-9]+-[0-9]+)%'                     "$SHARE" "zh hooks-are-free share"
exact i18n/README.zh-TW.md 'CLAUDE\.md（~[0-9,]+ token[^0-9]*([0-9]+-[0-9]+)%'   "$SHARE" "zh-TW economics share"
# "[^0-9]{0,2}%": French writes a non-breaking space before %, the others nothing.
for f in i18n/README.zh-TW.md "${I18N_LATIN[@]}"; do
  exact "$f" '^4\. \*\*.*[^0-9]([0-9]+-[0-9]+)[^0-9]{0,2}%'                   "$SHARE" "$f hooks-are-free share"
done
for f in "${I18N_LATIN[@]}"; do
  exact "$f" 'CLAUDE\.md \(~[0-9,]+ [^)0-9]*([0-9]+-[0-9]+)[^0-9]{0,2}%'         "$SHARE" "$f economics share"
done
exact GETTING-STARTED.md 'tokens \(~([0-9]+-[0-9]+)% overhead\)'                "$SHARE" "GETTING-STARTED share"
exact FAQ.md            'roughly ([0-9]+-[0-9]+)% overhead'                      "$SHARE" "FAQ share"
exact docs/CASE-STUDIES.md 'tokens up by ~([0-9]+-[0-9]+)%'                      "$SHARE" "CASE-STUDIES share"
exact docs/BENCHMARKS.md '^\| Quick fix [^|]*\| ~[0-9,]+ \| [^|]*\| ~([0-9]+-[0-9]+)% \|' "$SHARE" "BENCHMARKS quick-fix share"

# The two larger session rows: each % must follow from the figure in its own row,
# and that figure must be within 10% of CLAUDE.md plus the stated components.
FEAT=$((CM_TOKENS_100 + R_AVG + S_AVG))
CPLX=$((CM_TOKENS_100 + 2 * R_AVG + S_AVG))
for row in "Feature build:$FEAT" "Complex refactor:$CPLX"; do
  name=${row%%:*}; want=${row#*:}
  within docs/BENCHMARKS.md "^\\| $name [^|]*\\| ~([0-9,]+) \\|" "$want" "BENCHMARKS $name row"
  if [ -n "$GRAB" ]; then
    exact docs/BENCHMARKS.md "^\\| $name [^|]*\\| ~[0-9,]+ \\| [^|]*\\| ~([0-9]+-[0-9]+)% \\|" "$(share "$(num "$GRAB")")" "BENCHMARKS $name share"
  fi
done

# ============================================================================
echo ""
echo "--- BENCHMARKS component table (size and tokens within 10%) ---"
# KB is checked as KiB, in tenths. Each row is named, like a count-check binding,
# so deleting a row is reported (MISSING_ANCHOR) rather than skipped.
kb_near() { # <published "14.0"> <bytes>
  local pub; pub=$(num "${1//./}")
  case "$1" in *.*) ;; *) pub=$((pub * 10)) ;; esac
  near "$pub" $(( ($2 * 10 + 512) / 1024 ))
}
kb_of() { local t=$(( ($1 * 10 + 512) / 1024 )); echo "$((t / 10)).$((t % 10))"; }
for p in rules/testing.md rules/database-schema.md rules/api-endpoints.md \
         rules/session-lifecycle.md rules/memory-session.md \
         skills/review-full skills/deploy-check skills/test-check; do
  f="$p"; [ -d "$p" ] && f="$p/SKILL.md"
  if [ ! -f "$f" ]; then fail "BENCHMARKS row $p: no such file"; continue; fi
  b=$(bytes_of "$f"); t=$(tok "$b")
  grab docs/BENCHMARKS.md "^\| \*\*$p\*\* \| ([0-9.]+ KB \| ~[0-9,]+) tokens" || continue
  kb=${GRAB%% KB*}; tk=${GRAB##*~}
  if kb_near "$kb" "$b" && near "$(num "$tk")" "$t"; then
    pass "BENCHMARKS $p ($GRAB_AT) = $kb KB / ~$tk, measured $b B / $t"
  else
    fail "BENCHMARKS $p: $GRAB_AT says $kb KB / ~$tk tokens, measured $(kb_of "$b") KB / $t tokens"
  fi
done
# CLAUDE.md shows its size on disk and its size as loaded (HTML comments stripped).
if grab docs/BENCHMARKS.md '^\| \*\*CLAUDE\.md\*\* \| ([0-9.]+) KB '; then
  if kb_near "$GRAB" "$CM_FILE_BYTES"; then pass "BENCHMARKS CLAUDE.md size on disk ($GRAB_AT) = $GRAB KB, measured $(kb_of "$CM_FILE_BYTES")"
  else fail "BENCHMARKS CLAUDE.md size on disk: $GRAB_AT says $GRAB KB, measured $(kb_of "$CM_FILE_BYTES")"; fi
fi
if grab docs/BENCHMARKS.md '^\| \*\*CLAUDE\.md\*\* \| [0-9.]+ KB \(([0-9.]+) KB loaded\)'; then
  if kb_near "$GRAB" "$CM_LOADED_BYTES"; then pass "BENCHMARKS CLAUDE.md size loaded ($GRAB_AT) = $GRAB KB, measured $(kb_of "$CM_LOADED_BYTES")"
  else fail "BENCHMARKS CLAUDE.md size loaded: $GRAB_AT says $GRAB KB, measured $(kb_of "$CM_LOADED_BYTES")"; fi
fi

# ============================================================================
echo ""
echo "--- Per-preset and per-component figures (within 10%) ---"
within docs/BENCHMARKS.md '^\| minimal \| [^|]*\| ~([0-9,]+) \|'  "$(tok "$P_MINIMAL")"  "BENCHMARKS minimal preset"
within docs/BENCHMARKS.md '^\| standard \| [^|]*\| ~([0-9,]+) \|' "$(tok "$P_STANDARD")" "BENCHMARKS standard preset"
within docs/BENCHMARKS.md '^\| core \| [^|]*\| ~([0-9,]+) \|'     "$(tok "$P_CORE")"     "BENCHMARKS core preset"
within docs/BENCHMARKS.md '^\| full \| [^|]*\| ~([0-9,]+) \|'     "$(tok "$P_FULL")"     "BENCHMARKS full preset"
within README.md 'the full preset keeps ~([0-9,]+) tokens in context' "$(tok "$P_FULL")" "README full preset"
within i18n/README.ja.md 'full プリセットでは ~([0-9,]+) トークンが常に'   "$(tok "$P_FULL")" "ja full preset"
within i18n/README.ko.md 'full 프리셋은 ~([0-9,]+) 토큰을 항상'           "$(tok "$P_FULL")" "ko full preset"
within i18n/README.zh.md 'full 预设始终在上下文中保留 ~([0-9,]+) token'   "$(tok "$P_FULL")" "zh full preset"
# zh-TW and the non-CJK translations: the first "~N" within 80 characters after
# "full" / "Full" (word order differs by language: "preset full", "Full-Preset").
for f in i18n/README.zh-TW.md "${I18N_LATIN[@]}"; do
  within "$f" '[Ff]ull[^~|]{0,80}~([0-9,]+)'   "$(tok "$P_FULL")" "$f full preset"
done
# The counts the preset rows name, from the same arrays.
n_words() { echo $#; }
# shellcheck disable=SC2086 # the preset lists are space-separated on purpose
{
  N_STD_A=$(n_words $STD_AGENTS); N_CORE_A=$(n_words $STD_AGENTS $CORE_AGENTS)
  N_CORE_S=$(n_words $CORE_SKILLS); N_FULL_A=$(n_words $FULL_AGENT_SET); N_FULL_S=$(n_words $ALL_SKILLS)
}
exact docs/BENCHMARKS.md '^\| standard \| CLAUDE\.md \+ ([0-9]+) agent descriptions' "$N_STD_A" "BENCHMARKS standard agent count"
exact docs/BENCHMARKS.md '^\| core \| CLAUDE\.md \+ ([0-9]+) agent and'              "$N_CORE_A" "BENCHMARKS core agent count"
exact docs/BENCHMARKS.md '^\| core \| CLAUDE\.md \+ [0-9]+ agent and ([0-9]+) skill'   "$N_CORE_S" "BENCHMARKS core skill count"
exact docs/BENCHMARKS.md '^\| full \| .* \+ ([0-9]+) agent and'                         "$N_FULL_A" "BENCHMARKS full agent count"
exact docs/BENCHMARKS.md '^\| full \| .* \+ [0-9]+ agent and ([0-9]+) skill'           "$N_FULL_S" "BENCHMARKS full skill count"
within FAQ.md 'full preset keeps in context in every session is ~([0-9,]+) tokens' "$(tok "$P_FULL")" "FAQ full preset"
if [ -n "$GRAB" ]; then
  exact FAQ.md 'tokens, about ([0-9]+-[0-9]+)% of a typical session' "$(share "$(num "$GRAB")")" "FAQ full preset share"
fi
within docs/BENCHMARKS.md '^\| 1 rule \| ~([0-9,]+) \|'           "$R_AVG"             "BENCHMARKS API 1 rule"
within docs/BENCHMARKS.md '^\| 1 skill \| ~([0-9,]+) \|'          "$S_AVG"             "BENCHMARKS API 1 skill"
within docs/BENCHMARKS.md 'mean measured size \(~([0-9,]+) and'           "$R_AVG"             "BENCHMARKS mean rule size"
within docs/BENCHMARKS.md 'mean measured size \(~[0-9,]+ and ~([0-9,]+) tokens' "$S_AVG"       "BENCHMARKS mean skill size"
# The most path-scoping can save is every path-scoped rule staying unloaded.
within docs/BENCHMARKS.md '^\| Path-scoped rules vs global \| ~[0-9,]+-([0-9,]+)/session' "$R_SUM" "BENCHMARKS path-scoped saving, high end"
within docs/BENCHMARKS.md '\*\*~[0-9,]+-([0-9,]+)\*\* \(CLAUDE\.md alone' "$((CM_TOKENS_100 + R_AVG + S_AVG))" "BENCHMARKS API overhead high end"

LIFECYCLE=$(tok "$(bytes_of rules/session-lifecycle.md)")
# The README table names three path-scoped rules and three skills.
NR_LO=0; NR_HI=0
for r in testing database-schema api-endpoints; do
  t=$(tok "$(bytes_of "rules/$r.md")")
  if [ "$NR_LO" -eq 0 ] || [ "$t" -lt "$NR_LO" ]; then NR_LO=$t; fi
  if [ "$t" -gt "$NR_HI" ]; then NR_HI=$t; fi
done
NS_LO=0; NS_HI=0
for s in review-full test-check deploy-check; do
  t=$(tok "$(bytes_of "skills/$s/SKILL.md")")
  if [ "$NS_LO" -eq 0 ] || [ "$t" -lt "$NS_LO" ]; then NS_LO=$t; fi
  if [ "$t" -gt "$NS_HI" ]; then NS_HI=$t; fi
done
within README.md '\(session-lifecycle\) \| ~([0-9,]+) \|' "$LIFECYCLE" "README always-on rule"
range_within README.md '\(testing, schema, api\) \| ~([0-9,]+-[0-9,]+) \|' "$NR_LO" "$NR_HI" "README path-scoped rules"
range_within README.md '\(review-full, test-check, deploy-check\) \| ~([0-9,]+-[0-9,]+) \|' "$NS_LO" "$NS_HI" "README skills"
# Korean writes ASCII parentheses and commas in these rows; ja, zh and zh-TW write
# full-width ones.
within i18n/README.ko.md '\*\*\(session-lifecycle\) \| ~([0-9,]+) \|' "$LIFECYCLE" "i18n/README.ko.md always-on rule"
range_within i18n/README.ko.md '\*\*\(testing, schema, api\) \| ~([0-9,]+-[0-9,]+) \|' "$NR_LO" "$NR_HI" "i18n/README.ko.md path-scoped rules"
range_within i18n/README.ko.md '\*\*\(review-full, test-check, deploy-check\) \| ~([0-9,]+-[0-9,]+) \|' "$NS_LO" "$NS_HI" "i18n/README.ko.md skills"
for f in "${I18N_CJK[@]}"; do
  [ "$f" = i18n/README.ko.md ] && continue
  within "$f" '（session-lifecycle） \| ~([0-9,]+) \|' "$LIFECYCLE" "$f always-on rule"
  range_within "$f" '（testing、schema、api） \| ~([0-9,]+-[0-9,]+) \|' "$NR_LO" "$NR_HI" "$f path-scoped rules"
  range_within "$f" '（review-full、test-check、deploy-check） \| ~([0-9,]+-[0-9,]+) \|' "$NS_LO" "$NS_HI" "$f skills"
done
for f in "${I18N_LATIN[@]}"; do
  within "$f" '\(session-lifecycle\) \| ~([0-9,]+) \|' "$LIFECYCLE" "$f always-on rule"
  range_within "$f" '\(testing, schema, api\) \| ~([0-9,]+-[0-9,]+) \|' "$NR_LO" "$NR_HI" "$f path-scoped rules"
  range_within "$f" '\(review-full, test-check, deploy-check\) \| ~([0-9,]+-[0-9,]+) \|' "$NS_LO" "$NS_HI" "$f skills"
done
range_within GETTING-STARTED.md '^\| \*\*Rules\*\* \| ~([0-9,]+-[0-9,]+) ' "$R_MIN" "$R_MAX" "GETTING-STARTED rules"
range_within GETTING-STARTED.md '^\| \*\*Skills\*\* \| ~([0-9,]+-[0-9,]+) ' "$S_MIN" "$S_MAX" "GETTING-STARTED skills"

# ============================================================================
echo ""
echo "=== Results ==="
echo "  PASS: $PASS"
echo "  FAIL: $FAIL"
if [ "$FAIL" -gt 0 ]; then
  echo ""
  echo "A published figure disagrees with the files. Fix the document (or, for a"
  echo "deliberate CLAUDE.md growth, raise CLAUDE_MD_MAX_BYTES and refresh the figures)."
  exit 1
fi
exit 0
