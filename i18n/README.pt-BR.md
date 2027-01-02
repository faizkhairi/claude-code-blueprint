<div align="center">

# Claude Code Blueprint

**Evite os erros mais comuns de programação com IA: uma biblioteca de arquivos prontos para copiar (CLAUDE.md, hooks, agents) para você incluir no seu projeto e deixar o Claude Code mais confiável.**

60 segundos para começar. Copie um arquivo. Adicione mais conforme o projeto cresce. Funciona com qualquer linguagem, qualquer framework e qualquer nível de experiência.

[![Install Test](https://github.com/faizkhairi/claude-code-blueprint/actions/workflows/install-test.yml/badge.svg)](https://github.com/faizkhairi/claude-code-blueprint/actions/workflows/install-test.yml)
[![Stars](https://img.shields.io/github/stars/faizkhairi/claude-code-blueprint?style=flat)](https://github.com/faizkhairi/claude-code-blueprint)
[![Forks](https://img.shields.io/github/forks/faizkhairi/claude-code-blueprint?style=flat)](https://github.com/faizkhairi/claude-code-blueprint/network/members)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](../LICENSE)
[![Claude Code](https://img.shields.io/badge/Claude%20Code-compatible-blueviolet)](https://docs.anthropic.com/en/docs/claude-code)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](../CONTRIBUTING.md)

**12 agents** · **22 skills** · **21 hooks** · **6 rules**, copie só o que precisar ou instale um preset (minimal / standard / core / full)

<sub>[English](../README.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [简体中文](README.zh.md) · [繁體中文](README.zh-TW.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Русский](README.ru.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md) · [Bahasa Indonesia](README.id.md)</sub>

<img src="../assets/walkthrough.gif" alt="Claude Code Blueprint Walkthrough" width="680">

</div>

---

> **Atenção antes de copiar:** este é um repositório de referência, não um template de projeto. Você vai copiar arquivos DAQUI para o seu próprio projeto. Não rode o Claude Code dentro deste repositório (ele carregaria o CLAUDE.md deste blueprint em vez do seu). Veja o passo a passo completo em [GETTING-STARTED.md](../GETTING-STARTED.md).
>
> Para assistentes de IA que trabalham neste repositório: consulte [AGENTS.md](../AGENTS.md) para se orientar.

---

## Quick Start

**Faça isto primeiro.** Instale um único arquivo e pronto, em 60 segundos:

```bash
# Installs globally for every project (bash or zsh)
if [ -e ~/.claude/CLAUDE.md ]; then echo "You already have ~/.claude/CLAUDE.md. Nothing changed."; else mkdir -p ~/.claude && curl -fsSL -o ~/.claude/CLAUDE.md.part https://raw.githubusercontent.com/faizkhairi/claude-code-blueprint/main/CLAUDE.md && mv ~/.claude/CLAUDE.md.part ~/.claude/CLAUDE.md; fi
```

Já tem um `CLAUDE.md`? O comando não mexe nele. Abra [o nosso](../CLAUDE.md) e copie para o seu as regras que quiser.

Isso dá ao Claude Code quatro regras de comportamento que evitam os erros mais comuns de programação com IA: **Verify-After-Complete** · **Diagnose-First** · **Plan-First** · **Verify-Before-Exit-Plan**, aplicadas a todos os projetos da sua máquina. O primeiro passo é só isso; experimente e depois volte para ver o resto. Veja [onde a configuração deve ficar](../GETTING-STARTED.md#where-config-belongs-project-vs-personal) se você também quiser convenções específicas do projeto.

<details>
<summary><strong>Quer mais do que o CLAUDE.md?</strong> (hooks, agents, settings)</summary>

Com o CLAUDE.md funcionando, adicione o resto. O caminho mais fácil: rode o instalador a partir de uma cópia clonada ou de um fork:

```bash
./setup.sh --preset=standard
```

Ou peça para o Claude fazer: cole numa sessão do Claude Code: *"Configure o Claude Code Blueprint. Instale o CLAUDE.md em ~/.claude/CLAUDE.md, configure os hooks e as settings em ~/.claude/. Mostre cada etapa. Se eu já tiver um CLAUDE.md ou settings.json, mantenha o conteúdo e acrescente; não substitua."*

Para todas as opções de instalação (fork / clone / cherry-pick / presets) e uma checklist de verificação, veja **[SETUP.md](../SETUP.md)**.
</details>

**Está começando no Claude Code ou prefere a versão guiada?** O **[guia para iniciantes](../GETTING-STARTED.md)** conduz você pelo mesmo caminho, passo a passo. Quer saber para quem é? Veja [Who Is This For](#who-is-this-for) abaixo.

Se isto evitou retrabalho para você, [uma estrela](https://github.com/faizkhairi/claude-code-blueprint) ajuda outras pessoas a encontrar o projeto.

---

## What It Costs You (Token Budget)

Cada arquivo que você copia é um custo recorrente de contexto por sessão. Aqui está quanto cada componente custa e quando ele é carregado, para você decidir o que adicionar. Os números foram medidos nos arquivos reais (~4 caracteres por token):

| Componente | Custo em tokens | Quando é carregado |
|-----------|-----------|---------------|
| **CLAUDE.md** | ~3400 | No início de toda sessão |
| **Uma regra sempre ativa** (session-lifecycle) | ~770 | Em toda sessão |
| **Uma regra com escopo de caminho** (testing, schema, api) | ~1070-1670 | Somente ao editar arquivos correspondentes, senão **zero** |
| **Uma skill** (review-full, test-check, deploy-check) | ~540-1490 | Somente quando a frase de ativação é usada |
| **Hooks** (todos eles) | **Quase zero** | Rodam fora do contexto do Claude; só as notas curtas que alguns devolvem consomem tokens |
| **Um agent** (por execução) | Janela de contexto completa | Somente quando você o aciona |

**A economia:** hooks quase não custam tokens, e regras com escopo de caminho não custam nada até você tocar em um arquivo correspondente. Com o preset minimal, a base recorrente é só o CLAUDE.md (~3400 tokens, cerca de 2-7% de uma sessão típica); o preset full mantém ~6800 tokens no contexto ([por preset](../docs/BENCHMARKS.md#always-loaded-per-preset)). Um único retrabalho evitado economiza muito mais do que isso. Veja o [detalhamento completo e a conta da economia](../docs/BENCHMARKS.md#token-cost-per-component).

---

## Who Is This For?

**Qualquer desenvolvedor, qualquer framework, qualquer nível.** O blueprint configura o comportamento do Claude Code; não importa qual linguagem ou framework o seu projeto usa.

| Você é | Comece aqui | Tempo até ver resultado |
|---------|-----------|---------------|
| **Começando do zero** | [Start Here](../GETTING-STARTED.md#new-to-claude-code-start-here) | 1 minuto: basta copiar o CLAUDE.md |
| **Dev solo, projeto pequeno** | [CLAUDE.md](../CLAUDE.md) + 2 hooks | 5 minutos |
| **Startup pequena (2-5 devs)** | Tudo acima + regras compartilhadas + 2-3 agents | Veja [Team Setup](../GETTING-STARTED.md#setting-up-for-teams) |
| **Time estabelecido (5+ devs)** | Blueprint completo, adaptado | Faça um fork, personalize, versione a configuração compartilhada |
| **Aprendendo a programar** | Somente [GETTING-STARTED.md](../GETTING-STARTED.md) | Deixe agents/skills/memory para quando se sentir à vontade |
| **Vindo de outra ferramenta** | [CROSS-TOOL-GUIDE.md](../docs/CROSS-TOOL-GUIDE.md) | Os conceitos continuam valendo; veja as seções *Copilot/Cursor in depth* |

### Your Progression

Cresça conforme a necessidade: comece pelo CLAUDE.md (acima), adicione alguns hooks e depois agents/skills/rules à medida que seu fluxo de trabalho amadurece. O preset `core` é um bom passo intermediário. A ordem exata está no [Recommended adoption path](#recommended-adoption-path) abaixo, e os [Presets](../docs/PRESETS.md) trazem configurações prontas para copiar de cada nível.

---

## What Makes This Different

Outros repositórios despejam dezenas de agents em você. Aqui são só **12**, e explicamos por que cada um existe.

| Este blueprint | Repositórios de config genéricos |
|---------------|---------------------|
| Cada componente tem uma [história real](../docs/WHY.md) que explica por que existe | Configs sem contexto |
| [4 regras de comportamento](../CLAUDE.md) que evitam erros de programação com IA | Listas de settings para copiar |
| [Guia multiferramentas](../docs/CROSS-TOOL-GUIDE.md) para outras 10 ferramentas (Copilot, Cursor, Cline, Roo Code, OpenCode e mais) | Apenas uma ferramenta |
| [Pensado para iniciantes](../GETTING-STARTED.md), com 6 perfis de adoção | Pressupõe experiência |
| [Hooks com smoke test](../hooks/test-hooks.sh) e mais de 1000 verificações automatizadas | Scripts sem teste |
| Segurança em primeiro lugar: [guia de onde colocar a config](../GETTING-STARTED.md#where-config-belongs-project-vs-personal), avisos de privacidade, [degradação graciosa](../agents/README.md#agents-are-not-infallible) | Sem orientação de segurança |
| [Independente de framework](../FAQ.md#what-framework-or-language-does-this-work-with): funciona com qualquer linguagem e stack | Pressupõe uma linguagem/framework específico |

---

## What's Inside

<details>
<summary><strong>12 Agents</strong>: subagents especializados com níveis de modelo (opus/sonnet/haiku)</summary>

&nbsp;

| Agent | Modelo | Função |
|-------|-------|------|
| project-architect | opus | Design de sistemas, decisões de arquitetura, escolhas de tecnologia |
| backend-specialist | sonnet | Endpoints de API, serviços, operações de banco de dados, middleware |
| frontend-specialist | sonnet | Componentes de UI, gerenciamento de estado, formulários, estilização |
| code-reviewer | sonnet | Qualidade de código, padrões, boas práticas (somente leitura por intenção) |
| security-reviewer | sonnet | OWASP Top 10, falhas de autenticação, ataques de injeção (somente leitura por intenção) |
| db-analyst | sonnet | Análise de schema, otimização de queries, planejamento de migrations (somente leitura por intenção) |
| devops-engineer | sonnet | Configs de deploy, CI/CD, Docker, infraestrutura (somente leitura por intenção) |
| qa-tester | sonnet | Testes unitários, de integração e E2E |
| verify-plan | sonnet | Verificação mecânica de planos em 7 pontos (somente leitura por intenção) |
| docs-writer | haiku | README, documentação de API, changelogs, documentação de arquitetura |
| architecture-reviewer | sonnet | Direção de dependências, arquivos gigantes, código morto, modularidade (somente leitura por intenção) |
| memory-curator | sonnet | Audita seu diretório de memória em busca de órfãos, índice desatualizado, links quebrados e entradas obsoletas (apenas relatório) |

"Somente leitura por intenção" significa `permissionMode: plan`, que só vale quando a sua sessão principal roda no modo default ou dontAsk; agents que definem `memory` ainda podem escrever. Veja [agents/README.md](../agents/README.md) para modos de permissão, níveis relativos de custo, campos do frontmatter e maxTurns. Os aliases `opus`, `sonnet` e `haiku` apontam para o modelo mais novo de cada família na API da Anthropic, então os arquivos de agent não precisam de edição quando um novo modelo é lançado.

</details>

<details>
<summary><strong>22 Skills</strong>: workflows ativados por linguagem natural (cada um também roda como comando `/name`)</summary>

&nbsp;

| Categoria | Skills | Gatilhos |
|----------|--------|----------|
| Qualidade de código | review-full, review-diff | "is this secure?", "scan diff", "check for vulnerabilities" |
| Revisão de PR | pr-review | "review this PR", "review PR #N", "post a PR review" |
| Testes | test-check, e2e-check | "run the tests", "browser test", "are tests passing?" |
| Deploy | deploy-check | "deploy", "push to prod", "ready to ship" |
| Planejamento | sprint-plan, elicit-requirements, self-audit | "let's build", "new feature", "audit yourself", "did you check everything?" |
| Análise de impacto | blast-radius | "blast radius", "what does this break?", "who uses this?" |
| Documentos de entrega | delivery-docs | "what project documents are missing?", "write the handover report", "risk log" |
| Sessão | load-session, save-session, session-end, save-diary | Início/fim de sessão, "save", "bye", "done" |
| Projeto | scaffold-project, register-project, status, changelog | "new project", "status", "changelog" |
| Banco de dados | db-check | "check the schema", "validate models" |
| Depuração | diagnose-before-finding | "diagnose", "root cause", "is this a bug?", "must fix" |
| Utilitários | tech-radar | "what's new?", "should we upgrade?" |

Veja [skills/README.md](../skills/README.md) para personalização e configuração das variáveis de placeholder.

</details>

<details>
<summary><strong>21 Hooks</strong>: automação determinística do ciclo de vida (sempre disparam, ao contrário das regras do CLAUDE.md, que o modelo pode deixar em segundo plano)</summary>

&nbsp;

| Evento | Hook | Finalidade |
|-------|------|---------|
| SessionStart | session-start.sh | Injeta o contexto do workspace |
| InstructionsLoaded | instructions-loaded.sh | Registra quais regras foram carregadas e por quê |
| PreToolUse (Bash, PowerShell) | block-git-push.sh | Bloqueia push para os domínios que você listar (nenhum servidor real é bloqueado até você adicionar um) |
| PreToolUse (Bash, PowerShell) | pre-commit-secret-scan.sh | Bloqueia commits que contêm segredos |
| PreToolUse (Write/Edit) | protect-config.sh | Protege configs de linter e de build |
| PreToolUse (Write/Edit) | protect-claude-settings.sh | Pede confirmação para edições nas chaves de segurança do seu próprio settings.json e sinaliza regras allow sem efeito para caminhos protegidos |
| PreToolUse (Write/Edit/Bash) | agent-write-guard.sh | Mantém os agents somente leitura realmente somente leitura em qualquer modo de permissão |
| PreToolUse (ExitPlanMode) | guard-exit-plan.sh | Nega a saída do modo de planejamento até que o plano traga sua autoauditoria |
| PostToolUse (Write/Edit) | notify-file-changed.sh | Lembrete de verificação |
| PostToolUse (Write/Edit) | no-dash-check.sh | Avisa sobre violação de estilo de prosa (exemplo: travessões) |
| PostToolUse (Bash) | post-commit-review.sh | Revisão pós-commit |
| PostToolUse (Agent/Task) | verify-subagent-findings.sh | Trata os achados de subagents como hipóteses a verificar |
| PostToolUse (todas as ferramentas) | context-budget.sh | Avisa uma vez em 60% e 85% do orçamento de contexto, lido a partir do transcript |
| PostToolUseFailure (MCP) | mcp-failure-hint.sh | Orientação de fallback quando uma ferramenta MCP falha |
| PreCompact | precompact-state.sh | Serializa o estado em disco + diz ao resumo da compactação o que manter |
| Stop | cost-tracker.sh + session-checkpoint.sh | Métricas + salvamento de estado |
| Stop | stop-verify-ran.sh | Manda o Claude de volta uma vez quando ele alterou código e não rodou nenhuma verificação depois |
| StopFailure (opcional) | limit-resume.sh | Retoma a sessão sozinha depois que o limite de uso de 5 horas é renovado |
| SessionEnd | session-checkpoint.sh | Salvamento final garantido |

2 deles são scripts utilitários: `verify-mcp-sync.sh` (verificador de config MCP) e `status-line.sh` (status de branch/projeto), ambos instalados pelo preset full. Há também uma ferramenta auxiliar `check-no-dash-file.py` (um sanitizador de prosa pré-publicação para o hook `no-dash-check.sh`). O último arquivo da pasta é `test-hooks.sh`, o harness de testes local, executado com `bash hooks/test-hooks.sh` para verificar todos os hooks. É o único que não é instalado em `~/.claude/hooks/` e não entra na contagem total de "21 hooks".

Rode `bash hooks/test-hooks.sh` para verificar se todos os hooks passam (mais de 1000 verificações automatizadas).

Veja [hooks/README.md](../hooks/README.md) para o ciclo de vida completo, o guia de testes e os princípios de design.

</details>

<details>
<summary><strong>6 Rules</strong>: restrições de comportamento com escopo de caminho (carregadas somente ao editar arquivos correspondentes)</summary>

&nbsp;

| Regra | Ativa em | Finalidade |
|------|-------------|---------|
| api-endpoints | `**/server/api/**/*.{js,ts}` | Convenções de rotas de API |
| database-schema | `**/prisma/**`, `**/drizzle/**`, `**/migrations/**` | Padrões de design de schema |
| testing | `**/*.test.*`, `**/*.spec.*` | Convenções para escrever testes |
| testing-general | `**/*.test.*`, `**/*.spec.*` | Convenções de teste independentes de framework (complemento de testing) |
| session-lifecycle | Sempre | Comportamentos de início e fim de sessão |
| memory-session | `**/memory/**` | Gerenciamento de sessão do repositório de memória |

Veja [rules/README.md](../rules/README.md) para criar regras personalizadas.

</details>

**Também incluído:**

| Componente | Finalidade |
|-----------|---------|
| [**CLAUDE.md**](../CLAUDE.md) | Template de regras de comportamento validadas em projetos reais |
| [**Template de settings**](../examples/settings-template.json) | Configuração completa de hooks + permissões. A lista allow pré-aprova interpretadores e ferramentas de rede, então revise-a |
| [**Sistema de memória**](../memory/) | Opcional e já incluído: o Claude lembra preferências e o contexto das sessões entre execuções (ignorado pelo git, por privacidade) |

---

## Philosophy

1. **Hooks para impor, CLAUDE.md para orientar**: hooks disparam de forma determinística, sempre. As instruções do CLAUDE.md são seguidas na maioria das vezes, mas sem garantia; o modelo pode esquecer ou despriorizar uma regra. Se algo PRECISA acontecer, faça um hook.

2. **Conhecimento dentro do agent, sem inchar o contexto global**: os princípios de design vivem no agent de frontend, não no contexto de toda sessão. Os padrões de segurança vivem no security-reviewer, não no CLAUDE.md.

3. **Contexto vale ouro**: cada token carregado no contexto é um token que não está disponível para o seu código. Mantenha o MEMORY.md abaixo de 100 linhas. Extraia o resto para arquivos de tópico. Use regras com escopo de caminho para que regras irrelevantes não sejam carregadas.

4. **Hooks são de graça, contexto é barato**: os 21 scripts de hook quase não custam tokens (rodam fora do contexto do Claude, e só as notas curtas que alguns devolvem consomem algum). O CLAUDE.md adiciona ~3400 tokens por sessão, cerca de 2-7% de uma sessão típica. O blueprint economiza mais tokens do que custa, ao evitar ciclos de retrabalho. Veja [BENCHMARKS.md](../docs/BENCHMARKS.md#token-cost-per-component).

5. **Prática acima da teoria**: toda regra deste repositório existe porque algo deu errado sem ela. O "porquê" importa mais do que "o quê".

---

## Getting Started

O [Quick Start](#quick-start) acima é o caminho rápido: copie o `CLAUDE.md` e, em 60 segundos, está tudo funcionando. Para o próximo passo, escolha o documento que combina com você: **está começando no Claude Code?** Leia o **[GETTING-STARTED.md](../GETTING-STARTED.md)** (conceitos + um passo a passo guiado). **Só quer os comandos de instalação e os presets?** Vá direto ao **[SETUP.md](../SETUP.md)** (todas as opções + uma checklist de verificação). Para remover depois, siga [Uninstall](../SETUP.md#uninstall).

Depois, avance para o resto nesta ordem:

### Recommended adoption path

1. **Comece pelo [CLAUDE.md](../CLAUDE.md)**: o template de regras de comportamento. O maior impacto, sem configurar nada.
2. **Adicione 2-3 hooks**: [`protect-config.sh`](../hooks/protect-config.sh) + [`notify-file-changed.sh`](../hooks/notify-file-changed.sh) + [`cost-tracker.sh`](../hooks/cost-tracker.sh). Copie para `~/.claude/hooks/` e registre no [`settings.json`](../examples/settings-template.json).
3. **Leia o [WHY.md](../docs/WHY.md)** para entender o raciocínio; adapte, não copie às cegas.
4. **Adicione agents** conforme seu fluxo de trabalho amadurece, começando por `verify-plan` e `code-reviewer`.
5. **Configure o [sistema de memória](../memory/)** quando precisar de persistência entre sessões; é opcional e pode ser ativado durante o `./setup.sh` (responda Y).

---

## Deep Dives

| | | |
|:--|:--|:--|
| **[Arquitetura](../docs/ARCHITECTURE.md)** | **[Guia de settings](../docs/SETTINGS-GUIDE.md)** | **[Histórias reais](../docs/WHY.md)** |
| Design do sistema, ciclo de vida dos hooks, relações entre componentes | Cada variável de ambiente, permissão e hook explicados com a justificativa | Os incidentes e as lições por trás de cada componente |
| **[Benchmarks](../docs/BENCHMARKS.md)** | **[Presets](../docs/PRESETS.md)** | **[Guia multiferramentas](../docs/CROSS-TOOL-GUIDE.md)** |
| Economia de tokens, impacto no custo, métricas de qualidade | Configs prontas para copiar para uso solo, em equipe e em CI/CD | Copilot, Cursor, Cline, Roo Code, OpenCode e mais (10 outras ferramentas) |
| **[FAQ](../FAQ.md)** | **[Primeiros passos](../GETTING-STARTED.md)** | **[Solução de problemas](../TROUBLESHOOTING.md)** |
| Respostas às principais perguntas da comunidade | Do zero à produtividade em 30 minutos | Problemas comuns e correções |
| **[Guia de instalação](../SETUP.md)** | **[Estudos de caso](../docs/CASE-STUDIES.md)** | **[Roadmap](../docs/ROADMAP.md)** |
| Instalador automatizado + checklist de verificação | Histórias de quem adotou e métricas de antes e depois (a primeira entrada é do próprio mantenedor; envios de adotantes são bem-vindos) | Direção do projeto e o que vem a seguir |
| **[Automonitoramento](../docs/SELF-MONITORING.md)** | | |
| Padrões opcionais: pre-commit com gitleaks + agent memory-curator | | |

---

## Common Questions

**Funciona com o meu framework?** Sim. O blueprint é independente de framework: ele configura o Claude Code, não a sua stack. [Saiba mais...](../FAQ.md#what-framework-or-language-does-this-work-with)

**É avançado demais para mim?** Não. Comece com um arquivo (CLAUDE.md). Adicione mais só quando precisar. [Saiba mais...](../FAQ.md#im-a-juniorintermediate-developer-is-this-for-me)

**De qual plano eu preciso?** Funciona no Pro, Max, Team, Enterprise e na API. Hooks são gratuitos em todos os planos. [Saiba mais...](../FAQ.md#which-claude-code-plan-do-i-need-does-this-work-with-pro--max--api)

**Um colega te mandou isto?** Comece aqui: [guia rápido para quem veio por indicação](../FAQ.md#a-colleague-sent-me-this-link-what-do-i-do-first).

---

<details>
<summary><strong>Compatibilidade com plugins</strong></summary>

&nbsp;

Este blueprint foi pensado como uma **configuração independente**; nenhum plugin é necessário. Na verdade, plugins podem interferir em uma configuração personalizada:

**Problemas conhecidos:**
- **Plugins que modificam o CLAUDE.md** podem sobrescrever as suas regras de comportamento personalizadas
- **Plugins que adicionam hooks** nos mesmos eventos (por exemplo, Stop, PreToolUse) se somam aos seus hooks; isso pode causar lentidão ou instruções conflitantes
- **Plugins que injetam contexto** consomem tokens da sua janela de contexto, deixando menos espaço para os seus agents e o sistema de memória
- **Plugins de servidor MCP** funcionam bem junto com esta configuração: eles adicionam ferramentas, não regras, então não há conflito

**Opcional: os quatro hooks de proteção como plugin.** Se você quer só as proteções (block-git-push, pre-commit-secret-scan, protect-config, protect-claude-settings) e não o resto, instale-as pelo marketplace deste próprio repositório:

```
/plugin marketplace add faizkhairi/claude-code-blueprint
/plugin install blueprint-guards@claude-code-blueprint
```

O plugin traz apenas hooks: sem CLAUDE.md, agents, skills nem rules. Escolha um único caminho para as proteções: se o `setup.sh` já as ligou no `~/.claude/settings.json`, ativar também o plugin faz cada proteção rodar duas vezes, e o `bash setup.sh --doctor` avisa sobre isso. A lista de domínios bloqueados do block-git-push contém apenas o placeholder `internal.example.com` até você definir a sua com `/plugin configure blueprint-guards@claude-code-blueprint`. Até lá, ele não bloqueia nenhum push para um servidor real. Detalhes: [plugins/blueprint-guards](../plugins/blueprint-guards/README.md).

**Opcional: dois skills testados como plugin.** `diagnose-before-finding` verifica um achado antes de o Claude chamá-lo de bug. `elicit-requirements` pergunta o que uma funcionalidade precisa fazer antes de o Claude construí-la.

```
/plugin marketplace add faizkhairi/claude-code-blueprint
/plugin install faizkhairi-claude-code-blueprint@claude-code-blueprint
```

Ele contém só os dois skills em texto puro: sem hooks, scripts ou servidores. Se o `setup.sh` já copiou esses skills, não instale o plugin, ou o Claude Code vai listar cada um duas vezes. Resultados dos testes: [plugins/blueprint-skills](../plugins/blueprint-skills/README.md).

**Recomendação:** se você adotar este blueprint, audite os plugins instalados e desative os que:
1. Sobrescrevem o CLAUDE.md ou os hooks do settings.json
2. Injetam prompts no SessionStart (conflita com a sua regra session-lifecycle)
3. Adicionam permissões amplas que contornam as restrições de permissão que você definiu

Configuração própria > plugins genéricos, porque a sua configuração codifica o conhecimento de domínio do SEU projeto. Um plugin não conhece a sua arquitetura, as convenções do seu time nem as restrições da sua produção.

</details>

---

## Acknowledgments

O padrão do sistema de memória deste blueprint foi inspirado no [Project-AI-MemoryCore](https://github.com/Kiyoraka/Project-AI-MemoryCore) de Kiyoraka, uma arquitetura de memória de IA abrangente com 11 extensões de recursos (gerenciamento de projetos com LRU, consolidação de memória, recuperação por eco e mais). Se você quer um sistema de memória mais profundo e com mais recursos do que a versão enxuta embutida aqui, conheça esse projeto.

**Como eles se diferenciam:** este blueprint cobre a *configuração completa do Claude Code* (agents, skills, hooks, rules, settings) e traz uma memória embutida e opcional em `memory/`. O Project-AI-MemoryCore se aprofunda especificamente na camada de memória; eles são complementares, não concorrentes.

## Press

Vai escrever sobre o blueprint? O [PRESS.md](../PRESS.md) reúne descrições, dados e imagens que você pode reutilizar.

## License

MIT
