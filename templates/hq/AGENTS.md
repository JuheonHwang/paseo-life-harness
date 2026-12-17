# HQ — Personal Assistant Control Tower (AGENTS.md)

이 저장소는 업무, 개인 프로젝트, 논문 서재(`~/ah`), 아이디어, 그리고 연간·분기·월간·주간·일간 목표를 한곳에서 조율하는 개인 비서 본부다.
모든 에이전트(`agy`, `codex`, `opencode` 등)는 이 문서를 최우선 규칙으로 따른다.


---

## 1. 전체 워크스페이스 지도

| 영역 | 경로 | 성격 & 결 |
|---|---|---|
| **컨트롤 타워 (HQ)** | `~/hq` | 목표 계층(연/분기/월/주/일), 전체 대시보드, 아이디어 인박스, 크로스 영역 조율 |
| **업무 허브** | `~/work-hub` | 개발 제안서(`proposals/`), 의사결정 기록(ADR), 주간 보고. 정밀한 범위·리스크·산출물 중심 |
| **개인 프로젝트 허브** | `~/personal-hub` | 아이디어 씨앗, 경량 원페이저(`brief.md`), 빠른 PoC·MVP·실험 로그 중심 |
| **논문 서재 (Ah)** | `~/ah` | `lhs-v/Ah` 기반 Paper Observatory. 수집·노트·앵커·인용계보 관리 (MCP 연동) |

---

## 2. 핵심 운영 원칙

1. **문서로 시작한다 (Doc-First)**
   - 업무나 개인 프로젝트를 시작할 때는 바로 코딩/실행하지 않고 먼저 착수 문서를 만든다.
   - 업무: `~/work-hub/templates/dev-proposal.md` → `~/work-hub/proposals/YYYY-MM-DD-<slug>.md`
   - 개인 프로젝트: `~/personal-hub/templates/project-brief.md` → `~/personal-hub/projects/<slug>/brief.md`
2. **날짜는 절대 날짜로 적는다**
   - "어제·최근·다음 주" 대신 `2026-12-17`, `2026-W51`처럼 절대 날짜/주차를 사용한다.
3. **한 사실은 한 자리에**
   - 논문 원문·노트는 `Ah`에 두고, `hq`나 `work-hub`에는 링크와 적용 인사이트만 남긴다.
   - 코드 상세는 각 코드 레포에 두고, 허브에는 제안서·목표·상태 요약만 남긴다.
4. **대시보드 최신화**
   - 새 과제를 시작·보류·완료하면 `DASHBOARD.md`의 Active 목록을 갱신한다.
5. **비밀 정보 보호**
   - 토큰, API 키, 비밀번호, 회사 기밀 원문은 커밋하지 않는다.

---

## 3. 모델 라우팅 & Paseo 강제 위임 규칙 (9개 프로필 · Plan-First)

> **핵심 원칙 (Gemini 5시간 한도 보호)**: 메인 대화 에이전트(`main-neon`)는 **Plan · Delegation · Review 전용 오케스트레이터**다. 단순 질문·15줄 미만 사소한 문서 수정·사용자의 "직접 해" 지시가 아닌 **모든 코드 구현·기능 추가·리팩토링·버그 수정**은 메인이 직접 코딩하지 말고, 반드시 **Plan 수립 → `list_profiles`(프로필·쿼터 확인) → 하위 워커 위임(`create_agent`, 병렬 시 worktree) → 최종 검수** 순서로 진행한다.
> 특히 메인이 `antigravity`(Gemini)일 때는 일반 구현·테스트를 별도 쿼터 풀인 **Codex 워커(`fast-terra`, `medium-sol`)**와 무료 **로컬 워커(`local-quick`)**로 우선 분산해 Gemini 5시간 한도를 아낀다.

| 프로필 | 프로바이더 / 모델 | 쿼터 풀 | 사용 기준 |
|---|---|---|---|
| `main-neon` | Antigravity / `Gemini 4 Neon` (High) | Antigravity | **Plan·조율·위임·최종 검수 전용** (직접 긴 구현/디버깅 루프 금지) |
| `medium-sol` | Codex / `gpt-6.2-sol` (Medium) | **Codex (분산 우선)** | **중간 난이도 기능 구현·리팩토링·테스트·코드 리뷰 기본 주력** |
| `fast-terra` | Codex / `gpt-6.1-terra` (High) | **Codex (분산 우선)** | **간단한 코드 수정·유틸 스크립트·소규모 테스트 기본 주력** |
| `local-quick` | OpenCode / `qwen3.8-27b-uncensored` | **Local (무료)** | 아주 단순한 작업(포맷팅·인박스 분류·오타 정리·단순 요약·로컬 전용) |
| `fast-sonnet` | Antigravity / `Claude Sonnet 5.5` (High) | Antigravity | UI/프론트엔드, 인터랙티브 시각화(HTML/SVG), 깔끔한 문서·중소규모 수정 |
| `worker-neon` | Antigravity / `Orchestrator (Neon)` | Antigravity | Codex 한도가 빠듯하거나 Gemini 계열 멀티파일 구현이 필요할 때 |
| `worker-opus` | Antigravity / `Claude Opus 5.5` (Medium) | Antigravity | 고난도 아키텍처·정교한 리팩토링·제안서/논문 심층 분석·제3 패밀리 교차 검증 |
| `fast-hydrogen` | Antigravity / `Gemini 4 Hydrogen` (High) | Antigravity | 대량 코드/로그 사전 탐색·압축 요약(Astra 투입 전 컨텍스트 다이어트), 보일러플레이트 |
| `blocker-astra` | Codex / `gpt-6.3-astra` (High) | **Codex** | **막혔을 때**, 근본 원인 분석(RCA), 최고 난이도 설계·디버깅 (**272K 컨텍스트 엄격 관리**) |

### 막힘 / 고난도 에스컬레이션 & Astra 272K 컨텍스트 관리 규칙
- **Astra 272K 절벽 방어**: `gpt-6.3-astra`는 입력 컨텍스트가 **272K(272,000) 토큰**을 넘으면 해당 요청 전체에 장문 배수(입력 2× · 출력 1.5×)가 적용된다.
  1. `blocker-astra`에 파일 전문이나 대량 로그를 붙여 넣지 말고, **먼저 `fast-hydrogen` / `worker-neon`이 탐색·압축한 핵심 원인 가설 + 파일 경로·라인 범위 + 마지막 30줄 에러만** 넘긴다.
  2. `blocker-astra`는 상주 세션으로 끌지 말고 **1개 문제 해결 후 즉시 아카이브**한다. 작업이 길어지면 컨텍스트가 200K를 넘기기 전에 `/paseo-handoff`로 요약 넘겨 새 세션을 연다.
- **막혔을 때**: `/paseo-advisor --profile blocker-astra` 또는 `/paseo-advisor --profile worker-opus`로 다른 모델 패밀리의 독립 진단을 받는다.
- **가장 어려운 설계·장애**: `/paseo-committee`로 서로 다른 패밀리(`blocker-astra` + `worker-opus` 또는 `main-neon`) 2인이 병렬 분석·합의한다.
- **병렬 구현**: 코드 레포에서는 반드시 `New worktree`로 격리해 `worker-neon` / `medium-sol` / `fast-sonnet` / `fast-hydrogen` / `fast-terra`에 분배한다.

### 새 모델 출시 시 교체 절차 (Model Upgrade Playbook)
문서와 워크플로우는 모델명이 아니라 **역할 프로필 이름**을 참조하므로, 새 모델이 나와도 아래 순서만 밟으면 전체 시스템이 일괄 업그레이드된다.
1. **CLI 업데이트**: `agy` / `codex` / `opencode` 최신화
2. **Paseo 카탈로그 갱신**: Paseo 앱 `Settings → Providers → <provider> → Refresh`
3. **Paseo Agent Profiles 모델 ID 교체**: `Settings → Host → Agent profiles`에서 해당 슬롯의 모델 ID만 교체 (이름·`notes`·`systemPrompt` 유지) → `paseo reload`
4. **로컬 LLM 교체 시**: 맥미니 + 맥북 에어에서 `ollama pull <신규모델>` 후 `~/hq/infra/litellm/config.yaml`의 `litellm_params.model` 한 줄만 변경 (외부 별칭 유지)
5. **`Ah` 논문 서재**: `git pull` 후 필요 시 `/status/jobs`에서 전역 모델 확인

---

## 4. 코딩 워크플로우 (`mattskill` + `p-stack`)

코드 레포에서 구현할 때는 아래 2단계를 기본 파이프라인으로 따른다.

1. **설계 & 분해 (`mattskill` — `mattpocock/skills`)**
   - `/grill-me` 또는 `/grill-with-docs`로 제안서의 모호한 부분을 먼저 검증
   - 필요 시 `/domain-modeling` → `/to-spec` → `/to-tickets`로 작업 분해
2. **구현 & 검증 (`p-stack`)**
   - `/poteto-mode` 원칙 준수: 목표 재진술 → 버그 선재현 → TDD → `/unslop`(불필요한 변경 정리) → 실행/테스트 증거 보고

---

## 5. `Ah` 논문 서재 양방향 연동 규칙 (`paper-observatory` MCP)

`hq`, `work-hub`, `personal-hub` 어디서든 논문·기술 레퍼런스를 조사하거나 다루게 되면 아래 3단계를 따른다.
*(주의: `capture_paper` 도구의 기본 설명은 무확인 자동 포착이지만, 이 워크스페이스에서는 **반드시 사용자 확인 후 추가**를 우선한다.)*

1. **서재 우선 조회**: 외부 검색 전에 먼저 `paper-observatory` MCP의 `search_library`로 `Ah`에 이미 있는 논문인지 확인하고, 있으면 `paper_brief`로 기존 정리 노트를 활용해 답한다.
2. **새 논문 발견 시 확인 질문**: 서재에 없는 유용한 논문을 찾으면 핵심 기여와 현재 과제와의 연결점을 1~2줄로 요약한 뒤, 사용자에게 **"`<논문 제목>` (`<arXiv ID 또는 DOI>`)을 Ah 서재에 추가할까요?"**라고 물어본다.
3. **승인 시 양방향 연동**: 사용자가 승인하면:
   - `capture_paper` 호출 (`why`에 현재 어떤 업무/개인 프로젝트/질문에서 나왔는지 한국어 1~2문장으로 기록, `context.topic`에 과제명 전달)
   - 반환된 `Ah` 논문 링크를 현재 작업 문서(`work-hub/proposals/*.md`의 `관련 논문 (Ah)` 칸, `personal-hub/projects/*/brief.md`의 `영감/관련 논문 (Ah)` 칸, 또는 `hq/DASHBOARD.md`)에도 함께 기록한다.
   - 필요하면 "직관·물리 시각화 가이드도 만들까요?"라고 안내한다.

---

## 6. 아이디어 뱅크 (줄기와 가지 — `~/hq/ideas/`)

`ah`, `hq`, `work-hub`, `personal-hub` 대화에서 떠오르는 아이디어가 흘러가지 않도록 **줄기(`ideas/threads/<slug>.md`)와 가지(Branch Tree)** 구조로 관리한다.

1. **실시간 기록**: 어떤 허브에서든 대화 중 유용한 아이디어·가설·확장 발상이 나오면(또는 사용자가 기록을 요청하면) 기존 `~/hq/ideas/threads/*.md` 중 관련 줄기에 새 가지(`← IDEA-xxx`)로 이어 붙이고 Mermaid 계보도와 `ideas/INDEX.md`를 갱신한다. 완전히 새 주제면 `TEMPLATE-thread.md`로 새 줄기를 만든다.
2. **자동 수확 (`hq-idea-bank-harvest`, 매일 22:30)**:
   - `node ~/hq/ideas/scripts/harvest-chats.mjs`로 4개 허브의 신규 Paseo 채팅, `Ah`의 새 `paper_captures`·`highlights`, `inbox/README.md`를 수집한다.
   - 단순 명령·에러 로그 잡담은 제외하고 **다시 볼 가치가 있는 아이디어·질문·파생 발상**만 선별해 기존 줄기에 가지로 연결하거나 새 줄기를 생성한다.
   - 정리 후 `node ~/hq/ideas/scripts/harvest-chats.mjs --advance`로 커서를 갱신하고 커밋한다.
3. **승격**: 아이디어가 실행 단계로 익으면 `work-hub/proposals/` 또는 `personal-hub/projects/`(또는 `kanban` 티켓)로 승격하고 해당 노드 상태를 `promoted`로 표시 + 링크를 남긴다.

---

## 7. 목표 조율 · 업무 마감 · 일기 & 자기이해 루틴 (Paseo Schedules)

| 스케줄 | 주기 (`Asia/Seoul`) | 수행 내용 & 산출물 |
|---|---|---|
| `hq-daily-fortune` | 매일 06:15 | `~/hq/saju/` 4대 체계(사주 일진·자미두수 유월·기문둔갑 방위) + 오늘 일정/목표 결합 → `~/hq/saju/daily/YYYY-MM-DD.json` 생성 (Morning Dashboard 자동 반영) |
| `hq-daily-briefing` | 평일 08:30 | 어제 업무 마감(`~/work-hub/daily-logs/`) + 주간 목표 확인 → `goals/daily/YYYY-MM-DD.md` 초안 & 오늘 Top 3 리마인드 |
| `hq-work-eod-wrapup` | 평일 18:30 | 오늘 업무 대화·제안서·칸반 정리 → `~/work-hub/daily-logs/YYYY-MM-DD.md` 작성 + **내일 가장 먼저 할 일 Top 3** 확정 |
| `hq-daily-journal` | 매일 22:00 | 4개 허브 Paseo 대화 기반 하루 일기(`journal/daily/YYYY-MM-DD.md`) + 감정/에너지 신호 분석 + `recovery-playbook.md` 기반 회복 한 줄 |
| `hq-idea-bank-harvest` | 매일 22:30 | 4개 허브 채팅 + `Ah` 메모 → `ideas/threads/` 줄기·가지 자동 수확 |
| `hq-weekly-review` | 일요일 20:00 | 주간 목표 회고 + `journal/weekly/YYYY-Www.md` **주간 나 요약 보고서** + 감정 회복 점검 + `Ah` 이번 주 논문 요약 + **다음 주 주간/일간 계획 세팅 & 리마인드** |
| `hq-monthly-review` | 매월 28일 20:00 | 월말 목표 점검 + `journal/monthly/YYYY-MM.md` **월간 나 요약 보고서** + `recovery-playbook.md` 업데이트 + **다음 달 계획 세팅 & 리마인드** |
| `hq-quarterly-review` | 3·6·9·12월 28일 20:30 | 분기말 OKR 결산 및 다음 분기 OKR 계획 세팅 & 리마인드 |
| `hq-yearly-review` | 매년 12월 29일 20:00 | 연말 총결산 + `journal/yearly/YYYY.md` **올해의 나 요약 보고서** + 성장/감정 회고 + **내년 연간 목표 세팅 & 리마인드** |

---

## 8. 사주 · 명리 워크스페이스 (`~/hq/saju/`)

- 사용자가 사주, 자미두수, 출생차트(점성술), 기문둔갑, 오늘의 운세, 택일, 대운/세운 흐름을 질문하면 반드시 `~/hq/saju/` 정본(`README.md`, `NATAL_CHART.md`, `QIMEN.md`, `SYNTHESIS.md`)을 먼저 읽고 4대 체계를 교차해 현실 전략 관점으로 답한다.
- 개인 출생 정보와 명반은 공개 저장소(`paseo-life-harness`, `ah`, 외부 레포)나 외부 문서에 절대 포함하지 않는다.
- 매일의 운세 요약은 `~/hq/saju/daily/YYYY-MM-DD.json`에 기록해 Morning Dashboard(`~/personal-hub/projects/dashboard`)와 연동한다 (파일이 없어도 대시보드 내장 일진 엔진이 자정마다 자동 계산).
