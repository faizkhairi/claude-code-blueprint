<div align="center">

# Claude Code 藍圖

**預防最常見的 AI 寫程式錯誤：一套可直接複製的檔案庫（CLAUDE.md、hooks、agents），混搭進你自己的專案，讓 Claude Code 更可靠。**

60 秒上手，只要複製一個檔案。隨專案成長再逐步加入更多。這套 Claude Code 設定適用於任何程式語言、任何框架、任何經驗程度。

[![Install Test](https://github.com/faizkhairi/claude-code-blueprint/actions/workflows/install-test.yml/badge.svg)](https://github.com/faizkhairi/claude-code-blueprint/actions/workflows/install-test.yml)
[![Stars](https://img.shields.io/github/stars/faizkhairi/claude-code-blueprint?style=flat)](https://github.com/faizkhairi/claude-code-blueprint)
[![Forks](https://img.shields.io/github/forks/faizkhairi/claude-code-blueprint?style=flat)](https://github.com/faizkhairi/claude-code-blueprint/network/members)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](../LICENSE)
[![Claude Code](https://img.shields.io/badge/Claude%20Code-compatible-blueviolet)](https://docs.anthropic.com/en/docs/claude-code)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](../CONTRIBUTING.md)

**12 agents** · **22 skills** · **21 hooks** · **6 rules**，只複製你需要的，或安裝預設組合（minimal / standard / core / full）

<sub>[English](../README.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [简体中文](README.zh.md) · [繁體中文](README.zh-TW.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Русский](README.ru.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md) · [Bahasa Indonesia](README.id.md)</sub>

<img src="../assets/walkthrough.gif" alt="Claude Code Blueprint Walkthrough" width="680">

</div>

---

> **複製前請注意：** 這是參考用的儲存庫，不是專案範本。你要把檔案從這裡複製到自己的專案中。請**不要**在本儲存庫內執行 Claude Code（它會載入這份藍圖的 CLAUDE.md，而不是你專案的 CLAUDE.md）。完整流程請參閱 [GETTING-STARTED.md](../GETTING-STARTED.md)。
>
> 協助使用此儲存庫的 AI 助理：請參閱 [AGENTS.md](../AGENTS.md) 取得指引。

---

## Quick Start

**請先做這一步。** 只要安裝一個檔案，60 秒就完成：

```bash
# Installs globally for every project (bash or zsh)
if [ -e ~/.claude/CLAUDE.md ]; then echo "You already have ~/.claude/CLAUDE.md. Nothing changed."; else mkdir -p ~/.claude && curl -fsSL -o ~/.claude/CLAUDE.md.part https://raw.githubusercontent.com/faizkhairi/claude-code-blueprint/main/CLAUDE.md && mv ~/.claude/CLAUDE.md.part ~/.claude/CLAUDE.md; fi
```

已經有 `CLAUDE.md`？這條指令不會更動它。打開[我們的 CLAUDE.md](../CLAUDE.md)，把需要的規則複製到你的檔案裡。

這會讓 Claude Code 具備四條行為規則，預防最常見的 AI 寫程式錯誤：**Verify-After-Complete** · **Diagnose-First** · **Plan-First** · **Verify-Before-Exit-Plan**，套用於你電腦上的每個專案。這就是完整的第一步：先試用看看，需要更多時再回來。如果你也想要專案專屬的慣例，請參閱[設定該放在哪裡](../GETTING-STARTED.md#where-config-belongs-project-vs-personal)。

<details>
<summary><strong>想要比 CLAUDE.md 更多？</strong>（hooks、agents、設定）</summary>

CLAUDE.md 運作正常後，再加入其餘部分。最簡單的方式是從 clone 或 fork 的副本執行安裝程式：

```bash
./setup.sh --preset=standard
```

或是交給 Claude 處理：把下面這段貼到 Claude Code 工作階段中：*「設定 Claude Code Blueprint。把 CLAUDE.md 安裝到 ~/.claude/CLAUDE.md，並在 ~/.claude/ 中設定 hooks 與 settings。每一步都顯示給我看。如果我已經有 CLAUDE.md 或 settings.json，請保留原有內容並在其後新增，不要取代。」*

所有安裝選項（fork / clone / cherry-pick / presets）與驗證清單，請參閱 **[SETUP.md](../SETUP.md)**。
</details>

**剛接觸 Claude Code，或想要有指引的版本？** [**新手指南**](../GETTING-STARTED.md)會一步步帶你完成同樣的事。想知道這適合誰？請參閱下方的[適用對象](#who-is-this-for)。

如果這讓你少了一次重工，[按顆星](https://github.com/faizkhairi/claude-code-blueprint)能幫助其他人找到它。

---

## What It Costs You (Token Budget)

你複製的每個檔案，都是每個工作階段重複發生的上下文成本。下表列出各元件的成本與載入時機，方便你決定要加入什麼。數字皆由實際檔案量測而得（約每 token 4 個字元）：

| 元件 | Token 成本 | 載入時機 |
|-----------|-----------|---------------|
| **CLAUDE.md** | ~3,400 | 每次工作階段開始時 |
| **常駐規則**（session-lifecycle） | ~770 | 每個工作階段 |
| **路徑範圍規則**（testing、schema、api） | ~1,070-1,670 | 僅在編輯相符的檔案時載入，否則**為零** |
| **Skill**（review-full、test-check、deploy-check） | ~540-1,490 | 僅在使用其觸發語時載入 |
| **Hooks**（全部） | **幾乎為零** | 在 Claude 的上下文之外執行，只有部分 hook 回傳的簡短提示會用到 token |
| **Agent**（每次啟動） | 完整的上下文視窗 | 僅在你呼叫時 |

**經濟效益：** hooks 幾乎不耗用 token，路徑範圍規則在你碰到相符檔案之前也不花一毛。使用 minimal 預設時，每次固定的基本成本只有 CLAUDE.md（~3,400 token，約佔典型工作階段的 2-7%）；full 預設在上下文中保留 ~6,800 token（[各預設組合明細](../docs/BENCHMARKS.md#always-loaded-per-preset)）。只要避免一次重做，省下的遠比這多。請參閱[完整明細與節省試算](../docs/BENCHMARKS.md#token-cost-per-component)。

---

## Who Is This For?

**任何開發者、任何框架、任何經驗程度。** 這份藍圖設定的是 Claude Code 的行為，不在乎你的專案使用哪種程式語言或框架。

| 你是 | 從這裡開始 | 見效時間 |
|---------|-----------|---------------|
| **完全新手** | [從這裡開始](../GETTING-STARTED.md#new-to-claude-code-start-here) | 1 分鐘：只要複製 CLAUDE.md |
| **獨立開發者，小專案** | [CLAUDE.md](../CLAUDE.md) + 2 個 hook | 5 分鐘 |
| **小型新創（2-5 位開發者）** | 以上 + 共用規則 + 2-3 個 agents | 請參閱[團隊設定](../GETTING-STARTED.md#setting-up-for-teams) |
| **成熟團隊（5 位以上開發者）** | 完整藍圖，依需求調整 | Fork、客製化、提交共用設定 |
| **學習寫程式中** | 只看 [GETTING-STARTED.md](../GETTING-STARTED.md) | 在熟悉之前先忽略 agents/skills/memory |
| **從其他工具轉過來** | [CROSS-TOOL-GUIDE.md](../docs/CROSS-TOOL-GUIDE.md) | 概念可以沿用；請參閱 *Copilot/Cursor in depth* 各節 |

### Your Progression

依需求循序成長：先從 CLAUDE.md（見上）開始，加入幾個 hooks，等工作流程成熟後再加入 agents/skills/rules。`core` 預設是不錯的中間一步。確切順序請見下方的[建議導入路徑](#recommended-adoption-path)，而[預設組合](../docs/PRESETS.md) 提供各個層級可直接複製的設定。

---

## What Makes This Different

其他儲存庫會丟給你幾十個 agents。我們只給你 **12 個**，並說明每一個為什麼存在。

| 這份藍圖 | 一般設定儲存庫 |
|---------------|---------------------|
| 每個元件都有一則[實戰故事](../docs/WHY.md)說明它為何存在 | 沒有背景脈絡的設定 |
| [4 條行為規則](../CLAUDE.md)預防 AI 寫程式的錯誤 | 一堆要複製的設定清單 |
| 涵蓋另外 10 種工具的[跨工具指南](../docs/CROSS-TOOL-GUIDE.md)（Copilot、Cursor、Cline、Roo Code、OpenCode 等） | 只支援單一工具 |
| [對新手友善](../GETTING-STARTED.md)，提供 6 種導入角色 | 預設你已經是專家 |
| [經過冒煙測試的 hooks](../hooks/test-hooks.sh)，含超過 1,000 項自動化檢查 | 未經測試的腳本 |
| 安全優先：[設定放置指南](../GETTING-STARTED.md#where-config-belongs-project-vs-personal)、隱私警示、[優雅降級](../agents/README.md#agents-are-not-infallible) | 沒有安全指引 |
| [與框架無關](../FAQ.md#what-framework-or-language-does-this-work-with)：適用於任何程式語言與技術堆疊 | 預設特定的程式語言或框架 |

---

## What's Inside

<details>
<summary><strong>12 個 Agents</strong>：具備模型分級（opus/sonnet/haiku）的專職子 agents</summary>

&nbsp;

| Agent | Model | 角色 |
|-------|-------|------|
| project-architect | opus | 系統設計、架構決策、技術選型 |
| backend-specialist | sonnet | API 端點、服務、資料庫操作、中介軟體 |
| frontend-specialist | sonnet | UI 元件、狀態管理、表單、樣式 |
| code-reviewer | sonnet | 程式碼品質、模式、最佳實務（設計上唯讀） |
| security-reviewer | sonnet | OWASP Top 10、驗證缺陷、注入攻擊（設計上唯讀） |
| db-analyst | sonnet | 結構描述分析、查詢最佳化、遷移規劃（設計上唯讀） |
| devops-engineer | sonnet | 部署設定、CI/CD、Docker、基礎設施（設計上唯讀） |
| qa-tester | sonnet | 單元測試、整合測試、E2E 測試 |
| verify-plan | sonnet | 7 點機械式計畫驗證（設計上唯讀） |
| docs-writer | haiku | README、API 文件、變更記錄、架構文件 |
| architecture-reviewer | sonnet | 相依方向、god file、無用程式碼、模組化（設計上唯讀） |
| memory-curator | sonnet | 稽核你的記憶目錄中的孤立檔案、索引漂移、失效連結、過期項目（僅回報） |

「設計上唯讀」指的是 `permissionMode: plan`，只有在你的主要工作階段以 default 或 dontAsk 模式執行時才成立；設定了 `memory` 的 agent 仍然可以寫入。權限模式、相對成本層級、frontmatter 欄位與 maxTurns 請參閱 [agents/README.md](../agents/README.md)。在 Anthropic API 上，`opus`、`sonnet` 與 `haiku` 這幾個別名會解析為各系列最新的模型，所以新模型推出時，agent 檔案不必修改。

</details>

<details>
<summary><strong>22 個 Skills</strong>：以自然語言觸發的工作流程（每個也能當作 `/name` 指令執行）</summary>

&nbsp;

| 類別 | Skills | 觸發方式 |
|----------|--------|----------|
| Code Quality | review-full, review-diff | "is this secure?", "scan diff", "check for vulnerabilities" |
| PR Review | pr-review | "review this PR", "review PR #N", "post a PR review" |
| Testing | test-check, e2e-check | "run the tests", "browser test", "are tests passing?" |
| Deployment | deploy-check | "deploy", "push to prod", "ready to ship" |
| Planning | sprint-plan, elicit-requirements, self-audit | "let's build", "new feature", "audit yourself", "did you check everything?" |
| Impact Analysis | blast-radius | "blast radius", "what does this break?", "who uses this?" |
| Delivery Documents | delivery-docs | "what project documents are missing?", "write the handover report", "risk log" |
| Session | load-session, save-session, session-end, save-diary | 工作階段開始/結束, "save", "bye", "done" |
| Project | scaffold-project, register-project, status, changelog | "new project", "status", "changelog" |
| Database | db-check | "check the schema", "validate models" |
| Debugging | diagnose-before-finding | "diagnose", "root cause", "is this a bug?", "must fix" |
| Utilities | tech-radar | "what's new?", "should we upgrade?" |

客製化與預留位置變數的設定，請參閱 [skills/README.md](../skills/README.md)。

</details>

<details>
<summary><strong>21 個 Hooks</strong>：確定性的生命週期自動化（一定會觸發，不像 CLAUDE.md 的規則可能被模型降低優先順序）</summary>

&nbsp;

| 事件 | Hook | 用途 |
|-------|------|---------|
| SessionStart | session-start.sh | 注入工作區上下文 |
| InstructionsLoaded | instructions-loaded.sh | 記錄載入了哪些規則以及原因 |
| PreToolUse (Bash, PowerShell) | block-git-push.sh | 封鎖推送到你列出的網域（在你新增之前不會封鎖任何真實伺服器） |
| PreToolUse (Bash, PowerShell) | pre-commit-secret-scan.sh | 阻擋含有機密資訊的提交 |
| PreToolUse (Write/Edit) | protect-config.sh | 守護 linter/build 設定檔 |
| PreToolUse (Write/Edit) | protect-claude-settings.sh | 編輯你自己 settings.json 中的安全相關設定時要求確認，並標示針對受保護路徑、實際上不會生效的 allow 規則 |
| PreToolUse (Write/Edit/Bash) | agent-write-guard.sh | 讓唯讀 agent 在任何權限模式下都維持唯讀 |
| PreToolUse (ExitPlanMode) | guard-exit-plan.sh | 在計畫附上自我稽核之前，拒絕離開計畫模式 |
| PostToolUse (Write/Edit) | notify-file-changed.sh | 驗證提醒 |
| PostToolUse (Write/Edit) | no-dash-check.sh | 對行文風格違規發出警告（例如 em-dash） |
| PostToolUse (Bash) | post-commit-review.sh | 提交後審查 |
| PostToolUse (Agent/Task) | verify-subagent-findings.sh | 把 subagent 的發現視為有待驗證的假設 |
| PostToolUse (all tools) | context-budget.sh | 上下文用量達預算的 60% 與 85% 時各警告一次（從 transcript 讀取） |
| PostToolUseFailure (MCP) | mcp-failure-hint.sh | MCP 工具失敗時提供備援指引 |
| PreCompact | precompact-state.sh | 將狀態序列化到磁碟，並告訴壓縮摘要該保留什麼 |
| Stop | cost-tracker.sh + session-checkpoint.sh | 指標 + 狀態儲存 |
| Stop | stop-verify-ran.sh | 改了程式碼卻沒有在之後執行任何檢查時，讓 Claude 回去繼續一次 |
| StopFailure (opt-in) | limit-resume.sh | 5 小時用量上限重置後自動繼續工作階段 |
| SessionEnd | session-checkpoint.sh | 保證最後一次儲存 |

其中 2 個是工具腳本：`verify-mcp-sync.sh`（MCP 設定檢查器）與 `status-line.sh`（分支/專案狀態），兩者都由 full 預設部署。另有一個配套工具 `check-no-dash-file.py`（`no-dash-check.sh` hook 用的發文前文字清理工具）。資料夾中的最後一個檔案是 `test-hooks.sh`，也就是本機測試工具，執行 `bash hooks/test-hooks.sh` 即可驗證所有 hooks。它是唯一不會部署到 `~/.claude/hooks/` 的檔案，也不計入「21 hooks」的總數。

執行 `bash hooks/test-hooks.sh` 即可確認所有 hooks 都通過（超過 1,000 項自動化檢查）。

完整的生命週期、測試指南與設計原則，請參閱 [hooks/README.md](../hooks/README.md)。

</details>

<details>
<summary><strong>6 個 Rules</strong>：路徑範圍的行為限制（僅在編輯相符的檔案時載入）</summary>

&nbsp;

| Rule | 啟用條件 | 用途 |
|------|-------------|---------|
| api-endpoints | `**/server/api/**/*.{js,ts}` | API 路由慣例 |
| database-schema | `**/prisma/**`, `**/drizzle/**`, `**/migrations/**` | 結構描述設計模式 |
| testing | `**/*.test.*`, `**/*.spec.*` | 測試撰寫慣例 |
| testing-general | `**/*.test.*`, `**/*.spec.*` | 與框架無關的測試慣例（testing 的搭配規則） |
| session-lifecycle | 一律啟用 | 工作階段開始/結束時的行為 |
| memory-session | `**/memory/**` | 記憶儲存庫的工作階段管理 |

建立自訂規則的方式，請參閱 [rules/README.md](../rules/README.md)。

</details>

**另外還包含：**

| 元件 | 用途 |
|-----------|---------|
| [**CLAUDE.md**](../CLAUDE.md) | 經過實戰驗證的行為規則範本 |
| [**Settings Template**](../examples/settings-template.json) | 完整的 hook + 權限設定。allow 清單預先核准了直譯器與網路工具，請先檢查 |
| [**Memory System**](../memory/) | 內建、需自行啟用：Claude 會跨次執行記住你的偏好與工作階段上下文（為保護隱私，已被 git 忽略） |

---

## Philosophy

1. **以 hooks 強制執行，以 CLAUDE.md 提供指引**：Hooks 每次都會確定性地觸發。CLAUDE.md 的指示大多數時候會被遵守，但無法保證，模型可能忘記或降低某條規則的優先順序。如果某件事一定要發生，就把它做成 hook。

2. **知識放在 agent 範圍內，而不是全域膨脹**：設計原則放在 frontend agent 裡，而不是塞進每個工作階段的上下文。安全模式放在 security-reviewer 裡，而不是 CLAUDE.md。

3. **上下文就是貨幣**：載入上下文的每個 token，都是無法留給你程式碼的 token。讓 MEMORY.md 維持在 100 行以內，其餘拆到主題檔案。使用路徑範圍規則，讓無關的規則不會被載入。

4. **Hooks 免費，上下文便宜**：21 個 hook 腳本幾乎沒有 token 成本（在 Claude 的上下文之外執行，只有部分 hook 回傳的簡短提示會用到）。CLAUDE.md 每個工作階段增加約 3,400 個 token，大約是典型工作階段的 2-7%。這份藍圖靠著避免重做循環，省下的 token 比花掉的更多。請參閱 [BENCHMARKS.md](../docs/BENCHMARKS.md#token-cost-per-component)。

5. **實戰驗證勝過紙上談兵**：本儲存庫中的每條規則，都是因為少了它就出過問題。「為什麼」比「是什麼」更重要。

---

## Getting Started

上面的 [Quick Start](#quick-start) 是最快的路徑：複製 `CLAUDE.md`，60 秒就能開始。下一步請挑選適合你的文件：**剛接觸 Claude Code？** 請閱讀 **[GETTING-STARTED.md](../GETTING-STARTED.md)**（概念 + 引導式實作）。**只想要安裝指令與預設組合？** 直接前往 **[SETUP.md](../SETUP.md)**（所有選項 + 驗證清單）。日後要移除，請參照 [Uninstall](../SETUP.md#uninstall)。

接著依照這個順序逐步擴充：

### Recommended adoption path

1. **從 [CLAUDE.md](../CLAUDE.md) 開始**：行為規則範本。零設定就有最大的效果。
2. **加入 2-3 個 hooks**：[`protect-config.sh`](../hooks/protect-config.sh) + [`notify-file-changed.sh`](../hooks/notify-file-changed.sh) + [`cost-tracker.sh`](../hooks/cost-tracker.sh)。複製到 `~/.claude/hooks/`，並在 [`settings.json`](../examples/settings-template.json) 中接上。
3. **閱讀 [WHY.md](../docs/WHY.md)**，理解背後的考量；請依自己的情況調整，不要照單全收。
4. **隨著工作流程成熟再加入 agents**，先從 `verify-plan` 與 `code-reviewer` 開始。
5. **需要跨工作階段的持久記憶時，再設定[記憶系統](../memory/)**，在 `./setup.sh` 執行期間自行選擇啟用（回答 Y）。

---

## Deep Dives

| | | |
|:--|:--|:--|
| **[架構](../docs/ARCHITECTURE.md)** | **[設定指南](../docs/SETTINGS-GUIDE.md)** | **[實戰故事](../docs/WHY.md)** |
| 系統設計、hook 生命週期、元件之間的關係 | 每個環境變數、權限與 hook 的說明及理由 | 每個元件背後的事件與教訓 |
| **[效能基準](../docs/BENCHMARKS.md)** | **[預設組合](../docs/PRESETS.md)** | **[跨工具指南](../docs/CROSS-TOOL-GUIDE.md)** |
| Token 節省、成本影響、品質指標 | 適用於個人、團隊與 CI/CD、可直接複製的設定 | Copilot、Cursor、Cline、Roo Code、OpenCode 等（另外 10 種工具） |
| **[FAQ](../FAQ.md)** | **[新手入門](../GETTING-STARTED.md)** | **[疑難排解](../TROUBLESHOOTING.md)** |
| 社群最常見問題的解答 | 30 分鐘從零到上手 | 常見問題與解法 |
| **[安裝指南](../SETUP.md)** | **[案例研究](../docs/CASE-STUDIES.md)** | **[路線圖](../docs/ROADMAP.md)** |
| 自動化安裝程式 + 驗證清單 | 採用者的故事與前後對照指標（第一則是維護者自己的案例，歡迎採用者投稿） | 專案方向與後續規劃 |
| **[自我監控](../docs/SELF-MONITORING.md)** | | |
| 選用模式：gitleaks pre-commit + memory-curator agent | | |

---

## Common Questions

**適用於我的框架嗎？** 適用。這份藍圖與框架無關：它設定的是 Claude Code，而不是你的技術堆疊。[更多...](../FAQ.md#what-framework-or-language-does-this-work-with)

**對我來說太進階了嗎？** 不會。從一個檔案（CLAUDE.md）開始，需要時再加入更多。[更多...](../FAQ.md#im-a-juniorintermediate-developer-is-this-for-me)

**我需要哪個方案？** Pro、Max、Team、Enterprise 與 API 都能用。所有方案的 hooks 都是免費的。[更多...](../FAQ.md#which-claude-code-plan-do-i-need-does-this-work-with-pro--max--api)

**是同事傳給你的嗎？** 從這裡開始：[收到分享連結的快速上手](../FAQ.md#a-colleague-sent-me-this-link-what-do-i-do-first)。

---

<details>
<summary><strong>外掛相容性</strong></summary>

&nbsp;

這份藍圖設計為**獨立的設定組合**，不需要任何外掛。事實上，外掛可能會干擾自訂的設定：

**已知問題：**
- **會修改 CLAUDE.md 的外掛**可能覆寫你自訂的行為規則
- **在相同事件（例如 Stop、PreToolUse）上新增 hooks 的外掛**會與你的 hooks 疊加，可能造成變慢或指示互相衝突
- **注入上下文的外掛**會佔用你上下文視窗的 token，留給 agents 與記憶系統的空間就變少
- **MCP 伺服器外掛**與這套設定搭配得很好：它們新增的是工具，不是規則，所以不會衝突

**選用：把 4 個防護 hook 當作外掛安裝。** 如果你只想要防護（block-git-push、pre-commit-secret-scan、protect-config、protect-claude-settings），而不要其他部分，可以從本儲存庫自己的 marketplace 安裝：

```
/plugin marketplace add faizkhairi/claude-code-blueprint
/plugin install blueprint-guards@claude-code-blueprint
```

這個外掛只包含 hooks：不含 CLAUDE.md、agents、skills 或 rules。防護請只選擇一種安裝方式：如果 `setup.sh` 已經把它們接進 `~/.claude/settings.json`，再啟用外掛會讓每個防護執行兩次，`bash setup.sh --doctor` 會對此發出警告。在你用 `/plugin configure blueprint-guards@claude-code-blueprint` 設定自己的網域之前，block-git-push 的封鎖網域清單裡只有預留位置 `internal.example.com`。在那之前，它不會封鎖任何推送到真實伺服器的操作。詳細說明：[plugins/blueprint-guards](../plugins/blueprint-guards/README.md)。

**選用：以外掛安裝兩個經過測試的 skills。** `diagnose-before-finding` 會在 Claude 認定某個問題是 bug 之前先查證。`elicit-requirements` 會在 Claude 動手開發之前，先問清楚功能需要做到什麼。

```
/plugin marketplace add faizkhairi/claude-code-blueprint
/plugin install faizkhairi-claude-code-blueprint@claude-code-blueprint
```

內容只有這兩個純文字的 skills，沒有 hooks、指令碼或伺服器。如果 `setup.sh` 已經複製過這些 skills，就不要再安裝外掛，否則 Claude Code 會把每個 skill 列出兩次。測試結果：[plugins/blueprint-skills](../plugins/blueprint-skills/README.md)。

**建議：** 如果你採用這份藍圖，請檢查已安裝的外掛，並停用符合以下任一情況的外掛：
1. 覆寫 CLAUDE.md 或 settings.json 的 hooks
2. 在 SessionStart 注入提示（與你的 session-lifecycle 規則衝突）
3. 新增範圍過廣的權限，繞過你設下的權限限制

自訂設定 > 通用外掛，因為你的設定編碼了「你的」專案領域知識。外掛不可能知道你的架構、團隊的慣例，或你的正式環境限制。

</details>

---

## Acknowledgments

這份藍圖中的記憶系統模式，靈感來自 Kiyoraka 的 [Project-AI-MemoryCore](https://github.com/Kiyoraka/Project-AI-MemoryCore)，那是一套完整的 AI 記憶架構，附有 11 個功能擴充（LRU 專案管理、記憶整併、回聲召回等）。如果你想要比這裡精簡的內建版本更深入、功能更豐富的記憶系統，請看看那個專案。

**兩者的差異：** 這份藍圖涵蓋*完整的 Claude Code 設定*（agents、skills、hooks、rules、settings），並在 `memory/` 中內建一套需自行啟用的記憶系統。Project-AI-MemoryCore 則專注深入記憶層；兩者是互補關係，不是競爭關係。

## Press

想撰文介紹這份藍圖？[PRESS.md](../PRESS.md) 提供可直接沿用的介紹文字、基本資料與圖片。

## License

MIT
