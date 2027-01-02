#!/bin/bash
# Stop hook (sync): stops Claude once when it changed code this turn and ran no check
# afterwards. The message names the files and asks for a check, or for a plain "not
# verified" with the reason.
#
# How it decides
#   - Reads the session transcript backwards, from the newest entry to your last message.
#     The newest edit of a code file or the newest check decides: a check after the last
#     edit lets the turn end, an edit with no check after it blocks.
#   - An edit is Edit, Write or MultiEdit on a code file. Claude's own plan and memory
#     files and the system temp folders do not count, and neither does an edit that failed.
#   - A check is a test, build, lint, type-check or curl command in Bash or PowerShell, the
#     test-check or e2e-check skill, the qa-tester agent, or a browser tool.
#   - It blocks at most once per turn (stop_hook_active), and not when the reply says the
#     work was not verified or not tested.
#
# Limits: edits made through Bash and edits made by subagents are not seen. A failing test
# counts as a check, and so does a command that only mentions one. It is a nudge, not proof.
#
# STOP_VERIFY_EXTRA: a regular expression for check commands it does not know,
#   for example "mix test|zig build". A pattern that does not compile is ignored.
# To turn the hook off, delete its entry from settings.json.
#
# Requires: python3 or python on PATH
# Exit code: always 0. Any error, or no Python, lets the turn end.

# python3 can be the Windows Store stub (under WindowsApps, exits 49): skip it unless it runs.
PYTHON=""
for _p in python3 python py; do
  _c=$(command -v "$_p" 2>/dev/null) || continue
  case "$_c" in *[Ww]indows[Aa]pps*) "$_c" -c '' >/dev/null 2>&1 || continue ;; esac
  PYTHON=$_c; break
done
if [ -z "$PYTHON" ]; then exit 0; fi

IFS= read -r -d '' SOURCE <<'PYEOF' || true
import json, os, re, sys, time

CODE_EXT = (".ts", ".tsx", ".js", ".jsx", ".mjs", ".cjs", ".vue", ".py", ".sh", ".bash",
            ".ps1", ".go", ".rs", ".java", ".kt", ".cs", ".php", ".rb", ".sql", ".prisma")
NOT_CODE = ("/.claude/plans/", "/.claude/projects/", "/appdata/local/temp/")
TEMP_ROOTS = ("/tmp/", "c:/tmp/", "/private/tmp/", "/var/folders/", "/private/var/folders/")
INJECTED = ("<task-notification", "<system-reminder")
EDIT_TOOLS = ("Edit", "Write", "MultiEdit")
CHUNK = 1 << 20
MAX_READ = 64 << 20

# Commands that only read, move or install files: a test name inside them is not a check.
NOT_RUN = re.compile(
    r"(?:^|(?<=[\n;&|(]))\s*(git|ls|dir|cat|head|tail|less|grep|rg|echo|printf|cp|mv|rm|mkdir|touch|cd|chmod|code|sed|awk|wc|diff)\s[^\n;&|]*"
    r"|(?<![\w.-])(npm|pnpm|yarn|bun|pip3?|uv|poetry|gem|brew|composer|cargo|apt|apt-get)\s+(-\S+\s+)*(global\s+|pip\s+)?(install|add|i|require)\s[^\n;&|]*",
    re.I)
# [^\n;&|] keeps each match inside one command of a chain. The look-behind in front of a name
# skips file extensions (app.py), the look-ahead skips file names (jest.config.js).
CHECK = re.compile(
    r"(?<![\w.-])(npm|yarn|pnpm|npx|bun|bunx|deno|just|turbo|nx)\b[^\n;&|]*?\b(tests?|build|lint|check|type-?check|tsc|vitest|jest|mocha|cypress|playwright|biome)\b"
    r"|(?<![\w.-])(npm|yarn|pnpm)\s+t(?![\w-])"
    r"|(?<![\w.-])(tsc|vue-tsc|vitest|jest|eslint|pytest|tox|nox|mypy|pyright|flake8|shellcheck|bats|rspec|rubocop|phpunit|phpstan|invoke-pester|ctest|curl)(\.exe|\.cmd)?(?![\w./-])"
    r"|(?<![\w.-])prettier\b[^\n;&|]*--check|(?<![\w.-])ruff\s+(check|format\s+--check)"
    r"|(?<![\w.-])py(thon[0-9.]*)?(\.exe)?\s[^\n;&|]*?-m\s*(pytest|unittest|py_compile|compileall|mypy)\b"
    r"|(?<![\w.-])(go|cargo|dotnet|swift|flutter|dart)\s+(test|build|check|vet|clippy|analyze|nextest)\b"
    r"|(?<![\w.-])(mvn|mvnw|gradle|gradlew)\b[^\n;&|]*?\b(test|verify|check|build|compile|package|install)\b"
    r"|(?<![\w.-])(make|rake|rails|composer|artisan)\s+[^\n;&|]*?\b(tests?|check|lint|build|spec)\b|(?<![\w.-])make\s*(?=$|[\n;&|])"
    r"|(?<![\w.-])node\s[^\n;&|]*?--(test|check)\b|(?<![\w.-])(bash|sh|zsh)\s+(-[a-z]+\s+)*-n\b|(?<![\w.-])(php|ruby)\s+-[lc]\b"
    r"|(?<![\w.-])(prisma|terraform)\s+validate\b|(?<![\w.-])pre-commit\s+run\b"
    # A test script started by path: bash tests/run.sh, python run_tests.py, ./test.sh
    r"|((?<![\w.-])(bash|sh|zsh|pwsh|node|ruby|php|py|python[0-9.]*)\s|(^|[\n;&|(])\s*(\w+=\S*\s+|timeout\s+\S+\s+|time\s+|sudo\s+)*\./)[^\n;&|]*?(?<![a-z])tests?(?![a-z])",
    re.I)
SAID_SO = re.compile(
    r"\bun(verified|tested)\b"
    r"|(\bnot|n['\u2019]t)\s+(yet\s+|been\s+)*(verified|tested)\b"
    r"|\b(did|have|could|can)(\s*not|n['\u2019]t)\s+(yet\s+|be\s+)*(verify|test|run)\b"
    r"|\b(unable|not able)\s+to\s+(verify|test|run)\b", re.I)


def extra_pattern():
    try:
        value = os.environ.get("STOP_VERIFY_EXTRA", "")
        return re.compile(value, re.I) if value.strip() else None
    except re.error:
        return None


EXTRA = extra_pattern()


def is_code(path):
    p = str(path or "").replace("\\", "/").lower()
    return p.endswith(CODE_EXT) and not p.startswith(TEMP_ROOTS) and not any(x in p for x in NOT_CODE)


def is_check(name, given):
    if name in ("Bash", "PowerShell"):
        command = str(given.get("command") or "").replace("\\", "/")
        return bool(CHECK.search(NOT_RUN.sub(" ", command)) or (EXTRA and EXTRA.search(command)))
    if name == "Skill":
        return str(given.get("skill") or "").split(":")[-1] in ("test-check", "e2e-check")
    if name in ("Agent", "Task"):
        return str(given.get("subagent_type") or "").split(":")[-1] == "qa-tester"
    return name.startswith(("mcp__playwright", "mcp__claude-in-chrome__"))


def lines_backwards(path):
    with open(path, "rb") as f:
        pos = f.seek(0, os.SEEK_END)
        stop = max(0, pos - MAX_READ)
        tail = []  # pieces of a line whose start is not read yet, newest first
        while pos > stop:
            size = min(CHUNK, pos - stop)
            pos -= size
            f.seek(pos)
            parts = f.read(size).split(b"\n")
            if len(parts) == 1:
                tail.append(parts[0])
                continue
            yield parts[-1] + b"".join(reversed(tail))
            for line in reversed(parts[1:-1]):
                yield line
            tail = [parts[0]]
        if pos == 0:
            yield b"".join(reversed(tail))


def is_your_message(entry, content):
    # Not a new turn: notes the harness adds, tool results, and the summary a compaction writes.
    if entry.get("isMeta") or entry.get("isCompactSummary"):
        return False
    if isinstance(content, list):
        blocks = [b for b in content if isinstance(b, dict)]
        if any(b.get("type") == "tool_result" for b in blocks):
            return False
        text = "\n".join(str(b.get("text") or "") for b in blocks if b.get("type") == "text")
        return not text.lstrip().startswith(INJECTED) and bool(blocks)
    return isinstance(content, str) and bool(content.strip()) and not content.lstrip().startswith(INJECTED)


def unchecked_files(path):
    """Code files edited this turn after the last check, newest first. Empty: let it end."""
    files, failed = [], set()
    for line in lines_backwards(path):
        if b'"user"' not in line and b'"assistant"' not in line:
            continue
        try:
            entry = json.loads(line.decode("utf-8", "replace"))
        except ValueError:
            continue
        if not isinstance(entry, dict) or entry.get("isSidechain") or not isinstance(entry.get("message"), dict):
            continue
        content = entry["message"].get("content")
        if entry.get("type") == "user":
            if is_your_message(entry, content):
                break
            for b in content if isinstance(content, list) else []:
                if isinstance(b, dict) and b.get("type") == "tool_result" and b.get("is_error") is True:
                    failed.add(b.get("tool_use_id"))
            continue
        if entry.get("type") != "assistant" or not isinstance(content, list):
            continue
        for b in reversed(content):
            if not isinstance(b, dict) or b.get("type") != "tool_use":
                continue
            name = str(b.get("name") or "")
            given = b.get("input") if isinstance(b.get("input"), dict) else {}
            if name in EDIT_TOOLS:
                if is_code(given.get("file_path")) and b.get("id") not in failed:
                    files.append(str(given["file_path"]))
            elif is_check(name, given):
                return files
    return files


def shown(files):
    # File names reach Claude as text, so keep the base name, plain characters, and a length limit.
    names = []
    for f in files:
        n = re.sub(r"[^\w.@+()\[\] -]", "?", f.replace("\\", "/").rsplit("/", 1)[-1])[:60]
        if n not in names:
            names.append(n)
    more = len(names) - 3
    return ", ".join(names[:3]) + (" and %d more" % more if more > 0 else "")


def main():
    data = json.loads(sys.stdin.buffer.read().decode("utf-8", "replace"))
    path = data.get("transcript_path")
    if data.get("stop_hook_active") or not path:
        return
    if SAID_SO.search(str(data.get("last_assistant_message") or "")):
        return
    if not unchecked_files(path):
        return
    # The transcript is written in the background and can be a moment behind: look again.
    time.sleep(1)
    files = unchecked_files(path)
    if files:
        print(json.dumps({"decision": "block", "reason":
            "Code changed this turn (" + shown(files) + ") and no test, build, lint, type check or "
            "live check ran after the last change. Run the check that fits, or say in the reply "
            "what is not verified and why."}))


try:
    main()
except Exception:
    pass
PYEOF

"$PYTHON" -I -c "$SOURCE" 2>/dev/null

exit 0
