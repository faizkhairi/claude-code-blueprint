<div align="center">

# Claude Code 蓝图

**防止最常见的 AI 编码错误：一个可直接复制的文件库（CLAUDE.md、hooks、agents），你可以混入自己的项目，让 Claude Code 更加可靠。**

60 秒复制一个文件。随项目成长复制更多。适用于任何语言、任何框架、任何技能水平。

[![Install Test](https://github.com/faizkhairi/claude-code-blueprint/actions/workflows/install-test.yml/badge.svg)](https://github.com/faizkhairi/claude-code-blueprint/actions/workflows/install-test.yml)
[![Stars](https://img.shields.io/github/stars/faizkhairi/claude-code-blueprint?style=flat)](https://github.com/faizkhairi/claude-code-blueprint)
[![Forks](https://img.shields.io/github/forks/faizkhairi/claude-code-blueprint?style=flat)](https://github.com/faizkhairi/claude-code-blueprint/network/members)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](../LICENSE)
[![Claude Code](https://img.shields.io/badge/Claude%20Code-compatible-blueviolet)](https://docs.anthropic.com/en/docs/claude-code)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](../CONTRIBUTING.md)

**12 agents** · **22 skills** · **21 hooks** · **6 rules**，只复制你需要的，或安装预设（minimal / standard / core / full）

<sub>[English](../README.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [简体中文](README.zh.md) · [繁體中文](README.zh-TW.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Русский](README.ru.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md) · [Bahasa Indonesia](README.id.md)</sub>

<img src="../assets/walkthrough.gif" alt="Claude Code Blueprint Walkthrough" width="680">

</div>

---

> **复制前须知：** 这是一份参考仓库，而非项目模板。你需要把文件从这里复制到你自己的项目中。请**不要**在此仓库内运行 Claude Code，它会读取蓝图自身的 CLAUDE.md，而不是你项目的 CLAUDE.md。完整设置步骤请参见 [GETTING-STARTED.md](../GETTING-STARTED.md)。
>
> 协助使用此仓库的 AI 助手：请参见 [AGENTS.md](../AGENTS.md) 获取指引。

---

## Quick Start

**请先做这一步。** 只需安装一个文件，60 秒即可完成：

```bash
# 为所有项目全局安装 (bash or zsh)
if [ -e ~/.claude/CLAUDE.md ]; then echo "You already have ~/.claude/CLAUDE.md. Nothing changed."; else mkdir -p ~/.claude && curl -fsSL -o ~/.claude/CLAUDE.md.part https://raw.githubusercontent.com/faizkhairi/claude-code-blueprint/main/CLAUDE.md && mv ~/.claude/CLAUDE.md.part ~/.claude/CLAUDE.md; fi
```

已经有 `CLAUDE.md`？这条命令不会改动它。打开[我们的 CLAUDE.md](../CLAUDE.md)，把需要的规则复制到你的文件里。

这会给 Claude Code 添加四条行为规则，防止最常见的 AI 编码错误：**Verify-After-Complete** · **Diagnose-First** · **Plan-First** · **Verify-Before-Exit-Plan**，适用于你机器上的每个项目。这就是完整的第一步：先试用，需要更多时再回来。如果你还想要项目专属的约定，请参见[配置应该放在哪里](../GETTING-STARTED.md#where-config-belongs-project-vs-personal)。

<details>
<summary><strong>需要比 CLAUDE.md 更多？</strong>（hooks、agents、设置）</summary>

CLAUDE.md 生效后，再添加其余部分。最简单的方法是从克隆或 Fork 的副本中运行安装程序：

```bash
./setup.sh --preset=standard
```

或者让 Claude 来设置，粘贴到 Claude Code 会话中：*“设置 Claude Code Blueprint。将 CLAUDE.md 安装到 ~/.claude/CLAUDE.md，在 ~/.claude/ 中配置 hooks 和设置。每一步都展示给我看。如果我已经有 CLAUDE.md 或 settings.json，请保留原有内容并在其后添加，不要替换。”*

所有安装选项（fork / clone / cherry-pick / presets）以及验证清单，请参见 **[SETUP.md](../SETUP.md)**。
</details>

**刚接触 Claude Code，或想要手把手的版本？** [**初学者指南**](../GETTING-STARTED.md)会一步步带你完成同样的事情。想知道这适合谁？请参见下方的[适用对象](#who-is-this-for)。

如果它帮你省去了一次返工，[点个 star](https://github.com/faizkhairi/claude-code-blueprint) 能帮助更多人找到它。

---

## What It Costs You (Token Budget)

你复制的每个文件都是每次会话重复产生的上下文成本。下表列出了各组件的成本及其加载时机，供你决定添加哪些内容。数值均从实际文件测量得出（约每 token 4 个字符）：

| 组件 | Token 成本 | 加载时机 |
|-----------|-----------|--------------|
| **CLAUDE.md** | ~3,400 | 每次会话开始时 |
| **常驻规则**（session-lifecycle） | ~770 | 每次会话 |
| **路径范围规则**（testing、schema、api） | ~1,070-1,670 | 仅当编辑匹配文件时，否则**为零** |
| **Skill**（review-full、test-check、deploy-check） | ~540-1,490 | 仅当使用其触发词时 |
| **Hooks**（全部） | **几乎为零** | 在 Claude 上下文之外运行，只有部分 hook 返回的简短提示会消耗 token |
| **agent**（每次生成） | 完整上下文窗口 | 仅当你调用时 |

**经济性分析：** hooks 几乎不消耗 token，路径范围规则在你修改对应文件之前不产生任何成本。使用 minimal 预设时，循环产生的基础成本只有 CLAUDE.md（~3,400 token，约占典型会话的 2-7%）；full 预设始终在上下文中保留 ~6,800 token（[按预设](../docs/BENCHMARKS.md#always-loaded-per-preset)）。避免一次返工节省的远不止于此。参见[完整的组件成本明细与节省计算](../docs/BENCHMARKS.md#token-cost-per-component)。

---

## Who Is This For?

**任何开发者、任何框架、任何技能水平。** 蓝图配置的是 Claude Code 的行为，不关心你的项目使用什么语言或框架。

| 你的身份 | 从这里开始 | 见效时间 |
|---------|----------|------------|
| **完全新手** | [从这里开始](../GETTING-STARTED.md#new-to-claude-code-start-here) | 1 分钟：只需复制 CLAUDE.md |
| **独立开发者，小项目** | [CLAUDE.md](../CLAUDE.md) + 2 个 hook | 5 分钟 |
| **小初创（2-5 人）** | 上述 + 共享规则 + 2-3 个 agents | 参见 [团队设置](../GETTING-STARTED.md#setting-up-for-teams) |
| **成熟团队（5+ 人）** | 完整蓝图，根据需要改进 | Fork、定制、提交共享配置 |
| **学习编程** | 仅 [GETTING-STARTED.md](../GETTING-STARTED.md) | 在熟悉前忽略 agents/skills/memory |
| **从其他工具迁移** | [CROSS-TOOL-GUIDE.md](../docs/CROSS-TOOL-GUIDE.md) | 概念可转移；参见 *Copilot/Cursor in depth* 部分 |

### Your Progression

按需成长：先从 CLAUDE.md（见上）开始，添加几个 hooks，随着工作流成熟再添加 agents/skills/rules。`core` 预设是一个不错的中间步骤。确切顺序见下方的[推荐采用路径](#recommended-adoption-path)，每一档的即用配置见 [预设](../docs/PRESETS.md)。

---

## What Makes This Different

其他仓库给你 **数十个 agents**。我们给你 **12 个**，并解释每个为什么存在。

| 本蓝图 | 通用配置仓库 |
|------------|------------|
| 每个组件都有[实战故事](../docs/WHY.md)解释为什么存在 | 没有背景的配置 |
| [4 条行为规则](../CLAUDE.md)防止 AI 编码错误 | 要复制的设置列表 |
| [跨工具指南](../docs/CROSS-TOOL-GUIDE.md)覆盖 Copilot、Cursor、Cline、Roo Code、OpenCode 等 10 个工具 | 仅单一工具 |
| [对初学者友好](../GETTING-STARTED.md)，提供 6 个采用角色 | 假设具有专业知识 |
| [经过冒烟测试的 hooks](../hooks/test-hooks.sh)，含超过 1,000 项自动化检查 | 未测试的脚本 |
| 安全优先：[配置放置指南](../GETTING-STARTED.md#where-config-belongs-project-vs-personal)、隐私警告、[优雅降级](../agents/README.md#agents-are-not-infallible) | 无安全指导 |
| [框架无关](../FAQ.md#what-framework-or-language-does-this-work-with)：支持任何语言和技术栈 | 假设使用特定语言/框架 |

---

## What's Inside

<details>
<summary><strong>12 个 Agents</strong>：专用的子 agents，支持模型分级（opus/sonnet/haiku）</summary>

&nbsp;

| Agent | Model | 角色 |
|-------|-------|------|
| project-architect | opus | 系统设计、架构决策、技术选择 |
| backend-specialist | sonnet | API 端点、服务、数据库操作、中间件 |
| frontend-specialist | sonnet | UI 组件、状态管理、表单、样式 |
| code-reviewer | sonnet | 代码质量、模式、最佳实践（按设计只读） |
| security-reviewer | sonnet | OWASP Top 10、认证漏洞、注入攻击（按设计只读） |
| db-analyst | sonnet | Schema 分析、查询优化、迁移规划（按设计只读） |
| devops-engineer | sonnet | 部署配置、CI/CD、Docker、基础设施（按设计只读） |
| qa-tester | sonnet | 单元测试、集成测试、E2E 测试 |
| verify-plan | sonnet | 7 点机械化计划验证（按设计只读） |
| docs-writer | haiku | README、API 文档、更新日志、架构文档 |
| architecture-reviewer | sonnet | 依赖方向、god 文件、死代码、模块化（按设计只读） |
| memory-curator | sonnet | 审计记忆目录中的孤立文件、索引漂移、失效链接、过时条目（仅报告） |

“按设计只读”指 `permissionMode: plan`，仅当你的主会话以 default 或 dontAsk 模式运行时才成立；设置了 `memory` 的 agent 仍可写入。权限模式、相对成本层级、frontmatter 字段和 maxTurns 请参见 [agents/README.md](../agents/README.md)。在 Anthropic API 上，`opus`、`sonnet` 和 `haiku` 别名会解析为各系列最新的模型，因此新模型发布时无需修改 agent 文件。

</details>

<details>
<summary><strong>22 个 Skills</strong>：自然语言触发的工作流（每个也可作为 `/name` 命令运行）</summary>

&nbsp;

| 类别 | Skills | 触发方式 |
|------|--------|---------|
| Code Quality | review-full, review-diff | "is this secure?", "scan diff", "check for vulnerabilities" |
| PR Review | pr-review | "review this PR", "review PR #N", "post a PR review" |
| Testing | test-check, e2e-check | "run the tests", "browser test", "are tests passing?" |
| Deployment | deploy-check | "deploy", "push to prod", "ready to ship" |
| Planning | sprint-plan, elicit-requirements, self-audit | "let's build", "new feature", "audit yourself", "did you check everything?" |
| Impact Analysis | blast-radius | "blast radius", "what does this break?", "who uses this?" |
| Delivery Documents | delivery-docs | "what project documents are missing?", "write the handover report", "risk log" |
| Session | load-session, save-session, session-end, save-diary | 会话开始/结束, "save", "bye", "done" |
| Project | scaffold-project, register-project, status, changelog | "new project", "status", "changelog" |
| Database | db-check | "check the schema", "validate models" |
| Debugging | diagnose-before-finding | "diagnose", "root cause", "is this a bug?", "must fix" |
| Utilities | tech-radar | "what's new?", "should we upgrade?" |

参见 [skills/README.md](../skills/README.md) 了解自定义和占位符变量设置。

</details>

<details>
<summary><strong>21 个 Hooks</strong>：确定性的生命周期自动化（每次都会触发，不像 CLAUDE.md 的规则可能被模型降低优先级）</summary>

&nbsp;

| 事件 | Hook | 目的 |
|-----|------|------|
| SessionStart | session-start.sh | 注入工作区上下文 |
| InstructionsLoaded | instructions-loaded.sh | 记录加载了哪些规则及原因 |
| PreToolUse (Bash, PowerShell) | block-git-push.sh | 拦截推送到你列出的域名（在你添加之前不会拦截任何真实服务器） |
| PreToolUse (Bash, PowerShell) | pre-commit-secret-scan.sh | 阻止包含密钥的提交 |
| PreToolUse (Write/Edit) | protect-config.sh | 守护 linter/build 配置 |
| PreToolUse (Write/Edit) | protect-claude-settings.sh | 编辑你自己 settings.json 中与安全相关的键时要求确认，并标记针对受保护路径、实际上不会生效的 allow 规则 |
| PreToolUse (Write/Edit/Bash) | agent-write-guard.sh | 让只读 agent 在任何权限模式下都保持只读 |
| PreToolUse (ExitPlanMode) | guard-exit-plan.sh | 在计划包含自我审计之前，拒绝退出计划模式 |
| PostToolUse (Write/Edit) | notify-file-changed.sh | 验证提醒 |
| PostToolUse (Write/Edit) | no-dash-check.sh | 对文风违规（例如 em-dash）发出警告 |
| PostToolUse (Bash) | post-commit-review.sh | 提交后审查 |
| PostToolUse (Agent/Task) | verify-subagent-findings.sh | 将 subagent 的发现视为待验证的假设 |
| PostToolUse (all tools) | context-budget.sh | 上下文达到预算的 60% 和 85% 时各警告一次（从 transcript 读取） |
| PostToolUseFailure (MCP) | mcp-failure-hint.sh | MCP 工具失败时给出备用指引 |
| PreCompact | precompact-state.sh | 将状态序列化到磁盘 + 告诉压缩摘要需要保留什么 |
| Stop | cost-tracker.sh + session-checkpoint.sh | 指标 + 状态保存 |
| Stop | stop-verify-ran.sh | 改了代码却没有在之后运行任何检查时，让 Claude 返回继续一次 |
| StopFailure (opt-in) | limit-resume.sh | 5 小时用量上限重置后自动继续会话 |
| SessionEnd | session-checkpoint.sh | 保证最终保存 |

其中 2 个是实用脚本：`verify-mcp-sync.sh`（MCP 配置检查器）和 `status-line.sh`（分支/项目状态）。另有配套工具 `check-no-dash-file.py`（用于 `no-dash-check.sh` 的发布前文本检查）。实用脚本均由 full 预设部署。文件夹中的最后一个文件是 `test-hooks.sh`，作为本地测试工具，通过 `bash hooks/test-hooks.sh` 运行以验证所有 hooks。它是唯一不会部署到 `~/.claude/hooks/` 的文件，也不计入“21 hooks”的总数。

运行 `bash hooks/test-hooks.sh` 验证所有 hooks 通过（超过 1,000 项自动化检查）。

参见 [hooks/README.md](../hooks/README.md) 了解完整的生命周期、测试指南和设计原则。

</details>

<details>
<summary><strong>6 个 Rules</strong>：路径范围的行为约束（仅在编辑匹配的文件时加载）</summary>

&nbsp;

| Rule | 激活条件 | 目的 |
|------|---------|------|
| api-endpoints | `**/server/api/**/*.{js,ts}` | API 路由约定 |
| database-schema | `**/prisma/**`, `**/drizzle/**`, `**/migrations/**` | Schema 设计模式 |
| testing | `**/*.test.*`, `**/*.spec.*` | 测试编写约定 |
| testing-general | `**/*.test.*`, `**/*.spec.*` | 框架无关的测试约定（testing 的补充） |
| session-lifecycle | 始终 | 会话启动/结束行为 |
| memory-session | `**/memory/**` | 记忆仓库会话管理 |

参见 [rules/README.md](../rules/README.md) 了解如何创建自定义规则。

</details>

**还包括：**

| 组件 | 目的 |
|------|------|
| [**CLAUDE.md**](../CLAUDE.md) | 经过实战验证的行为规则模板 |
| [**Settings Template**](../examples/settings-template.json) | 完整的 hook + 权限配置。allow 列表预先批准了解释器和网络工具，请先检查 |
| [**Memory System**](../memory/) | 内置，需主动启用：Claude 会跨运行记住偏好和会话上下文（出于隐私考虑已被 git 忽略） |

---

## Philosophy

1. **Hooks 用于强制执行，CLAUDE.md 用于指导**：Hooks 每次都会确定性地触发。CLAUDE.md 指令在大多数情况下会被遵循，但无法保证，模型可能会遗忘规则或降低其优先级。如果某件事必须发生，就把它做成 hook。

2. **Agent 范围的知识，不是全局臃肿**：设计原则放在 frontend agent，而不是每次会话的上下文。安全模式放在 security-reviewer，而不是 CLAUDE.md。

3. **上下文是货币**：加载到上下文的每个 token 都是无法用于代码的 token。让 MEMORY.md 保持在 100 行以下。提取到专题文件。使用路径范围规则，防止无关规则加载。

4. **Hooks 免费，上下文便宜**：21 个 hook 脚本几乎没有 token 成本（在 Claude 上下文外部运行，只有部分 hook 返回的简短提示会消耗）。CLAUDE.md 每个会话增加约 3,400 个 token，大约是典型会话的 2-7%。蓝图通过防止重做循环节省的 token 超过其成本。参见 [BENCHMARKS.md](../docs/BENCHMARKS.md#token-cost-per-component)。

5. **实战验证优于理论**：本仓库中的每条规则，都是因为缺了它就出过问题才存在的。“为什么”比“是什么”重要得多。

---

## Getting Started

上面的 [Quick Start](#quick-start) 是最快的路径：复制 `CLAUDE.md`，60 秒即可上手。下一步请选择适合你的文档：**刚接触 Claude Code？** 请阅读 **[GETTING-STARTED.md](../GETTING-STARTED.md)**（概念 + 手把手演练）。**只想要安装命令和预设？** 直接前往 **[SETUP.md](../SETUP.md)**（所有选项 + 验证清单）。日后如需移除，请参照 [Uninstall](../SETUP.md#uninstall)。

然后按以下顺序逐步扩展：

### Recommended adoption path

1. **从 [CLAUDE.md](../CLAUDE.md) 开始**：行为规则模板。零设置，效果最大。
2. **添加 2-3 个 hooks**：[`protect-config.sh`](../hooks/protect-config.sh) + [`notify-file-changed.sh`](../hooks/notify-file-changed.sh) + [`cost-tracker.sh`](../hooks/cost-tracker.sh)。复制到 `~/.claude/hooks/` 并在 [`settings.json`](../examples/settings-template.json) 中配置。
3. **阅读 [WHY.md](../docs/WHY.md)**：理解其中的思路，根据自己的情况调整，不要盲目复制。
4. **随着工作流成熟而添加 agents**：从 `verify-plan` 和 `code-reviewer` 开始。
5. **[记忆系统](../memory/) 在 `./setup.sh` 期间为可选项**：回答 Y 以启用跨会话的持久化上下文。

---

## Deep Dives

| | | |
|:--|:--|:--|
| **[架构](../docs/ARCHITECTURE.md)** | **[设置指南](../docs/SETTINGS-GUIDE.md)** | **[实战故事](../docs/WHY.md)** |
| 系统设计、hook 生命周期、组件关系 | 每个环境变量、权限和 hook 的完整说明及理由 | 每个组件背后的事件和教训 |
| **[基准测试](../docs/BENCHMARKS.md)** | **[预设](../docs/PRESETS.md)** | **[跨工具指南](../docs/CROSS-TOOL-GUIDE.md)** |
| Token 节省、成本影响、质量指标 | 为独立开发者、团队和 CI/CD 提供的现成配置 | Copilot、Cursor、Cline、Roo Code、OpenCode 等 10 个工具 |
| **[FAQ](../FAQ.md)** | **[新手入门](../GETTING-STARTED.md)** | **[疑难解答](../TROUBLESHOOTING.md)** |
| 社区常见问题解答 | 30 分钟从零上手 | 常见问题与解决方案 |
| **[安装指南](../SETUP.md)** | **[案例研究](../docs/CASE-STUDIES.md)** | **[路线图](../docs/ROADMAP.md)** |
| 自动安装程序 + 验证清单 | 采用者故事和前后对比指标（首个案例来自维护者本人，欢迎采用者投稿） | 项目方向和后续计划 |
| **[自我监控](../docs/SELF-MONITORING.md)** | | |
| 可选模式：gitleaks pre-commit + memory-curator agent | | |

---

## Common Questions

**支持我的框架吗？** 是的，蓝图框架无关，它配置 Claude Code 的行为，而非你的技术栈。[详情...](../FAQ.md#what-framework-or-language-does-this-work-with)

**对我来说太高级了？** 不是。从一个文件（CLAUDE.md）开始，需要时再添加更多。[详情...](../FAQ.md#im-a-juniorintermediate-developer-is-this-for-me)

**需要哪个套餐？** Pro、Max、Team、Enterprise、API 均可。所有套餐的 hooks 均免费。[详情...](../FAQ.md#which-claude-code-plan-do-i-need-does-this-work-with-pro--max--api)

**同事发给你的？** 从这里开始：[收到同事分享链接后的快速入门](../FAQ.md#a-colleague-sent-me-this-link-what-do-i-do-first)。

---

<details>
<summary><strong>插件兼容性</strong></summary>

&nbsp;

这个蓝图被设计为**独立配置**，不需要插件。事实上，插件可能会干扰自定义设置：

**已知问题：**
- **修改 CLAUDE.md 的插件** 可能会覆盖你的自定义行为规则
- **在相同事件上添加 hooks 的插件**（例如 Stop、PreToolUse）会与你的 hooks 堆叠，这可能导致速度变慢或指令冲突
- **注入上下文的插件** 消耗你上下文窗口的 token，为 agents 和记忆系统留下更少空间
- **MCP 服务器插件** 与此设置配合良好，它们添加工具，不添加规则，所以没有冲突

**可选：以插件形式安装 4 个守卫 hook。** 如果你只需要守卫（block-git-push、pre-commit-secret-scan、protect-config、protect-claude-settings），可以从本仓库自己的插件市场安装：

```
/plugin marketplace add faizkhairi/claude-code-blueprint
/plugin install blueprint-guards@claude-code-blueprint
```

该插件只包含 hooks（不含 CLAUDE.md、agents、skills 或 rules）。守卫只选一种安装方式：如果 `setup.sh` 已经把它们接入 `~/.claude/settings.json`，再启用插件会让每个守卫运行两次，`bash setup.sh --doctor` 会对此发出警告。在你用 `/plugin configure blueprint-guards@claude-code-blueprint` 设置自己的域名之前，block-git-push 的拦截域名列表中只有占位域名 `internal.example.com`。在此之前，它不会拦截任何推送到真实服务器的操作。详情：[plugins/blueprint-guards](../plugins/blueprint-guards/README.md)。

**可选：以插件安装两个经过测试的 skills。** `diagnose-before-finding` 会在 Claude 把某个问题认定为 bug 之前先核实。`elicit-requirements` 会在 Claude 动手开发之前，先问清楚功能需要做到什么。

```
/plugin marketplace add faizkhairi/claude-code-blueprint
/plugin install faizkhairi-claude-code-blueprint@claude-code-blueprint
```

内容只有这两个纯文本的 skills，没有 hooks、脚本或服务器。如果 `setup.sh` 已经复制过这些 skills，就不要再安装插件，否则 Claude Code 会把每个 skill 列出两次。测试结果：[plugins/blueprint-skills](../plugins/blueprint-skills/README.md)。

**建议：** 如果采用此蓝图，审计已安装的插件并禁用符合以下任一情况的插件：
1. 覆盖 CLAUDE.md 或 settings.json hooks
2. 在 SessionStart 上注入提示（与你的 session-lifecycle 规则冲突）
3. 添加绕过你权限限制的广泛权限

自定义设置 > 通用插件，因为你的设置承载着你项目的领域知识。插件无法了解你的架构、团队的约定或生产约束。

</details>

---

## Acknowledgments

本蓝图中的记忆系统模式受到 Kiyoraka 的 [Project-AI-MemoryCore](https://github.com/Kiyoraka/Project-AI-MemoryCore) 启发，是一个包含 11 个功能扩展的综合 AI 记忆架构（LRU 项目管理、记忆整合、回声召回等）。如果你想要比这里包含的精简内置版本更深入、功能更丰富的记忆系统，请查看那个项目。

**它们的区别：** 本蓝图涵盖*完整的 Claude Code 配置*（agents、skills、hooks、规则、设置），并在 `memory/` 中附带内置、需主动启用的记忆系统。Project-AI-MemoryCore 深入记忆层，二者互补，而非竞争。

## Press

想撰文介绍本蓝图？[PRESS.md](../PRESS.md) 提供可直接复用的介绍文字、基本信息和图片。

## License

MIT
