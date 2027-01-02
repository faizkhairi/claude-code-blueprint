<div align="center">

# Claude Code Blueprint

**AI コーディングで最も起こりがちなミスを防ぐ：コピペ可能なファイルのライブラリ（CLAUDE.md、hooks、agents）を自分のプロジェクトに組み込んで、Claude Code をより信頼できるものに。**

60秒で1ファイルをコピー。プロジェクトが成長したらもっとコピー。あらゆる言語、あらゆるフレームワーク、あらゆるスキルレベルで動作します。

[![Install Test](https://github.com/faizkhairi/claude-code-blueprint/actions/workflows/install-test.yml/badge.svg)](https://github.com/faizkhairi/claude-code-blueprint/actions/workflows/install-test.yml)
[![Stars](https://img.shields.io/github/stars/faizkhairi/claude-code-blueprint?style=flat)](https://github.com/faizkhairi/claude-code-blueprint)
[![Forks](https://img.shields.io/github/forks/faizkhairi/claude-code-blueprint?style=flat)](https://github.com/faizkhairi/claude-code-blueprint/network/members)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](../LICENSE)
[![Claude Code](https://img.shields.io/badge/Claude%20Code-compatible-blueviolet)](https://docs.anthropic.com/en/docs/claude-code)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](../CONTRIBUTING.md)

**12 agents** · **22 skills** · **21 hooks** · **6 rules**、必要なものだけコピーするか、プリセット（minimal / standard / core / full）をインストール

<sub>[English](../README.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [简体中文](README.zh.md) · [繁體中文](README.zh-TW.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Русский](README.ru.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md) · [Bahasa Indonesia](README.id.md)</sub>

<img src="../assets/walkthrough.gif" alt="Claude Code Blueprint Walkthrough" width="680">

</div>

---

> **コピーする前に：** これは参照リポジトリであり、プロジェクトテンプレートではありません。ファイルをここから自分のプロジェクトへコピーして使います。**このリポジトリ内で** Claude Code を**実行しないでください**（自分のプロジェクトの CLAUDE.md ではなく、ブループリント自体の CLAUDE.md が読み込まれます）。完全なセットアップ手順は [GETTING-STARTED.md](../GETTING-STARTED.md) を参照してください。
>
> このリポジトリで作業する AI アシスタント向け：オリエンテーションは [AGENTS.md](../AGENTS.md) を参照してください。

---

## Quick Start

**まずはこれだけ。** ファイル1つをインストールすれば、60秒で完了です：

```bash
# すべてのプロジェクトに対してグローバルにインストール (bash or zsh)
if [ -e ~/.claude/CLAUDE.md ]; then echo "You already have ~/.claude/CLAUDE.md. Nothing changed."; else mkdir -p ~/.claude && curl -fsSL -o ~/.claude/CLAUDE.md.part https://raw.githubusercontent.com/faizkhairi/claude-code-blueprint/main/CLAUDE.md && mv ~/.claude/CLAUDE.md.part ~/.claude/CLAUDE.md; fi
```

すでに `CLAUDE.md` がある場合、このコマンドは何も変更しません。[こちらの CLAUDE.md](../CLAUDE.md) を開き、必要なルールを自分のファイルにコピーしてください。

これで Claude Code に4つの行動ルールが加わり、AI コーディングで最も起こりがちなミスを防ぎます：**Verify-After-Complete** · **Diagnose-First** · **Plan-First** · **Verify-Before-Exit-Plan**。マシン上のすべてのプロジェクトに適用されます。最初のステップはこれだけです。試してみて、また戻ってきてください。プロジェクト固有の規約も使いたい場合は、[設定の置き場所](../GETTING-STARTED.md#where-config-belongs-project-vs-personal)を参照してください。

<details>
<summary><strong>CLAUDE.md 以上が必要ですか？</strong>（hooks、agents、設定）</summary>

CLAUDE.md が機能したら、残りを追加しましょう。最も簡単な方法は、クローンまたはフォークしたコピーからインストーラーを実行することです：

```bash
./setup.sh --preset=standard
```

または Claude に設定を任せましょう。Claude Code セッションに貼り付けてください：*「Claude Code Blueprint をセットアップしてください。CLAUDE.md を ~/.claude/CLAUDE.md にインストールし、hooks と設定を ~/.claude/ にセットアップしてください。各ステップを見せてください。すでに CLAUDE.md や settings.json がある場合は、置き換えず、中身を残して追記してください。」*

すべてのセットアップオプション（fork / clone / cherry-pick / presets）と検証チェックリストについては **[SETUP.md](../SETUP.md)** をご覧ください。
</details>

**Claude Code は初めてですか？ ガイド付きで進めたいですか？** **[初心者ガイド](../GETTING-STARTED.md)** が同じ内容をステップごとに案内します。誰のためのものか知りたい方は、下の[対象者](#who-is-this-for)をご覧ください。

やり直しを防ぐのに役立ったら、[スター](https://github.com/faizkhairi/claude-code-blueprint)を付けていただけると、ほかの人がこのリポジトリを見つけやすくなります。

---

## What It Costs You (Token Budget)

コピーするファイルはすべて、セッションごとに繰り返し発生するコンテキストコストになります。各コンポーネントのコストとロードされるタイミングを以下に示しますので、何を追加するか判断の参考にしてください。数値は実際のファイルから計測したものです（1トークンあたり約4文字）：

| コンポーネント | トークンコスト | ロードされるタイミング |
|-----------|-----------|---------------|
| **CLAUDE.md** | ~3,400 | 毎セッション開始時 |
| **常時オンのルール**（session-lifecycle） | ~770 | 毎セッション |
| **パススコープルール**（testing、schema、api） | ~1,070-1,670 | 対象ファイルを編集するときのみ。それ以外は**ゼロ** |
| **Skill**（review-full、test-check、deploy-check） | ~540-1,490 | そのトリガーフレーズが使われたときのみ |
| **Hooks**（すべて） | **ほぼゼロ** | Claude のコンテキスト外で実行され、一部の hook が返す短い通知だけがトークンを使う |
| **agent**（スポーンごと） | フルコンテキストウィンドウ | 呼び出したときのみ |

**経済性：** hooks はトークンをほとんど消費せず、パススコープルールは対象ファイルに触れるまでコストがかかりません。minimal プリセットでは、繰り返し発生するベースラインは CLAUDE.md のみ（~3,400 トークン、典型的なセッションの約 2-7%）です。full プリセットでは ~6,800 トークンが常にコンテキストに残ります（[プリセット別](../docs/BENCHMARKS.md#always-loaded-per-preset)）。やり直しを一度防ぐだけでそれをはるかに上回る節約になります。[コンポーネントごとの詳細な内訳と節約計算](../docs/BENCHMARKS.md#token-cost-per-component)をご覧ください。

---

## Who Is This For?

**あらゆる開発者、あらゆるフレームワーク、あらゆるスキルレベル。** このブループリントは Claude Code の動作を設定するものであり、プロジェクトの言語やフレームワークは問いません。

| あなたは | ここから始める | 価値実現までの時間 |
|---------|-----------|---------------|
| **完全な初心者** | [Start Here](../GETTING-STARTED.md#new-to-claude-code-start-here) | 1分：CLAUDE.md をコピーするだけ |
| **ソロ開発、小規模プロジェクト** | [CLAUDE.md](../CLAUDE.md) + 2 hooks | 5分 |
| **小規模スタートアップ（開発者 2-5 人）** | 上記 + 共有ルール + 2-3 agents | [Team Setup](../GETTING-STARTED.md#setting-up-for-teams) を参照 |
| **成熟したチーム（開発者 5 人以上）** | ブループリント全体を自分たちに合わせて調整 | Fork、カスタマイズ、共有設定をコミット |
| **コーディング学習中** | [GETTING-STARTED.md](../GETTING-STARTED.md) のみ | 慣れるまで agents/skills/memory は無視 |
| **別のツールからの移行** | [CROSS-TOOL-GUIDE.md](../docs/CROSS-TOOL-GUIDE.md) | 概念は転用可能。*Copilot/Cursor in depth* セクションを参照 |

### Your Progression

必要に応じて成長させましょう：まず CLAUDE.md（上記）から始め、いくつかの hook を追加し、ワークフローが成熟したら agents/skills/rules を追加します。`core` プリセットは良い中間ステップです。正確な順序は下の[採用パス](#recommended-adoption-path)を、各段階のすぐにコピー可能な設定は [Presets](../docs/PRESETS.md) を参照してください。

---

## What Makes This Different

他のリポジトリは **何十もの agent** を一方的に押し付けてきます。私たちは **12個** だけを提供し、それぞれが存在する理由を説明します。

| このブループリント | 汎用設定リポジトリ |
|---------------|---------------------|
| すべてのコンポーネントに[実戦の記録](../docs/WHY.md)があり、なぜ存在するのか説明 | コンテキストなしの設定 |
| AI コーディングミスを防ぐ[4つの行動ルール](../CLAUDE.md) | コピーする設定リスト |
| [クロスツールガイド](../docs/CROSS-TOOL-GUIDE.md)：Copilot、Cursor、Cline、Roo Code、OpenCode 他10ツール対応 | 単一ツールのみ |
| [初心者向け](../GETTING-STARTED.md)：6つの採用ペルソナ | 専門知識を前提 |
| [スモークテスト済み hook](../hooks/test-hooks.sh)：1,000件を超える自動チェック | テストなしのスクリプト |
| 安全性優先：[設定配置ガイド](../GETTING-STARTED.md#where-config-belongs-project-vs-personal)、プライバシー警告、[グレースフルデグラデーション](../agents/README.md#agents-are-not-infallible) | 安全性ガイダンスなし |
| [フレームワーク非依存](../FAQ.md#what-framework-or-language-does-this-work-with)：あらゆる言語とスタックで動作 | 特定の言語/フレームワークを前提 |

---

## What's Inside

<details>
<summary><strong>12 Agents</strong>：モデル階層（opus/sonnet/haiku）別の専用 sub-agent</summary>

&nbsp;

| Agent | Model | 役割 |
|-------|-------|------|
| project-architect | opus | システム設計、アーキテクチャ決定、技術選択 |
| backend-specialist | sonnet | API エンドポイント、サービス、データベース操作、ミドルウェア |
| frontend-specialist | sonnet | UI コンポーネント、状態管理、フォーム、スタイリング |
| code-reviewer | sonnet | コード品質、パターン、ベストプラクティス（意図的に読み取り専用） |
| security-reviewer | sonnet | OWASP Top 10、認証の脆弱性、インジェクション攻撃（意図的に読み取り専用） |
| db-analyst | sonnet | スキーマ分析、クエリ最適化、マイグレーション計画（意図的に読み取り専用） |
| devops-engineer | sonnet | デプロイ設定、CI/CD、Docker、インフラ（意図的に読み取り専用） |
| qa-tester | sonnet | ユニットテスト、統合テスト、E2E テスト |
| verify-plan | sonnet | 7点の機械的計画検証（意図的に読み取り専用） |
| docs-writer | haiku | README、API ドキュメント、チェンジログ、アーキテクチャドキュメント |
| architecture-reviewer | sonnet | 依存関係の方向、god ファイル、デッドコード、モジュール性（意図的に読み取り専用） |
| memory-curator | sonnet | メモリディレクトリの孤立ファイル、インデックスのドリフト、リンク切れ、古いエントリを監査（レポートのみ） |

「意図的に読み取り専用」とは `permissionMode: plan` を指し、メインセッションが default または dontAsk モードで動作している場合にのみ有効です。`memory` を設定した agent は書き込みが可能です。パーミッションモード、相対コスト層、frontmatter フィールド、maxTurns については [agents/README.md](../agents/README.md) を参照してください。Anthropic API では `opus`、`sonnet`、`haiku` のエイリアスが各ファミリーの最新モデルに解決されるため、新しいモデルが出ても agent ファイルを編集する必要はありません。

</details>

<details>
<summary><strong>22 Skills</strong>：自然言語トリガーのワークフロー（それぞれ `/name` コマンドとしても実行可能）</summary>

&nbsp;

| カテゴリ | Skill | トリガー |
|----------|--------|----------|
| コード品質 | review-full、review-diff | "これはセキュアですか？"、"scan diff"、"脆弱性をチェック" |
| PR レビュー | pr-review | "この PR をレビュー"、"PR #N をレビュー"、"PR レビューを投稿" |
| テスト | test-check、e2e-check | "テスト実行"、"ブラウザテスト"、"テストパスしてますか？" |
| デプロイ | deploy-check | "デプロイ"、"本番へプッシュ"、"リリース準備完了" |
| 計画 | sprint-plan、elicit-requirements、self-audit | "ビルドしよう"、"新機能"、"自己監査"、"全部確認した？" |
| 影響分析 | blast-radius | "影響範囲"、"これで何が壊れる？"、"誰が使っている？" |
| 納品文書 | delivery-docs | "足りないプロジェクト文書は？"、"引き継ぎ報告書を書いて"、"リスクログ" |
| セッション | load-session、save-session、session-end、save-diary | セッション開始/終了、"保存"、"さようなら"、"完了" |
| プロジェクト | scaffold-project、register-project、status、changelog | "新規プロジェクト"、"ステータス"、"チェンジログ" |
| データベース | db-check | "スキーマをチェック"、"モデル検証" |
| デバッグ | diagnose-before-finding | "診断"、"根本原因"、"これはバグ？"、"必須修正" |
| ユーティリティ | tech-radar | "新機能は？"、"アップグレードすべき？" |

カスタマイズとプレースホルダ変数の設定については [skills/README.md](../skills/README.md) を参照してください。

</details>

<details>
<summary><strong>21 Hooks</strong>：決定論的なライフサイクル自動化（毎回必ず発火します。モデルに優先度を下げられることがある CLAUDE.md のルールとは異なります）</summary>

&nbsp;

| イベント | Hook | 目的 |
|-------|------|---------|
| SessionStart | session-start.sh | ワークスペースコンテキストを注入 |
| InstructionsLoaded | instructions-loaded.sh | どのルールが、なぜロードされたかを記録 |
| PreToolUse (Bash, PowerShell) | block-git-push.sh | 指定したドメインへの push をブロック（追加するまで実際のサーバーは何もブロックしない） |
| PreToolUse (Bash, PowerShell) | pre-commit-secret-scan.sh | シークレットを含むコミットをブロック |
| PreToolUse (Write/Edit) | protect-config.sh | linter/ビルド設定をガード |
| PreToolUse (Write/Edit) | protect-claude-settings.sh | 自分の settings.json の安全に関わるキーを編集するときに確認を求め、保護パスに対して効果のない allow ルールを警告 |
| PreToolUse (Write/Edit/Bash) | agent-write-guard.sh | 読み取り専用 agent を、どのパーミッションモードでも読み取り専用に保つ |
| PreToolUse (ExitPlanMode) | guard-exit-plan.sh | プランに自己監査が含まれるまで、プランモードの終了を拒否 |
| PostToolUse (Write/Edit) | notify-file-changed.sh | 検証リマインダー |
| PostToolUse (Write/Edit) | no-dash-check.sh | 文体違反（例：em-dash）を警告 |
| PostToolUse (Bash) | post-commit-review.sh | コミット後レビュー |
| PostToolUse (Agent/Task) | verify-subagent-findings.sh | sub-agent の発見を、検証すべき仮説として扱う |
| PostToolUse (all tools) | context-budget.sh | コンテキストが予算の 60% と 85% に達したときに、それぞれ一度だけ警告する（transcript から読み取り） |
| PostToolUseFailure (MCP) | mcp-failure-hint.sh | MCP ツールが失敗したときのフォールバックガイダンス |
| PreCompact | precompact-state.sh | 状態をディスクにシリアライズ + 圧縮サマリーに何を残すかを伝える |
| Stop | cost-tracker.sh + session-checkpoint.sh | メトリクス + 状態保存 |
| Stop | stop-verify-ran.sh | コードを変更した後に何も検証していない場合、Claude を一度だけ作業に戻す |
| StopFailure (opt-in) | limit-resume.sh | 5 時間の使用量制限がリセットされた後、セッションを自動で再開する |
| SessionEnd | session-checkpoint.sh | 保証された最終保存 |

そのうち 2 つはユーティリティスクリプトです：`verify-mcp-sync.sh`（MCP 設定チェッカー）と `status-line.sh`（ブランチ/プロジェクトステータス）。ほかにコンパニオンツール `check-no-dash-file.py`（`no-dash-check.sh` 用の投稿前の文章チェック）もあります。ユーティリティは full プリセットでデプロイされます。フォルダ内の最後のファイルは `test-hooks.sh` で、ローカルテストハーネスとして `bash hooks/test-hooks.sh` で実行して、すべての hook を検証します。これは `~/.claude/hooks/` にデプロイされない唯一のファイルであり、「21 hooks」の合計には含まれません。

すべての hook が動作することを確認するには `bash hooks/test-hooks.sh` を実行してください（1,000件を超える自動チェック）。

フルライフサイクル、テストガイド、設計原則の詳細は [hooks/README.md](../hooks/README.md) を参照してください。

</details>

<details>
<summary><strong>6 Rules</strong>：パススコープの動作制約（一致するファイルの編集時のみロード）</summary>

&nbsp;

| Rule | アクティベーション | 目的 |
|------|-------------|---------|
| api-endpoints | `**/server/api/**/*.{js,ts}` | API ルート規約 |
| database-schema | `**/prisma/**`、`**/drizzle/**`、`**/migrations/**` | スキーマ設計パターン |
| testing | `**/*.test.*`、`**/*.spec.*` | テスト作成規約 |
| testing-general | `**/*.test.*`、`**/*.spec.*` | フレームワーク非依存のテスト規約（testing の補完） |
| session-lifecycle | 常に | セッション開始/終了の動作 |
| memory-session | `**/memory/**` | メモリリポジトリのセッション管理 |

カスタムルールの作成方法は [rules/README.md](../rules/README.md) を参照してください。

</details>

**その他含まれるもの：**

| コンポーネント | 目的 |
|-----------|---------|
| [**CLAUDE.md**](../CLAUDE.md) | 本番環境で検証された行動ルールテンプレート |
| [**Settings Template**](../examples/settings-template.json) | hook とパーミッションの完全な設定。allow リストはインタープリタとネットワークツールを事前に許可するので、内容を確認してください |
| [**Memory System**](../memory/) | 組み込みのオプトイン式：Claude が実行をまたいで好みの設定とセッションコンテキストを記憶（プライバシー保護のため git の追跡対象外） |

---

## Philosophy

1. **強制には hook、ガイダンスには CLAUDE.md を使う**：hook は毎回確実に発火します。CLAUDE.md の指示はほとんどの場合従われますが、保証はありません。モデルがルールを忘れたり、優先度を下げることがあります。何かが「必須」なら、hook にしましょう。

2. **グローバルな肥大化を避け、agent 単位でナレッジを持つ**：デザイン原則は frontend agent に置くべきであり、毎セッションのコンテキストに置くべきではありません。セキュリティパターンは security-reviewer に置くべきで、CLAUDE.md に置くべきではありません。

3. **コンテキストは通貨である**：コンテキストに読み込まれるすべてのトークンは、コードに使えないトークンです。MEMORY.md は 100 行以下に保ちましょう。topic ファイルに抽出します。パススコープルールを使って、無関係なルールがロードされないようにします。

4. **hook は無料、コンテキストは安い**：21個の hook スクリプトのトークンコストはほぼゼロです（Claude のコンテキスト外で実行され、一部の hook が返す短い通知だけがトークンを使います）。CLAUDE.md はセッションあたり約 3,400 トークンを追加します。これは通常セッションの約 2-7% です。ブループリントはやり直しサイクルの防止により、コスト以上のトークンを節約します。[BENCHMARKS.md](../docs/BENCHMARKS.md#token-cost-per-component) を参照してください。

5. **理論より実戦経験**：このリポジトリのすべてのルールは、それがなければ何か問題が起きたから存在します。「WHY」が「WHAT」より重要です。

---

## Getting Started

上の [Quick Start](#quick-start) が最短ルートです。`CLAUDE.md` をコピーすれば60秒で始められます。次のステップは、自分に合ったドキュメントを選んでください：**Claude Code が初めてなら** **[GETTING-STARTED.md](../GETTING-STARTED.md)**（コンセプト + ガイド付きウォークスルー）を。**インストールコマンドとプリセットだけ知りたいなら** **[SETUP.md](../SETUP.md)**（すべてのオプション + 検証チェックリスト）へ直接どうぞ。あとで削除する場合は [Uninstall](../SETUP.md#uninstall) に従ってください。

残りは次の順序で段階的に取り入れましょう：

### Recommended adoption path

1. **[CLAUDE.md](../CLAUDE.md) から始める**：行動ルールのテンプレート。セットアップなしで最大の効果。
2. **2-3 個の hook を追加する**：[`protect-config.sh`](../hooks/protect-config.sh) + [`notify-file-changed.sh`](../hooks/notify-file-changed.sh) + [`cost-tracker.sh`](../hooks/cost-tracker.sh)。`~/.claude/hooks/` にコピーして [`settings.json`](../examples/settings-template.json) に接続します。
3. **[WHY.md](../docs/WHY.md) を読む**：理由を理解するためです。盲目的にコピーするのではなく、適応させます。
4. **ワークフロー成熟時に agent を追加する**：`verify-plan` と `code-reviewer` から始めます。
5. **[Memory system](../memory/) は `./setup.sh` 中のオプトイン** です。Y と答えてセッション間で永続的なコンテキストを有効化します。

---

## Deep Dives

| | | |
|:--|:--|:--|
| **[Architecture](../docs/ARCHITECTURE.md)** | **[Settings Guide](../docs/SETTINGS-GUIDE.md)** | **[Battle Stories](../docs/WHY.md)** |
| システム設計、hook ライフサイクル、コンポーネント関係 | すべての環境変数、パーミッション、hook を根拠とともに説明 | すべてのコンポーネントの背景にあるインシデントと教訓 |
| **[Benchmarks](../docs/BENCHMARKS.md)** | **[Presets](../docs/PRESETS.md)** | **[Cross-Tool Guide](../docs/CROSS-TOOL-GUIDE.md)** |
| トークン削減、コスト影響、品質メトリクス | ソロ、チーム、CI/CD 用のそのままコピーできる設定 | Copilot、Cursor、Cline、Roo Code、OpenCode 他10ツール |
| **[FAQ](../FAQ.md)** | **[Getting Started](../GETTING-STARTED.md)** | **[Troubleshooting](../TROUBLESHOOTING.md)** |
| コミュニティからのよくある質問 | ゼロから 30 分で使いこなせるように | 一般的な問題と解決策 |
| **[Setup Guide](../SETUP.md)** | **[Case Studies](../docs/CASE-STUDIES.md)** | **[Roadmap](../docs/ROADMAP.md)** |
| 自動インストーラー + 検証チェックリスト | 採用者のストーリーと before/after メトリクス（最初の事例はメンテナー自身のもの。採用者の投稿を歓迎） | プロジェクトの方向性と今後の予定 |
| **[Self-Monitoring](../docs/SELF-MONITORING.md)** | | |
| オプションのパターン：gitleaks pre-commit + memory-curator agent | | |

---

## Common Questions

**フレームワーク対応？** はい。ブループリントはフレームワーク非依存です。Claude Code の動作を設定するものであり、スタックを問いません。[詳細...](../FAQ.md#what-framework-or-language-does-this-work-with)

**上級者向け？** いいえ。CLAUDE.md 1 ファイルから始めます。必要になったときだけ追加します。[詳細...](../FAQ.md#im-a-juniorintermediate-developer-is-this-for-me)

**どのプランが必要？** Pro、Max、Team、Enterprise、API すべて対応。Hook はすべてのプランで無料。[詳細...](../FAQ.md#which-claude-code-plan-do-i-need-does-this-work-with-pro--max--api)

**同僚から紹介された？** クイックスタートへ：[紹介された方向けガイド](../FAQ.md#a-colleague-sent-me-this-link-what-do-i-do-first)。

---

<details>
<summary><strong>プラグイン互換性</strong></summary>

&nbsp;

このブループリントは**スタンドアロン設定**として設計されています。プラグインは不要です。実際、プラグインはカスタムセットアップに干渉することがあります：

**既知の問題：**
- **CLAUDE.md を修正するプラグイン** はカスタム行動ルールを上書きすることがあります
- **Hook を追加するプラグイン** は同じイベント（Stop、PreToolUse など）で積み重なる可能性があり、動作の低速化や指示の競合を引き起こすことがあります
- **コンテキスト注入プラグイン** はコンテキストウィンドウからトークンを消費し、agents とメモリシステム用の領域が減ります
- **MCP サーバープラグイン** はこのセットアップと問題なく併用できます。ツールを追加するだけで、ルールを追加するわけではないため競合しません

**任意：4 つのガード hook だけをプラグインとして導入することもできます。** ガード（block-git-push、pre-commit-secret-scan、protect-config、protect-claude-settings）だけが必要な場合は、このリポジトリのマーケットプレイスからインストールできます：

```
/plugin marketplace add faizkhairi/claude-code-blueprint
/plugin install blueprint-guards@claude-code-blueprint
```

このプラグインに含まれるのは hook だけです（CLAUDE.md、agents、skills、rules は含みません）。ガードの導入方法は 1 つに絞ってください。`setup.sh` で `~/.claude/settings.json` にすでに設定済みの状態でプラグインも有効にすると、各ガードが 2 回実行され、`bash setup.sh --doctor` が警告します。block-git-push のブロック対象ドメインの一覧は、`/plugin configure blueprint-guards@claude-code-blueprint` で独自のドメインを設定するまで、プレースホルダーのドメイン `internal.example.com` だけです。それまでは、実際のサーバーへの push は一切ブロックされません。詳細：[plugins/blueprint-guards](../plugins/blueprint-guards/README.md)。

**任意: テスト済みの skill 2 つをプラグインで導入。** `diagnose-before-finding` は、Claude がバグと断定する前に指摘を検証します。`elicit-requirements` は、Claude が機能を作る前に、その機能に必要なことを質問します。

```
/plugin marketplace add faizkhairi/claude-code-blueprint
/plugin install faizkhairi-claude-code-blueprint@claude-code-blueprint
```

中身はプレーンテキストの skill 2 つだけで、hook、スクリプト、サーバーは含みません。`setup.sh` でこれらの skill をコピー済みの場合、プラグインは入れないでください。Claude Code の一覧に同じ skill が 2 回表示されます。テスト結果: [plugins/blueprint-skills](../plugins/blueprint-skills/README.md)。

**推奨事項：** このブループリントを導入する場合、インストール済みプラグインを監査して、以下を実行するプラグインを無効にしてください：
1. CLAUDE.md または settings.json hook をオーバーライド
2. SessionStart にプロンプト注入（セッションライフサイクルルールと競合）
3. パーミッション制限をバイパスする広範なパーミッションを追加

カスタムセットアップ > 汎用プラグイン。セットアップにはあなたのプロジェクトのドメイン知識が組み込まれているからです。プラグインはあなたのアーキテクチャ、チームの慣例、本番環境の制約を知ることはできません。

</details>

---

## Acknowledgments

このブループリントのメモリシステムパターンは、Kiyoraka による [Project-AI-MemoryCore](https://github.com/Kiyoraka/Project-AI-MemoryCore) にインスパイアされました。LRU プロジェクト管理、メモリ統合、エコーリコール、その他を含む 11 個の機能拡張を備えた包括的な AI メモリアーキテクチャです。ここに含まれる軽量な組み込み版よりも深く、より機能豊富なメモリシステムが必要なら、そのプロジェクトをチェックしてください。

**違いは何か：** このブループリントは*完全な Claude Code 設定*（agents、skills、hooks、rules、settings）をカバーし、組み込みのオプトイン式メモリを `memory/` に同梱しています。Project-AI-MemoryCore はメモリレイヤーに特化しており、補完関係にあって競合しません。

## Press

ブループリントについて記事を書く方へ：再利用できる説明文、基本情報、画像は [PRESS.md](../PRESS.md) にまとめています。

## License

MIT
