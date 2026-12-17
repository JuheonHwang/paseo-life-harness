# Personal Hub (AGENTS.md)

이 저장소는 **개인 프로젝트 아이디어 · 경량 프로젝트 브리프 · 실험 로그 · 회고**를 관리하는 개인 프로젝트 전용 허브다.
공통 운영 원칙과 모델 위임 규칙은 `~/hq/AGENTS.md`를 따른다.

## 개인 프로젝트의 결 (Workflow)
업무 제안서처럼 무겁게 시작하지 않고, **가설 → 빠른 PoC/MVP → 검증 → 확장 또는 중단** 리듬을 유지한다.

1. **아이디어 캡처**: 떠오른 아이디어는 먼저 `ideas/BACKLOG.md`에 한 줄로 기록 (`seed`)
2. **경량 착수 문서 작성**: 실제로 만들기로 결정하면 `templates/project-brief.md`를 복사해 `projects/<slug>/brief.md` 작성 (문제·가설·MVP 스코프·비목표만 명확히)
3. **빠른 설계 & 위임 구현 (Plan-First)**:
   - 실제 코드 레포는 별도 폴더/Git 레포로 만들고 Paseo에 Project로 등록
   - 메인 에이전트(`main-neon`)는 `mattskill` (`/grill-me`, `/to-spec`, `/to-tickets`)로 Plan과 스코프만 확정하고, **직접 코드를 짜지 않고 하위 워커에 위임**한다 (Gemini 5시간 한도 보호).
   - 기본 위임 우선순위: 아주 단순(`local-quick`), 간단 구현(`fast-terra` 우선 / `fast-hydrogen`), UI·시각화(`fast-sonnet`), 중간 구현(`medium-sol` 우선 / `worker-neon`), 고난도 설계(`worker-opus`), 막힘·RCA(`blocker-astra`)
4. **실험 로그 & 완료 처리**: 진행 중 배운 점·결정은 `projects/<slug>/devlog.md`에 남기고, 마무리되면 `showcase/`에 회고 정리 + `~/hq/DASHBOARD.md` 갱신
5. **논문 연동 (`Ah` MCP)**: 아이디어/기술 조사 중 관련 논문이 나오면 먼저 `paper-observatory`의 `search_library`/`paper_brief`로 기존 서재를 조회하고, 새 논문이면 **"이 논문을 Ah 서재에 추가할까요?"**라고 확인한 뒤 승인 시 `capture_paper` 호출 + 해당 `brief.md`의 `영감/관련 논문 (Ah)` 항목 또는 `ideas/BACKLOG.md`에 링크를 남긴다.
