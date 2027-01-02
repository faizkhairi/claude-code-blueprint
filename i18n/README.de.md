<div align="center">

# Claude Code Blueprint

**Verhindere die häufigsten KI-Coding-Fehler: eine Bibliothek aus kopierfertigen Dateien (CLAUDE.md, Hooks, Agents), die du in dein eigenes Projekt einmischst, damit Claude Code zuverlässiger arbeitet.**

In 60 Sekunden startklar. Eine Datei kopieren. Mehr hinzufügen, wenn dein Projekt wächst. Funktioniert mit jeder Sprache, jedem Framework und jedem Erfahrungsstand.

[![Install Test](https://github.com/faizkhairi/claude-code-blueprint/actions/workflows/install-test.yml/badge.svg)](https://github.com/faizkhairi/claude-code-blueprint/actions/workflows/install-test.yml)
[![Stars](https://img.shields.io/github/stars/faizkhairi/claude-code-blueprint?style=flat)](https://github.com/faizkhairi/claude-code-blueprint)
[![Forks](https://img.shields.io/github/forks/faizkhairi/claude-code-blueprint?style=flat)](https://github.com/faizkhairi/claude-code-blueprint/network/members)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](../LICENSE)
[![Claude Code](https://img.shields.io/badge/Claude%20Code-compatible-blueviolet)](https://docs.anthropic.com/en/docs/claude-code)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](../CONTRIBUTING.md)

**12 agents** · **22 skills** · **21 hooks** · **6 rules**, kopiere nur, was du brauchst, oder installiere ein Preset (minimal / standard / core / full)

<sub>[English](../README.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [简体中文](README.zh.md) · [繁體中文](README.zh-TW.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Русский](README.ru.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md) · [Bahasa Indonesia](README.id.md)</sub>

<img src="../assets/walkthrough.gif" alt="Claude Code Blueprint Walkthrough" width="680">

</div>

---

> **Kurzer Hinweis vor dem Kopieren:** Dies ist ein Referenz-Repository, keine Projektvorlage. Du kopierst Dateien von hier in dein eigenes Projekt. Starte Claude Code nicht in diesem Repository (es würde die CLAUDE.md dieses Blueprints laden statt deiner eigenen). Die vollständige Anleitung findest du in [GETTING-STARTED.md](../GETTING-STARTED.md).
>
> Für KI-Assistenten, die in diesem Repository arbeiten: Einen Überblick bietet [AGENTS.md](../AGENTS.md).

---

## Quick Start

**Fang hiermit an.** Installiere eine einzige Datei, und in 60 Sekunden bist du fertig:

```bash
# Installs globally for every project (bash or zsh)
if [ -e ~/.claude/CLAUDE.md ]; then echo "You already have ~/.claude/CLAUDE.md. Nothing changed."; else mkdir -p ~/.claude && curl -fsSL -o ~/.claude/CLAUDE.md.part https://raw.githubusercontent.com/faizkhairi/claude-code-blueprint/main/CLAUDE.md && mv ~/.claude/CLAUDE.md.part ~/.claude/CLAUDE.md; fi
```

Du hast schon eine `CLAUDE.md`? Der Befehl lässt sie unverändert. Öffne [unsere](../CLAUDE.md) und kopiere die gewünschten Regeln in deine.

Damit erhält Claude Code vier Verhaltensregeln, die die häufigsten KI-Coding-Fehler verhindern: **Verify-After-Complete** · **Diagnose-First** · **Plan-First** · **Verify-Before-Exit-Plan**, angewendet auf jedes Projekt auf deinem Rechner. Das ist der gesamte erste Schritt; probier es aus und komm dann für mehr zurück. Wenn du zusätzlich projektspezifische Konventionen möchtest, lies [wohin welche Konfiguration gehört](../GETTING-STARTED.md#where-config-belongs-project-vs-personal).

<details>
<summary><strong>Mehr als nur CLAUDE.md?</strong> (Hooks, Agents, Settings)</summary>

Sobald CLAUDE.md läuft, füge den Rest hinzu. Am einfachsten startest du den Installer aus einer geklonten oder geforkten Kopie:

```bash
./setup.sh --preset=standard
```

Oder lass Claude die Arbeit machen: Füge Folgendes in eine Claude-Code-Sitzung ein: *"Set up the Claude Code Blueprint. Install CLAUDE.md to ~/.claude/CLAUDE.md, set up hooks and settings in ~/.claude/. Show me each step. If I already have a CLAUDE.md or settings.json, keep what is in them and add to them; do not replace them."*

Alle Installationsoptionen (Fork / Clone / Cherry-Pick / Presets) samt Prüfliste zur Verifizierung findest du in **[SETUP.md](../SETUP.md)**.
</details>

**Neu bei Claude Code oder lieber geführt?** Die **[Anleitung für Einsteiger](../GETTING-STARTED.md)** führt dich Schritt für Schritt durch dasselbe. Neugierig, für wen das gedacht ist? Siehe unten [Who Is This For](#who-is-this-for).

Hat dir das eine Korrekturrunde erspart? [Ein Stern](https://github.com/faizkhairi/claude-code-blueprint) hilft anderen, das Projekt zu finden.

---

## What It Costs You (Token Budget)

Jede Datei, die du kopierst, verursacht wiederkehrende Kontextkosten pro Sitzung. Hier siehst du, was jede Komponente kostet und wann sie geladen wird, damit du entscheiden kannst, was du hinzufügst. Die Zahlen sind an den tatsächlichen Dateien gemessen (~4 Zeichen pro Token):

| Komponente | Token-Kosten | Wann sie geladen wird |
|-----------|-----------|---------------|
| **CLAUDE.md** | ~3400 | Bei jedem Sitzungsstart |
| **Eine immer aktive Regel** (session-lifecycle) | ~770 | In jeder Sitzung |
| **Eine pfadbezogene Regel** (testing, schema, api) | ~1070-1670 | Nur beim Bearbeiten passender Dateien, sonst **null** |
| **Ein Skill** (review-full, test-check, deploy-check) | ~540-1490 | Nur, wenn seine Auslöseformulierung verwendet wird |
| **Hooks** (alle zusammen) | **Fast null** | Sie laufen außerhalb von Claudes Kontext; nur die kurzen Hinweise, die einige zurückgeben, verbrauchen Tokens |
| **Ein Agent** (pro Start) | Volles Kontextfenster | Nur, wenn du ihn aufrufst |

**Die Rechnung:** Hooks kosten fast keine Tokens, und pfadbezogene Regeln kosten nichts, bis du eine passende Datei anfasst. Mit dem Minimal-Preset besteht die wiederkehrende Grundlast nur aus CLAUDE.md (~3400 Tokens, grob 2-7% einer typischen Sitzung); das Full-Preset hält ~6800 Tokens im Kontext ([pro Preset](../docs/BENCHMARKS.md#always-loaded-per-preset)). Ein einziger vermiedener Wiederholungsdurchlauf spart weit mehr. Siehe die [vollständige Aufschlüsselung samt Einsparungsrechnung](../docs/BENCHMARKS.md#token-cost-per-component).

---

## Who Is This For?

**Jeder Entwickler, jedes Framework, jeder Erfahrungsstand.** Das Blueprint konfiguriert das Verhalten von Claude Code; welche Sprache oder welches Framework dein Projekt nutzt, spielt dabei keine Rolle.

| Du bist | Starte hier | Zeit bis zum Nutzen |
|---------|-----------|---------------|
| **Absoluter Einsteiger** | [Start Here](../GETTING-STARTED.md#new-to-claude-code-start-here) | 1 Minute: einfach CLAUDE.md kopieren |
| **Solo-Entwickler, kleines Projekt** | [CLAUDE.md](../CLAUDE.md) + 2 Hooks | 5 Minuten |
| **Kleines Startup (2-5 Entwickler)** | Wie oben + gemeinsame Regeln + 2-3 Agents | Siehe [Team Setup](../GETTING-STARTED.md#setting-up-for-teams) |
| **Etabliertes Team (5+ Entwickler)** | Komplettes Blueprint, angepasst | Forken, anpassen, gemeinsame Konfiguration committen |
| **Du lernst gerade programmieren** | Nur [GETTING-STARTED.md](../GETTING-STARTED.md) | Agents/Skills/Memory ignorieren, bis du dich sicher fühlst |
| **Du kommst von einem anderen Tool** | [CROSS-TOOL-GUIDE.md](../docs/CROSS-TOOL-GUIDE.md) | Die Konzepte lassen sich übertragen; siehe die Abschnitte *Copilot/Cursor in depth* |

### Your Progression

Wachse nach Bedarf: Beginne mit CLAUDE.md (siehe oben), füge ein paar Hooks hinzu, dann Agents/Skills/Rules, sobald dein Workflow reift. Das `core`-Preset ist ein guter Zwischenschritt. Die genaue Reihenfolge steht unten unter [Recommended adoption path](#recommended-adoption-path), und [Presets](../docs/PRESETS.md) enthält kopierfertige Konfigurationen für jede Stufe.

---

## What Makes This Different

Andere Repos kippen dir Dutzende Agents vor die Tür. Wir geben dir **12** und erklären, warum es jeden einzelnen gibt.

| Dieses Blueprint | Generische Konfigurations-Repos |
|---------------|---------------------|
| Jede Komponente hat eine [Battle Story](../docs/WHY.md), die erklärt, warum es sie gibt | Konfigurationen ohne Kontext |
| [4 Verhaltensregeln](../CLAUDE.md), die KI-Coding-Fehler verhindern | Listen von Einstellungen zum Kopieren |
| [Cross-Tool-Guide](../docs/CROSS-TOOL-GUIDE.md) für 10 andere Tools (Copilot, Cursor, Cline, Roo Code, OpenCode und mehr) | Nur für ein einziges Tool |
| [Einsteigerfreundlich](../GETTING-STARTED.md) mit 6 Einführungs-Personas | Setzt Vorkenntnisse voraus |
| [Per Smoke-Test geprüfte Hooks](../hooks/test-hooks.sh) mit über 1000 automatisierten Prüfungen | Ungetestete Skripte |
| Sicherheit zuerst: [Leitfaden zur Konfigurationsplatzierung](../GETTING-STARTED.md#where-config-belongs-project-vs-personal), Datenschutzhinweise, [Graceful Degradation](../agents/README.md#agents-are-not-infallible) | Keine Sicherheitshinweise |
| [Framework-unabhängig](../FAQ.md#what-framework-or-language-does-this-work-with): funktioniert mit jeder Sprache und jedem Stack | Setzt eine bestimmte Sprache oder ein bestimmtes Framework voraus |

---

## What's Inside

<details>
<summary><strong>12 Agents</strong>: spezialisierte Subagents mit Modellstufen (opus/sonnet/haiku)</summary>

&nbsp;

| Agent | Modell | Rolle |
|-------|-------|------|
| project-architect | opus | Systemdesign, Architekturentscheidungen, Technologiewahl |
| backend-specialist | sonnet | API-Endpunkte, Services, Datenbankoperationen, Middleware |
| frontend-specialist | sonnet | UI-Komponenten, State-Management, Formulare, Styling |
| code-reviewer | sonnet | Codequalität, Muster, Best Practices (absichtlich nur lesend) |
| security-reviewer | sonnet | OWASP Top 10, Authentifizierungslücken, Injection-Angriffe (absichtlich nur lesend) |
| db-analyst | sonnet | Schemaanalyse, Abfrageoptimierung, Migrationsplanung (absichtlich nur lesend) |
| devops-engineer | sonnet | Deployment-Konfigurationen, CI/CD, Docker, Infrastruktur (absichtlich nur lesend) |
| qa-tester | sonnet | Unit-Tests, Integrationstests, E2E-Tests |
| verify-plan | sonnet | Mechanische 7-Punkte-Plan-Verifizierung (absichtlich nur lesend) |
| docs-writer | haiku | README, API-Dokumentation, Changelogs, Architekturdokumentation |
| architecture-reviewer | sonnet | Abhängigkeitsrichtung, God Files, toter Code, Modularität (absichtlich nur lesend) |
| memory-curator | sonnet | Prüft dein Memory-Verzeichnis auf verwaiste Einträge, Index-Drift, defekte Links und veraltete Einträge (nur Bericht) |

„Absichtlich nur lesend“ bedeutet `permissionMode: plan`. Das gilt nur, wenn deine Hauptsitzung im Default- oder dontAsk-Modus läuft; Agents, die `memory` setzen, können trotzdem schreiben. Berechtigungsmodi, relative Kostenstufen, Frontmatter-Felder und maxTurns findest du in [agents/README.md](../agents/README.md). Die Aliase `opus`, `sonnet` und `haiku` verweisen auf das jeweils neueste Modell der Familie in der Anthropic API, sodass die Agent-Dateien bei einem neuen Modell nicht angepasst werden müssen.

</details>

<details>
<summary><strong>22 Skills</strong>: per natürlicher Sprache ausgelöste Workflows (jeder läuft auch als `/name`-Befehl)</summary>

&nbsp;

| Kategorie | Skills | Auslöser |
|----------|--------|----------|
| Codequalität | review-full, review-diff | "is this secure?", "scan diff", "check for vulnerabilities" |
| PR-Review | pr-review | "review this PR", "review PR #N", "post a PR review" |
| Tests | test-check, e2e-check | "run the tests", "browser test", "are tests passing?" |
| Deployment | deploy-check | "deploy", "push to prod", "ready to ship" |
| Planung | sprint-plan, elicit-requirements, self-audit | "let's build", "new feature", "audit yourself", "did you check everything?" |
| Auswirkungsanalyse | blast-radius | "blast radius", "what does this break?", "who uses this?" |
| Projektdokumente | delivery-docs | "what project documents are missing?", "write the handover report", "risk log" |
| Sitzung | load-session, save-session, session-end, save-diary | Sitzungsstart/-ende, "save", "bye", "done" |
| Projekt | scaffold-project, register-project, status, changelog | "new project", "status", "changelog" |
| Datenbank | db-check | "check the schema", "validate models" |
| Debugging | diagnose-before-finding | "diagnose", "root cause", "is this a bug?", "must fix" |
| Hilfswerkzeuge | tech-radar | "what's new?", "should we upgrade?" |

Anpassung und Einrichtung der Platzhaltervariablen findest du in [skills/README.md](../skills/README.md).

</details>

<details>
<summary><strong>21 Hooks</strong>: deterministische Lifecycle-Automatisierung (feuert immer, anders als CLAUDE.md-Regeln, die das Modell geringer gewichten kann)</summary>

&nbsp;

| Event | Hook | Zweck |
|-------|------|---------|
| SessionStart | session-start.sh | Workspace-Kontext einspeisen |
| InstructionsLoaded | instructions-loaded.sh | Protokollieren, welche Regeln geladen wurden und warum |
| PreToolUse (Bash, PowerShell) | block-git-push.sh | Pushes an von dir eingetragene Domains blockieren (ohne Eintrag wird kein echter Server blockiert) |
| PreToolUse (Bash, PowerShell) | pre-commit-secret-scan.sh | Commits mit Secrets blockieren |
| PreToolUse (Write/Edit) | protect-config.sh | Linter-/Build-Konfigurationen schützen |
| PreToolUse (Write/Edit) | protect-claude-settings.sh | Änderungen an Sicherheitsschlüsseln in deiner eigenen settings.json bestätigen lassen und wirkungslose Allow-Regeln für geschützte Pfade melden |
| PreToolUse (Write/Edit/Bash) | agent-write-guard.sh | Schreibgeschützte Agents in jedem Berechtigungsmodus schreibgeschützt halten |
| PreToolUse (ExitPlanMode) | guard-exit-plan.sh | Das Verlassen des Plan-Modus verweigern, bis der Plan sein Self-Audit enthält |
| PostToolUse (Write/Edit) | notify-file-changed.sh | Erinnerung zur Verifizierung |
| PostToolUse (Write/Edit) | no-dash-check.sh | Vor einem Verstoß gegen den Prosa-Stil warnen (Beispiel: Geviertstriche) |
| PostToolUse (Bash) | post-commit-review.sh | Review nach dem Commit |
| PostToolUse (Agent/Task) | verify-subagent-findings.sh | Ergebnisse von Subagents als zu prüfende Hypothesen behandeln |
| PostToolUse (alle Tools) | context-budget.sh | Einmal bei 60% und 85% des Kontextbudgets warnen, aus dem Transkript gelesen |
| PostToolUseFailure (MCP) | mcp-failure-hint.sh | Ausweichhinweise, wenn ein MCP-Tool fehlschlägt |
| PreCompact | precompact-state.sh | Zustand auf den Datenträger serialisieren + der Kompaktierungszusammenfassung sagen, was erhalten bleiben soll |
| Stop | cost-tracker.sh + session-checkpoint.sh | Metriken + Zustand sichern |
| Stop | stop-verify-ran.sh | Schickt Claude einmal zurück, wenn es Code geändert und danach nichts geprüft hat |
| StopFailure (Opt-in) | limit-resume.sh | Setzt eine Sitzung nach dem Zurücksetzen des 5-Stunden-Limits selbst fort |
| SessionEnd | session-checkpoint.sh | Garantierte abschließende Sicherung |

2 davon sind Hilfsskripte: `verify-mcp-sync.sh` (Prüfer der MCP-Konfiguration) und `status-line.sh` (Branch-/Projektstatus), beide vom Full-Preset eingerichtet. Dazu kommt ein Begleitwerkzeug `check-no-dash-file.py` (ein Prosa-Bereiniger, der vor dem Veröffentlichen läuft, für den Hook `no-dash-check.sh`). Die letzte Datei im Ordner ist `test-hooks.sh`, das lokale Test-Harness, ausgeführt per `bash hooks/test-hooks.sh`, um alle Hooks zu prüfen. Sie ist die einzige, die nicht nach `~/.claude/hooks/` ausgerollt wird, und zählt nicht zur Gesamtzahl „21 hooks“.

Führe `bash hooks/test-hooks.sh` aus, um zu prüfen, dass alle Hooks die Tests bestehen (über 1000 automatisierte Prüfungen).

Den vollständigen Lifecycle, den Testleitfaden und die Designprinzipien findest du in [hooks/README.md](../hooks/README.md).

</details>

<details>
<summary><strong>6 Rules</strong>: pfadbezogene Verhaltensvorgaben (werden nur beim Bearbeiten passender Dateien geladen)</summary>

&nbsp;

| Regel | Aktiv bei | Zweck |
|------|-------------|---------|
| api-endpoints | `**/server/api/**/*.{js,ts}` | Konventionen für API-Routen |
| database-schema | `**/prisma/**`, `**/drizzle/**`, `**/migrations/**` | Muster für das Schemadesign |
| testing | `**/*.test.*`, `**/*.spec.*` | Konventionen zum Schreiben von Tests |
| testing-general | `**/*.test.*`, `**/*.spec.*` | Framework-unabhängige Testkonventionen (Ergänzung zu testing) |
| session-lifecycle | Immer | Verhalten bei Sitzungsstart und -ende |
| memory-session | `**/memory/**` | Sitzungsverwaltung des Memory-Repositorys |

Eigene Regeln erstellen: siehe [rules/README.md](../rules/README.md).

</details>

**Ebenfalls enthalten:**

| Komponente | Zweck |
|-----------|---------|
| [**CLAUDE.md**](../CLAUDE.md) | Praxiserprobte Vorlage für Verhaltensregeln |
| [**Settings Template**](../examples/settings-template.json) | Vollständige Hook- und Berechtigungskonfiguration. Die Allow-Liste gibt Interpreter und Netzwerkwerkzeuge vorab frei, also prüfe sie |
| [**Memory System**](../memory/) | Eingebaut und optional: Claude merkt sich Präferenzen und Sitzungskontext über Läufe hinweg (aus Datenschutzgründen von Git ignoriert) |

---

## Philosophy

1. **Hooks für die Durchsetzung, CLAUDE.md für die Orientierung**: Hooks feuern jedes Mal deterministisch. Anweisungen in CLAUDE.md werden meistens befolgt, aber nicht garantiert; das Modell kann eine Regel vergessen oder geringer gewichten. Wenn etwas passieren MUSS, mach einen Hook daraus.

2. **Wissen im Agent, nicht globaler Ballast**: Designprinzipien leben im Frontend-Agent, nicht im Kontext jeder Sitzung. Sicherheitsmuster leben im security-reviewer, nicht in CLAUDE.md.

3. **Kontext ist Währung**: Jedes in den Kontext geladene Token steht für deinen Code nicht mehr zur Verfügung. Halte MEMORY.md unter 100 Zeilen. Lagere in Themendateien aus. Nutze pfadbezogene Regeln, damit irrelevante Regeln nicht geladen werden.

4. **Hooks sind gratis, Kontext ist günstig**: Die 21 Hook-Skripte kosten fast keine Tokens (sie laufen außerhalb von Claudes Kontext, nur die kurzen Hinweise einiger Hooks verbrauchen welche). CLAUDE.md fügt ~3400 Tokens pro Sitzung hinzu, grob 2-7% einer typischen Sitzung. Das Blueprint spart mehr Tokens, als es kostet, weil es Wiederholungsdurchläufe verhindert. Siehe [BENCHMARKS.md](../docs/BENCHMARKS.md#token-cost-per-component).

5. **Praxiserprobt statt theoretisch**: Jede Regel in diesem Repo existiert, weil ohne sie etwas schiefgelaufen ist. Das „Warum“ zählt mehr als das „Was“.

---

## Getting Started

[Quick Start](#quick-start) oben ist der schnelle Weg: `CLAUDE.md` kopieren, und in 60 Sekunden legst du los. Für den nächsten Schritt wähle das Dokument, das zu dir passt: **neu bei Claude Code?** Lies **[GETTING-STARTED.md](../GETTING-STARTED.md)** (Konzepte + geführte Anleitung). **Du willst nur die Installationsbefehle und Presets?** Geh direkt zu **[SETUP.md](../SETUP.md)** (alle Optionen + Prüfliste zur Verifizierung). Zum späteren Entfernen folge [Uninstall](../SETUP.md#uninstall).

Wachse dann in der folgenden Reihenfolge in den Rest hinein:

### Recommended adoption path

1. **Beginne mit [CLAUDE.md](../CLAUDE.md)**: die Vorlage für Verhaltensregeln. Größte Wirkung ohne jeden Einrichtungsaufwand.
2. **Füge 2-3 Hooks hinzu**: [`protect-config.sh`](../hooks/protect-config.sh) + [`notify-file-changed.sh`](../hooks/notify-file-changed.sh) + [`cost-tracker.sh`](../hooks/cost-tracker.sh). Nach `~/.claude/hooks/` kopieren und in [`settings.json`](../examples/settings-template.json) einbinden.
3. **Lies [WHY.md](../docs/WHY.md)**, um die Überlegungen dahinter zu verstehen; anpassen, nicht blind kopieren.
4. **Füge Agents hinzu**, sobald dein Workflow reift, beginnend mit `verify-plan` und `code-reviewer`.
5. **Richte das [Memory-System](../memory/) ein**, wenn du sitzungsübergreifende Persistenz brauchst, optional während `./setup.sh` (mit Y antworten).

---

## Deep Dives

| | | |
|:--|:--|:--|
| **[Architecture](../docs/ARCHITECTURE.md)** | **[Settings Guide](../docs/SETTINGS-GUIDE.md)** | **[Battle Stories](../docs/WHY.md)** |
| Systemdesign, Hook-Lifecycle, Zusammenspiel der Komponenten | Jede Umgebungsvariable, Berechtigung und jeder Hook samt Begründung erklärt | Die Vorfälle und Lehren hinter jeder Komponente |
| **[Benchmarks](../docs/BENCHMARKS.md)** | **[Presets](../docs/PRESETS.md)** | **[Cross-Tool Guide](../docs/CROSS-TOOL-GUIDE.md)** |
| Token-Einsparungen, Kostenauswirkung, Qualitätsmetriken | Kopierfertige Konfigurationen für Solo, Team und CI/CD | Copilot, Cursor, Cline, Roo Code, OpenCode und mehr (10 andere Tools) |
| **[FAQ](../FAQ.md)** | **[Getting Started](../GETTING-STARTED.md)** | **[Troubleshooting](../TROUBLESHOOTING.md)** |
| Die häufigsten Fragen aus der Community beantwortet | Von null zu produktiv in 30 Minuten | Häufige Probleme und Lösungen |
| **[Setup Guide](../SETUP.md)** | **[Case Studies](../docs/CASE-STUDIES.md)** | **[Roadmap](../docs/ROADMAP.md)** |
| Automatischer Installer + Prüfliste zur Verifizierung | Erfahrungsberichte von Anwendern und Vorher-Nachher-Kennzahlen (der erste Eintrag stammt vom Maintainer selbst; Einsendungen von Anwendern sind willkommen) | Projektrichtung und was als Nächstes kommt |
| **[Self-Monitoring](../docs/SELF-MONITORING.md)** | | |
| Optionale Muster: gitleaks-Pre-Commit + memory-curator-Agent | | |

---

## Common Questions

**Funktioniert es mit meinem Framework?** Ja. Das Blueprint ist framework-unabhängig: Es konfiguriert Claude Code, nicht deinen Stack. [Mehr...](../FAQ.md#what-framework-or-language-does-this-work-with)

**Zu fortgeschritten für mich?** Nein. Beginne mit einer Datei (CLAUDE.md). Füge mehr nur hinzu, wenn du es brauchst. [Mehr...](../FAQ.md#im-a-juniorintermediate-developer-is-this-for-me)

**Welchen Tarif brauche ich?** Funktioniert mit Pro, Max, Team, Enterprise und API. Hooks sind in allen Tarifen kostenlos. [Mehr...](../FAQ.md#which-claude-code-plan-do-i-need-does-this-work-with-pro--max--api)

**Ein Kollege hat dir das geschickt?** Fang hier an: [Schnellstart für Empfehlungen](../FAQ.md#a-colleague-sent-me-this-link-what-do-i-do-first).

---

<details>
<summary><strong>Plugin Compatibility</strong></summary>

&nbsp;

Dieses Blueprint ist als **eigenständige Konfiguration** konzipiert; es werden keine Plugins benötigt. Tatsächlich können Plugins eine individuelle Einrichtung stören:

**Bekannte Probleme:**
- **Plugins, die CLAUDE.md ändern**, können deine eigenen Verhaltensregeln überschreiben
- **Plugins, die Hooks auf denselben Events hinzufügen** (z. B. Stop, PreToolUse), laufen zusätzlich zu deinen Hooks; das kann zu Verlangsamungen oder widersprüchlichen Anweisungen führen
- **Plugins, die Kontext einspeisen**, verbrauchen Tokens aus deinem Kontextfenster und lassen weniger Platz für deine Agents und dein Memory-System
- **MCP-Server-Plugins** funktionieren gut neben dieser Einrichtung: Sie fügen Tools hinzu, keine Regeln, daher gibt es keinen Konflikt

**Optional: die vier Guard-Hooks als Plugin.** Wenn du nur die Guards willst (block-git-push, pre-commit-secret-scan, protect-config, protect-claude-settings) und nicht den Rest, installiere sie aus dem eigenen Marketplace dieses Repos:

```
/plugin marketplace add faizkhairi/claude-code-blueprint
/plugin install blueprint-guards@claude-code-blueprint
```

Das Plugin enthält nur Hooks: keine CLAUDE.md, keine Agents, Skills oder Rules. Wähle für die Guards einen Weg: Wenn `setup.sh` sie bereits in `~/.claude/settings.json` eingebunden hat, führt das zusätzliche Aktivieren des Plugins jeden Guard doppelt aus, und `bash setup.sh --doctor` warnt davor. Die Liste der von block-git-push blockierten Domains enthält nur den Platzhalter `internal.example.com`, bis du mit `/plugin configure blueprint-guards@claude-code-blueprint` deine eigenen setzt. Bis dahin blockiert es keinen Push an einen echten Server. Details: [plugins/blueprint-guards](../plugins/blueprint-guards/README.md).

**Optional: zwei getestete Skills als Plugin.** `diagnose-before-finding` prüft einen Befund, bevor Claude ihn als Bug bezeichnet. `elicit-requirements` fragt, was ein Feature leisten muss, bevor Claude es baut.

```
/plugin marketplace add faizkhairi/claude-code-blueprint
/plugin install faizkhairi-claude-code-blueprint@claude-code-blueprint
```

Es enthält nur die beiden Skills als reinen Text: keine Hooks, Skripte oder Server. Wenn `setup.sh` diese Skills bereits kopiert hat, lass das Plugin weg, sonst listet Claude Code jeden Skill doppelt auf. Testergebnisse: [plugins/blueprint-skills](../plugins/blueprint-skills/README.md).

**Empfehlung:** Wenn du dieses Blueprint übernimmst, prüfe deine installierten Plugins und deaktiviere jene, die:
1. CLAUDE.md oder die Hooks in settings.json überschreiben
2. Prompts bei SessionStart einspeisen (kollidiert mit deiner session-lifecycle-Regel)
3. Weitreichende Berechtigungen hinzufügen, die deine Berechtigungsbeschränkungen umgehen

Eigene Einrichtung > generische Plugins, denn deine Einrichtung kodiert das Domänenwissen DEINES Projekts. Ein Plugin kennt weder deine Architektur noch die Konventionen deines Teams oder deine Produktionsvorgaben.

</details>

---

## Acknowledgments

Das Memory-System-Muster in diesem Blueprint wurde von [Project-AI-MemoryCore](https://github.com/Kiyoraka/Project-AI-MemoryCore) von Kiyoraka inspiriert, einer umfassenden KI-Memory-Architektur mit 11 Funktionserweiterungen (LRU-Projektverwaltung, Memory-Konsolidierung, Echo Recall und mehr). Wenn du ein tieferes, funktionsreicheres Memory-System möchtest als die schlanke eingebaute Version hier, schau dir dieses Projekt an.

**Wie sie sich unterscheiden:** Dieses Blueprint deckt die *vollständige Claude-Code-Konfiguration* ab (Agents, Skills, Hooks, Rules, Settings) und liefert ein eingebautes, optionales Memory in `memory/` mit. Project-AI-MemoryCore geht gezielt in die Tiefe der Memory-Schicht; die beiden ergänzen sich, sie konkurrieren nicht.

## Press

Du schreibst über das Blueprint? In [PRESS.md](../PRESS.md) findest du Beschreibungen, Fakten und Bilder, die du frei weiterverwenden kannst.

## License

MIT
