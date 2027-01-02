<div align="center">

# Claude Code Blueprint

**Évitez les erreurs les plus fréquentes du code généré par IA : une bibliothèque de fichiers prêts à l'emploi, à copier dans votre propre projet (CLAUDE.md, hooks, agents) pour rendre Claude Code plus fiable.**

Prêt en 60 secondes : copiez un seul fichier, puis ajoutez le reste au fil de la croissance de votre projet. Compatible avec tous les langages, tous les frameworks et tous les niveaux.

[![Install Test](https://github.com/faizkhairi/claude-code-blueprint/actions/workflows/install-test.yml/badge.svg)](https://github.com/faizkhairi/claude-code-blueprint/actions/workflows/install-test.yml)
[![Stars](https://img.shields.io/github/stars/faizkhairi/claude-code-blueprint?style=flat)](https://github.com/faizkhairi/claude-code-blueprint)
[![Forks](https://img.shields.io/github/forks/faizkhairi/claude-code-blueprint?style=flat)](https://github.com/faizkhairi/claude-code-blueprint/network/members)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](../LICENSE)
[![Claude Code](https://img.shields.io/badge/Claude%20Code-compatible-blueviolet)](https://docs.anthropic.com/en/docs/claude-code)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](../CONTRIBUTING.md)

**12 agents** · **22 skills** · **21 hooks** · **6 rules**, copiez uniquement ce dont vous avez besoin, ou installez un preset (minimal / standard / core / full)

<sub>[English](../README.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [简体中文](README.zh.md) · [繁體中文](README.zh-TW.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Русский](README.ru.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md) · [Bahasa Indonesia](README.id.md)</sub>

<img src="../assets/walkthrough.gif" alt="Claude Code Blueprint Walkthrough" width="680">

</div>

---

> **À lire avant de copier :** ce dépôt sert de référence, ce n'est pas un modèle de projet. Vous copiez des fichiers DEPUIS ce dépôt VERS votre propre projet. N'exécutez pas Claude Code à l'intérieur de ce dépôt (il chargerait le CLAUDE.md de ce blueprint au lieu du vôtre). Consultez [GETTING-STARTED.md](../GETTING-STARTED.md) pour le guide complet.
>
> Pour les assistants IA qui travaillent dans ce dépôt : consultez [AGENTS.md](../AGENTS.md) pour vous orienter.

---

## Quick Start

**Commencez par là.** Un seul fichier à installer, et c'est fait en 60 secondes :

```bash
# Installs globally for every project (bash or zsh)
if [ -e ~/.claude/CLAUDE.md ]; then echo "You already have ~/.claude/CLAUDE.md. Nothing changed."; else mkdir -p ~/.claude && curl -fsSL -o ~/.claude/CLAUDE.md.part https://raw.githubusercontent.com/faizkhairi/claude-code-blueprint/main/CLAUDE.md && mv ~/.claude/CLAUDE.md.part ~/.claude/CLAUDE.md; fi
```

Vous avez déjà un `CLAUDE.md` ? La commande n'y touche pas. Ouvrez [le nôtre](../CLAUDE.md) et copiez les règles voulues dans le vôtre.

Claude Code hérite ainsi de quatre règles de conduite qui évitent les erreurs les plus fréquentes du code généré par IA : **Verify-After-Complete** · **Diagnose-First** · **Plan-First** · **Verify-Before-Exit-Plan**, appliquées à tous les projets de votre machine. C'est toute la première étape ; essayez-la, puis revenez pour en savoir plus. Consultez [où placer la configuration](../GETTING-STARTED.md#where-config-belongs-project-vs-personal) si vous voulez aussi des conventions propres à un projet.

<details>
<summary><strong>Besoin de plus que CLAUDE.md ?</strong> (hooks, agents, paramètres)</summary>

Une fois CLAUDE.md en place, ajoutez le reste. Le plus simple : lancez le script d'installation depuis un clone ou un fork :

```bash
./setup.sh --preset=standard
```

Ou laissez Claude s'en charger : collez ceci dans une session Claude Code : *"Set up the Claude Code Blueprint. Install CLAUDE.md to ~/.claude/CLAUDE.md, set up hooks and settings in ~/.claude/. Show me each step. If I already have a CLAUDE.md or settings.json, keep what is in them and add to them; do not replace them."*

Pour toutes les options d'installation (fork / clone / sélection de fichiers / presets) et une liste de vérification, consultez **[SETUP.md](../SETUP.md)**.
</details>

**Vous débutez avec Claude Code, ou vous préférez être guidé ?** Le **[guide du débutant](../GETTING-STARTED.md)** vous accompagne pas à pas dans la même démarche. Vous vous demandez à qui s'adresse ce projet ? Voir [Who Is This For](#who-is-this-for) ci-dessous.

Si cela vous a évité de refaire un travail, [une étoile](https://github.com/faizkhairi/claude-code-blueprint) aide d'autres personnes à trouver le projet.

---

## What It Costs You (Token Budget)

Chaque fichier copié pèse sur le contexte à chaque session. Voici ce que coûte chaque composant et quand il est chargé, pour que vous puissiez décider quoi ajouter. Les chiffres sont mesurés sur les fichiers réels (environ 4 caractères par token) :

| Composant | Coût en tokens | Quand il est chargé |
|-----------|-----------|---------------|
| **CLAUDE.md** | ~3400 | À chaque démarrage de session |
| **Une règle toujours active** (session-lifecycle) | ~770 | À chaque session |
| **Une règle à portée de chemin** (testing, schema, api) | ~1070-1670 | Uniquement lors de l'édition de fichiers correspondants, sinon **zéro** |
| **Un skill** (review-full, test-check, deploy-check) | ~540-1490 | Uniquement quand sa phrase de déclenchement est utilisée |
| **Hooks** (tous) | **Presque zéro** | Ils s'exécutent hors du contexte de Claude ; seules les courtes notes que certains renvoient consomment des tokens |
| **Un agent** (par lancement) | Fenêtre de contexte complète | Uniquement quand vous l'invoquez |

**L'économie :** les hooks ne coûtent presque aucun token, et les règles à portée de chemin ne coûtent rien tant que vous ne touchez pas un fichier correspondant. Avec le preset minimal, la base récurrente se résume à CLAUDE.md (~3400 tokens, soit environ 2-7 % d'une session typique) ; le preset full garde ~6800 tokens en contexte ([par preset](../docs/BENCHMARKS.md#always-loaded-per-preset)). Un seul cycle de reprise évité fait économiser bien plus que cela. Voir le [détail complet et le calcul des économies](../docs/BENCHMARKS.md#token-cost-per-component).

---

## Who Is This For?

**Tout développeur, tout framework, tout niveau.** Le blueprint configure le comportement de Claude Code ; peu importe le langage ou le framework de votre projet.

| Vous êtes | Par où commencer | Temps avant le premier gain |
|---------|-----------|---------------|
| **Grand débutant** | [Start Here](../GETTING-STARTED.md#new-to-claude-code-start-here) | 1 minute : copiez simplement CLAUDE.md |
| **Dev solo, petit projet** | [CLAUDE.md](../CLAUDE.md) + 2 hooks | 5 minutes |
| **Petite startup (2-5 devs)** | Ce qui précède + règles partagées + 2-3 agents | Voir [Team Setup](../GETTING-STARTED.md#setting-up-for-teams) |
| **Équipe établie (5+ devs)** | Blueprint complet, adapté | Forkez, personnalisez, versionnez la configuration partagée |
| **Vous apprenez à coder** | [GETTING-STARTED.md](../GETTING-STARTED.md) uniquement | Ignorez agents/skills/mémoire jusqu'à être à l'aise |
| **Vous venez d'un autre outil** | [CROSS-TOOL-GUIDE.md](../docs/CROSS-TOOL-GUIDE.md) | Les concepts se transposent ; voir les sections *Copilot/Cursor in depth* |

### Your Progression

Évoluez selon vos besoins : commencez par CLAUDE.md (voir plus haut), ajoutez quelques hooks, puis des agents, skills et règles à mesure que votre workflow mûrit. Le preset `core` est une bonne étape intermédiaire. L'ordre exact figure dans le [Recommended adoption path](#recommended-adoption-path) ci-dessous, et [Presets](../docs/PRESETS.md) propose des configurations prêtes à copier pour chaque niveau.

---

## What Makes This Different

D'autres dépôts vous déversent des dizaines d'agents. Nous vous en donnons **12**, et nous expliquons pourquoi chacun existe.

| Ce blueprint | Dépôts de configuration génériques |
|---------------|---------------------|
| Chaque composant a une [histoire vécue](../docs/WHY.md) qui explique pourquoi il existe | Des configurations sans contexte |
| [4 règles de conduite](../CLAUDE.md) qui évitent les erreurs les plus fréquentes du code généré par IA | Des listes de paramètres à copier |
| [Guide multi-outils](../docs/CROSS-TOOL-GUIDE.md) pour 10 autres outils (Copilot, Cursor, Cline, Roo Code, OpenCode, et d'autres) | Un seul outil couvert |
| [Accessible aux débutants](../GETTING-STARTED.md) avec 6 profils d'adoption | Expertise supposée acquise |
| [Hooks testés par smoke tests](../hooks/test-hooks.sh) avec plus de 1000 vérifications automatisées | Scripts non testés |
| Sécurité d'abord : [guide de placement de la configuration](../GETTING-STARTED.md#where-config-belongs-project-vs-personal), avertissements de confidentialité, [dégradation maîtrisée](../agents/README.md#agents-are-not-infallible) | Aucun conseil de sécurité |
| [Indépendant du framework](../FAQ.md#what-framework-or-language-does-this-work-with) : fonctionne avec tout langage et toute stack | Suppose un langage ou framework précis |

---

## What's Inside

<details>
<summary><strong>12 Agents</strong> : sous-agents spécialisés avec hiérarchie de modèles (opus/sonnet/haiku)</summary>

&nbsp;

| Agent | Modèle | Rôle |
|-------|-------|------|
| project-architect | opus | Conception système, décisions d'architecture, choix technologiques |
| backend-specialist | sonnet | Endpoints d'API, services, opérations de base de données, middleware |
| frontend-specialist | sonnet | Composants d'interface, gestion d'état, formulaires, style |
| code-reviewer | sonnet | Qualité du code, patterns, bonnes pratiques (lecture seule par intention) |
| security-reviewer | sonnet | OWASP Top 10, failles d'authentification, attaques par injection (lecture seule par intention) |
| db-analyst | sonnet | Analyse de schéma, optimisation des requêtes, planification des migrations (lecture seule par intention) |
| devops-engineer | sonnet | Configurations de déploiement, CI/CD, Docker, infrastructure (lecture seule par intention) |
| qa-tester | sonnet | Tests unitaires, tests d'intégration, tests E2E |
| verify-plan | sonnet | Vérification mécanique d'un plan en 7 points (lecture seule par intention) |
| docs-writer | haiku | README, documentation d'API, changelogs, documentation d'architecture |
| architecture-reviewer | sonnet | Sens des dépendances, fichiers monolithiques, code mort, modularité (lecture seule par intention) |
| memory-curator | sonnet | Audite votre dossier mémoire : orphelins, dérive de l'index, liens cassés, entrées périmées (rapport uniquement) |

« Lecture seule par intention » signifie `permissionMode: plan`, qui ne tient que si votre session principale s'exécute en mode default ou dontAsk ; les agents qui définissent `memory` peuvent tout de même écrire. Consultez [agents/README.md](../agents/README.md) pour les modes de permission, les niveaux de coût relatifs, les champs de frontmatter et maxTurns. Les alias `opus`, `sonnet` et `haiku` pointent vers le modèle le plus récent de chaque famille sur l'API Anthropic, donc les fichiers d'agents n'ont pas besoin d'être modifiés à la sortie d'un nouveau modèle.

</details>

<details>
<summary><strong>22 Skills</strong> : workflows déclenchés en langage naturel (chacun s'exécute aussi comme commande `/name`)</summary>

&nbsp;

| Catégorie | Skills | Déclencheurs |
|----------|--------|----------|
| Qualité du code | review-full, review-diff | "is this secure?", "scan diff", "check for vulnerabilities" |
| Revue de PR | pr-review | "review this PR", "review PR #N", "post a PR review" |
| Tests | test-check, e2e-check | "run the tests", "browser test", "are tests passing?" |
| Déploiement | deploy-check | "deploy", "push to prod", "ready to ship" |
| Planification | sprint-plan, elicit-requirements, self-audit | "let's build", "new feature", "audit yourself", "did you check everything?" |
| Analyse d'impact | blast-radius | "blast radius", "what does this break?", "who uses this?" |
| Documents de livraison | delivery-docs | "what project documents are missing?", "write the handover report", "risk log" |
| Session | load-session, save-session, session-end, save-diary | Début/fin de session, "save", "bye", "done" |
| Projet | scaffold-project, register-project, status, changelog | "new project", "status", "changelog" |
| Base de données | db-check | "check the schema", "validate models" |
| Débogage | diagnose-before-finding | "diagnose", "root cause", "is this a bug?", "must fix" |
| Utilitaires | tech-radar | "what's new?", "should we upgrade?" |

Consultez [skills/README.md](../skills/README.md) pour la personnalisation et la configuration des variables de substitution.

</details>

<details>
<summary><strong>21 Hooks</strong> : automatisation déterministe du cycle de vie (se déclenchent toujours, contrairement aux règles de CLAUDE.md que le modèle peut reléguer au second plan)</summary>

&nbsp;

| Événement | Hook | Rôle |
|-------|------|---------|
| SessionStart | session-start.sh | Injecter le contexte de l'espace de travail |
| InstructionsLoaded | instructions-loaded.sh | Journaliser quelles règles ont été chargées et pourquoi |
| PreToolUse (Bash, PowerShell) | block-git-push.sh | Bloquer les push vers les domaines que vous listez (aucun serveur réel bloqué tant que vous n'en ajoutez pas) |
| PreToolUse (Bash, PowerShell) | pre-commit-secret-scan.sh | Bloquer les commits contenant des secrets |
| PreToolUse (Write/Edit) | protect-config.sh | Protéger les configurations de linter et de build |
| PreToolUse (Write/Edit) | protect-claude-settings.sh | Demander confirmation pour les modifications des clés de sécurité de votre propre settings.json, et signaler les règles allow sans effet sur des chemins protégés |
| PreToolUse (Write/Edit/Bash) | agent-write-guard.sh | Garder les agents en lecture seule réellement en lecture seule, dans tous les modes de permission |
| PreToolUse (ExitPlanMode) | guard-exit-plan.sh | Refuser de quitter le mode plan tant que le plan ne contient pas son auto-audit |
| PostToolUse (Write/Edit) | notify-file-changed.sh | Rappel de vérification |
| PostToolUse (Write/Edit) | no-dash-check.sh | Avertir d'une entorse au style de prose (exemple : les tirets cadratins) |
| PostToolUse (Bash) | post-commit-review.sh | Revue après commit |
| PostToolUse (Agent/Task) | verify-subagent-findings.sh | Traiter les constats des sous-agents comme des hypothèses à vérifier |
| PostToolUse (tous les outils) | context-budget.sh | Avertir une fois à 60 % et 85 % du budget de contexte, lu depuis la transcription |
| PostToolUseFailure (MCP) | mcp-failure-hint.sh | Conseil de repli quand un outil MCP échoue |
| PreCompact | precompact-state.sh | Sérialiser l'état sur disque + indiquer au résumé de compaction quoi conserver |
| Stop | cost-tracker.sh + session-checkpoint.sh | Métriques + sauvegarde de l'état |
| Stop | stop-verify-ran.sh | Renvoie Claude au travail une fois s'il a modifié du code sans lancer de vérification ensuite |
| StopFailure (facultatif) | limit-resume.sh | Reprend la session d'elle-même après la réinitialisation de la limite d'usage de 5 heures |
| SessionEnd | session-checkpoint.sh | Sauvegarde finale garantie |

2 d'entre eux sont des scripts utilitaires : `verify-mcp-sync.sh` (vérificateur de configuration MCP) et `status-line.sh` (statut de branche/projet), tous deux déployés par le preset full. S'y ajoute un outil compagnon `check-no-dash-file.py` (un outil d'assainissement de la prose à lancer avant publication, pour le hook `no-dash-check.sh`). Le dernier fichier du dossier est `test-hooks.sh`, le harnais de test local, lancé via `bash hooks/test-hooks.sh` pour vérifier tous les hooks. C'est le seul qui n'est pas déployé dans `~/.claude/hooks/`, et il n'est pas compté dans le total « 21 hooks ».

Lancez `bash hooks/test-hooks.sh` pour vérifier que tous les hooks passent (plus de 1000 vérifications automatisées).

Consultez [hooks/README.md](../hooks/README.md) pour le cycle de vie complet, le guide de test et les principes de conception.

</details>

<details>
<summary><strong>6 Rules</strong> : contraintes de comportement à portée de chemin (chargées uniquement lors de l'édition de fichiers correspondants)</summary>

&nbsp;

| Règle | S'active sur | Rôle |
|------|-------------|---------|
| api-endpoints | `**/server/api/**/*.{js,ts}` | Conventions des routes d'API |
| database-schema | `**/prisma/**`, `**/drizzle/**`, `**/migrations/**` | Patterns de conception de schéma |
| testing | `**/*.test.*`, `**/*.spec.*` | Conventions d'écriture des tests |
| testing-general | `**/*.test.*`, `**/*.spec.*` | Conventions de test indépendantes du framework (complément de testing) |
| session-lifecycle | Toujours | Comportements de début/fin de session |
| memory-session | `**/memory/**` | Gestion de session du dépôt de mémoire |

Consultez [rules/README.md](../rules/README.md) pour créer vos propres règles.

</details>

**Également inclus :**

| Composant | Rôle |
|-----------|---------|
| [**CLAUDE.md**](../CLAUDE.md) | Modèle de règles de comportement éprouvées sur le terrain |
| [**Modèle de paramètres**](../examples/settings-template.json) | Configuration complète des hooks et des permissions. La liste allow autorise d'avance des interpréteurs et des outils réseau : relisez-la |
| [**Système de mémoire**](../memory/) | Intégré et optionnel : Claude retient vos préférences et le contexte de session d'une exécution à l'autre (ignoré par git pour la confidentialité) |

---

## Philosophy

1. **Des hooks pour imposer, CLAUDE.md pour orienter** : les hooks se déclenchent de façon déterministe à chaque fois. Les instructions de CLAUDE.md sont suivies la plupart du temps, sans garantie ; le modèle peut oublier ou reléguer une règle au second plan. Si quelque chose DOIT arriver, faites-en un hook.

2. **Des connaissances propres à chaque agent, pas un fourre-tout global** : les principes de conception vivent dans l'agent frontend, pas dans le contexte de chaque session. Les patterns de sécurité vivent dans security-reviewer, pas dans CLAUDE.md.

3. **Le contexte est une monnaie** : chaque token chargé dans le contexte est un token indisponible pour votre code. Gardez MEMORY.md sous 100 lignes. Déportez le détail dans des fichiers thématiques. Utilisez des règles à portée de chemin pour que les règles hors sujet ne soient pas chargées.

4. **Les hooks sont gratuits, le contexte est bon marché** : les 21 scripts de hook ne coûtent presque aucun token (ils s'exécutent hors du contexte de Claude, et seules les courtes notes que certains renvoient en consomment). CLAUDE.md ajoute ~3400 tokens par session, soit environ 2-7 % d'une session typique. Le blueprint fait économiser plus de tokens qu'il n'en coûte, en évitant les cycles de reprise. Voir [BENCHMARKS.md](../docs/BENCHMARKS.md#token-cost-per-component).

5. **L'éprouvé plutôt que le théorique** : chaque règle de ce dépôt existe parce que quelque chose a mal tourné sans elle. Le « pourquoi » compte plus que le « quoi ».

---

## Getting Started

[Quick Start](#quick-start) ci-dessus est la voie rapide : copiez `CLAUDE.md` et vous êtes lancé en 60 secondes. Pour la suite, choisissez le document qui vous convient : **nouveau sur Claude Code ?** Lisez **[GETTING-STARTED.md](../GETTING-STARTED.md)** (concepts + guide pas à pas). **Vous voulez seulement les commandes d'installation et les presets ?** Allez directement à **[SETUP.md](../SETUP.md)** (toutes les options + une liste de vérification). Pour le retirer plus tard, suivez [Uninstall](../SETUP.md#uninstall).

Montez ensuite en puissance dans cet ordre :

### Recommended adoption path

1. **Commencez par [CLAUDE.md](../CLAUDE.md)** : le modèle de règles de comportement. Le plus gros impact sans aucune configuration.
2. **Ajoutez 2-3 hooks** : [`protect-config.sh`](../hooks/protect-config.sh) + [`notify-file-changed.sh`](../hooks/notify-file-changed.sh) + [`cost-tracker.sh`](../hooks/cost-tracker.sh). Copiez-les dans `~/.claude/hooks/` et branchez-les dans [`settings.json`](../examples/settings-template.json).
3. **Lisez [WHY.md](../docs/WHY.md)** pour comprendre le raisonnement ; adaptez, ne copiez pas aveuglément.
4. **Ajoutez des agents** à mesure que votre workflow mûrit, en commençant par `verify-plan` et `code-reviewer`.
5. **Mettez en place le [système de mémoire](../memory/)** quand vous avez besoin de persistance entre les sessions, en option pendant `./setup.sh` (répondez Y).

---

## Deep Dives

| | | |
|:--|:--|:--|
| **[Architecture](../docs/ARCHITECTURE.md)** | **[Guide des paramètres](../docs/SETTINGS-GUIDE.md)** | **[Histoires vécues](../docs/WHY.md)** |
| Conception du système, cycle de vie des hooks, relations entre composants | Chaque variable d'environnement, permission et hook expliqué avec sa justification | Les incidents et les leçons derrière chaque composant |
| **[Benchmarks](../docs/BENCHMARKS.md)** | **[Presets](../docs/PRESETS.md)** | **[Guide multi-outils](../docs/CROSS-TOOL-GUIDE.md)** |
| Économies de tokens, impact sur les coûts, métriques de qualité | Configurations prêtes à copier pour usage solo, équipe et CI/CD | Copilot, Cursor, Cline, Roo Code, OpenCode, et d'autres (10 autres outils) |
| **[FAQ](../FAQ.md)** | **[Premiers pas](../GETTING-STARTED.md)** | **[Dépannage](../TROUBLESHOOTING.md)** |
| Réponses aux questions les plus fréquentes de la communauté | De zéro à productif en 30 minutes | Problèmes courants et solutions |
| **[Guide d'installation](../SETUP.md)** | **[Études de cas](../docs/CASE-STUDIES.md)** | **[Roadmap](../docs/ROADMAP.md)** |
| Script d'installation automatisé + liste de vérification | Témoignages d'adopteurs et métriques avant/après (la première étude est celle du mainteneur ; les contributions d'adopteurs sont bienvenues) | Orientation du projet et prochaines étapes |
| **[Auto-surveillance](../docs/SELF-MONITORING.md)** | | |
| Patterns optionnels : gitleaks en pre-commit + agent memory-curator | | |

---

## Common Questions

**Compatible avec mon framework ?** Oui. Le blueprint est indépendant du framework : il configure Claude Code, pas votre stack. [En savoir plus...](../FAQ.md#what-framework-or-language-does-this-work-with)

**Trop avancé pour moi ?** Non. Commencez par un seul fichier (CLAUDE.md). N'ajoutez le reste que lorsque vous en avez besoin. [En savoir plus...](../FAQ.md#im-a-juniorintermediate-developer-is-this-for-me)

**De quel abonnement ai-je besoin ?** Fonctionne avec Pro, Max, Team, Enterprise et l'API. Les hooks sont gratuits sur tous les plans. [En savoir plus...](../FAQ.md#which-claude-code-plan-do-i-need-does-this-work-with-pro--max--api)

**Un collègue vous a envoyé ce lien ?** Commencez ici : [démarrage rapide pour les personnes arrivées sur recommandation](../FAQ.md#a-colleague-sent-me-this-link-what-do-i-do-first).

---

<details>
<summary><strong>Compatibilité avec les plugins</strong></summary>

&nbsp;

Ce blueprint est conçu comme une **configuration autonome** ; aucun plugin requis. En fait, les plugins peuvent perturber une configuration personnalisée :

**Problèmes connus :**
- **Les plugins qui modifient CLAUDE.md** peuvent écraser vos règles de comportement personnalisées
- **Les plugins qui ajoutent des hooks** sur les mêmes événements (par ex. Stop, PreToolUse) s'empilent avec vos hooks ; cela peut provoquer des ralentissements ou des instructions contradictoires
- **Les plugins qui injectent du contexte** consomment des tokens de votre fenêtre de contexte, laissant moins de place à vos agents et à votre système de mémoire
- **Les plugins de serveurs MCP** fonctionnent bien avec cette configuration : ils ajoutent des outils, pas des règles, donc aucun conflit

**Optionnel : les quatre hooks de garde sous forme de plugin.** Si vous ne voulez que les garde-fous (block-git-push, pre-commit-secret-scan, protect-config, protect-claude-settings) et pas le reste, installez-les depuis le marketplace de ce dépôt :

```
/plugin marketplace add faizkhairi/claude-code-blueprint
/plugin install blueprint-guards@claude-code-blueprint
```

Le plugin ne contient que des hooks : ni CLAUDE.md, ni agents, ni skills, ni règles. Choisissez une seule voie pour les garde-fous : si `setup.sh` les a déjà branchés dans `~/.claude/settings.json`, activer aussi le plugin exécute chaque garde-fou deux fois, et `bash setup.sh --doctor` vous en avertit. La liste des domaines bloqués de block-git-push ne contient que le placeholder `internal.example.com` tant que vous n'avez pas défini la vôtre avec `/plugin configure blueprint-guards@claude-code-blueprint`. D'ici là, il ne bloque aucun push vers un serveur réel. Détails : [plugins/blueprint-guards](../plugins/blueprint-guards/README.md).

**Facultatif : deux skills testés sous forme de plugin.** `diagnose-before-finding` vérifie un constat avant que Claude ne parle de bug. `elicit-requirements` demande ce qu'une fonctionnalité doit faire avant que Claude ne la construise.

```
/plugin marketplace add faizkhairi/claude-code-blueprint
/plugin install faizkhairi-claude-code-blueprint@claude-code-blueprint
```

Il ne contient que les deux skills en texte brut : ni hooks, ni scripts, ni serveurs. Si `setup.sh` a déjà copié ces skills, n'installez pas le plugin, sinon Claude Code affichera chacun deux fois. Résultats des tests : [plugins/blueprint-skills](../plugins/blueprint-skills/README.md).

**Recommandation :** si vous adoptez ce blueprint, passez en revue vos plugins installés et désactivez ceux qui :
1. Remplacent CLAUDE.md ou les hooks de settings.json
2. Injectent des prompts à SessionStart (en conflit avec votre règle session-lifecycle)
3. Ajoutent de larges permissions qui contournent vos restrictions de permission

Une configuration sur mesure vaut mieux que des plugins génériques, car votre configuration encode les connaissances métier de VOTRE projet. Un plugin ne peut pas connaître votre architecture, les conventions de votre équipe ni vos contraintes de production.

</details>

---

## Acknowledgments

Le pattern du système de mémoire de ce blueprint s'inspire de [Project-AI-MemoryCore](https://github.com/Kiyoraka/Project-AI-MemoryCore) de Kiyoraka, une architecture de mémoire IA complète avec 11 extensions fonctionnelles (gestion de projets LRU, consolidation de la mémoire, rappel par écho, et plus encore). Si vous voulez un système de mémoire plus profond et plus riche en fonctionnalités que la version intégrée et légère proposée ici, découvrez ce projet.

**En quoi ils diffèrent :** ce blueprint couvre la *configuration complète de Claude Code* (agents, skills, hooks, règles, paramètres) et fournit une mémoire intégrée optionnelle dans `memory/`. Project-AI-MemoryCore va en profondeur sur la couche mémoire spécifiquement ; ils sont complémentaires, pas concurrents.

## Press

Vous écrivez sur le blueprint ? [PRESS.md](../PRESS.md) rassemble des descriptions, des chiffres clés et des images réutilisables.

## License

MIT
