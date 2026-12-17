# [개발 제안서] <프로젝트 / 모델 개발 제목>

- **문서 ID**: PROP-YYYYMMDD-01
- **작성일**: YYYY-MM-DD
- **상태**: Draft / In Review / Approved / In Progress / Done / Parked
- **연관 목표**: `~/hq/goals/quarterly/...`
- **연관 스펙 / 레퍼런스**: *(Confluence / Jira / Design Doc 링크)*
- **연관 코드 레포 / 브랜치**: `<repo-name>` / `<branch>`
- **관련 논문 (`Ah`)**: *(있으면 논문 링크/ID)*

---

## 1. Ground-Truth Data & Protocol (기준 데이터 및 프로토콜)
> 기존 프로토콜 링크와 이번에 추가·변경하는 요구사항을 `Current vs Requested change`로 명확히 대비한다.

### 1.1 프로토콜 변경 사항
| Protocol Area | Current | Requested Change |
|---|---|---|
| 샘플/프레임 선정 기준 | *(현재 기준)* | *(추가·변경 기준 및 제약 조건)* |
| 어노테이션 대상 / 피처 | *(현재 항목)* | *(추가 항목 및 식별 가능 조건)* |

### 1.2 라벨링 / 판정 절차 (Labeling & Inclusion Rules)
- **현재 방식**:
- **변경 요구사항**:
  - **OK (포함/허용 조건)**:
  - **NOT OK (제외/거부 조건)**: *(예: 모호하거나 불확실한 케이스를 음성/비가시로 혼동하지 않고 명시적으로 분리·제외)*
  - **예외 처리 규칙**: *(예: 비가시(not visible) 케이스는 위치 스코어링에서 제외하고 가시성 지표만 별도 채점)*

---

## 2. Data Split & Governance Records (데이터 분할 및 추적 기록)
> 데이터 누수(Leakage) 방지를 위해 엔티티 단위(예: 환자/세션/사용자)로 분할하고, Formal Verification용 데이터는 끝까지 분리 보관한다.

### 2.1 데이터 분할 계획
| Split | Entity Count | Sample Count | Purpose |
|---|---:|---:|---|
| Training | *(80%)* | | 학습(Approach A/B) 및 추가 라벨링 후보 추출 |
| Development (Validation) | *(10%)* | | 베이스라인·배치별 반복 평가 및 난제(Challenge) 서브셋 분석 |
| External / Internal Holdout | *(10%)* | | 최종 동결(Locked) 모델의 1회 일반화 검증 (튜닝·체크포인트 선택 금지) |
| **Total** | **100%** | | *(별도 보관된 Formal Verification 셋 제외 명시)* |

### 2.2 추적·규제 기록 (Master CSV / Audit Trail)
- 학습 착수 전 **Master CSV** 생성 (고유 ID, 분할 할당, 메타데이터, 출처/승인 정보 포함)
- 분할 간 중복/누수 0건 검증 후 티켓(Jira 등)에 첨부·리뷰

---

## 3. Inputs / Training Seeds & Approaches (접근 전략)

### 3.1 입력 / 시드 소스 (Training Seeds & Screening)
- **소스 1 (수동/검증 데이터)**: 장단점 및 활용 방식
- **소스 2 (자동/AI 생성 데이터)**: 스케일 장점 및 사전 스크리닝(Screening) 주의사항 *(실패 케이스가 편향되어 탈락하지 않도록 확인)*

### 3.2 단계별 접근 방법 (Approaches)
| Approach | Description | 우선순위 |
|---|---|---|
| **A. Baseline / Self-supervised** | 초기 베이스라인 구축 및 주요 결함(깨짐/드리프트/불안정성) 1차 개선 | 필수 |
| **B. Iterative / Pseudo-label** | 개선 모델로 후보 생성 → 신뢰 구간만 선별·보정(보정 툴 병행) → 배치 단위 반복 학습 | 필수 |
| **C. Synthetic Data** | `[OPTIONAL]` 반복 실패 패턴(예: 극단적 겹침·엣지케이스) 겨냥 합성 데이터 학습 및 실데이터 전이 검증 | 선택 (게이트 판정) |
| **D. Manual Labels** | `[OPTIONAL]` 자동/의사라벨로 해결 불가한 고난도 케이스 대상 수동 어노테이션 투입 | 선택 (게이트 판정) |

---

## 4. Timeline, Milestones & Reporting (일정 및 평가 리포팅)

### Step 1. 베이스라인 구축 — Approach A (`1–2주`)
- **목표**: 기존(Off-the-shelf) 대비 도메인 특화 베이스라인 확립
- **리포트 필수 항목** *(Step 1에서 지표를 고정해 이후 배치 비교의 일관성 확보)*:
  - **핵심 지표**: 정량 오차(물리 단위) + 보조 분류/가시성 지표 분리 보고 *(누락이 오차 지표에 숨지 않도록)*
  - **안정성/결함 지표**: 극단값(95th percentile 등) 및 급격한 튐/단절 비율
  - **서브셋 & 서브그룹 분석**: 전체 Dev 셋 + 태그된 Challenge 서브셋 별도 보고
  - **리포트 템플릿 경로**: *(예: 팀 공유 리포트 포맷 경로)*

### Step 2. 반복 고도화 — Approach B (`N주 / 배치 단위`)
- 총 `N`개 배치(예: 배치당 `200`건, 배치당 `2주`)로 선별·검수·학습 반복
- **첫 배치 품질 최우선**: 단순 재생/요약으로 놓치는 미세 드리프트·경계 오류까지 정밀 검수
- **배치 종료마다 동일 기준 리포트 반복**: Off-the-shelf vs Step 1 Baseline vs 직전 배치 비교

### Step 3. 선택 접근(C / D) 필요성 게이트 리뷰
- 매 배치 후 태그된 Challenge 케이스의 고질적 실패 유형을 점검해 **C(합성)** 또는 **D(수동 라벨)** 착수 여부 결정
- 수동 라벨 리드타임(예: 1개월)을 고려해 필요 확인 즉시 선요청

### Step 4. 동결 모델 최종 검증 (Locked Model Check)
- Holdout 셋에 **단 1회** 평가하여 미관측 데이터 일반화 확인
- Formal Verification 예약 데이터는 전 과정에서 절대 미사용 유지

---

## 5. 실행 메모 & 작업 분배 (Paseo Execution Notes)
- **설계 검증 (`mattskill`)**: `/grill-me` → `/to-spec` → `/to-tickets`
- **구현/검증 (`p-stack`)**: `/poteto-mode` (재현 → TDD → `/unslop` → 증거 보고)
- **난이도별 모델 위임**: 단순(`fast-hydrogen`/`fast-terra`), 중간(`medium-sol`), 핵심/막힘(`main-neon`/`blocker-astra`)
- **진행 로그**:
  - `YYYY-MM-DD`: 제안서 초안 작성
