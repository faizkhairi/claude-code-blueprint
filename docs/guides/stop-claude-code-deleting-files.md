# How do I stop Claude Code from deleting my files?

Commit your work first, then add `ask` rules for the delete commands that Claude Code does not stop by itself. With a commit you can undo a wrong delete, and with the rules the common ones need your yes.

Claude Code already protects your home folder, your drive and your project folder from `rm`. The folders people report losing often went another way: `find -delete`, `Remove-Item -Recurse`, `cmd /c rmdir` or `robocopy`.

## 1. Commit before you let Claude work

```bash
git status        # check that no secret is about to be committed
git add -A
git commit -m "before Claude"
```

This is the step that brings a file back. `/rewind` restores what Claude changed with its edit tools, and [not what only a shell command changed](https://code.claude.com/docs/en/checkpointing). Files that git ignores, such as `.env` or a local database, need a copy somewhere else.

The commits live in the project folder too, so push them to GitHub or another server. If the folder is not a git repository yet, run `git init` first. If `git status` shows a file with a secret, add it to `.gitignore` before `git add`.

## 2. Know what is already protected

Claude Code checks some deletes by itself, and [no allow rule turns that off](https://code.claude.com/docs/en/permission-modes#critical-paths):

| Command | Target | What happens |
|---|---|---|
| `rm`, `rmdir` | The root and the folders directly under it, your home folder, the project folder and its parents, `"$DIR"/*` | It asks you, or refuses when nobody can answer. In `auto` mode, the safety check can decide some of these instead |
| `Remove-Item` in PowerShell | The root, the folders directly under it and your home folder, or a target that ends in `\*` | It refuses |
| `Remove-Item -Recurse` | The project folder and its parents | It follows your mode like any other command. `bypassPermissions` skips the check |

Everything else follows your permission mode:

- **Default mode** asks before any delete that you have not allowed.
- **`acceptEdits`** runs `rm` and `Remove-Item` inside the project without asking.
- **`auto` and `bypassPermissions`** can remove a folder such as `~/projects/app` without asking.

## 3. Add the rules

Add these to `~/.claude/settings.json`, which covers every project. If you use this repo's `setup.sh`, version 1.9.0 or later adds them for you, unless it warned that it found no Python. Search the file for `find *-delete*` to see whether you have them.

```json
{
  "permissions": {
    "ask": [
      "Bash(find *-delete*)",
      "Bash(find *-exec* rm *)",
      "Bash(rm -*r* *~/*)",
      "Bash(rm -*R* *~/*)",
      "Bash(rm -*r* *HOME*/*)",
      "Bash(rm -*R* *HOME*/*)",
      "Bash(cmd*rmdir *)",
      "Bash(cmd*/c rd *)",
      "Bash(cmd*/c \"rd *)",
      "Bash(cmd*del */s*)",
      "Bash(cmd*erase */s*)",
      "Bash(robocopy*)",
      "PowerShell(Remove-Item -r*)",
      "PowerShell(Remove-Item * -r*)",
      "PowerShell(cmd*rmdir *)",
      "PowerShell(cmd*/c rd *)",
      "PowerShell(cmd*/c \"rd *)",
      "PowerShell(cmd*del */s*)",
      "PowerShell(cmd*erase */s*)",
      "PowerShell(robocopy*)"
    ]
  }
}
```

If the file already has a `permissions` key or an `ask` list, add only the new lines inside it. Never write the same key twice, because only one of the two would count. On macOS and Linux you can leave out the `cmd`, `robocopy` and `PowerShell` lines.

An `ask` rule [wins over an `allow` rule](https://code.claude.com/docs/en/permissions), so these work even if you allowed `Bash(find *)`. If one asks too often, delete it, or move it to `allow` if you use `setup.sh`, which would add it again. A Bash rule does not cover the PowerShell tool, which is why some appear twice.

| Asks you first | Not touched by these rules |
|---|---|
| `find $DIR -type f -delete` | `find . -name '*.ts'` |
| `rm -rf ~/projects/app` | `rm -rf node_modules` |
| `Remove-Item node_modules -Recurse` | `Remove-Item file.txt` |

**Test it once.** Start a new session and ask Claude to run `find ./no-such-folder -type f -delete`. Claude Code should stop and ask you, or refuse if you are in `dontAsk` mode, where `setup.sh` starts you. If it asks, say no. If it runs, nothing is lost, because the folder does not exist. In that case, open `/permissions` and look for the rule: if it is not listed, the file has a mistake in it or is in another folder.

## 4. What happens when a rule matches

The line under the input box shows your mode, and `Shift+Tab` switches between most of them.

- **Default, `acceptEdits`, `auto` and `bypassPermissions`:** Claude Code asks you.
- **`dontAsk`:** the command is refused. This mode refuses every command that you have not allowed, so most deletes did not run there anyway.
- **`claude -p`, with no one at the keyboard:** the command is refused.

After a refusal, Claude may look for another command that does the same thing. Add a line to your `CLAUDE.md`: "If a delete is refused, stop and ask me. Do not retry it with another command."

## What still gets past

The rules read the command as it is written. They catch ordinary mistakes and are not a wall.

- **Programs and scripts:** `python -c "shutil.rmtree(...)"`, `bash -c "rm -rf ~/projects"`, `/bin/rm`, or a cleanup script in the project.
- **`rm -r` with another kind of path:** `rm -r ../other-project`, or a full path such as `/c/work/app`. A rule for every `rm -r` would also ask about `rm -rf node_modules`, so often that you would click yes without reading.
- **Unusual spelling:** `rm ~/projects -rf`, or `RD` in capitals from Git Bash.
- **Links inside a worktree:** on Windows, deleting a worktree can follow a linked folder, such as a shared `node_modules`, and empty the real one. Remove the link before you remove the worktree.

A few harmless commands are asked about too, for example `rm --force ~/notes.txt`.

For a stronger limit, run Claude Code in a container or a virtual machine that holds only what you can afford to lose, or turn on the [sandbox](https://code.claude.com/docs/en/sandboxing). A sandboxed command can still delete your project folder.

## Something was deleted. What now?

1. Stop Claude, and save as little as possible to that disk.
2. If the files were committed, run `git status` to see what is missing, then `git restore path/to/folder`. Avoid `git restore .`, because it also throws away your other uncommitted edits.
3. If not, look in your editor's local history (the **Timeline** view in VS Code), then in your backup. A file deleted from the shell does not go to the recycle bin.

---

More from this repo: [all guides](README.md), [the whole ask list](../SETTINGS-GUIDE.md#the-ask-list), [how the hooks work](../../hooks/README.md)
