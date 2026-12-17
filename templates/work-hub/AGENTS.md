# Work Hub (AGENTS.md)

이 저장소는 **업무 기획 · 개발 제안서 · 의사결정(ADR) · 주간 보고**를 관리하는 업무 전용 허브다.
공통 운영 원칙과 모델 위임 규칙은 `~/hq/AGENTS.md`를 따른다.

## 업무 영역의 결 (Workflow)
업무 과제는 명확한 범위·일정·리스크·산출물이 핵심이다. 아래 순서로 진행한다.

1. **착수 문서 작성**: `templates/dev-proposal.md`를 복사해 `proposals/YYYY-MM-DD-<slug>.md` 생성
2. **설계 검증 (`mattskill`)**: 코드 구현이 포함된 제안서는 `/grill-me` 또는 `/grill-with-docs`로 요구사항·엣지케이스·비목표 검증 → `/to-spec` → `/to-tickets`
3. **격리 구현 (Plan-First 위임 + `p-stack` + Worktree)**: 메인 에이전트(`main-neon`)는 Plan·분해·검수만 맡고 직접 구현하지 않는다. 실제 코드 레포에서는 `list_profiles`로 쿼터를 확인한 뒤 `New worktree`로 브랜치를 격리해 Codex(`fast-terra`/`medium-sol`), `fast-sonnet`, `worker-opus`, `local-quick` 등 하위 워커에게 `/poteto-mode` 원칙(재현 → TDD → `/unslop` → 증거 보고)으로 구현을 위임한다.
4. **의사결정 기록**: 중요한 아키텍처·정책 결정은 `decisions/YYYY-MM-DD-<slug>.md`에 남김
5. **상태 동기화**: 착수/완료/보류 시 `~/hq/DASHBOARD.md`와 해당 `weekly-reports/`에 반영
6. **논문 연동 (`Ah` MCP)**: 업무 조사 중 관련 논문이 나오면 먼저 `paper-observatory`의 `search_library`/`paper_brief`로 기존 서재를 조회하고, 새 논문이면 **"이 논문을 Ah 서재에 추가할까요?"**라고 확인한 뒤 승인 시 `capture_paper` 호출 + 해당 `proposals/*.md`의 `관련 논문 (Ah)` 항목에 링크를 기록한다.

## 보안 규칙
- 회사 기밀 원문, 고객 개인정보, API 키/토큰은 이 저장소에 저장하거나 공개 레포에 push하지 않는다.
- 외부 레포나 원격 저장소에 올릴 때는 반드시 Private 레포 여부를 먼저 확인한다.
