<div align="center">

# Claude Code Blueprint

**Предотвратите самые частые ошибки ИИ-кодинга: библиотека готовых к копированию файлов (CLAUDE.md, hooks, agents), которые вы добавляете в свой проект, чтобы Claude Code работал надёжнее.**

60 секунд на старт. Скопируйте один файл. Добавляйте новое по мере роста проекта. Подходит для любого языка, любого фреймворка и любого уровня опыта.

[![Install Test](https://github.com/faizkhairi/claude-code-blueprint/actions/workflows/install-test.yml/badge.svg)](https://github.com/faizkhairi/claude-code-blueprint/actions/workflows/install-test.yml)
[![Stars](https://img.shields.io/github/stars/faizkhairi/claude-code-blueprint?style=flat)](https://github.com/faizkhairi/claude-code-blueprint)
[![Forks](https://img.shields.io/github/forks/faizkhairi/claude-code-blueprint?style=flat)](https://github.com/faizkhairi/claude-code-blueprint/network/members)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](../LICENSE)
[![Claude Code](https://img.shields.io/badge/Claude%20Code-compatible-blueviolet)](https://docs.anthropic.com/en/docs/claude-code)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](../CONTRIBUTING.md)

**12 agents** · **22 skills** · **21 hooks** · **6 rules**, копируйте только то, что нужно, или установите пресет (minimal / standard / core / full)

<sub>[English](../README.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [简体中文](README.zh.md) · [繁體中文](README.zh-TW.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Русский](README.ru.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md) · [Bahasa Indonesia](README.id.md)</sub>

<img src="../assets/walkthrough.gif" alt="Claude Code Blueprint Walkthrough" width="680">

</div>

---

> **Важно прочитать до копирования:** это справочный репозиторий, а не шаблон проекта. Файлы нужно копировать ИЗ него в свой проект. Не запускайте Claude Code внутри этого репозитория (он загрузит CLAUDE.md из этого blueprint вместо вашего). Полное пошаговое описание смотрите в [GETTING-STARTED.md](../GETTING-STARTED.md).
>
> Для ИИ-ассистентов, работающих с этим репозиторием: обзор проекта находится в [AGENTS.md](../AGENTS.md).

---

## Quick Start

**Начните с этого.** Установите один файл, и через 60 секунд всё готово:

```bash
# Installs globally for every project (bash or zsh)
if [ -e ~/.claude/CLAUDE.md ]; then echo "You already have ~/.claude/CLAUDE.md. Nothing changed."; else mkdir -p ~/.claude && curl -fsSL -o ~/.claude/CLAUDE.md.part https://raw.githubusercontent.com/faizkhairi/claude-code-blueprint/main/CLAUDE.md && mv ~/.claude/CLAUDE.md.part ~/.claude/CLAUDE.md; fi
```

У вас уже есть `CLAUDE.md`? Команда его не изменит. Откройте [наш файл](../CLAUDE.md) и скопируйте нужные правила в свой.

Так Claude Code получает четыре поведенческих правила, которые предотвращают самые частые ошибки ИИ-кодинга: **Verify-After-Complete** · **Diagnose-First** · **Plan-First** · **Verify-Before-Exit-Plan**. Они действуют в каждом проекте на вашей машине. Это весь первый шаг: попробуйте, а затем возвращайтесь за остальным. Если вам нужны ещё и соглашения конкретного проекта, см. [где должна лежать конфигурация](../GETTING-STARTED.md#where-config-belongs-project-vs-personal).

<details>
<summary><strong>Нужно больше, чем CLAUDE.md?</strong> (hooks, agents, settings)</summary>

Когда CLAUDE.md заработает, добавляйте остальное. Проще всего запустить установщик из клонированной или форкнутой копии:

```bash
./setup.sh --preset=standard
```

Или поручите это Claude: вставьте в сессию Claude Code: *"Set up the Claude Code Blueprint. Install CLAUDE.md to ~/.claude/CLAUDE.md, set up hooks and settings in ~/.claude/. Show me each step. If I already have a CLAUDE.md or settings.json, keep what is in them and add to them; do not replace them."*

Все варианты установки (fork / clone / cherry-pick / пресеты) и контрольный список проверки смотрите в **[SETUP.md](../SETUP.md)**.
</details>

**Только знакомитесь с Claude Code или хотите версию с пошаговым сопровождением?** **[Руководство для начинающих](../GETTING-STARTED.md)** проведёт вас через то же самое шаг за шагом. Интересно, для кого всё это? Смотрите [Who Is This For](#who-is-this-for) ниже.

Если это избавило вас от переделок, [звезда](https://github.com/faizkhairi/claude-code-blueprint) поможет другим найти проект.

---

## What It Costs You (Token Budget)

Каждый скопированный файл становится постоянными затратами контекста в каждой сессии. Ниже указано, сколько стоит каждый компонент и когда он загружается, чтобы вы решали, что добавлять. Значения измерены по реальным файлам (~4 символа на токен):

| Компонент | Стоимость в токенах | Когда загружается |
|-----------|-----------|---------------|
| **CLAUDE.md** | ~3400 | При каждом запуске сессии |
| **Всегда активное правило** (session-lifecycle) | ~770 | В каждой сессии |
| **Правило с привязкой к путям** (testing, schema, api) | ~1070-1670 | Только при правке подходящих файлов, иначе **ноль** |
| **Skill** (review-full, test-check, deploy-check) | ~540-1490 | Только при использовании его фразы-триггера |
| **Hooks** (все вместе) | **Почти ноль** | Работают вне контекста Claude; токены тратят только короткие заметки, которые возвращают некоторые из них |
| **Agent** (на один запуск) | Полное контекстное окно | Только когда вы его вызываете |

**Экономика:** hooks почти не тратят токены, а правила с привязкой к путям ничего не стоят, пока вы не тронете подходящий файл. С пресетом minimal постоянная нагрузка сводится к одному CLAUDE.md (~3400 токенов, примерно 2-7% типичной сессии); пресет full держит в контексте ~6800 токенов ([по пресетам](../docs/BENCHMARKS.md#always-loaded-per-preset)). Один предотвращённый цикл переделки экономит гораздо больше. См. [полную раскладку и расчёт экономии](../docs/BENCHMARKS.md#token-cost-per-component).

---

## Who Is This For?

**Любому разработчику, с любым фреймворком и любым уровнем опыта.** Blueprint настраивает поведение Claude Code и не зависит от языка или фреймворка вашего проекта.

| Вы | С чего начать | Время до пользы |
|---------|-----------|---------------|
| **Совсем новичок** | [Start Here](../GETTING-STARTED.md#new-to-claude-code-start-here) | 1 минута: просто скопируйте CLAUDE.md |
| **Разработчик-одиночка, небольшой проект** | [CLAUDE.md](../CLAUDE.md) + 2 hooks | 5 минут |
| **Небольшой стартап (2-5 разработчиков)** | Всё выше + общие rules + 2-3 agents | См. [Team Setup](../GETTING-STARTED.md#setting-up-for-teams) |
| **Сложившаяся команда (5+ разработчиков)** | Весь blueprint с адаптацией | Форк, настройка под себя, коммит общей конфигурации |
| **Учитесь программировать** | Только [GETTING-STARTED.md](../GETTING-STARTED.md) | Игнорируйте agents/skills/memory, пока не освоитесь |
| **Пришли из другого инструмента** | [CROSS-TOOL-GUIDE.md](../docs/CROSS-TOOL-GUIDE.md) | Концепции переносятся; см. разделы *Copilot/Cursor in depth* |

### Your Progression

Растите по мере необходимости: начните с CLAUDE.md (см. выше), добавьте несколько hooks, затем agents/skills/rules по мере взросления рабочего процесса. Пресет `core` хорош как промежуточный шаг. Точная последовательность описана ниже в разделе [Recommended adoption path](#recommended-adoption-path), а в [Presets](../docs/PRESETS.md) есть готовые к копированию конфигурации для каждого уровня.

---

## What Makes This Different

Другие репозитории сваливают на вас десятки agents. Мы даём **12** и объясняем, зачем нужен каждый.

| Этот blueprint | Типовые репозитории с конфигурациями |
|---------------|---------------------|
| У каждого компонента есть [история из практики](../docs/WHY.md), объясняющая, зачем он нужен | Конфигурации без контекста |
| [4 поведенческих правила](../CLAUDE.md), предотвращающие ошибки ИИ-кодинга | Списки настроек для копирования |
| [Руководство по другим инструментам](../docs/CROSS-TOOL-GUIDE.md) для 10 других инструментов (Copilot, Cursor, Cline, Roo Code, OpenCode и других) | Только один инструмент |
| [Удобно для новичков](../GETTING-STARTED.md), 6 профилей пользователей по уровню внедрения | Предполагается готовая экспертиза |
| [Hooks с дымовыми тестами](../hooks/test-hooks.sh), более 1000 автоматических проверок | Непроверенные скрипты |
| Безопасность прежде всего: [руководство по размещению конфигурации](../GETTING-STARTED.md#where-config-belongs-project-vs-personal), предупреждения о приватности, [плавная деградация](../agents/README.md#agents-are-not-infallible) | Нет рекомендаций по безопасности |
| [Независимо от фреймворка](../FAQ.md#what-framework-or-language-does-this-work-with): работает с любым языком и стеком | Рассчитано на конкретный язык или фреймворк |

---

## What's Inside

<details>
<summary><strong>12 Agents</strong>: специализированные субагенты с разделением по уровням моделей (opus/sonnet/haiku)</summary>

&nbsp;

| Agent | Модель | Роль |
|-------|-------|------|
| project-architect | opus | Проектирование систем, архитектурные решения, выбор технологий |
| backend-specialist | sonnet | API-эндпоинты, сервисы, операции с базой данных, middleware |
| frontend-specialist | sonnet | UI-компоненты, управление состоянием, формы, стилизация |
| code-reviewer | sonnet | Качество кода, паттерны, лучшие практики (только чтение по замыслу) |
| security-reviewer | sonnet | OWASP Top 10, ошибки аутентификации, инъекции (только чтение по замыслу) |
| db-analyst | sonnet | Анализ схемы, оптимизация запросов, планирование миграций (только чтение по замыслу) |
| devops-engineer | sonnet | Конфигурации деплоя, CI/CD, Docker, инфраструктура (только чтение по замыслу) |
| qa-tester | sonnet | Модульные, интеграционные и E2E-тесты |
| verify-plan | sonnet | Механическая проверка плана по 7 пунктам (только чтение по замыслу) |
| docs-writer | haiku | README, документация API, changelog, архитектурная документация |
| architecture-reviewer | sonnet | Направление зависимостей, god-файлы, мёртвый код, модульность (только чтение по замыслу) |
| memory-curator | sonnet | Проверяет каталог памяти на осиротевшие файлы, рассинхрон индекса, битые ссылки и устаревшие записи (только отчёт) |

«Только чтение по замыслу» означает `permissionMode: plan`; это работает, только если основная сессия запущена в режиме default или dontAsk, а agents с настройкой `memory` всё равно могут писать. О режимах разрешений, относительных ценовых уровнях, полях frontmatter и maxTurns см. [agents/README.md](../agents/README.md). В Anthropic API алиасы `opus`, `sonnet` и `haiku` указывают на новейшую модель каждого семейства, поэтому при выходе новой модели файлы agents править не нужно.

</details>

<details>
<summary><strong>22 Skills</strong>: рабочие процессы, запускаемые естественным языком (каждый также работает как команда `/name`)</summary>

&nbsp;

| Категория | Skills | Триггеры |
|----------|--------|----------|
| Качество кода | review-full, review-diff | "is this secure?", "scan diff", "check for vulnerabilities" |
| Ревью PR | pr-review | "review this PR", "review PR #N", "post a PR review" |
| Тестирование | test-check, e2e-check | "run the tests", "browser test", "are tests passing?" |
| Деплой | deploy-check | "deploy", "push to prod", "ready to ship" |
| Планирование | sprint-plan, elicit-requirements, self-audit | "let's build", "new feature", "audit yourself", "did you check everything?" |
| Анализ влияния | blast-radius | "blast radius", "what does this break?", "who uses this?" |
| Проектные документы | delivery-docs | "what project documents are missing?", "write the handover report", "risk log" |
| Сессия | load-session, save-session, session-end, save-diary | Начало и конец сессии, "save", "bye", "done" |
| Проект | scaffold-project, register-project, status, changelog | "new project", "status", "changelog" |
| База данных | db-check | "check the schema", "validate models" |
| Отладка | diagnose-before-finding | "diagnose", "root cause", "is this a bug?", "must fix" |
| Утилиты | tech-radar | "what's new?", "should we upgrade?" |

О настройке под себя и переменных-заполнителях см. [skills/README.md](../skills/README.md).

</details>

<details>
<summary><strong>21 Hooks</strong>: детерминированная автоматизация жизненного цикла (срабатывают всегда, в отличие от правил CLAUDE.md, приоритет которых модель может занизить)</summary>

&nbsp;

| Событие | Hook | Назначение |
|-------|------|---------|
| SessionStart | session-start.sh | Внедряет контекст рабочей области |
| InstructionsLoaded | instructions-loaded.sh | Логирует, какие правила загружены и почему |
| PreToolUse (Bash, PowerShell) | block-git-push.sh | Блокирует push на указанные вами домены (пока вы не добавите свой, ни один настоящий сервер не блокируется) |
| PreToolUse (Bash, PowerShell) | pre-commit-secret-scan.sh | Блокирует коммиты с секретами |
| PreToolUse (Write/Edit) | protect-config.sh | Защищает конфигурации линтера и сборки |
| PreToolUse (Write/Edit) | protect-claude-settings.sh | Запрашивает подтверждение правок ключей безопасности в вашем settings.json и помечает не имеющие эффекта allow-правила для защищённых путей |
| PreToolUse (Write/Edit/Bash) | agent-write-guard.sh | Не даёт agents, предназначенным только для чтения, писать ни в одном режиме разрешений |
| PreToolUse (ExitPlanMode) | guard-exit-plan.sh | Запрещает выход из режима плана, пока в плане нет самопроверки |
| PostToolUse (Write/Edit) | notify-file-changed.sh | Напоминание о проверке |
| PostToolUse (Write/Edit) | no-dash-check.sh | Предупреждает о нарушении стиля прозы (например, длинные тире) |
| PostToolUse (Bash) | post-commit-review.sh | Ревью после коммита |
| PostToolUse (Agent/Task) | verify-subagent-findings.sh | Напоминает считать находки субагентов гипотезами, которые нужно проверить |
| PostToolUse (все инструменты) | context-budget.sh | Предупреждает по одному разу при 60% и 85% бюджета контекста, считывая его из транскрипта |
| PostToolUseFailure (MCP) | mcp-failure-hint.sh | Запасные подсказки при сбое инструмента MCP |
| PreCompact | precompact-state.sh | Сериализует состояние на диск и сообщает сводке сжатия контекста, что сохранить |
| Stop | cost-tracker.sh + session-checkpoint.sh | Метрики + сохранение состояния |
| Stop | stop-verify-ran.sh | Один раз возвращает Claude к работе, если он изменил код и ничего после этого не проверил |
| StopFailure (по желанию) | limit-resume.sh | Сам продолжает сессию после сброса 5-часового лимита использования |
| SessionEnd | session-checkpoint.sh | Гарантированное финальное сохранение |

2 из них являются вспомогательными скриптами: `verify-mcp-sync.sh` (проверка конфигурации MCP) и `status-line.sh` (статус ветки и проекта), оба разворачиваются пресетом full. Есть также сопутствующий инструмент `check-no-dash-file.py` (очиститель прозы перед публикацией для hook `no-dash-check.sh`). Последний файл в папке, `test-hooks.sh`, локальный тестовый стенд; запустите `bash hooks/test-hooks.sh`, чтобы проверить все hooks. Это единственный файл, который не копируется в `~/.claude/hooks/` и не входит в общее число «21 hooks».

Запустите `bash hooks/test-hooks.sh`, чтобы убедиться, что все hooks проходят проверку (более 1000 автоматических проверок).

Полный жизненный цикл, руководство по тестированию и принципы проектирования см. в [hooks/README.md](../hooks/README.md).

</details>

<details>
<summary><strong>6 Rules</strong>: поведенческие ограничения с привязкой к путям (загружаются только при правке подходящих файлов)</summary>

&nbsp;

| Правило | Когда активно | Назначение |
|------|-------------|---------|
| api-endpoints | `**/server/api/**/*.{js,ts}` | Соглашения для API-маршрутов |
| database-schema | `**/prisma/**`, `**/drizzle/**`, `**/migrations/**` | Паттерны проектирования схемы |
| testing | `**/*.test.*`, `**/*.spec.*` | Соглашения по написанию тестов |
| testing-general | `**/*.test.*`, `**/*.spec.*` | Соглашения по тестированию, не зависящие от фреймворка (дополнение к testing) |
| session-lifecycle | Всегда | Поведение в начале и конце сессии |
| memory-session | `**/memory/**` | Управление сессиями репозитория памяти |

О создании собственных правил см. [rules/README.md](../rules/README.md).

</details>

**Также включено:**

| Компонент | Назначение |
|-----------|---------|
| [**CLAUDE.md**](../CLAUDE.md) | Проверенный практикой шаблон поведенческих правил |
| [**Settings Template**](../examples/settings-template.json) | Полная конфигурация hooks и разрешений. Список allow заранее разрешает интерпретаторы и сетевые инструменты, поэтому проверьте его |
| [**Memory System**](../memory/) | Встроенная, подключаемая по желанию: Claude запоминает предпочтения и контекст сессий между запусками (исключена из git ради приватности) |

---

## Philosophy

1. **Hooks для гарантированного исполнения, CLAUDE.md для рекомендаций**: hooks срабатывают детерминированно каждый раз. Инструкции CLAUDE.md выполняются в большинстве случаев, но без гарантий: модель может забыть правило или отдать ему низкий приоритет. Если что-то ДОЛЖНО произойти, оформите это как hook.

2. **Знания живут в agent и не раздувают глобальный контекст**: принципы дизайна живут в frontend agent, а не в контексте каждой сессии. Паттерны безопасности живут в security-reviewer, а не в CLAUDE.md.

3. **Контекст как валюта**: каждый токен, загруженный в контекст, недоступен для вашего кода. Держите MEMORY.md короче 100 строк. Выносите детали в тематические файлы. Используйте правила с привязкой к путям, чтобы лишние правила не загружались.

4. **Hooks бесплатны, контекст дёшев**: 21 скрипт-hook почти не тратит токены (они работают вне контекста Claude, токены уходят только на короткие заметки некоторых из них). CLAUDE.md добавляет ~3400 токенов на сессию, примерно 2-7% типичной сессии. Blueprint экономит больше токенов, чем тратит, предотвращая циклы переделки. См. [BENCHMARKS.md](../docs/BENCHMARKS.md#token-cost-per-component).

5. **Проверено практикой, а не теорией**: каждое правило в этом репозитории появилось потому, что без него что-то пошло не так. «Почему» важнее, чем «что».

---

## Getting Started

В разделе [Quick Start](#quick-start) выше описан быстрый путь: скопируйте `CLAUDE.md`, и через 60 секунд вы в деле. Для следующего шага выберите документ под себя: **впервые работаете с Claude Code?** Читайте **[GETTING-STARTED.md](../GETTING-STARTED.md)** (концепции и пошаговое руководство). **Нужны только команды установки и пресеты?** Переходите сразу в **[SETUP.md](../SETUP.md)** (все варианты и контрольный список проверки). Чтобы удалить всё позже, следуйте разделу [Uninstall](../SETUP.md#uninstall).

Затем осваивайте остальное в таком порядке:

### Recommended adoption path

1. **Начните с [CLAUDE.md](../CLAUDE.md)**: шаблон поведенческих правил. Наибольший эффект без какой-либо настройки.
2. **Добавьте 2-3 hooks**: [`protect-config.sh`](../hooks/protect-config.sh) + [`notify-file-changed.sh`](../hooks/notify-file-changed.sh) + [`cost-tracker.sh`](../hooks/cost-tracker.sh). Скопируйте в `~/.claude/hooks/` и подключите в [`settings.json`](../examples/settings-template.json).
3. **Прочитайте [WHY.md](../docs/WHY.md)**, чтобы понять логику; адаптируйте, а не копируйте вслепую.
4. **Добавляйте agents** по мере взросления рабочего процесса, начиная с `verify-plan` и `code-reviewer`.
5. **Настройте [систему памяти](../memory/)**, когда понадобится сохранение между сессиями; она подключается по желанию во время `./setup.sh` (ответьте Y).

---

## Deep Dives

| | | |
|:--|:--|:--|
| **[Architecture](../docs/ARCHITECTURE.md)** | **[Settings Guide](../docs/SETTINGS-GUIDE.md)** | **[Battle Stories](../docs/WHY.md)** |
| Проектирование системы, жизненный цикл hooks, связи компонентов | Каждая переменная окружения, разрешение и hook с обоснованием | Инциденты и уроки, стоящие за каждым компонентом |
| **[Benchmarks](../docs/BENCHMARKS.md)** | **[Presets](../docs/PRESETS.md)** | **[Cross-Tool Guide](../docs/CROSS-TOOL-GUIDE.md)** |
| Экономия токенов, влияние на стоимость, метрики качества | Готовые к копированию конфигурации для одиночной работы, команды и CI/CD | Copilot, Cursor, Cline, Roo Code, OpenCode и другие (10 других инструментов) |
| **[FAQ](../FAQ.md)** | **[Getting Started](../GETTING-STARTED.md)** | **[Troubleshooting](../TROUBLESHOOTING.md)** |
| Ответы на самые частые вопросы сообщества | От нуля до продуктивной работы за 30 минут | Типичные проблемы и их решения |
| **[Setup Guide](../SETUP.md)** | **[Case Studies](../docs/CASE-STUDIES.md)** | **[Roadmap](../docs/ROADMAP.md)** |
| Автоматический установщик и контрольный список проверки | Истории внедрения и метрики до и после (первая запись принадлежит автору проекта; истории от пользователей приветствуются) | Направление проекта и что дальше |
| **[Self-Monitoring](../docs/SELF-MONITORING.md)** | | |
| Необязательные паттерны: pre-commit с gitleaks и agent memory-curator | | |

---

## Common Questions

**Работает с моим фреймворком?** Да. Blueprint не зависит от фреймворка: он настраивает Claude Code, а не ваш стек. [Подробнее...](../FAQ.md#what-framework-or-language-does-this-work-with)

**Слишком сложно для меня?** Нет. Начните с одного файла (CLAUDE.md). Добавляйте остальное, только когда понадобится. [Подробнее...](../FAQ.md#im-a-juniorintermediate-developer-is-this-for-me)

**Какой тариф нужен?** Работает на Pro, Max, Team, Enterprise и API. Hooks бесплатны на всех тарифах. [Подробнее...](../FAQ.md#which-claude-code-plan-do-i-need-does-this-work-with-pro--max--api)

**Вам прислал это коллега?** Начните здесь: [быстрый старт для тех, кто пришёл по ссылке](../FAQ.md#a-colleague-sent-me-this-link-what-do-i-do-first).

---

<details>
<summary><strong>Plugin Compatibility</strong></summary>

&nbsp;

Этот blueprint задуман как **автономная конфигурация**: плагины не требуются. Более того, плагины могут мешать собственной настройке:

**Известные проблемы:**
- **Плагины, изменяющие CLAUDE.md**, могут перезаписать ваши собственные поведенческие правила
- **Плагины, добавляющие hooks** на те же события (например, Stop, PreToolUse), накладываются на ваши hooks; это может вызвать замедления или противоречивые инструкции
- **Плагины, внедряющие контекст**, расходуют токены вашего контекстного окна, оставляя меньше места для agents и системы памяти
- **Плагины MCP-серверов** хорошо сочетаются с этой настройкой: они добавляют инструменты, а не правила, поэтому конфликта нет

**Необязательно: четыре защитных hooks как плагин.** Если вам нужны только защитные hooks (block-git-push, pre-commit-secret-scan, protect-config, protect-claude-settings), а остальное не нужно, установите их из собственного marketplace этого репозитория:

```
/plugin marketplace add faizkhairi/claude-code-blueprint
/plugin install blueprint-guards@claude-code-blueprint
```

Плагин содержит только hooks: ни CLAUDE.md, ни agents, ни skills, ни rules. Выберите один путь для защитных hooks: если `setup.sh` уже подключил их в `~/.claude/settings.json`, включение плагина запустит каждый hook дважды, и `bash setup.sh --doctor` предупредит об этом. В списке заблокированных доменов block-git-push лежит только заглушка `internal.example.com`, пока вы не зададите свои домены через `/plugin configure blueprint-guards@claude-code-blueprint`. До тех пор он не блокирует ни один push на настоящий сервер. Подробности: [plugins/blueprint-guards](../plugins/blueprint-guards/README.md).

**По желанию: два проверенных skills в виде плагина.** `diagnose-before-finding` проверяет замечание, прежде чем Claude назовёт его багом. `elicit-requirements` спрашивает, что должна делать функция, прежде чем Claude начнёт её писать.

```
/plugin marketplace add faizkhairi/claude-code-blueprint
/plugin install faizkhairi-claude-code-blueprint@claude-code-blueprint
```

Внутри только эти два skills в виде простого текста: без hooks, скриптов и серверов. Если `setup.sh` уже скопировал эти skills, не ставьте плагин, иначе Claude Code покажет каждый из них дважды. Результаты тестов: [plugins/blueprint-skills](../plugins/blueprint-skills/README.md).

**Рекомендация:** если вы внедряете этот blueprint, проверьте установленные плагины и отключите те, которые:
1. Переопределяют CLAUDE.md или hooks в settings.json
2. Внедряют промпты на SessionStart (конфликт с вашим правилом session-lifecycle)
3. Добавляют широкие разрешения, обходящие ваши ограничения

Собственная настройка лучше универсальных плагинов, потому что ваша конфигурация несёт знания о предметной области ИМЕННО вашего проекта. Плагин не может знать вашу архитектуру, соглашения вашей команды и ограничения вашего продакшена.

</details>

---

## Acknowledgments

Паттерн системы памяти в этом blueprint вдохновлён проектом [Project-AI-MemoryCore](https://github.com/Kiyoraka/Project-AI-MemoryCore) автора Kiyoraka, комплексной архитектурой ИИ-памяти с 11 функциональными расширениями (управление проектами по принципу LRU, консолидация памяти, echo recall и другие). Если вам нужна более глубокая и функциональная система памяти, чем лёгкая встроенная версия здесь, посмотрите этот проект.

**Чем они отличаются:** этот blueprint охватывает *всю конфигурацию Claude Code* (agents, skills, hooks, rules, settings) и поставляется со встроенной подключаемой памятью в `memory/`. Project-AI-MemoryCore глубоко работает именно со слоем памяти; они дополняют друг друга, а не конкурируют.

## Press

Пишете о Claude Code Blueprint? В [PRESS.md](../PRESS.md) собраны описания, факты и изображения, которые можно свободно использовать.

## License

MIT
