#!/bin/bash
# Checks the permissions.ask rules in examples/settings-template.json against real commands.
#
# WHY THIS EXISTS
#
# A permission rule that matches nothing looks exactly like one that works: no error, no
# warning, and the command runs. So every rule needs a command that it catches, and the
# everyday commands next to it must stay free, or people learn to click yes.
#
# WHAT IT CHECKS
#
#   ASK    commands that must match a rule. Every rule must be hit by at least one of them.
#   FREE   everyday commands that must match none.
#   KNOWN  commands the rules get wrong, and docs/guides/stop-claude-code-deleting-files.md
#          says so. When one changes, update the guide.
#   twins  every Bash rule has the same rule for PowerShell, except the ones named in NO_TWIN.
#   guide  the rules to copy in that guide are the template's.
#
# WHAT IT CANNOT SEE
#
# This is a copy of the documented matching (https://code.claude.com/docs/en/permissions): `*`
# matches anything, a chain is split and each part is checked, PowerShell ignores case and
# resolves aliases. It catches a broken pattern, not a change in Claude Code itself.
#
# Run: bash tests/ask-rules.sh [settings.json]

set -u

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
FILE="${1:-$ROOT/examples/settings-template.json}"

# python3 can be the Windows Store stub, and python can be a Python 2: run it before trusting it.
PY=""
for c in python3 python py; do
  if "$c" -I -c 'import sys; sys.exit(0 if sys.version_info[0] == 3 else 1)' > /dev/null 2>&1; then PY="$c"; break; fi
done
if [ -z "$PY" ]; then
  echo "  FAIL: Python 3 is needed to read the template"
  exit 1
fi

PYTHONIOENCODING=utf-8 "$PY" - "$FILE" "$ROOT/docs/guides/stop-claude-code-deleting-files.md" << 'PYTEST'
import json, re, sys

# (tools, command): B = Bash, P = PowerShell, BP = both.
ASK = [
    ("B", "find ./cache -type f -delete"),
    ("B", "T=; find $T -type f -delete"),
    ("B", "echo cleaning && find build -delete"),
    ("B", "find . -name '*.log' -exec rm {} +"),
    ("B", "find . -type d -name dist -exec rm -rf {} \\;"),
    ("B", "rm -rf ~/projects"),
    ("B", "rm -fr ~/projects/app"),
    ("B", "rm -r -f ~/projects"),
    ("B", "rm -R ~/projects"),
    ("B", 'rm -rf "$HOME"/projects'),
    ("B", "rm -rf ${HOME}/projects"),
    ("B", "rm -Rf $HOME/projects"),
    ("B", 'cmd //c "rmdir /s /q build"'),
    ("B", 'cmd //c "rd /s /q build"'),
    ("B", 'cmd.exe //c "del /s /q build"'),
    ("B", 'cmd //c "erase /s /q build"'),
    ("B", "cmd //c rd //s //q build"),
    ("B", "robocopy empty build //MIR"),
    ("B", "robocopy.exe a b //MOVE //E"),
    ("P", "Remove-Item -Recurse -Force build"),
    ("P", "Remove-Item build -Recurse -Force"),
    ("P", "Remove-Item -Path build -Recurse"),
    ("P", "remove-item build -recurse"),
    ("P", "rm -rf build"),
    ("P", "ri build -r"),
    ("P", "rd build -Recurse"),
    ("P", "del build -Recurse -Force"),
    ("P", "cd src; Remove-Item build -Recurse"),
    ("P", "Get-ChildItem build | Remove-Item -Recurse"),
    ("P", 'cmd /c "rmdir /s /q build"'),
    ("P", "cmd /c rmdir /s /q build"),
    ("P", 'cmd /c "rd /s /q build"'),
    ("P", "cmd /c RD /s /q build"),
    ("P", 'cmd /c "del /s /q build"'),
    ("P", 'cmd /c "erase /s /q build"'),
    ("P", "robocopy empty build /MIR"),
    ("BP", "gh repo delete me/app --yes"),
    ("BP", "gh repo archive me/app"),
    ("BP", "gh repo edit --visibility public"),
    ("BP", "gh repo rename app2"),
    ("BP", "gh release delete v1.0.0"),
    ("BP", "gh secret set TOKEN"),
    ("BP", "gh secret delete TOKEN"),
    ("BP", "gh secret remove TOKEN"),
    ("BP", "gh auth token"),
    ("BP", "gh api -X DELETE repos/me/app"),
    ("BP", "git reset --hard"),
    ("BP", "git reset HEAD~1 --hard"),
    ("BP", "git clean -fd"),
    ("BP", "git restore ."),
    ("BP", "git restore ./"),
    ("BP", "git restore :/"),
    ("BP", "git restore --staged --worktree ."),
    ("BP", "git restore --source HEAD~1 ."),
    ("BP", "git checkout ."),
    ("BP", "git checkout -- ."),
    ("BP", "git checkout -f main"),
    ("BP", "git checkout --force main"),
    ("B", "git branch -D old"),
    ("BP", "git branch --delete --force old"),
    ("BP", "git push --force origin main"),
    ("BP", "git push -f origin main"),
    ("BP", "git push origin main -f"),
    ("BP", "docker system prune -a"),
    ("BP", "docker volume rm data"),
    ("BP", "docker volume remove data"),
    ("BP", "docker volume prune -f"),
    ("BP", "docker compose down -v"),
    ("BP", "npm publish --access public"),
    ("BP", "npm unpublish app@1.0.0"),
    ("BP", "pnpm publish --no-git-checks"),
    ("BP", "pnpm -r publish --access public"),
    ("BP", "yarn publish --new-version 1.0.1"),
    ("BP", "yarn npm publish --access public"),
    ("BP", "vercel --prod"),
    ("BP", "npx vercel deploy --prod"),
    ("BP", "vercel promote app.vercel.app"),
    ("BP", "vercel remove app"),
    ("BP", "vercel rm app"),
    ("BP", "vercel env rm KEY production"),
    ("B", "chmod -R 777 ."),
]

FREE = [
    ("B", "find . -name '*.ts'"),
    ("B", "find . -name '*.sh' -exec chmod +x {} +"),
    ("B", "find src -type f -exec grep -l TODO {} +"),
    ("B", "rm file.txt"),
    ("B", "rm -f ~/notes.txt"),
    ("B", "rm -rf node_modules"),
    ("B", "rm -rf dist build .cache"),
    ("B", "rm -rf ./tmp && npm run build"),
    ("B", "rm -rf /tmp/work"),
    ("B", "ls ~/projects"),
    ("B", "cp -r template ~/projects/app"),
    ("B", "rmdir empty"),
    ("B", 'cmd //c "dir /s"'),
    ("B", 'cmd //c "npm run build"'),
    ("B", "chmod 755 setup.sh"),
    ("P", "Remove-Item file.txt"),
    ("P", "Remove-Item file.txt -Force"),
    ("P", "Get-ChildItem -Recurse src"),
    ("P", "Copy-Item template app -Recurse"),
    ("P", 'cmd /c "dir /s"'),
    ("P", "cmd /c npm run build"),
    ("BP", "git status"),
    ("BP", "git reset HEAD~1"),
    ("BP", "git restore src/app.ts"),
    ("BP", "git checkout main"),
    ("BP", "git checkout -b feature"),
    ("BP", "git branch -d merged"),
    ("BP", "git push origin feature"),
    ("BP", "git push -u origin feature"),
    ("BP", "git worktree remove ../app-wt"),
    ("BP", "gh pr create --fill"),
    ("BP", "gh release view v1.0.0"),
    ("BP", "gh api repos/me/app"),
    ("BP", "docker compose down"),
    ("BP", "docker compose up -d"),
    ("BP", "docker ps"),
    ("BP", "npm run build"),
    ("BP", "npm install"),
    ("BP", "vercel env ls"),
]

# (tool, command, is it asked about today?)
KNOWN = [
    ("B", "rm ~/projects -rf", False),
    ("B", 'cmd //c "RD /s /q build"', False),
    ("B", "rm -r ../other-project", False),
    ("B", 'bash -c "rm -rf ~/projects"', False),
    ("B", "/bin/rm -rf ~/projects", False),
    ("B", "python -c \"import shutil; shutil.rmtree('build')\"", False),
    ("B", "git -C ../app reset --hard", False),
    ("B", "rm --force ~/notes.txt", True),
    ("B", "rm -f server.log ~/notes.txt", True),
    ("P", "Remove-Item 'my -run.log'", True),
]

# PowerShell ignores case: its -D rule would also ask about the safe -d. chmod, find and a Bash
# style rm do not exist there; Remove-Item and its aliases have their own rules.
NO_TWIN = {
    "git branch -D *", "chmod *777*", "find *-delete*", "find *-exec* rm *",
    "rm -*r* *~/*", "rm -*R* *~/*", "rm -*r* *HOME*/*", "rm -*R* *HOME*/*",
}
ONLY_POWERSHELL = {"Remove-Item -r*", "Remove-Item * -r*"}
ALIASES = {"ri", "rm", "rmdir", "rd", "del", "erase"}


def parts(command):
    """Split a chain on ; & | and newlines, outside quotes."""
    out, quote = [""], ""
    for ch in command:
        if quote:
            quote = "" if ch == quote else quote
        elif ch in "'\"":
            quote = ch
        elif ch in ";&|\n":
            out.append("")
            continue
        out[-1] += ch
    return [p.strip() for p in out if p.strip()]


def matches(tool, pattern, command):
    flags = re.S | (re.I if tool == "PowerShell" else 0)
    tail = ""
    # A last " *" also covers the command with nothing after it, if it is the only wildcard.
    if pattern.endswith(" *") and pattern.count("*") == 1:
        pattern, tail = pattern[:-2], r"(\s.*)?"
    rx = ".*".join(re.escape(p) for p in pattern.split("*")) + tail
    for part in parts(command):
        if tool == "PowerShell":
            first, _, rest = part.partition(" ")
            if first.lower() in ALIASES:
                part = ("Remove-Item " + rest).strip()
        if re.fullmatch(rx, part, flags):
            return True
    return False


rules, bad = [], []
for raw in json.load(open(sys.argv[1], encoding="utf-8"))["permissions"]["ask"]:
    m = re.fullmatch(r"(Bash|PowerShell)\((.+)\)", raw)
    if m:
        rules.append(m.groups())
    else:
        bad.append("not a Bash or PowerShell rule: " + raw)

passed = 0
hit = set()
TOOLS = {"B": ["Bash"], "P": ["PowerShell"], "BP": ["Bash", "PowerShell"]}


def check(tool, command, want, label):
    global passed
    found = [r for r in rules if r[0] == tool and matches(tool, r[1], command)]
    if bool(found) == want:
        passed += 1
    else:
        bad.append("%s: %s `%s` %s" % (label, tool, command,
                   "matches no rule" if want else "is matched by " + ", ".join(r[1] for r in found)))
    return found


for tools, command in ASK:
    for tool in TOOLS[tools]:
        hit.update(check(tool, command, True, "must ask"))
for tools, command in FREE:
    for tool in TOOLS[tools]:
        check(tool, command, False, "must not ask")
for tools, command, want in KNOWN:
    check(TOOLS[tools][0], command, want, "the guide says otherwise")

for rule in rules:
    if rule in hit:
        passed += 1
    else:
        bad.append("no command in ASK reaches %s(%s)" % rule)
if len(rules) != len(set(rules)):
    bad.append("a rule is listed twice")

bash = {p for t, p in rules if t == "Bash"}
power = {p for t, p in rules if t == "PowerShell"}
for p in sorted(bash - power - NO_TWIN):
    bad.append("PowerShell twin missing: " + p)
for p in sorted(power - bash - ONLY_POWERSHELL):
    bad.append("Bash twin missing: " + p)
for p in sorted((NO_TWIN - bash) | (NO_TWIN & power) | (ONLY_POWERSHELL - power)):
    bad.append("exception list is out of date: " + p)

# The guide prints the delete rules to copy: they must be the template's, all of them.
guide = open(sys.argv[2], encoding="utf-8").read()
block = re.search(r"```json\n(.*?)```", guide, re.S)
shown = json.loads(block.group(1))["permissions"]["ask"] if block else []
deletes = ["%s(%s)" % r for r in rules if re.match(r"find |rm |cmd|robocopy|Remove-Item ", r[1])]
if deletes and shown == deletes:
    passed += 1
else:
    bad.append("the guide's list differs from the template: %s" % sorted(set(shown) ^ set(deletes)))

print("=== Ask rules ===\n")
for b in bad:
    print("  FAIL: " + b)
print("\nRules: %d  PASS: %d  FAIL: %d" % (len(rules), passed, len(bad)))
sys.exit(1 if bad else 0)
PYTEST
