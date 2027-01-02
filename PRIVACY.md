# Privacy

This page covers the `faizkhairi-claude-code-blueprint` plugin in [plugins/blueprint-skills](plugins/blueprint-skills/README.md).

**The plugin collects nothing.** It is two skills written as plain text. It has no hooks, scripts, servers or analytics, and it sends nothing to its author or to anyone else. There is no service behind it, so no data is kept.

**What Claude reads and runs.** Both skills tell Claude to read the code in your project that your question is about. `diagnose-before-finding` can also have Claude run a test, a web request or a read-only database query, and look at live settings, to check whether something is really a bug. Claude Code's permission settings decide what it may run. What you type, what Claude reads and what those commands return go to Anthropic, or to the provider you set up for Claude Code, as with any other Claude Code session. Their terms apply, not ours: see [Claude Code data usage](https://code.claude.com/docs/en/data-usage).

**What is saved.** `elicit-requirements` can save a requirements summary as a file after you confirm it. `diagnose-before-finding` can have Claude add temporary debug lines or a fix to your code. These are ordinary files where you run Claude Code; the plugin sends no copy anywhere.

**Changes.** The history of this page is in Git. Questions: [open an issue](https://github.com/faizkhairi/claude-code-blueprint/issues).
