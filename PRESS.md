# Press and media kit

Writing about Claude Code Blueprint, listing it in a directory, or covering it in another language? Quote it, screenshot it and reuse the text and images on this page; a link back to the repository is all we ask. If you redistribute the files themselves, the [MIT license](LICENSE) asks you to keep its notice.

## The repository

**https://github.com/faizkhairi/claude-code-blueprint**

Several unrelated projects on GitHub and in plugin directories also use the name "claude-code-blueprint". The owner name `faizkhairi` in the URL is how to tell this one apart.

To try it, the [Quick Start](README.md#quick-start) installs a single file. Maintained by [faizkhairi](https://github.com/faizkhairi), with translations and fixes from contributors.

## Descriptions

For a directory listing, use the one-line version. The taglines further down are the README headers, kept word for word.

When translating, keep the name "Claude Code Blueprint" and the terms CLAUDE.md, hooks, agents, skills and rules in English, as every README does.

**One line**

An independent library of ready-to-copy Claude Code files (CLAUDE.md, hooks, agents, skills and rules), with the reasoning behind them.

**About 50 words**

Claude Code Blueprint is an independent, open-source reference library for Claude Code, Anthropic's coding agent. It is not a framework to install. You copy files into your own setup: a CLAUDE.md with working rules, plus hooks, agents, skills and rules. The reasons behind each choice are written down. MIT licensed.

**About 150 words**

Claude Code Blueprint is an independent, open-source reference library for configuring Claude Code. It is not a framework, and it is not one plugin you install whole. You copy the pieces you want into your own `~/.claude` folder or project.

The first step is a single file. CLAUDE.md gives Claude Code a few working rules: check the work before calling it done, diagnose before fixing, and plan before a large change. From there a project can add hooks, which run outside the model's context and so add almost nothing to it, then agents, skills and path-scoped rules. Presets give a guided order, from minimal to full.

The reasoning is written down, much of it as the real incident that prompted a rule, and the README publishes the token cost of each piece. CI checks the counts in the docs against the files. The README is available in 11 languages. MIT licensed.

## Tagline in each language

The bold line at the top of each README, word for word.

| Language | Tagline |
|----------|---------|
| [English](README.md) | Prevent the most common AI coding mistakes: a library of ready-to-copy files (CLAUDE.md, hooks, agents) you mix into your own project to make Claude Code more reliable. |
| [日本語](i18n/README.ja.md) | AI コーディングで最も起こりがちなミスを防ぐ：コピペ可能なファイルのライブラリ（CLAUDE.md、hooks、agents）を自分のプロジェクトに組み込んで、Claude Code をより信頼できるものに。 |
| [한국어](i18n/README.ko.md) | 가장 흔한 AI 코딩 실수를 방지하세요: 복사-붙여넣기 가능한 파일 라이브러리 (CLAUDE.md, hooks, agents)를 자신의 프로젝트에 섞어 넣어 Claude Code를 더 신뢰할 수 있게 만드세요. |
| [简体中文](i18n/README.zh.md) | 防止最常见的 AI 编码错误：一个可直接复制的文件库（CLAUDE.md、hooks、agents），你可以混入自己的项目，让 Claude Code 更加可靠。 |
| [繁體中文](i18n/README.zh-TW.md) | 預防最常見的 AI 寫程式錯誤：一套可直接複製的檔案庫（CLAUDE.md、hooks、agents），混搭進你自己的專案，讓 Claude Code 更可靠。 |
| [Français](i18n/README.fr.md) | Évitez les erreurs les plus fréquentes du code généré par IA : une bibliothèque de fichiers prêts à l'emploi, à copier dans votre propre projet (CLAUDE.md, hooks, agents) pour rendre Claude Code plus fiable. |
| [Deutsch](i18n/README.de.md) | Verhindere die häufigsten KI-Coding-Fehler: eine Bibliothek aus kopierfertigen Dateien (CLAUDE.md, Hooks, Agents), die du in dein eigenes Projekt einmischst, damit Claude Code zuverlässiger arbeitet. |
| [Русский](i18n/README.ru.md) | Предотвратите самые частые ошибки ИИ-кодинга: библиотека готовых к копированию файлов (CLAUDE.md, hooks, agents), которые вы добавляете в свой проект, чтобы Claude Code работал надёжнее. |
| [Español](i18n/README.es.md) | Evita los errores más comunes de la programación con IA: una biblioteca de archivos listos para copiar (CLAUDE.md, hooks, agents) que puedes combinar en tu propio proyecto para que Claude Code sea más fiable. |
| [Português (Brasil)](i18n/README.pt-BR.md) | Evite os erros mais comuns de programação com IA: uma biblioteca de arquivos prontos para copiar (CLAUDE.md, hooks, agents) para você incluir no seu projeto e deixar o Claude Code mais confiável. |
| [Bahasa Indonesia](i18n/README.id.md) | Cegah kesalahan coding AI yang paling umum: pustaka file siap salin (CLAUDE.md, hooks, agents) yang bisa Anda padukan ke proyek sendiri untuk membuat Claude Code lebih andal. |

## Fact sheet

| Item | Value |
|------|-------|
| Name | Claude Code Blueprint |
| Repository | https://github.com/faizkhairi/claude-code-blueprint |
| License | MIT |
| First release | 1.0.0, 2026-03-25 |
| Latest release | 1.10.0, 2027-01-03 |
| Agents | 12 |
| Skills | 22 |
| Hooks | 21 |
| Rules | 6 |
| Presets | minimal, standard, core, full |
| README languages | 11 |
| Optional plugins | `blueprint-guards` (the guard hooks) and `faizkhairi-claude-code-blueprint` (two tested skills), from this repository's plugin marketplace |
| Other tools | The [cross-tool guide](docs/CROSS-TOOL-GUIDE.md) maps the same ideas to Copilot, Cursor, Cline and others |

The counts above are checked against the repository's files on every pull request.

## What it is, and what it is not

- **It is a reference.** Files to read, copy and adapt, each with the reason it exists ([WHY.md](docs/WHY.md)).
- **It is framework-agnostic.** It shapes how Claude Code works, not your application code, so the language and stack do not matter.
- **It is not a project template.** You copy files out of it. Running Claude Code inside the repository itself loads the blueprint's own CLAUDE.md.
- **It is not one plugin.** Only the guard hooks and two skills ship as plugins. Everything else is copied by hand or with `setup.sh`.
- **It is not affiliated with Anthropic.** It is an independent community project. Claude and Claude Code are Anthropic's products.

## Images

All files are in [`assets/`](assets/) and fall under the same MIT license. A suggested credit line: "Image: Claude Code Blueprint, github.com/faizkhairi/claude-code-blueprint". To embed or download one directly, use `https://raw.githubusercontent.com/faizkhairi/claude-code-blueprint/main/assets/` followed by the file name.

| File | Size (px) | Shows |
|------|-----------|-------|
| [card-social-preview.png](assets/card-social-preview.png) | 1280 x 640 | Title, short pitch and component counts. Good as a header image. |
| [card-overview.png](assets/card-overview.png) | 800 x 900 | Overview with component counts |
| [card-architecture.png](assets/card-architecture.png) | 800 x 900 | Which hook fires at each point of a session |
| [card-philosophy.png](assets/card-philosophy.png) | 800 x 900 | Four of the design principles behind the blueprint |
| [card-crosstool.png](assets/card-crosstool.png) | 800 x 900 | How the concepts map to Cursor, Codex CLI, Gemini CLI and Windsurf |
| [walkthrough.gif](assets/walkthrough.gif) | 800 x 450 | Animated walkthrough, the one at the top of the README |

If a number on a card ever differs from the fact sheet above, the fact sheet is the current one.

## Featured in

Third-party sites that have written about or listed the blueprint.

| Site | Language | What it is |
|------|----------|------------|
| [2R导航](https://2rdh.com/sites/1410.html) | Chinese | Directory entry |
| [Cult of Claude](https://cultofclaude.com/skills/claude-code-blueprint/) | English | Skills directory listing |
| [Skills.lc](https://skills.lc/faizkhairi/claude-code-blueprint/faizkhairi-claude-code-blueprint-e2e-check) | English | Skills directory listing (one page per skill) |

Wrote about it, or found a page we missed? Tell us in [Discussions](https://github.com/faizkhairi/claude-code-blueprint/discussions) and we will add it.

## Contact

Questions, corrections and interview requests go to [GitHub Discussions](https://github.com/faizkhairi/claude-code-blueprint/discussions). Security reports follow [SECURITY.md](SECURITY.md). To translate the README into another language, see [Adding a translation](CONTRIBUTING.md#adding-a-translation).
