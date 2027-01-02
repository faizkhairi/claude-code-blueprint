<div align="center">

# Claude Code Blueprint

**Evita los errores más comunes de la programación con IA: una biblioteca de archivos listos para copiar (CLAUDE.md, hooks, agents) que puedes combinar en tu propio proyecto para que Claude Code sea más fiable.**

60 segundos para empezar. Copia un archivo. Añade más a medida que tu proyecto crezca. Funciona con cualquier lenguaje, cualquier framework y cualquier nivel de experiencia.

[![Install Test](https://github.com/faizkhairi/claude-code-blueprint/actions/workflows/install-test.yml/badge.svg)](https://github.com/faizkhairi/claude-code-blueprint/actions/workflows/install-test.yml)
[![Stars](https://img.shields.io/github/stars/faizkhairi/claude-code-blueprint?style=flat)](https://github.com/faizkhairi/claude-code-blueprint)
[![Forks](https://img.shields.io/github/forks/faizkhairi/claude-code-blueprint?style=flat)](https://github.com/faizkhairi/claude-code-blueprint/network/members)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](../LICENSE)
[![Claude Code](https://img.shields.io/badge/Claude%20Code-compatible-blueviolet)](https://docs.anthropic.com/en/docs/claude-code)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](../CONTRIBUTING.md)

**12 agents** · **22 skills** · **21 hooks** · **6 rules**, copia solo lo que necesites o instala un preset (minimal / standard / core / full)

<sub>[English](../README.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [简体中文](README.zh.md) · [繁體中文](README.zh-TW.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Русский](README.ru.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md) · [Bahasa Indonesia](README.id.md)</sub>

<img src="../assets/walkthrough.gif" alt="Claude Code Blueprint Walkthrough" width="680">

</div>

---

> **Aviso antes de copiar:** Este es un repositorio de referencia, no una plantilla de proyecto. Vas a copiar archivos DESDE aquí hacia tu propio proyecto. No ejecutes Claude Code dentro de este repositorio (cargaría el CLAUDE.md de este blueprint en lugar del tuyo). Consulta [GETTING-STARTED.md](../GETTING-STARTED.md) para ver el recorrido completo.
>
> Para asistentes de IA que trabajan en este repositorio: consulta [AGENTS.md](../AGENTS.md) para orientarte.

---

## Quick Start

**Haz esto primero.** Instala un solo archivo y listo en 60 segundos:

```bash
# Installs globally for every project (bash or zsh)
if [ -e ~/.claude/CLAUDE.md ]; then echo "You already have ~/.claude/CLAUDE.md. Nothing changed."; else mkdir -p ~/.claude && curl -fsSL -o ~/.claude/CLAUDE.md.part https://raw.githubusercontent.com/faizkhairi/claude-code-blueprint/main/CLAUDE.md && mv ~/.claude/CLAUDE.md.part ~/.claude/CLAUDE.md; fi
```

¿Ya tienes un `CLAUDE.md`? El comando no lo toca. Abre [el nuestro](../CLAUDE.md) y copia en el tuyo las reglas que quieras.

Eso le da a Claude Code cuatro reglas de comportamiento que evitan los errores más comunes de la programación con IA: **Verify-After-Complete** · **Diagnose-First** · **Plan-First** · **Verify-Before-Exit-Plan**, aplicadas a todos los proyectos de tu máquina. Ese es todo el primer paso; pruébalo y vuelve después por más. Consulta [dónde debe ir la configuración](../GETTING-STARTED.md#where-config-belongs-project-vs-personal) si además quieres convenciones específicas de cada proyecto.

<details>
<summary><strong>¿Quieres algo más que CLAUDE.md?</strong> (hooks, agents, settings)</summary>

Cuando CLAUDE.md ya funcione, añade el resto. El camino más fácil: ejecuta el instalador desde una copia clonada o bifurcada (fork):

```bash
./setup.sh --preset=standard
```

O deja que Claude lo haga por ti: pega esto en una sesión de Claude Code: *"Set up the Claude Code Blueprint. Install CLAUDE.md to ~/.claude/CLAUDE.md, set up hooks and settings in ~/.claude/. Show me each step. If I already have a CLAUDE.md or settings.json, keep what is in them and add to them; do not replace them."*

Para ver todas las opciones de instalación (fork / clone / cherry-pick / presets) y una lista de verificación, consulta **[SETUP.md](../SETUP.md)**.
</details>

**¿Eres nuevo en Claude Code o prefieres la versión guiada?** La **[guía para principiantes](../GETTING-STARTED.md)** te lleva paso a paso por lo mismo. ¿Quieres saber a quién va dirigido? Consulta [Who Is This For](#who-is-this-for) más abajo.

Si esto te ahorró rehacer trabajo, [una estrella](https://github.com/faizkhairi/claude-code-blueprint) ayuda a que otras personas lo encuentren.

---

## What It Costs You (Token Budget)

Cada archivo que copias supone un coste de contexto recurrente por sesión. Aquí tienes lo que cuesta cada componente y cuándo se carga, para que decidas qué añadir. Las cifras se midieron sobre los archivos reales (~4 caracteres por token):

| Componente | Coste en tokens | Cuándo se carga |
|-----------|-----------|---------------|
| **CLAUDE.md** | ~3400 | Al inicio de cada sesión |
| **Una regla siempre activa** (session-lifecycle) | ~770 | En cada sesión |
| **Una regla con alcance por ruta** (testing, schema, api) | ~1070-1670 | Solo al editar archivos que coinciden; si no, **cero** |
| **Un skill** (review-full, test-check, deploy-check) | ~540-1490 | Solo cuando se usa su frase de activación |
| **Hooks** (todos) | **Casi cero** | Se ejecutan fuera del contexto de Claude; solo las notas breves que algunos devuelven consumen tokens |
| **Un agent** (por invocación) | Ventana de contexto completa | Solo cuando lo invocas |

**La economía:** los hooks casi no cuestan tokens y las reglas con alcance por ruta no cuestan nada hasta que tocas un archivo que coincide. Con el preset minimal, la carga base recurrente es solo CLAUDE.md (~3400 tokens, aproximadamente el 2-7% de una sesión típica); el preset full mantiene ~6800 tokens en contexto ([por preset](../docs/BENCHMARKS.md#always-loaded-per-preset)). Un solo ciclo de repetición evitado ahorra mucho más que eso. Consulta el [desglose completo y el cálculo del ahorro](../docs/BENCHMARKS.md#token-cost-per-component).

---

## Who Is This For?

**Cualquier desarrollador, cualquier framework, cualquier nivel.** El blueprint configura el comportamiento de Claude Code; no le importa qué lenguaje o framework use tu proyecto.

| Tú eres | Empieza aquí | Tiempo hasta ver valor |
|---------|-----------|---------------|
| **Principiante total** | [Start Here](../GETTING-STARTED.md#new-to-claude-code-start-here) | 1 minuto: solo copia CLAUDE.md |
| **Desarrollador en solitario, proyecto pequeño** | [CLAUDE.md](../CLAUDE.md) + 2 hooks | 5 minutos |
| **Startup pequeña (2-5 devs)** | Lo anterior + reglas compartidas + 2-3 agents | Consulta [Team Setup](../GETTING-STARTED.md#setting-up-for-teams) |
| **Equipo consolidado (5+ devs)** | Blueprint completo, adaptado | Haz un fork, personalízalo y sube la configuración compartida al repositorio |
| **Aprendiendo a programar** | Solo [GETTING-STARTED.md](../GETTING-STARTED.md) | Ignora agents/skills/memory hasta sentirte cómodo |
| **Vienes de otra herramienta** | [CROSS-TOOL-GUIDE.md](../docs/CROSS-TOOL-GUIDE.md) | Los conceptos se trasladan; consulta las secciones *Copilot/Cursor in depth* |

### Your Progression

Crece según lo necesites: empieza con CLAUDE.md (arriba), añade unos pocos hooks y luego agents/skills/rules a medida que madure tu flujo de trabajo. El preset `core` es un buen paso intermedio. El orden exacto está en el [Recommended adoption path](#recommended-adoption-path) más abajo, y [Presets](../docs/PRESETS.md) ofrece configuraciones listas para copiar para cada nivel.

---

## What Makes This Different

Otros repositorios te lanzan decenas de agents. Nosotros te damos **12** y te explicamos por qué existe cada uno.

| Este blueprint | Repositorios de configuración genéricos |
|---------------|---------------------|
| Cada componente tiene una [historia real](../docs/WHY.md) que explica por qué existe | Configuraciones sin contexto |
| [4 reglas de comportamiento](../CLAUDE.md) que evitan errores de programación con IA | Listas de ajustes para copiar |
| [Guía multiherramienta](../docs/CROSS-TOOL-GUIDE.md) para otras 10 herramientas (Copilot, Cursor, Cline, Roo Code, OpenCode y más) | Solo para una herramienta |
| [Apto para principiantes](../GETTING-STARTED.md) con 6 perfiles de adopción | Se presupone experiencia |
| [Hooks con pruebas de humo](../hooks/test-hooks.sh) y más de 1000 comprobaciones automatizadas | Scripts sin probar |
| Seguridad primero: [guía de ubicación de la configuración](../GETTING-STARTED.md#where-config-belongs-project-vs-personal), avisos de privacidad, [degradación controlada](../agents/README.md#agents-are-not-infallible) | Sin guía de seguridad |
| [Independiente del framework](../FAQ.md#what-framework-or-language-does-this-work-with): funciona con cualquier lenguaje y stack | Presupone un lenguaje o framework concreto |

---

## What's Inside

<details>
<summary><strong>12 Agents</strong>: subagents especializados con niveles de modelo (opus/sonnet/haiku)</summary>

&nbsp;

| Agent | Modelo | Rol |
|-------|-------|------|
| project-architect | opus | Diseño de sistemas, decisiones de arquitectura, elección de tecnologías |
| backend-specialist | sonnet | Endpoints de API, servicios, operaciones de base de datos, middleware |
| frontend-specialist | sonnet | Componentes de UI, gestión de estado, formularios, estilos |
| code-reviewer | sonnet | Calidad del código, patrones, buenas prácticas (pensado como solo lectura) |
| security-reviewer | sonnet | OWASP Top 10, fallos de autenticación, ataques de inyección (pensado como solo lectura) |
| db-analyst | sonnet | Análisis de esquemas, optimización de consultas, planificación de migraciones (pensado como solo lectura) |
| devops-engineer | sonnet | Configuración de despliegues, CI/CD, Docker, infraestructura (pensado como solo lectura) |
| qa-tester | sonnet | Pruebas unitarias, de integración y E2E |
| verify-plan | sonnet | Verificación mecánica de planes en 7 puntos (pensado como solo lectura) |
| docs-writer | haiku | README, documentación de API, changelogs, documentos de arquitectura |
| architecture-reviewer | sonnet | Dirección de dependencias, archivos gigantes, código muerto, modularidad (pensado como solo lectura) |
| memory-curator | sonnet | Audita tu directorio de memoria en busca de huérfanos, desfase del índice, enlaces rotos y entradas obsoletas (solo informa) |

«Pensado como solo lectura» significa `permissionMode: plan`, que solo se cumple cuando tu sesión principal se ejecuta en modo default o dontAsk; los agents que definen `memory` aún pueden escribir. Consulta [agents/README.md](../agents/README.md) para ver los modos de permisos, los niveles de coste relativo, los campos del frontmatter y maxTurns. Los alias `opus`, `sonnet` y `haiku` apuntan al modelo más reciente de cada familia en la API de Anthropic, así que los archivos de los agents no necesitan cambios cuando sale un modelo nuevo.

</details>

<details>
<summary><strong>22 Skills</strong>: flujos de trabajo activados con lenguaje natural (cada uno también se ejecuta como comando `/name`)</summary>

&nbsp;

| Categoría | Skills | Activadores |
|----------|--------|----------|
| Calidad de código | review-full, review-diff | "is this secure?", "scan diff", "check for vulnerabilities" |
| Revisión de PR | pr-review | "review this PR", "review PR #N", "post a PR review" |
| Pruebas | test-check, e2e-check | "run the tests", "browser test", "are tests passing?" |
| Despliegue | deploy-check | "deploy", "push to prod", "ready to ship" |
| Planificación | sprint-plan, elicit-requirements, self-audit | "let's build", "new feature", "audit yourself", "did you check everything?" |
| Análisis de impacto | blast-radius | "blast radius", "what does this break?", "who uses this?" |
| Documentos de entrega | delivery-docs | "what project documents are missing?", "write the handover report", "risk log" |
| Sesión | load-session, save-session, session-end, save-diary | Inicio/fin de sesión, "save", "bye", "done" |
| Proyecto | scaffold-project, register-project, status, changelog | "new project", "status", "changelog" |
| Base de datos | db-check | "check the schema", "validate models" |
| Depuración | diagnose-before-finding | "diagnose", "root cause", "is this a bug?", "must fix" |
| Utilidades | tech-radar | "what's new?", "should we upgrade?" |

Consulta [skills/README.md](../skills/README.md) para la personalización y la configuración de variables de marcador.

</details>

<details>
<summary><strong>21 Hooks</strong>: automatización determinista del ciclo de vida (siempre se ejecutan, a diferencia de las reglas de CLAUDE.md, a las que el modelo puede restar prioridad)</summary>

&nbsp;

| Evento | Hook | Propósito |
|-------|------|---------|
| SessionStart | session-start.sh | Inyectar el contexto del espacio de trabajo |
| InstructionsLoaded | instructions-loaded.sh | Registrar qué reglas se cargaron y por qué |
| PreToolUse (Bash, PowerShell) | block-git-push.sh | Bloquear los push a los dominios que indiques (no bloquea ningún servidor real hasta que añadas uno) |
| PreToolUse (Bash, PowerShell) | pre-commit-secret-scan.sh | Bloquear commits que contengan secretos |
| PreToolUse (Write/Edit) | protect-config.sh | Proteger las configuraciones de linter y de build |
| PreToolUse (Write/Edit) | protect-claude-settings.sh | Pedir confirmación para editar claves de seguridad en tu propio settings.json y avisar de reglas allow sin efecto sobre rutas protegidas |
| PreToolUse (Write/Edit/Bash) | agent-write-guard.sh | Mantener a los agents de solo lectura en solo lectura en cualquier modo de permisos |
| PreToolUse (ExitPlanMode) | guard-exit-plan.sh | Denegar la salida del modo plan hasta que el plan incluya su autoauditoría |
| PostToolUse (Write/Edit) | notify-file-changed.sh | Recordatorio de verificación |
| PostToolUse (Write/Edit) | no-dash-check.sh | Avisar de una infracción de estilo en la prosa (ejemplo: rayas largas) |
| PostToolUse (Bash) | post-commit-review.sh | Revisión posterior al commit |
| PostToolUse (Agent/Task) | verify-subagent-findings.sh | Tratar los hallazgos de los subagents como hipótesis por verificar |
| PostToolUse (todas las herramientas) | context-budget.sh | Avisar una vez al 60% y al 85% del presupuesto de contexto, leído de la transcripción |
| PostToolUseFailure (MCP) | mcp-failure-hint.sh | Orientación alternativa cuando falla una herramienta MCP |
| PreCompact | precompact-state.sh | Serializar el estado a disco e indicar al resumen de compactación qué conservar |
| Stop | cost-tracker.sh + session-checkpoint.sh | Métricas + guardado de estado |
| Stop | stop-verify-ran.sh | Hace volver a Claude una vez cuando cambió código y no ejecutó ninguna comprobación después |
| StopFailure (opcional) | limit-resume.sh | Reanuda la sesión por sí sola cuando se restablece el límite de uso de 5 horas |
| SessionEnd | session-checkpoint.sh | Guardado final garantizado |

2 de ellos son scripts de utilidad: `verify-mcp-sync.sh` (verificador de la configuración MCP) y `status-line.sh` (estado de rama/proyecto), ambos desplegados por el preset full. Hay también una herramienta complementaria `check-no-dash-file.py` (un saneador de prosa previo a la publicación para el hook `no-dash-check.sh`). El último archivo de la carpeta es `test-hooks.sh`, el arnés de pruebas local, que se ejecuta con `bash hooks/test-hooks.sh` para verificar todos los hooks. Es el único que no se despliega en `~/.claude/hooks/` y no se cuenta en el total de «21 hooks».

Ejecuta `bash hooks/test-hooks.sh` para comprobar que todos los hooks pasan (más de 1000 comprobaciones automatizadas).

Consulta [hooks/README.md](../hooks/README.md) para ver el ciclo de vida completo, la guía de pruebas y los principios de diseño.

</details>

<details>
<summary><strong>6 Rules</strong>: restricciones de comportamiento con alcance por ruta (se cargan solo al editar archivos que coinciden)</summary>

&nbsp;

| Regla | Se activa en | Propósito |
|------|-------------|---------|
| api-endpoints | `**/server/api/**/*.{js,ts}` | Convenciones de rutas de API |
| database-schema | `**/prisma/**`, `**/drizzle/**`, `**/migrations/**` | Patrones de diseño de esquemas |
| testing | `**/*.test.*`, `**/*.spec.*` | Convenciones para escribir pruebas |
| testing-general | `**/*.test.*`, `**/*.spec.*` | Convenciones de pruebas independientes del framework (complemento de testing) |
| session-lifecycle | Siempre | Comportamientos de inicio y fin de sesión |
| memory-session | `**/memory/**` | Gestión de sesiones del repositorio de memoria |

Consulta [rules/README.md](../rules/README.md) para crear reglas personalizadas.

</details>

**También incluido:**

| Componente | Propósito |
|-----------|---------|
| [**CLAUDE.md**](../CLAUDE.md) | Plantilla de reglas de comportamiento contrastada en proyectos reales |
| [**Plantilla de ajustes**](../examples/settings-template.json) | Configuración completa de hooks y permisos. La lista allow aprueba de antemano intérpretes y herramientas de red, así que revísala |
| [**Sistema de memoria**](../memory/) | Opcional e integrado: Claude recuerda preferencias y contexto de sesión entre ejecuciones (excluido de git por privacidad) |

---

## Philosophy

1. **Hooks para imponer, CLAUDE.md para orientar**: los hooks se ejecutan de forma determinista cada vez. Las instrucciones de CLAUDE.md se siguen la mayoría de las veces, pero no está garantizado; el modelo puede olvidar una regla o restarle prioridad. Si algo DEBE ocurrir, conviértelo en un hook.

2. **Conocimiento acotado al agent, no un lastre global**: los principios de diseño viven en el agent de frontend, no en el contexto de cada sesión. Los patrones de seguridad viven en el security-reviewer, no en CLAUDE.md.

3. **El contexto es moneda**: cada token cargado en el contexto es un token que no está disponible para tu código. Mantén MEMORY.md por debajo de 100 líneas. Extrae el resto a archivos por tema. Usa reglas con alcance por ruta para que las reglas irrelevantes no se carguen.

4. **Los hooks son gratis, el contexto es barato**: los 21 scripts de hooks casi no cuestan tokens (se ejecutan fuera del contexto de Claude y solo consumen las notas breves que algunos devuelven). CLAUDE.md añade ~3400 tokens por sesión, aproximadamente el 2-7% de una sesión típica. El blueprint ahorra más tokens de los que cuesta al evitar ciclos de repetición. Consulta [BENCHMARKS.md](../docs/BENCHMARKS.md#token-cost-per-component).

5. **Contrastado en proyectos reales antes que teórico**: cada regla de este repositorio existe porque algo salió mal sin ella. El «por qué» importa más que el «qué».

---

## Getting Started

El [Quick Start](#quick-start) de arriba es el camino rápido: copia `CLAUDE.md` y en 60 segundos estás en marcha. Para el siguiente paso, elige el documento que te convenga: **¿eres nuevo en Claude Code?** Lee **[GETTING-STARTED.md](../GETTING-STARTED.md)** (conceptos + un recorrido guiado). **¿Solo quieres los comandos de instalación y los presets?** Ve directo a **[SETUP.md](../SETUP.md)** (todas las opciones + una lista de verificación). Para quitarlo más adelante, sigue [Uninstall](../SETUP.md#uninstall).

Después ve incorporando el resto en este orden:

### Recommended adoption path

1. **Empieza con [CLAUDE.md](../CLAUDE.md)**: la plantilla de reglas de comportamiento. El mayor impacto sin ninguna configuración.
2. **Añade 2-3 hooks**: [`protect-config.sh`](../hooks/protect-config.sh) + [`notify-file-changed.sh`](../hooks/notify-file-changed.sh) + [`cost-tracker.sh`](../hooks/cost-tracker.sh). Cópialos a `~/.claude/hooks/` y conéctalos en [`settings.json`](../examples/settings-template.json).
3. **Lee [WHY.md](../docs/WHY.md)** para entender el razonamiento; adapta, no copies a ciegas.
4. **Añade agents** a medida que madure tu flujo de trabajo, empezando por `verify-plan` y `code-reviewer`.
5. **Configura el [sistema de memoria](../memory/)** cuando necesites persistencia entre sesiones, opcional durante `./setup.sh` (responde Y).

---

## Deep Dives

| | | |
|:--|:--|:--|
| **[Architecture](../docs/ARCHITECTURE.md)** | **[Guía de ajustes](../docs/SETTINGS-GUIDE.md)** | **[Historias reales](../docs/WHY.md)** |
| Diseño del sistema, ciclo de vida de los hooks, relaciones entre componentes | Cada variable de entorno, permiso y hook explicado con su justificación | Los incidentes y lecciones detrás de cada componente |
| **[Benchmarks](../docs/BENCHMARKS.md)** | **[Presets](../docs/PRESETS.md)** | **[Guía multiherramienta](../docs/CROSS-TOOL-GUIDE.md)** |
| Ahorro de tokens, impacto en costes, métricas de calidad | Configuraciones listas para copiar para uso individual, equipos y CI/CD | Copilot, Cursor, Cline, Roo Code, OpenCode y más (10 herramientas más) |
| **[FAQ](../FAQ.md)** | **[Primeros pasos](../GETTING-STARTED.md)** | **[Solución de problemas](../TROUBLESHOOTING.md)** |
| Respuestas a las preguntas más frecuentes de la comunidad | De cero a productivo en 30 minutos | Problemas comunes y soluciones |
| **[Guía de instalación](../SETUP.md)** | **[Casos de estudio](../docs/CASE-STUDIES.md)** | **[Roadmap](../docs/ROADMAP.md)** |
| Instalador automático + lista de verificación | Historias de adopción y métricas de antes y después (la primera entrada es la del propio mantenedor; se aceptan aportes de quienes lo adopten) | Dirección del proyecto y próximos pasos |
| **[Autosupervisión](../docs/SELF-MONITORING.md)** | | |
| Patrones opcionales: gitleaks en pre-commit + agent memory-curator | | |

---

## Common Questions

**¿Funciona con mi framework?** Sí. El blueprint es independiente del framework: configura Claude Code, no tu stack. [Más...](../FAQ.md#what-framework-or-language-does-this-work-with)

**¿Es demasiado avanzado para mí?** No. Empieza con un solo archivo (CLAUDE.md). Añade más solo cuando lo necesites. [Más...](../FAQ.md#im-a-juniorintermediate-developer-is-this-for-me)

**¿Qué plan necesito?** Funciona con Pro, Max, Team, Enterprise y API. Los hooks son gratuitos en todos los planes. [Más...](../FAQ.md#which-claude-code-plan-do-i-need-does-this-work-with-pro--max--api)

**¿Te lo envió un colega?** Empieza aquí: [guía rápida para quienes llegan por recomendación](../FAQ.md#a-colleague-sent-me-this-link-what-do-i-do-first).

---

<details>
<summary><strong>Compatibilidad con plugins</strong></summary>

&nbsp;

Este blueprint está diseñado como una **configuración independiente**; no requiere plugins. De hecho, los plugins pueden interferir con una configuración personalizada:

**Problemas conocidos:**
- **Los plugins que modifican CLAUDE.md** pueden sobrescribir tus reglas de comportamiento personalizadas
- **Los plugins que añaden hooks** en los mismos eventos (p. ej., Stop, PreToolUse) se acumulan con los tuyos; esto puede causar lentitud o instrucciones contradictorias
- **Los plugins que inyectan contexto** consumen tokens de tu ventana de contexto y dejan menos espacio para tus agents y tu sistema de memoria
- **Los plugins de servidores MCP** funcionan bien junto a esta configuración: añaden herramientas, no reglas, así que no hay conflicto

**Opcional: los cuatro hooks de protección como plugin.** Si solo quieres las protecciones (block-git-push, pre-commit-secret-scan, protect-config, protect-claude-settings) y no el resto, instálalas desde el marketplace de este mismo repositorio:

```
/plugin marketplace add faizkhairi/claude-code-blueprint
/plugin install blueprint-guards@claude-code-blueprint
```

El plugin incluye solo hooks: ni CLAUDE.md, ni agents, ni skills, ni rules. Elige una sola vía para las protecciones: si `setup.sh` ya las conectó en `~/.claude/settings.json`, activar también el plugin ejecuta cada protección dos veces, y `bash setup.sh --doctor` avisa de ello. La lista de dominios bloqueados de block-git-push contiene solo el marcador `internal.example.com` hasta que definas la tuya con `/plugin configure blueprint-guards@claude-code-blueprint`. Hasta entonces no bloquea ningún push a un servidor real. Detalles: [plugins/blueprint-guards](../plugins/blueprint-guards/README.md).

**Opcional: dos skills probados como plugin.** `diagnose-before-finding` comprueba un hallazgo antes de que Claude lo llame bug. `elicit-requirements` pregunta qué debe hacer una función antes de que Claude la construya.

```
/plugin marketplace add faizkhairi/claude-code-blueprint
/plugin install faizkhairi-claude-code-blueprint@claude-code-blueprint
```

Contiene solo los dos skills en texto plano: sin hooks, scripts ni servidores. Si `setup.sh` ya copió estos skills, no instales el plugin, o Claude Code mostrará cada uno dos veces. Resultados de las pruebas: [plugins/blueprint-skills](../plugins/blueprint-skills/README.md).

**Recomendación:** si adoptas este blueprint, revisa tus plugins instalados y desactiva los que:
1. Sobrescriban CLAUDE.md o los hooks de settings.json
2. Inyecten prompts en SessionStart (entra en conflicto con tu regla session-lifecycle)
3. Añadan permisos amplios que eludan tus restricciones de permisos

Una configuración propia vale más que los plugins genéricos, porque tu configuración codifica el conocimiento de dominio de TU proyecto. Un plugin no puede conocer tu arquitectura, las convenciones de tu equipo ni las restricciones de tu producción.

</details>

---

## Acknowledgments

El patrón del sistema de memoria de este blueprint se inspiró en [Project-AI-MemoryCore](https://github.com/Kiyoraka/Project-AI-MemoryCore) de Kiyoraka, una completa arquitectura de memoria para IA con 11 extensiones de funcionalidad (gestión de proyectos LRU, consolidación de memoria, evocación por eco y más). Si quieres un sistema de memoria más profundo y con más funciones que la versión ligera integrada aquí, echa un vistazo a ese proyecto.

**En qué se diferencian:** este blueprint cubre la *configuración completa de Claude Code* (agents, skills, hooks, rules, settings) e incluye una memoria opcional integrada en `memory/`. Project-AI-MemoryCore profundiza específicamente en la capa de memoria; son complementarios, no competidores.

## Press

¿Vas a escribir sobre el blueprint? En [PRESS.md](../PRESS.md) tienes descripciones, datos e imágenes que puedes reutilizar.

## License

MIT
