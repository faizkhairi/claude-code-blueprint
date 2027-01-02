<div align="center">

# Claude Code Blueprint

**가장 흔한 AI 코딩 실수를 방지하세요: 복사-붙여넣기 가능한 파일 라이브러리 (CLAUDE.md, hooks, agents)를 자신의 프로젝트에 섞어 넣어 Claude Code를 더 신뢰할 수 있게 만드세요.**

60초 안에 한 파일을 복사하세요. 프로젝트가 커지면 더 복사하세요. 모든 언어, 모든 프레임워크, 모든 스킬 레벨에서 작동합니다.

[![Install Test](https://github.com/faizkhairi/claude-code-blueprint/actions/workflows/install-test.yml/badge.svg)](https://github.com/faizkhairi/claude-code-blueprint/actions/workflows/install-test.yml)
[![Stars](https://img.shields.io/github/stars/faizkhairi/claude-code-blueprint?style=flat)](https://github.com/faizkhairi/claude-code-blueprint)
[![Forks](https://img.shields.io/github/forks/faizkhairi/claude-code-blueprint?style=flat)](https://github.com/faizkhairi/claude-code-blueprint/network/members)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](../LICENSE)
[![Claude Code](https://img.shields.io/badge/Claude%20Code-compatible-blueviolet)](https://docs.anthropic.com/en/docs/claude-code)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](../CONTRIBUTING.md)

**12 agents** · **22 skills** · **21 hooks** · **6 rules**, 필요한 것만 복사하거나 프리셋(minimal / standard / core / full)을 설치하세요

<sub>[English](../README.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [简体中文](README.zh.md) · [繁體中文](README.zh-TW.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Русский](README.ru.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md) · [Bahasa Indonesia](README.id.md)</sub>

<img src="../assets/walkthrough.gif" alt="Claude Code Blueprint Walkthrough" width="680">

</div>

---

> **복사하기 전에:** 이것은 프로젝트 템플릿이 아니라 참조 저장소입니다. 파일을 여기서 자신의 프로젝트로 복사해 사용합니다. **이 저장소 내에서** Claude Code를 **실행하지 마세요.** (내 프로젝트의 CLAUDE.md가 아니라 블루프린트 자체의 CLAUDE.md가 로드됩니다.) 전체 설정 안내는 [GETTING-STARTED.md](../GETTING-STARTED.md)를 참조하세요.
>
> 이 저장소로 작업하는 AI 어시스턴트용: 오리엔테이션은 [AGENTS.md](../AGENTS.md)를 참조하세요.

---

## Quick Start

**먼저 이것부터 하세요.** 파일 하나만 설치하면 60초 안에 끝납니다:

```bash
# 모든 프로젝트에 전역으로 설치 (bash or zsh)
if [ -e ~/.claude/CLAUDE.md ]; then echo "You already have ~/.claude/CLAUDE.md. Nothing changed."; else mkdir -p ~/.claude && curl -fsSL -o ~/.claude/CLAUDE.md.part https://raw.githubusercontent.com/faizkhairi/claude-code-blueprint/main/CLAUDE.md && mv ~/.claude/CLAUDE.md.part ~/.claude/CLAUDE.md; fi
```

이미 `CLAUDE.md`가 있다면 이 명령은 파일을 그대로 둡니다. [저희 CLAUDE.md](../CLAUDE.md)를 열어 원하는 규칙을 직접 복사해 넣으세요.

이렇게 하면 Claude Code에 가장 흔한 AI 코딩 실수를 방지하는 4가지 행동 규칙이 추가됩니다: **Verify-After-Complete** · **Diagnose-First** · **Plan-First** · **Verify-Before-Exit-Plan**. 이 규칙은 내 컴퓨터의 모든 프로젝트에 적용됩니다. 첫 단계는 이것이 전부입니다. 먼저 써 보고, 더 필요하면 다시 오세요. 프로젝트별 규칙도 원한다면 [설정을 둘 위치](../GETTING-STARTED.md#where-config-belongs-project-vs-personal)를 참조하세요.

<details>
<summary><strong>CLAUDE.md 이상을 원하시나요?</strong> (hooks, agents, 설정)</summary>

CLAUDE.md가 작동하면 나머지도 추가하세요. 가장 쉬운 방법은 클론 또는 포크한 복사본에서 설치 프로그램을 실행하는 것입니다:

```bash
./setup.sh --preset=standard
```

또는 Claude에게 맡기세요. Claude Code 세션에 붙여넣으세요: *"Claude Code Blueprint을 설정해 주세요. CLAUDE.md를 ~/.claude/CLAUDE.md에 설치하고, hooks와 설정을 ~/.claude/에 구성해 주세요. 각 단계를 보여주세요. 이미 CLAUDE.md나 settings.json이 있으면 덮어쓰지 말고 기존 내용을 유지한 채 추가해 주세요."*

모든 설치 옵션(fork / clone / cherry-pick / presets)과 검증 체크리스트는 [**SETUP.md**](../SETUP.md)를 참조하세요.
</details>

**Claude Code가 처음이거나 안내를 따라 하고 싶으신가요?** [**초보자 가이드**](../GETTING-STARTED.md)가 같은 내용을 단계별로 안내합니다. 누구를 위한 것인지 궁금하다면 아래 [대상자](#who-is-this-for)를 확인하세요.

재작업을 줄이는 데 도움이 되었다면 [스타](https://github.com/faizkhairi/claude-code-blueprint)를 눌러 주세요. 다른 사람들이 이 저장소를 찾는 데 도움이 됩니다.

---

## What It Costs You (Token Budget)

복사하는 파일은 모두 세션마다 반복적으로 발생하는 컨텍스트 비용이 됩니다. 각 컴포넌트의 비용과 로드되는 시점을 아래에 정리했으니, 무엇을 추가할지 결정하는 데 참고하세요. 수치는 실제 파일에서 측정한 값입니다(1토큰당 약 4자):

| 컴포넌트 | 토큰 비용 | 로드되는 시점 |
|-----------|-----------|--------------|
| **CLAUDE.md** | ~3,400 | 매 세션 시작 시 |
| **상시 활성 규칙**(session-lifecycle) | ~770 | 매 세션 |
| **경로 범위 규칙**(testing, schema, api) | ~1,070-1,670 | 해당 파일을 편집할 때만, 그 외에는 **제로** |
| **Skill**(review-full, test-check, deploy-check) | ~540-1,490 | 트리거 문구가 사용될 때만 |
| **Hooks**(전체) | **거의 제로** | Claude의 컨텍스트 외부에서 실행되며, 일부 hook이 돌려보내는 짧은 알림만 토큰을 사용함 |
| **agent**(생성당) | 전체 컨텍스트 윈도우 | 호출할 때만 |

**경제성:** hooks는 토큰을 거의 소비하지 않고, 경로 범위 규칙은 해당 파일을 건드리기 전까지 비용이 없습니다. minimal 프리셋에서 반복 발생하는 기본 비용은 CLAUDE.md뿐입니다(~3,400 토큰, 일반적인 세션의 약 2-7%). full 프리셋은 ~6,800 토큰을 항상 컨텍스트에 유지합니다([프리셋별](../docs/BENCHMARKS.md#always-loaded-per-preset)). 재작업 한 번을 방지하는 것만으로 그 비용을 훨씬 초과하는 절약이 됩니다. [컴포넌트별 세부 내역 및 절약 계산](../docs/BENCHMARKS.md#token-cost-per-component)을 참조하세요.

---

## Who Is This For?

**모든 개발자, 모든 프레임워크, 모든 스킬 레벨.** 블루프린트는 Claude Code의 동작을 설정하며, 프로젝트의 언어나 프레임워크는 상관하지 않습니다.

| 해당하는 유형 | 여기서 시작 | 가치 실현 시간 |
|--------|-----------|--------------|
| **완전 초보자** | [Start Here](../GETTING-STARTED.md#new-to-claude-code-start-here) | 1분: CLAUDE.md 복사만 하면 됩니다 |
| **솔로 개발자, 소규모 프로젝트** | [CLAUDE.md](../CLAUDE.md) + 2개 hooks | 5분 |
| **소규모 스타트업(2-5명)** | 위 내용 + 공유 규칙 + 2-3개 agents | [Team Setup](../GETTING-STARTED.md#setting-up-for-teams) 보기 |
| **자리 잡은 팀(5명 이상)** | 전체 블루프린트를 팀에 맞게 조정 | 포크, 커스터마이즈, 공유 설정 커밋 |
| **코딩 학습 중** | [GETTING-STARTED.md](../GETTING-STARTED.md)만 | Agents/skills/memory는 편해질 때까지 무시 |
| **다른 도구에서 전환 중** | [CROSS-TOOL-GUIDE.md](../docs/CROSS-TOOL-GUIDE.md) | 개념은 그대로 적용됩니다. *Copilot/Cursor in depth* 섹션 참조 |

### Your Progression

필요에 따라 키워 가세요: CLAUDE.md(위)로 시작해 hooks를 몇 개 추가하고, 워크플로우가 성숙하면 agents/skills/rules를 추가하세요. `core` 프리셋이 좋은 중간 단계입니다. 정확한 순서는 아래 [권장 도입 경로](#recommended-adoption-path)에, 각 단계별로 바로 복사할 수 있는 설정은 [Presets](../docs/PRESETS.md)에 있습니다.

---

## What Makes This Different

다른 저장소는 **수십 개의 agents**를 제공합니다. 우리는 **12개**를 제공하며, 각각이 왜 존재하는지 설명합니다.

| 이 블루프린트 | 범용 설정 저장소 |
|-------------|----------------|
| 모든 컴포넌트에는 왜 존재하는지 설명하는 [실전 경험담](../docs/WHY.md)이 있습니다 | 컨텍스트 없는 설정 |
| AI 코딩 실수를 방지하는 [4개의 행동 규칙](../CLAUDE.md) | 복사할 설정 목록 |
| Copilot, Cursor, Cline, Roo Code, OpenCode 등 10개 도구를 위한 [크로스 툴 가이드](../docs/CROSS-TOOL-GUIDE.md) | 단일 도구만 |
| [초보자 친화적](../GETTING-STARTED.md): 6개의 도입 페르소나 제공 | 전문성 가정 |
| [스모크 테스트를 거친 hooks](../hooks/test-hooks.sh): 1,000개가 넘는 자동 검사 | 테스트되지 않은 스크립트 |
| 안전 우선: [설정 배치 가이드](../GETTING-STARTED.md#where-config-belongs-project-vs-personal), 개인정보 경고, [우아한 성능 저하](../agents/README.md#agents-are-not-infallible) | 안전 지침 없음 |
| [프레임워크 비의존적](../FAQ.md#what-framework-or-language-does-this-work-with): 모든 언어와 스택에서 동작 | 특정 언어/프레임워크를 가정 |

---

## What's Inside

<details>
<summary><strong>12 Agents</strong>: 모델 티어링(opus/sonnet/haiku)을 갖춘 전문화된 sub-agent</summary>

&nbsp;

| Agent | Model | 역할 |
|-------|-------|------|
| project-architect | opus | 시스템 설계, 아키텍처 결정, 기술 선택 |
| backend-specialist | sonnet | API 엔드포인트, 서비스, 데이터베이스 작업, 미들웨어 |
| frontend-specialist | sonnet | UI 컴포넌트, 상태 관리, 폼, 스타일링 |
| code-reviewer | sonnet | 코드 품질, 패턴, 모범 사례 (의도적 읽기 전용) |
| security-reviewer | sonnet | OWASP Top 10, 인증 결함, 주입 공격 (의도적 읽기 전용) |
| db-analyst | sonnet | 스키마 분석, 쿼리 최적화, 마이그레이션 계획 (의도적 읽기 전용) |
| devops-engineer | sonnet | 배포 설정, CI/CD, Docker, 인프라 (의도적 읽기 전용) |
| qa-tester | sonnet | 단위 테스트, 통합 테스트, E2E 테스트 |
| verify-plan | sonnet | 7개 항목 기계적 계획 검증 (의도적 읽기 전용) |
| docs-writer | haiku | README, API 문서, 변경 로그, 아키텍처 문서 |
| architecture-reviewer | sonnet | 의존성 방향, god 파일, 데드 코드, 모듈성 (의도적 읽기 전용) |
| memory-curator | sonnet | 메모리 디렉터리의 고아 파일, 인덱스 드리프트, 깨진 링크, 오래된 항목 감사 (보고 전용) |

"의도적 읽기 전용"은 `permissionMode: plan`을 의미하며, 메인 세션이 default 또는 dontAsk 모드로 실행될 때만 유지됩니다. `memory`를 설정한 agent는 여전히 쓰기가 가능합니다. 권한 모드, 상대 비용 티어, frontmatter 필드, maxTurns는 [agents/README.md](../agents/README.md)를 참조하세요. Anthropic API에서 `opus`, `sonnet`, `haiku` 별칭은 각 계열의 최신 모델로 해석되므로, 새 모델이 출시되어도 agent 파일을 수정할 필요가 없습니다.

</details>

<details>
<summary><strong>22 Skills</strong>: 자연어 트리거 워크플로우(각각 `/name` 명령으로도 실행 가능)</summary>

&nbsp;

| 범주 | Skills | 트리거 |
|-----|--------|--------|
| Code Quality | review-full, review-diff | "이게 안전한가?", "scan diff", "취약점 확인" |
| PR Review | pr-review | "이 PR 리뷰", "PR #N 리뷰", "PR 리뷰 게시" |
| Testing | test-check, e2e-check | "테스트 실행", "브라우저 테스트", "테스트가 통과했나?" |
| Deployment | deploy-check | "배포", "프로덕션에 푸시", "배포 준비 완료" |
| Planning | sprint-plan, elicit-requirements, self-audit | "빌드하자", "새로운 기능", "자체 감사", "전부 확인했어?" |
| Impact Analysis | blast-radius | "영향 범위", "이걸 바꾸면 뭐가 깨지나?", "누가 이걸 쓰나?" |
| Delivery Documents | delivery-docs | "어떤 프로젝트 문서가 빠졌나?", "인수인계 보고서 작성해줘", "리스크 로그" |
| Session | load-session, save-session, session-end, save-diary | 세션 시작/종료, "저장", "안녕", "완료" |
| Project | scaffold-project, register-project, status, changelog | "새 프로젝트", "상태", "변경 로그" |
| Database | db-check | "스키마 확인", "모델 검증" |
| Debugging | diagnose-before-finding | "진단", "근본 원인", "이게 버그인가?", "반드시 수정" |
| Utilities | tech-radar | "새로 나온 게 뭐야?", "업그레이드해야 할까?" |

[skills/README.md](../skills/README.md)에서 커스터마이제이션과 플레이스홀더 변수 설정을 참조하세요.

</details>

<details>
<summary><strong>21 Hooks</strong>: 결정론적 라이프사이클 자동화(항상 발동하며, 모델이 우선순위를 낮출 수 있는 CLAUDE.md 규칙과 다름)</summary>

&nbsp;

| 이벤트 | Hook | 목적 |
|--------|------|------|
| SessionStart | session-start.sh | 작업공간 컨텍스트 주입 |
| InstructionsLoaded | instructions-loaded.sh | 어떤 규칙이 왜 로드되었는지 기록 |
| PreToolUse (Bash, PowerShell) | block-git-push.sh | 지정한 도메인으로의 push 차단 (추가하기 전에는 실제 서버를 차단하지 않음) |
| PreToolUse (Bash, PowerShell) | pre-commit-secret-scan.sh | 시크릿이 포함된 커밋 차단 |
| PreToolUse (Write/Edit) | protect-config.sh | linter/build 설정 가드 |
| PreToolUse (Write/Edit) | protect-claude-settings.sh | 자신의 settings.json에서 안전 관련 키를 편집할 때 확인을 요청하고, 보호된 경로에 대한 효과 없는 allow 규칙을 표시 |
| PreToolUse (Write/Edit/Bash) | agent-write-guard.sh | 읽기 전용 agent를 모든 권한 모드에서 읽기 전용으로 유지 |
| PreToolUse (ExitPlanMode) | guard-exit-plan.sh | 계획에 자체 감사가 포함될 때까지 plan 모드 종료를 거부 |
| PostToolUse (Write/Edit) | notify-file-changed.sh | 검증 알림 |
| PostToolUse (Write/Edit) | no-dash-check.sh | 문체 위반(예: em-dash)을 경고 |
| PostToolUse (Bash) | post-commit-review.sh | 커밋 후 검토 |
| PostToolUse (Agent/Task) | verify-subagent-findings.sh | sub-agent의 발견을 검증해야 할 가설로 취급 |
| PostToolUse (all tools) | context-budget.sh | 컨텍스트가 예산의 60%와 85%에 도달하면 각각 한 번만 경고 (transcript에서 읽음) |
| PostToolUseFailure (MCP) | mcp-failure-hint.sh | MCP 도구가 실패할 때의 대체 안내 |
| PreCompact | precompact-state.sh | 상태를 디스크에 직렬화 + 압축 요약에 무엇을 남길지 알림 |
| Stop | cost-tracker.sh + session-checkpoint.sh | 메트릭 + 상태 저장 |
| Stop | stop-verify-ran.sh | 코드를 변경한 뒤 아무 검사도 실행하지 않았으면 Claude를 한 번 돌려보냄 |
| StopFailure (opt-in) | limit-resume.sh | 5시간 사용량 한도가 초기화되면 세션을 자동으로 이어서 실행 |
| SessionEnd | session-checkpoint.sh | 최종 저장 보장 |

그중 2개는 유틸리티 스크립트입니다: `verify-mcp-sync.sh` (MCP 설정 확인) 및 `status-line.sh` (브랜치/프로젝트 상태). 보조 도구 `check-no-dash-file.py` (`no-dash-check.sh`용 게시 전 문장 검사)도 있습니다. 유틸리티는 full 프리셋으로 배포됩니다. 폴더의 마지막 파일은 `test-hooks.sh`이며, 로컬 테스트 하네스로 `bash hooks/test-hooks.sh`로 실행하여 모든 hooks를 검증합니다. 이 파일만 `~/.claude/hooks/`에 배포되지 않으며, "21 hooks" 총합에도 포함되지 않습니다.

`bash hooks/test-hooks.sh`를 실행하여 모든 hooks가 통과하는지 확인하세요 (1,000개가 넘는 자동 검사).

[hooks/README.md](../hooks/README.md)에서 전체 라이프사이클, 테스트 가이드, 설계 원칙을 참조하세요.

</details>

<details>
<summary><strong>6 Rules</strong>: 경로 범위 행동 제약(일치하는 파일 편집 시에만 로드)</summary>

&nbsp;

| 규칙 | 활성화 | 목적 |
|------|--------|------|
| api-endpoints | `**/server/api/**/*.{js,ts}` | API 라우트 규칙 |
| database-schema | `**/prisma/**`, `**/drizzle/**`, `**/migrations/**` | 스키마 설계 패턴 |
| testing | `**/*.test.*`, `**/*.spec.*` | 테스트 작성 규칙 |
| testing-general | `**/*.test.*`, `**/*.spec.*` | 프레임워크에 구애받지 않는 테스트 규칙 (testing의 보완) |
| session-lifecycle | 항상 | 세션 시작/종료 동작 |
| memory-session | `**/memory/**` | 메모리 저장소 세션 관리 |

[rules/README.md](../rules/README.md)에서 커스텀 규칙 생성을 참조하세요.

</details>

**포함된 추가 항목:**

| 컴포넌트 | 목적 |
|---------|------|
| [**CLAUDE.md**](../CLAUDE.md) | 실전에서 검증된 행동 규칙 템플릿 |
| [**Settings Template**](../examples/settings-template.json) | 완전한 hook + 권한 설정. allow 목록은 인터프리터와 네트워크 도구를 미리 허용하므로 확인하세요 |
| [**Memory System**](../memory/) | 내장 옵트인: Claude가 실행 간에 환경설정과 세션 컨텍스트를 기억 (개인정보 보호를 위해 git에서 제외) |

---

## Philosophy

1. **집행은 hooks, 안내는 CLAUDE.md**: Hooks는 매번 확정적으로 발동합니다. CLAUDE.md 지시는 대부분 따르지만 보장되지는 않습니다. 모델이 규칙을 잊거나 우선순위를 낮출 수 있습니다. 반드시 일어나야 한다면 hook으로 만드세요.

2. **전역적 비대화가 아닌 agent 단위의 지식**: 설계 원칙은 frontend agent에 두고, 모든 세션의 컨텍스트에 두지 않습니다. 보안 패턴은 security-reviewer에 두고, CLAUDE.md에 두지 않습니다.

3. **컨텍스트는 통화다**: 컨텍스트에 로드된 모든 토큰은 코드에 사용할 수 없는 토큰입니다. MEMORY.md는 100줄 미만으로 유지하세요. 주제 파일로 추출하세요. 관련 없는 규칙이 로드되지 않도록 경로 범위 규칙을 사용하세요.

4. **Hooks는 무료, 컨텍스트는 저렴**: 21개 hook 스크립트는 토큰 비용이 거의 없습니다 (Claude 컨텍스트 외부에서 실행되며, 일부가 돌려보내는 짧은 알림만 토큰을 사용). CLAUDE.md는 세션당 약 3,400 토큰을 추가합니다. 일반 세션의 약 2-7%입니다. 블루프린트는 재작업 사이클을 방지해서 비용 이상의 토큰을 절약합니다. [BENCHMARKS.md](../docs/BENCHMARKS.md#token-cost-per-component) 참조.

5. **이론 위의 실전**: 이 저장소의 모든 규칙은 그 규칙이 없어서 문제가 생겼기 때문에 존재합니다. "왜"가 "무엇"보다 중요합니다.

---

## Getting Started

위의 [Quick Start](#quick-start)가 빠른 길입니다. `CLAUDE.md`를 복사하면 60초 안에 시작할 수 있습니다. 다음 단계는 자신에게 맞는 문서를 고르세요: **Claude Code가 처음이라면** **[GETTING-STARTED.md](../GETTING-STARTED.md)**(개념 + 안내형 워크스루)를 읽으세요. **설치 명령과 프리셋만 필요하다면** **[SETUP.md](../SETUP.md)**(모든 옵션 + 검증 체크리스트)로 바로 가세요. 나중에 제거하려면 [Uninstall](../SETUP.md#uninstall)을 따르세요.

나머지는 다음 순서로 차근차근 도입하세요:

### Recommended adoption path

1. **[CLAUDE.md](../CLAUDE.md)부터 시작하세요**: 행동 규칙 템플릿. 설정 없이도 가장 큰 효과를 냅니다.
2. **2-3개 hooks 추가하세요**: [`protect-config.sh`](../hooks/protect-config.sh) + [`notify-file-changed.sh`](../hooks/notify-file-changed.sh) + [`cost-tracker.sh`](../hooks/cost-tracker.sh). `~/.claude/hooks/`에 복사하고 [`settings.json`](../examples/settings-template.json)에 연결하세요.
3. **[WHY.md](../docs/WHY.md)를 읽으세요**: 그 취지를 이해하세요. 무조건 복사하지 말고 상황에 맞게 조정하세요.
4. **워크플로우가 성숙하면 agents를 추가하세요**: `verify-plan`과 `code-reviewer`부터 시작하세요.
5. **[Memory system](../memory/)은 `./setup.sh` 중에 옵트인입니다**: Y로 답하여 세션 간 지속 컨텍스트를 활성화하세요.

---

## Deep Dives

| | | |
|:--|:--|:--|
| **[Architecture](../docs/ARCHITECTURE.md)** | **[Settings Guide](../docs/SETTINGS-GUIDE.md)** | **[Battle Stories](../docs/WHY.md)** |
| 시스템 설계, hook 라이프사이클, 컴포넌트 관계 | 모든 환경 변수, 권한, hook을 근거와 함께 설명 | 모든 컴포넌트 뒤의 사건과 교훈 |
| **[Benchmarks](../docs/BENCHMARKS.md)** | **[Presets](../docs/PRESETS.md)** | **[Cross-Tool Guide](../docs/CROSS-TOOL-GUIDE.md)** |
| 토큰 절감, 비용 영향, 품질 메트릭 | 솔로, 팀, CI/CD 환경을 위한 바로 복사해 쓸 수 있는 설정 | Copilot, Cursor, Cline, Roo Code, OpenCode 등 10개 도구 |
| **[FAQ](../FAQ.md)** | **[Getting Started](../GETTING-STARTED.md)** | **[Troubleshooting](../TROUBLESHOOTING.md)** |
| 커뮤니티에서 자주 묻는 질문 | 처음부터 30분 만에 생산적으로 | 일반적인 문제와 해결책 |
| **[Setup Guide](../SETUP.md)** | **[Case Studies](../docs/CASE-STUDIES.md)** | **[Roadmap](../docs/ROADMAP.md)** |
| 자동 설치 프로그램 + 검증 체크리스트 | 도입자 스토리와 before/after 메트릭 (첫 사례는 메인테이너 본인의 것, 도입자 사례 제출 환영) | 프로젝트 방향과 향후 계획 |
| **[Self-Monitoring](../docs/SELF-MONITORING.md)** | | |
| 선택적 패턴: gitleaks pre-commit + memory-curator agent | | |

---

## Common Questions

**내 프레임워크에서 동작하나요?** 네. 블루프린트는 프레임워크 비의존적입니다. Claude Code를 설정하며, 스택은 상관없습니다. [더 보기...](../FAQ.md#what-framework-or-language-does-this-work-with)

**너무 어렵지 않나요?** 아니요. 하나의 파일(CLAUDE.md)부터 시작하세요. 필요할 때만 더 추가하세요. [더 보기...](../FAQ.md#im-a-juniorintermediate-developer-is-this-for-me)

**어떤 플랜이 필요한가요?** Pro, Max, Team, Enterprise, API 모두 지원합니다. Hooks는 모든 플랜에서 무료입니다. [더 보기...](../FAQ.md#which-claude-code-plan-do-i-need-does-this-work-with-pro--max--api)

**동료에게 링크를 받으셨나요?** 여기서 시작하세요: [링크를 받은 분을 위한 퀵스타트](../FAQ.md#a-colleague-sent-me-this-link-what-do-i-do-first).

---

<details>
<summary><strong>플러그인 호환성</strong></summary>

&nbsp;

이 블루프린트는 **독립형 설정**으로 설계되었습니다. 플러그인은 필요 없습니다. 실제로 플러그인은 커스텀 설정에 간섭할 수 있습니다:

**알려진 문제점:**
- **CLAUDE.md를 수정하는 플러그인**은 커스텀 행동 규칙을 덮어쓸 수 있습니다
- **hooks를 추가하는 플러그인**(예: Stop, PreToolUse와 같은 이벤트)은 기존 hooks와 함께 쌓여, 속도 저하나 서로 충돌하는 지시를 일으킬 수 있습니다
- **컨텍스트를 주입하는 플러그인**은 컨텍스트 창에서 토큰을 소비하고, agents와 메모리 시스템을 위한 공간을 줄입니다
- **MCP 서버 플러그인**은 이 설정과 잘 작동합니다. 규칙이 아닌 도구를 추가하므로 충돌이 없습니다

**선택 사항: 4개의 가드 hook을 플러그인으로 설치하기.** 가드(block-git-push, pre-commit-secret-scan, protect-config, protect-claude-settings)만 필요하다면 이 저장소의 마켓플레이스에서 설치할 수 있습니다:

```
/plugin marketplace add faizkhairi/claude-code-blueprint
/plugin install blueprint-guards@claude-code-blueprint
```

이 플러그인에는 hook만 들어 있습니다(CLAUDE.md, agents, skills, rules는 없음). 가드는 한 가지 방법으로만 설치하세요. `setup.sh`가 이미 `~/.claude/settings.json`에 연결해 둔 상태에서 플러그인까지 활성화하면 각 가드가 두 번 실행되며, `bash setup.sh --doctor`가 경고합니다. block-git-push의 차단 도메인 목록에는 `/plugin configure blueprint-guards@claude-code-blueprint`로 직접 도메인을 설정하기 전까지 자리표시자 도메인 `internal.example.com`만 들어 있습니다. 그전까지는 실제 서버로의 push를 전혀 차단하지 않습니다. 자세한 내용: [plugins/blueprint-guards](../plugins/blueprint-guards/README.md).

**선택 사항: 테스트를 거친 skill 두 개를 플러그인으로 설치.** `diagnose-before-finding`은 Claude가 버그라고 단정하기 전에 지적 사항을 확인합니다. `elicit-requirements`는 Claude가 기능을 만들기 전에 그 기능이 무엇을 해야 하는지 묻습니다.

```
/plugin marketplace add faizkhairi/claude-code-blueprint
/plugin install faizkhairi-claude-code-blueprint@claude-code-blueprint
```

일반 텍스트로 된 skill 두 개만 들어 있으며 hook, 스크립트, 서버는 없습니다. `setup.sh`로 이 skill들을 이미 복사했다면 플러그인은 설치하지 마세요. Claude Code 목록에 각각 두 번씩 표시됩니다. 테스트 결과: [plugins/blueprint-skills](../plugins/blueprint-skills/README.md).

**권장사항:** 이 블루프린트를 도입하면 설치된 플러그인을 감사하고 다음 중 하나에 해당하는 플러그인을 비활성화하세요:
1. CLAUDE.md나 settings.json hooks를 덮어씁니다
2. SessionStart에 프롬프트를 주입합니다(session-lifecycle 규칙과 충돌)
3. 권한 제약을 우회하는 광범위한 권한을 추가합니다

커스텀 설정 > 범용 플러그인. 설정에는 *내 프로젝트의* 도메인 지식이 담겨 있기 때문입니다. 플러그인은 아키텍처, 팀 규칙, 프로덕션 제약을 알 수 없습니다.

</details>

---

## Acknowledgments

이 블루프린트의 메모리 시스템 패턴은 Kiyoraka의 [Project-AI-MemoryCore](https://github.com/Kiyoraka/Project-AI-MemoryCore)에서 영감을 받았습니다. LRU 프로젝트 관리, 메모리 통합, 에코 회상 등 11개 기능 확장이 있는 포괄적인 AI 메모리 아키텍처입니다. 여기 포함된 가벼운 내장 버전보다 더 깊고 기능 풍부한 메모리 시스템을 원하면 그 프로젝트를 확인하세요.

**어떻게 다른가요:** 이 블루프린트는 *전체 Claude Code 설정*(agents, skills, hooks, rules, settings)을 다루며, `memory/`에 내장 옵트인 메모리를 함께 제공합니다. Project-AI-MemoryCore는 메모리 계층에 깊이 들어가며, 경쟁하지 않고 보완합니다.

## Press

블루프린트에 대해 글을 쓰시나요? 그대로 가져다 쓸 수 있는 소개 문구, 기본 정보, 이미지를 [PRESS.md](../PRESS.md)에 모아 두었습니다.

## License

MIT
