# Personal Hub (AGENTS.md)

이 저장소는 **개인 프로젝트 아이디어 · 경량 프로젝트 브리프 · 실험 로그 · 회고**를 관리하는 개인 프로젝트 전용 허브다.
공통 운영 원칙과 모델 위임 규칙은 `~/hq/AGENTS.md`를 따른다.

## 개인 프로젝트의 결 (Workflow)
업무 제안서처럼 무겁게 시작하지 않고, **가설 → 빠른 PoC/MVP → 검증 → 확장 또는 중단** 리듬을 유지한다.

1. **아이디어 캡처**: 떠오른 아이디어는 먼저 `ideas/BACKLOG.md`에 한 줄로 기록 (`seed`)
2. **경량 착수 문서 작성**: 실제로 만들기로 결정하면 `templates/project-brief.md`를 복사해 `projects/<slug>/brief.md` 작성 (문제·가설·MVP 스코프·비목표만 명확히)
3. **빠른 설계 & 구현**:
   - 실제 코드 레포는 별도 폴더/Git 레포로 만들고 Paseo에 Project로 등록
   - `mattskill` (`/grill-me`, `/to-spec`)로 과도한 스코프를 잘라내고, `p-stack` (`/poteto-mode`)으로 깔끔하게 구현
   - 단순 구현은 `fast-hydrogen`/`fast-terra`, 중간 난이도는 `medium-sol`/`main-neon`, 막히면 `blocker-astra`
4. **실험 로그 & 완료 처리**: 진행 중 배운 점·결정은 `projects/<slug>/devlog.md`에 남기고, 마무리되면 `showcase/`에 회고 정리 + `~/hq/DASHBOARD.md` 갱신
5. **논문 연동 (`Ah` MCP)**: 아이디어/기술 조사 중 관련 논문이 나오면 먼저 `paper-observatory`의 `search_library`/`paper_brief`로 기존 서재를 조회하고, 새 논문이면 **"이 논문을 Ah 서재에 추가할까요?"**라고 확인한 뒤 승인 시 `capture_paper` 호출 + 해당 `brief.md`의 `영감/관련 논문 (Ah)` 항목 또는 `ideas/BACKLOG.md`에 링크를 남긴다.
