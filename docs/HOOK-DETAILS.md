# Hook details: what the guards read, and what they miss

You do not need this page to use the hooks. It is for two cases: a guard stopped a command and you want to know why, or you want to change a guard. For what each hook does, and how to turn one off, see [hooks/README.md](../hooks/README.md).

- [The git guards](#the-git-guards): `block-git-push.sh` and `pre-commit-secret-scan.sh`
- [The read-only agent guard](#the-read-only-agent-guard): `agent-write-guard.sh`

Both read the text of a command before it runs. They stop honest mistakes. They are not a sandbox, and a command that hides what it does on purpose can get past them.

## The git guards

### One parser in three scripts

`block-git-push.sh`, `pre-commit-secret-scan.sh` and `post-commit-review.sh` hold the same command parser, between the lines `BEGIN SHARED CMDPARSE` and `END SHARED CMDPARSE`. Each hook stays a single file that you can copy, so the text is repeated. `test-hooks.sh` compares the copies: edit all three together.

The parser works out which git command would run:

- It splits the line on `; && || |` and newlines, outside quotes.
- It unwraps `env`, `sudo`, `VAR=val`, `bash -c`, `eval` and `$(...)`.
- It knows `git` and `git.exe`, with `-C`, `-c` and the other global options.
- It follows `cd`, `pushd` and `Set-Location` from one part to the next.

The three scripts start Python only when the command could hold a push or a commit. Any other command, such as `ls`, is let through by a short check in Bash.

In the settings template, the two guards run for both the `Bash` and the `PowerShell` tool.

### When they cannot tell, they block

A guard blocks with a message, and does not guess, when it meets one of these:

- a variable or a substitution as the command or the subcommand
- a shell alias given with `-c alias.x=!...`
- a commit folder that comes from a variable, a substitution, `~user` or `cd -`
- a missing folder or an unknown remote
- `git add -f` with a file name built at run time
- a `--git-dir` or `--work-tree` whose value is built at run time
- for a push, also a `--repo`, or a remote setting given with `-c`, that is built at run time
- text that does not parse, or an error while judging it
- an error while a commit scan is being prepared, or a parser that stops abnormally on a command that mentions `push` or `commit`

In PowerShell, a `( )` after a command name is one argument built at run time. As the remote of a push it blocks. As a redirect target or a commit message it changes nothing.

A `cd` inside a block is judged both ways, as run and as skipped. So a push can be blocked because of the folder that the block did not take, and more than eight possible folders block as unknown.

### When the secret scan reads every changed file

It normally scans what the commit would record. It reads every changed file when it cannot know the list:

- a file argument of `git add` or `git commit` is built at run time
- the paths come from a pipe or a file (`xargs git add`, `--pathspec-from-file`)
- a `git add` fails when the hook tries it

The scan has no exception for `--no-verify` or `--amend`. Those flags skip git's own hooks, not this one. `$GITLEAKS_BIN` names the gitleaks program to use.

### What the git guards do not see

- **Text handed to another program:** `echo "git push" | bash`, `find . -exec git push {} \;`, `su -c 'git push'`, and the PowerShell `iex` and `Start-Process` forms.
- **PowerShell started in an unusual way:** `pwsh -EncodedCommand` (base64 text), or an abbreviated parameter. Only `-Command`, `-c` and `-cmd` are read. The glued form `cmd /c"..."` is not read either.
- **A command inside a PowerShell hashtable,** such as `@{ r = git push }`.
- **A wrapper they do not know,** such as `chrt 10 git push`.
- **The failure branch of a condition that does the `cd`:** in `if cd x; then ...; else git push; fi` the push is judged in `x` only. The same goes for `elif`.
- **A folder change by `popd` or `Pop-Location`.**
- **A `cd` behind `&&` or `||` that did not happen:** it is taken as run. After `false && cd ../other; git push` the push is judged in `../other`.
- **A push address that only comes from configuration:** a file pulled in with `-c include.path=<file>`, or `GIT_CONFIG_*` variables. Only `remote.`, `url.`, `branch.` and `push.` keys given with `-c` are applied.
- **For the secret scan, a file that is not there yet:** a file staged with `git update-index` in the same command line, or a secret written to a new file earlier in that line (`echo "$KEY" > .env && git add .env && git commit`). When the hook runs, there is nothing to scan.

### When a guard fails

- **No Python:** the secret scan prints a warning on stderr and allows the commit. `block-git-push.sh` does the same for a push.
- **No git on the `PATH`:** `block-git-push.sh` allows with a warning.
- **Timeout:** when Claude Code stops a hook at its time limit, the command runs. Set `onFailure: "block"` on the hook to turn that around ([fields](../hooks/README.md#handler-types-and-fields)). It is off here on purpose.

### The guards' own git calls

A `-c` pair from the command is not passed on to the guards' own git calls, so `git -c core.fsmonitor=<program> commit` cannot make a hook run a program before you decide. There is one exception. To find out where a push goes, `block-git-push.sh` passes on pairs whose key starts with `remote.`, `url.`, `branch.` or `push.`, in upper or lower case.

### The list of blocked domains

`block-git-push.sh` blocks the domains in its `BLOCKED_DOMAINS` line. The line ships with `internal.example.com`, so it blocks no push to a real server until you add your own. With the [guards plugin](../plugins/blueprint-guards/README.md), the `blocked_domains` option reaches the script as `CLAUDE_PLUGIN_OPTION_BLOCKED_DOMAINS`. When that names at least one domain, it replaces the list.

## The read-only agent guard

`agent-write-guard.sh` reads `agent_type` from the hook input. That field is there only inside a subagent, or in a session started with `claude --agent <name>`, so the main chat is never limited.

### Which agents, which tools

- The default list is the agents in this repo with `permissionMode: plan`, except memory-curator.
- `AGENT_WRITE_GUARD_AGENTS` replaces the list. Give names with spaces between them, for example in the `env` block of `settings.json`.
- It judges `Monitor` commands like Bash. Add `Monitor` to the matcher in your settings if your Claude Code version does not already run the Bash entry for them.
- If the checker itself fails (very deeply nested input, or no usable way to start Python), a guarded agent gets a refusal. Only a missing Python allows.

### What it refuses

**Git**
- a `GIT_*=` variable set on the command
- `git fetch --upload-pack` and `--recurse-submodules`, `git grep -O`, `git --exec-path`
- A plain `git fetch` is allowed on purpose: it updates remote-tracking refs, never the working tree.

**Packages**
- package runners: `npx`, `bunx`, `pnpm dlx`, `yarn dlx`
- changes, also when they come after an option with a value: `npm --prefix . install x`, `npm version`, `npm publish`, `python -m pip install`
- `npm config set|delete|edit`, `npm cache clean`, `npm pack`, and `cargo fmt` without `--check`
- These stay reads: `npm config get|list`, `npm pkg get` and a bare `npm version`.

**Files**
- `curl -o` and `-O`, `wget`, `sort -o`
- `flock`, `robocopy`, `xcopy`, `Expand-Archive`, `Compress-Archive`, `rg --pre`
- PowerShell `[IO.File]::Write*`, and a `.Delete(`, `.MoveTo(` or `.CopyTo(` call
- links of any kind: `ln`, `mklink` (also through `cmd /c`), `junction`, `fsutil hardlink`, `fsutil reparsepoint`, and `New-Item` of any item type

**Commands that start other code**
- backtick and quoted `$(...)` substitutions
- `trap` with an action. A bare `trap`, `trap -l` and `trap -p` are reads.
- `start` in Bash
- in PowerShell: `start`, `iex`, `Invoke-Expression`, `Start-Process`, `saps`, `Invoke-Command`, `icm`, `Start-Job`, `sajb`, `Start-ThreadJob`, `Invoke-Item`, `ii`, `Invoke-WmiMethod`, `Invoke-CimMethod`, `[scriptblock]::Create` and `New-Object -ComObject`

### How it finds the real command

- Names are matched on the bare name, so `/usr/bin/xargs` and `\xargs` are both `xargs`.
- `env -S` (also `--split`, or any prefix of `--split-string`) judges the split string with the words after it.
- The bodies of `<(...)` and `>(...)` are commands.
- `watch` and `script -c` have their command string judged.
- `stdbuf`, `chrt`, `taskset` and `busybox` are unwrapped like `nice` and `timeout`.
- The checks run on the raw text, and again on a copy without quotes, backslashes and line continuations (in PowerShell, also without backticks). So a name split as `HO''ME`, or a keyword split as `fun"ction`, is seen.

### Heredocs and here-strings

A heredoc body is treated as text only in the plain one-line shape `<reader> [args] <<[-]DELIM`:

- The reader is the bare name `cat`, `grep`, `egrep`, `fgrep`, `head`, `tail`, `wc`, `jq`, `sort`, `nl` or `:`. It comes first on its line, with no path, quote or leading backslash, and nothing before it such as `VAR=value`, `PATH=...` or `!`.
- `less` and `more` are not readers, because `less -o`, `--log-file` and `+!cmd` write or run.
- The delimiter may be quoted, also as `\EOF`, and must close. `cat<<EOF` with no space is the same heredoc.
- After it, at most `> file` or `>> file`.
- Before the `<<` there is no `( ) $` backtick, backslash, `| ; & <` or quote, and no trailing backslash. A `$HOME`, `${HOME}` or `"$HOME"` expansion is fine.

Any other shape is judged as commands, because bash may run the body. So is a `$(...)` in an unquoted body. No heredoc counts as text when:

- the command defines a function or alias (`function`, `name() {`, `alias`, `shopt`, `enable`, `hash`, `Set-Alias`), because a reader name could then be anything
- it sets `PATH`, `LD_PRELOAD`, `BASH_ENV` or `IFS`
- it uses `eval`
- an unquoted body has a line that ends in an odd number of backslashes, because that can end the heredoc early

A `<<<` here-string is text for a bare reader, for `read`, and for a plain text filter: `tr`, `cut`, `rev`, `fold`, `fmt`, `tac`, `column`, `paste`, `base64`, `od` and the checksum tools. `sed` and `awk` are not on that list, because they can run text. A pipe may carry it on only to another reader or filter. So these are refused: `bash <<< 'rm x'`, `cut -c1 <<< 'rm x' | sh`, and a loop fed by `done <<<`.

### Writing to the agent's own memory folder

A guarded agent may write inside `~/.claude/agent-memory/<agent>/`. These commands are allowed when every target is a plain absolute path in that folder: `rm`, `cp`, `touch`, `mkdir`, `curl -o`, `wget -O` and `sort -o`.

**Paths it accepts.** The path may start with `$HOME`, `${HOME}`, `"$HOME"` or `~`, and `"$HOME"/...` is expanded. Bash splits an unquoted `$HOME` or `${HOME}`, so those count only when your home path has no space and none of `*?[`. `~` and `"$HOME"` always count, and PowerShell does not split.

**Paths it refuses.** A relative path, a quoted path, a backslash, a glob, a brace, another variable, a `..` component, a `~` or `:` inside the path, or a component made only of dots and spaces.

**Options of `cp`.** Only `-r -R -p -f -v -n -t`, and `--preserve=<list>` without `mode` or `all`. A copied file keeps its mode, so an executable stays executable.

**The whole allowance is off** when the path could mean another place:

- the command changes the folder: `cd`, `pushd`, `popd`, `Set-Location`, `sl`, `Push-Location`, `chdir`, `env -C`, `sudo -D`
- it uses the word `HOME`, `USERPROFILE`, `HOMEDRIVE` or `HOMEPATH` other than as `$HOME` or `${HOME}`: an assignment, `for HOME in`, `read HOME`, `unset HOME`, `printf -v HOME`, `$env:HOME`, `Set-Variable HOME`. PowerShell ignores case here.
- it can set a variable whose name the text does not show: `eval`, `read`, `mapfile`, `readarray`, `printf -v`, `declare`, `typeset` or `local` with `-n`, `${!name}`
- the same in PowerShell: `Set-Variable`, `sv`, `New-Variable`, `nv`, `Set-Item` or `si` on `variable:` or `env:`, or `SetEnvironmentVariable`
- it runs under `xargs`, `parallel` or `find -exec`

A word such as `eval`, `read` or `cd` anywhere in the command turns the allowance off. Words inside a plain heredoc with a quoted delimiter (`<<'EOF'`, `<<"EOF"`, `<<\EOF`) do not count, because bash never runs that body. So `cat > ~/.claude/agent-memory/<agent>/n.md <<'EOF'` stays allowed for a note that mentions `cd`, `HOME` or `eval`. Words in an unquoted body do count.

### Nothing in the memory folder is ever run

A path under `.claude/agent-memory`, in any spelling and with `..` resolved, is refused:

- as the command, or as the argument of `source` or `.`
- as the program file of an interpreter: `bash`, `sh`, `zsh`, `dash`, `ksh`, `fish`, `python*`, `py`, `node`, `deno`, `bun`, `perl`, `ruby`, `php`, `pwsh`, `powershell`, `cmd`, `wsl`. Options and their values are skipped.
- as a file that an interpreter loads through an option: `node -r`, `--require`, `--import`, `--loader`, `bash --rcfile`, `--init-file`, `ruby -r`
- as the `-f` program of `sed`, `awk` or `make`, also `gawk -E` and `-i`, and `-f -` with the file on `<`
- as the `<` input of an interpreter, unless `-c` or `-e` gives the code

### What the agent guard does not see

- an interpreter that writes a file itself: `python -c`, `node -e`
- a script file outside the memory folder that is run by name
- a file in the memory folder reached through `eval "$(cat file)"`, or through a glob spelling of its path
- a `sed` or `awk` program: `sed e`, `sed w`, and `system()` and redirects in `awk`
- an archive tool, a git alias, a `curl -K` config file, `curl --output-dir`
- other launchers: `strace`, `chroot`, `unshare`, `systemd-run`, `su -c`
- a symlink inside the memory folder that was made earlier. It is not followed, and the agent cannot make a new one.
- text piped into a shell, other than a heredoc

The allowances are narrow on purpose: when an unusual spelling can be seen, it is refused.
