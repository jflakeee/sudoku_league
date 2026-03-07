# 스도쿠 리그(Sudoku League) Flutter 앱 - 종합 테스트 계획 체크리스트

**작성일**: 2026-03-05
**버전**: 1.0
**참고 문서**:
- `docs/feature-review-20260305.md` (최종 기능 목록 — 4 Phase, 65개 기능)
- `docs/design-flutter-app-20260305.md` (Flutter 상세 설계 — 16섹션)
- `docs/research-flutter-implementation-20260305.md` (구현 사례 — 테스트 섹션)

---

## 목차

1. [테스트 전략 개요](#1-테스트-전략-개요)
2. [테스트 환경 설정](#2-테스트-환경-설정)
3. [Unit Test 종합 체크리스트](#3-unit-test-종합-체크리스트)
4. [Widget Test 종합 체크리스트](#4-widget-test-종합-체크리스트)
5. [Integration Test 종합 체크리스트](#5-integration-test-종합-체크리스트)
6. [성능 테스트 체크리스트](#6-성능-테스트-체크리스트)
7. [호환성 테스트 체크리스트](#7-호환성-테스트-체크리스트)
8. [보안 테스트 체크리스트](#8-보안-테스트-체크리스트)
9. [접근성 테스트 체크리스트](#9-접근성-테스트-체크리스트)
10. [스토어 심사 대비 테스트](#10-스토어-심사-대비-테스트)
11. [회귀 테스트 전략](#11-회귀-테스트-전략)
12. [테스트 메트릭스 및 리포팅](#12-테스트-메트릭스-및-리포팅)
13. [웹앱 Playwright 테스트 매핑](#13-웹앱-playwright-테스트-매핑)
14. [총 테스트 수량 요약](#14-총-테스트-수량-요약)

---

## 1. 테스트 전략 개요

### 1.1 테스트 피라미드

```
                    ┌────────────┐
                    │ Integration │   15%  (~85개)
                    │    Test     │
                ┌───┴────────────┴───┐
                │    Widget Test     │   25%  (~140개)
            ┌───┴────────────────────┴───┐
            │        Unit Test           │   60%  (~335개)
            └────────────────────────────┘
```

| 레벨 | 비율 | 예상 수 | 대상 | 도구 |
|------|------|---------|------|------|
| **Unit** | 60% | ~335개 | 코어 엔진, 도메인 모델, 서비스, Provider 로직 | `flutter_test`, `mockito`, `mocktail` |
| **Widget** | 25% | ~140개 | UI 컴포넌트, 화면 위젯, 테마, 접근성 | `flutter_test`, `golden_toolkit` |
| **Integration** | 15% | ~85개 | 전체 화면 흐름, E2E 시나리오 | `integration_test`, Firebase Test Lab |

### 1.2 테스트 커버리지 목표

| 영역 | 목표 커버리지 | 근거 |
|------|-------------|------|
| **코어 엔진** (`core/engine/`) | **90%+** | 퍼즐 생성/풀이/검증은 앱 핵심, 결함 시 게임 불가 |
| **도메인 모델** (`core/models/`) | **90%+** | 데이터 무결성, 직렬화/역직렬화 정확성 |
| **서비스** (`core/services/`) | **85%+** | XP, 업적, 힌트 등 비즈니스 로직 |
| **Provider** (`core/providers/`) | **80%+** | 상태 관리 로직, 사이드 이펙트 |
| **저장소** (`core/storage/`) | **80%+** | 데이터 영속화, 마이그레이션 |
| **UI 위젯** (`features/*/widgets/`) | **75%+** | 사용자 인터랙션 정확성 |
| **화면** (`features/*/`) | **70%+** | 화면 구성, 네비게이션 |
| **전체 평균** | **80%+** | lcov 기준 line coverage |

### 1.3 테스트 원칙

| 원칙 | 설명 |
|------|------|
| **AAA 패턴** | Arrange(준비) → Act(실행) → Assert(검증) 구조 일관 적용 |
| **Given-When-Then** | Integration test에서 시나리오 기반 BDD 스타일 |
| **독립성** | 각 테스트는 독립적으로 실행 가능, 순서 의존 없음 |
| **결정론적** | 동일 입력 → 동일 결과, Random seed 고정 |
| **빠른 피드백** | Unit 1ms 이내, Widget 100ms 이내, Integration 5s 이내 (개별) |
| **단일 책임** | 하나의 테스트는 하나의 동작만 검증 |
| **경계값 테스트** | 보드 크기 최솟값(4) / 최댓값(16), 빈칸 0개/전체 등 |
| **Mock 최소화** | 코어 엔진은 순수 함수 → Mock 불필요, 외부 의존만 Mock |

### 1.4 Phase별 테스트 전략

| Phase | 테스트 초점 | 자동화 비율 |
|-------|-----------|-----------|
| **Phase 1 (MVP)** | 코어 엔진 Unit 100%, 핵심 화면 Widget, 기본 E2E | 95% |
| **Phase 2 (기능 강화)** | AI 힌트/미션 Unit, 변형 튜토리얼 Widget, 릴레이 모드 E2E | 90% |
| **Phase 3 (소셜/수익화)** | Firebase Mock 테스트, IAP 시뮬레이션, 오프라인 동기화 | 80% |
| **Phase 4 (고급 기능)** | 실시간 대전 Mock, 신규 변형 Unit, 토너먼트 E2E | 75% |

---

## 2. 테스트 환경 설정

### 2.1 Flutter Test 환경 셋업

- [ ] `flutter_test` SDK 의존성 확인
- [ ] `test/` 디렉토리 구조 생성 (`test/core/`, `test/features/`, `test/shared/`)
- [ ] `test/helpers/` 디렉토리에 테스트 유틸리티 배치
- [ ] `test/fixtures/` 디렉토리에 테스트 데이터(JSON, 퍼즐 등) 배치
- [ ] `analysis_options.yaml` 린트 규칙 설정 (`flutter_lints`)
- [ ] `flutter test` 명령어 기본 실행 확인

### 2.2 Mockito / Mocktail 설정

- [ ] `mockito: ^5.4.0` 패키지 추가 (dev_dependencies)
- [ ] `mocktail: ^1.0.0` 패키지 추가 (코드 생성 없는 Mock용)
- [ ] `build_runner` 설정 확인 (Mockito `@GenerateMocks` 지원)
- [ ] Mock 클래스 공통 파일 생성 (`test/mocks/`)
  - [ ] `MockStorageService` (Hive Box Mock)
  - [ ] `MockSharedPreferences`
  - [ ] `MockSoundService` (just_audio Mock)
  - [ ] `MockAdService` (google_mobile_ads Mock)
  - [ ] `MockGoRouter` (네비게이션 Mock)
- [ ] Riverpod `ProviderContainer` 오버라이드 헬퍼 작성

### 2.3 Golden Test 설정 (golden_toolkit)

- [ ] `golden_toolkit: ^0.15.0` 패키지 추가
- [ ] `flutter_test_config.dart` 파일 생성 (goldenFileComparator 설정)
- [ ] 기준 이미지 디렉토리 생성 (`test/goldens/`)
- [ ] 디바이스 프리셋 정의 (iPhone SE, iPhone 15, iPad Pro, Pixel 7)
- [ ] 테마별(6종) x 다크모드(2) = 12가지 골든 테스트 시나리오 설정
- [ ] CI에서 golden 비교 실행 설정 (플랫폼별 픽셀 차이 허용치)
- [ ] `--update-goldens` 플래그로 기준 이미지 갱신 스크립트 작성

### 2.4 Integration Test 환경

- [ ] `integration_test/` 디렉토리 생성 (프로젝트 루트)
- [ ] `integration_test` SDK 의존성 추가
- [ ] `IntegrationTestWidgetsFlutterBinding` 초기화 코드
- [ ] 에뮬레이터/시뮬레이터 구동 스크립트 작성 (Android + iOS)
- [ ] `flutter test integration_test/` 기본 실행 확인
- [ ] 스크린샷 캡처 헬퍼 작성 (실패 시 자동 스크린샷)

### 2.5 테스트 Fixture / Factory 클래스 구성

- [ ] `TestBoardFactory` — 미리 정의된 Board 상태 생성
  - [ ] `createEmptyBoard(size)` — 빈 보드
  - [ ] `createSolvedBoard(size, variant)` — 완성된 보드
  - [ ] `createPartialBoard(size, filledCount)` — 일부 채워진 보드
  - [ ] `createKillerBoard()` — 킬러 변형 (케이지 포함)
  - [ ] `createEvenOddBoard()` — 짝홀 변형 (맵 포함)
- [ ] `TestPuzzleFactory` — Puzzle 객체 생성
  - [ ] 난이도별 고정 퍼즐 (easy ~ master, 시드 고정)
  - [ ] 보드 크기별 고정 퍼즐 (4x4, 6x6, 9x9, 12x12, 16x16)
  - [ ] 변형별 고정 퍼즐 (7종)
- [ ] `TestGameStateFactory` — GameState 스냅샷
- [ ] `TestSettingsFactory` — Settings 기본값 / 커스텀
- [ ] `TestStatsFactory` — 통계 데이터
- [ ] `TestGameRecordFactory` — 게임 기록 리스트
- [ ] `TestAchievementFactory` — 업적 상태
- [ ] JSON Fixture 파일 (`test/fixtures/`)
  - [ ] `board_9x9_easy.json` — 9x9 쉬움 퍼즐
  - [ ] `board_16x16_hard.json` — 16x16 어려움 퍼즐
  - [ ] `killer_cages_9x9.json` — 킬러 케이지 데이터
  - [ ] `game_history_sample.json` — 게임 기록 샘플

### 2.6 CI/CD 테스트 자동화 (GitHub Actions)

- [ ] `.github/workflows/flutter_test.yml` 워크플로우 작성
  - [ ] `flutter pub get` + `build_runner build`
  - [ ] `flutter analyze` (정적 분석)
  - [ ] `flutter test --coverage` (Unit + Widget)
  - [ ] `flutter test integration_test/` (Integration)
  - [ ] `lcov` 커버리지 리포트 생성
  - [ ] 커버리지 배지 업데이트 (codecov 또는 coveralls)
- [ ] PR 체크: 커버리지 80% 미만 시 실패
- [ ] PR 체크: 기존 테스트 1개라도 실패 시 머지 차단
- [ ] 주간 전체 테스트 실행 스케줄 (cron)
- [ ] Golden test 실행 (별도 job, ubuntu-latest)
- [ ] 테스트 결과 Slack/Discord 알림 (선택)

### 2.7 Firebase Test Lab 설정

- [ ] Firebase 프로젝트 연결
- [ ] `gcloud` CLI 설정
- [ ] Android Instrumentation Test APK 빌드 스크립트
- [ ] iOS XCTest 빌드 스크립트
- [ ] 디바이스 매트릭스 정의
  - [ ] Android: Pixel 7 (API 34), Samsung Galaxy S23 (API 33), 저사양 (API 24)
  - [ ] iOS: iPhone 15 (iOS 17), iPhone SE (iOS 14), iPad Pro (iOS 16)
- [ ] Robo Test 설정 (자동 탐색)
- [ ] 테스트 결과 리포트 다운로드 자동화
- [ ] Flaky test 감지 (3회 재시도)

---

## 3. Unit Test 종합 체크리스트

### 3.1 코어 엔진 — Solver (`core/engine/solver.dart`) — ~30개

- [ ] **기본 풀이**
  - [ ] 빈 보드에서 유효한 솔루션 생성 (9x9)
  - [ ] 부분 채워진 보드에서 올바른 솔루션 반환
  - [ ] 풀이 불가능한 보드에서 `null` 반환
  - [ ] 유일해 보드에서 정확한 솔루션 반환
- [ ] **보드 크기별 풀이**
  - [ ] 4x4 보드 풀이 (블록 2x2)
  - [ ] 6x6 보드 풀이 (블록 2x3)
  - [ ] 9x9 보드 풀이 (블록 3x3)
  - [ ] 12x12 보드 풀이 (블록 3x4)
  - [ ] 16x16 보드 풀이 (블록 4x4)
- [ ] **후보 숫자**
  - [ ] `getCandidates()` 빈 보드에서 모든 숫자 반환
  - [ ] `getCandidates()` 행 충돌 제거
  - [ ] `getCandidates()` 열 충돌 제거
  - [ ] `getCandidates()` 블록 충돌 제거
  - [ ] `getCandidates()` 변형 규칙 적용 (diagonal 등)
- [ ] **해 개수 확인**
  - [ ] `countSolutions()` 유일해 보드 → 1 반환
  - [ ] `countSolutions()` 다중해 보드 → 2+ 반환 (limit 적용)
  - [ ] `countSolutions()` 해 없음 → 0 반환
- [ ] **MRV 휴리스틱**
  - [ ] 후보 수 최소 셀 우선 선택 확인
  - [ ] 여러 셀의 후보 수 동일 시 안정 동작
- [ ] **변형별 풀이**
  - [ ] diagonal 변형: 대각선 제약 적용
  - [ ] anti-knight 변형: 나이트 이동 제약 적용
  - [ ] anti-king 변형: 킹 이동 제약 적용
  - [ ] even-odd 변형: 짝홀 맵 제약 적용
  - [ ] windoku 변형: 윈도우 영역 제약 적용
  - [ ] killer 변형: 케이지 합계 + 중복 금지 적용
- [ ] **성능/엣지 케이스**
  - [ ] 이미 완성된 보드 → 즉시 반환
  - [ ] 1칸만 비어있는 보드 → 즉시 반환
  - [ ] 대형 보드(16x16) 타임아웃 없이 풀이

### 3.2 코어 엔진 — Validator (`core/engine/validator.dart`) — ~30개

- [ ] **이동 검증 (`validateMove`)**
  - [ ] 정답 숫자 입력 → 정답(correct) 반환
  - [ ] 오답 숫자 입력 → 오답(wrong) 반환
  - [ ] given 셀에 입력 시도 → 거부
  - [ ] 범위 초과 숫자 → 거부 (0, boardSize+1)
  - [ ] 빈칸에 0 입력(지우기) → 허용
- [ ] **충돌 감지 (`checkConflicts`)**
  - [ ] 같은 행 충돌 감지
  - [ ] 같은 열 충돌 감지
  - [ ] 같은 블록 충돌 감지
  - [ ] 같은 대각선 충돌 감지 (diagonal 변형)
  - [ ] 나이트 이동 위치 충돌 감지 (anti-knight 변형)
  - [ ] 킹 이동 위치 충돌 감지 (anti-king 변형)
  - [ ] 윈도우 영역 충돌 감지 (windoku 변형)
  - [ ] 케이지 중복 감지 (killer 변형)
  - [ ] 케이지 합계 초과 감지 (killer 변형)
  - [ ] 충돌 없는 경우 빈 리스트 반환
- [ ] **보드 완료 확인 (`isBoardComplete`)**
  - [ ] 모든 셀이 정답과 일치 → true
  - [ ] 빈칸 존재 → false
  - [ ] 오답 존재 → false
- [ ] **보드 크기별 검증**
  - [ ] 4x4 검증 정확성
  - [ ] 6x6 블록(2x3) 경계 정확성
  - [ ] 12x12 블록(3x4) 경계 정확성
  - [ ] 16x16 검증 정확성
- [ ] **변형별 검증**
  - [ ] even-odd: 짝수 셀에 홀수 입력 → 충돌
  - [ ] even-odd: 홀수 셀에 짝수 입력 → 충돌
  - [ ] killer: 케이지 완성 시 합계 불일치 → 충돌
  - [ ] killer: 케이지 내 중복 숫자 → 충돌
- [ ] **엣지 케이스**
  - [ ] 보드 경계 셀 (0,0), (0,max), (max,0), (max,max) 검증
  - [ ] 단일 셀 케이지 (killer)
  - [ ] 양쪽 대각선 교차점 셀 (diagonal)

### 3.3 코어 엔진 — Generator (`core/engine/generator.dart`) — ~25개

- [ ] **기본 생성**
  - [ ] 유효한 퍼즐 생성 (빈칸 + 솔루션)
  - [ ] 생성된 퍼즐이 유일해 보장
  - [ ] given 셀이 솔루션과 일치
- [ ] **난이도별 생성**
  - [ ] easy: 빈칸 수 최소 범위 이내
  - [ ] normal: 빈칸 수 중간 범위
  - [ ] hard: 빈칸 수 많음
  - [ ] expert: 빈칸 수 더 많음
  - [ ] master: 빈칸 수 최대 범위 이내
  - [ ] 난이도 순서대로 빈칸 수 증가 확인
- [ ] **보드 크기별 생성**
  - [ ] 4x4 보드 생성 (블록 2x2)
  - [ ] 6x6 보드 생성 (블록 2x3)
  - [ ] 9x9 보드 생성 (블록 3x3)
  - [ ] 12x12 보드 생성 (블록 3x4)
  - [ ] 16x16 보드 생성 (블록 4x4)
- [ ] **변형별 생성**
  - [ ] diagonal 변형: 대각선 제약 적용 퍼즐
  - [ ] killer 변형: 케이지 데이터 생성 포함
  - [ ] even-odd 변형: evenOddMap 생성 포함
  - [ ] windoku 변형: 윈도우 영역 제약 적용
  - [ ] anti-knight 변형: 나이트 제약 적용
  - [ ] anti-king 변형: 킹 제약 적용
- [ ] **시드 기반 생성**
  - [ ] 동일 시드 → 동일 퍼즐 (결정론적)
  - [ ] 다른 시드 → 다른 퍼즐
  - [ ] 일일도전 시드 (날짜 기반) 일관성
- [ ] **엣지 케이스**
  - [ ] master 16x16 → 타임아웃 없이 생성 완료
  - [ ] killer 4x4는 지원하지 않음 (9x9 전용 확인)

### 3.4 코어 엔진 — Scorer (`core/engine/scorer.dart`) — ~20개

- [ ] **셀 점수 계산 (`calculateCellScore`)**
  - [ ] 난이도별 기본 점수 차등 (easy < normal < hard < expert < master)
  - [ ] 메모 미사용 보너스
  - [ ] 빠른 입력 보너스 (시간 기반)
- [ ] **완료 보너스 (`calculateCompletionBonus`)**
  - [ ] 실수 0 → 최대 보너스
  - [ ] 실수 증가 → 보너스 감소
  - [ ] 난이도별 보너스 차등
  - [ ] 시간 기반 보너스 (빠를수록 높음)
- [ ] **타임어택 보너스 (`calculateTimeAttackBonus`)**
  - [ ] 남은 시간 비율 기반 보너스
  - [ ] 시간 초과 시 보너스 0
  - [ ] 실수 없이 빠른 완료 시 최대 보너스
- [ ] **총점 계산**
  - [ ] 셀 점수 합산 + 완료 보너스 정확성
  - [ ] 음수 점수 없음 확인
  - [ ] 최대 점수 상한 없음 확인
- [ ] **엣지 케이스**
  - [ ] 힌트로 모든 셀 채움 → 최저 점수
  - [ ] 경과 시간 0 → 보너스 최대
  - [ ] 실수 횟수 0 → 실수 페널티 없음

### 3.5 코어 엔진 — Variant Rules (`core/engine/variant_rules.dart` + `variants/`) — ~45개

- [ ] **레지스트리 패턴**
  - [ ] `VariantRegistry.register()` 정상 등록
  - [ ] `VariantRegistry.get()` 등록된 변형 조회
  - [ ] `VariantRegistry.get()` 미등록 키 → null
  - [ ] `VariantRegistry.getAll()` 7종 전체 반환
  - [ ] `registerAllVariants()` 초기화 후 7종 등록 확인
- [ ] **Standard 변형**
  - [ ] `getExtraCells()` → 빈 리스트 (추가 제약 없음)
  - [ ] `supportedSizes` → [4, 6, 9, 12, 16]
  - [ ] `getPaintInfo()` → null (추가 시각 없음)
- [ ] **Diagonal 변형**
  - [ ] 주대각선 셀의 extra cells 반환 (boardSize-1개)
  - [ ] 부대각선 셀의 extra cells 반환
  - [ ] 양쪽 대각선 교차점의 extra cells 합산
  - [ ] 대각선 외 셀 → 빈 리스트
  - [ ] `getPaintInfo()` 대각선 셀 배경색 반환
  - [ ] `supportedSizes` 확인
- [ ] **Anti-Knight 변형**
  - [ ] 나이트 이동 8방향 extra cells 반환
  - [ ] 보드 경계 밖 셀 제외
  - [ ] 코너 셀 (0,0) extra cells 수 확인 (2개)
  - [ ] 중앙 셀 extra cells 수 확인 (최대 8개)
- [ ] **Anti-King 변형**
  - [ ] 킹 이동 8방향 extra cells 반환
  - [ ] 보드 경계 밖 셀 제외
  - [ ] 코너 셀 extra cells 수 확인 (3개)
  - [ ] 가장자리 셀 extra cells 수 확인 (5개)
  - [ ] 중앙 셀 extra cells 수 확인 (8개)
- [ ] **Even-Odd 변형**
  - [ ] 짝수 셀에서 짝수만 허용
  - [ ] 홀수 셀에서 홀수만 허용
  - [ ] evenOddMap 데이터 정확성
  - [ ] `getPaintInfo()` 짝수 → 원, 홀수 → 마름모 정보 반환
- [ ] **Windoku 변형**
  - [ ] 4개 윈도우 영역 셀의 extra cells 반환
  - [ ] 영역 내 9셀이 1~9 모두 포함 제약
  - [ ] 윈도우 외 셀 → 빈 리스트
  - [ ] `getPaintInfo()` 윈도우 영역 배경색 반환
- [ ] **Killer 변형**
  - [ ] 케이지 내 셀의 extra cells (같은 케이지 셀) 반환
  - [ ] 케이지 합계 검증 로직
  - [ ] 케이지 내 중복 금지 로직
  - [ ] `getPaintInfo()` 케이지 경계선 + 합계 텍스트 정보
  - [ ] BFS 기반 케이지 생성: 2~4셀 그룹
  - [ ] 모든 셀이 정확히 하나의 케이지에 속함
  - [ ] 케이지 합계가 솔루션 숫자 합과 일치
- [ ] **9x9 전용 제약**
  - [ ] diagonal 변형: non-9x9 → 사용 불가 확인
  - [ ] killer 변형: non-9x9 → 사용 불가 확인
  - [ ] even-odd 변형: non-9x9 → 사용 불가 확인
  - [ ] windoku 변형: non-9x9 → 사용 불가 확인
  - [ ] anti-knight 변형: non-9x9 → 사용 불가 확인
  - [ ] anti-king 변형: non-9x9 → 사용 불가 확인

### 3.6 도메인 모델 — Board (`core/models/board.dart`) — ~25개

- [ ] **생성**
  - [ ] `Board.fromPuzzle()` 초기 상태 정확성
  - [ ] boardSize, blockSize 매핑 정확성 (5종)
  - [ ] given 플래그 정확성
  - [ ] cells 초기값 = puzzle 값
  - [ ] solution 저장 정확성
- [ ] **셀 조작**
  - [ ] 셀 값 설정 → cells 업데이트
  - [ ] given 셀 값 변경 → 거부
  - [ ] 셀 지우기 → 값 0으로 초기화
  - [ ] 셀 마킹 색상 변경 (0~6)
- [ ] **연필자국 (Notes)**
  - [ ] 노트 추가 → notes 맵 업데이트
  - [ ] 노트 제거 → notes 맵에서 삭제
  - [ ] 같은 숫자 노트 토글 (추가 → 제거)
  - [ ] 관련 셀 노트 자동 제거 (숫자 입력 시)
- [ ] **실행취소 (History)**
  - [ ] 입력 히스토리 기록
  - [ ] 지우기 히스토리 기록
  - [ ] 노트 변경 히스토리 기록
  - [ ] 마킹 변경 히스토리 기록
  - [ ] undo 시 이전 상태 복원
  - [ ] 빈 히스토리에서 undo → 무동작
- [ ] **직렬화**
  - [ ] Hive TypeAdapter 정확성 (serialize → deserialize 일치)
  - [ ] 모든 필드 포함 (nullable 필드 포함)
  - [ ] 킬러 cages 직렬화
  - [ ] evenOddMap 직렬화
  - [ ] cellColors 직렬화

### 3.7 도메인 모델 — 기타 모델 — ~15개

- [ ] **Cell**
  - [ ] 생성자 필드 정확성
  - [ ] CellState enum 값 (empty, given, userInput, error)
  - [ ] equality 비교
- [ ] **Cage**
  - [ ] cells + sum 저장 정확성
  - [ ] Hive TypeAdapter 직렬화
- [ ] **HistoryEntry**
  - [ ] type (input, erase, note, color) 정확성
  - [ ] prevValue / newValue 정확성
  - [ ] prevNotes / newNotes 정확성
  - [ ] Hive TypeAdapter 직렬화
- [ ] **GameRecord**
  - [ ] 모든 필드 저장/로드
  - [ ] playedAt DateTime 정확성
  - [ ] nullable 필드 (cages, evenOddMap) 처리
- [ ] **Stats / DifficultyStats**
  - [ ] 기본값 초기화
  - [ ] 난이도별 통계 분리
  - [ ] Hive TypeAdapter 직렬화
- [ ] **Settings**
  - [ ] 기본값 정확성 (모든 필드)
  - [ ] SharedPreferences 매핑 정확성

### 3.8 유틸리티 — XP / Level (`core/services/xp_service.dart`) — ~18개

- [ ] **XP 계산**
  - [ ] 난이도별 base XP (easy=20, normal=40, hard=70, expert=100, master=150)
  - [ ] 실수 0 보너스 (`noMistakes` multiplier 1.5)
  - [ ] 힌트 미사용 보너스 (`noHints` multiplier 1.3)
  - [ ] 빠른 클리어 보너스 (`speedBonus` multiplier 1.2)
  - [ ] 일일 도전 보너스 (`dailyChallenge` multiplier 2.0)
  - [ ] 복수 보너스 중첩 계산 정확성
  - [ ] 보너스 없는 기본 XP 반환
- [ ] **레벨 계산**
  - [ ] `getLevelFromXP(0)` → 레벨 1
  - [ ] `getLevelFromXP(49)` → 레벨 1
  - [ ] `getLevelFromXP(50)` → 레벨 1 (이차 성장 경계)
  - [ ] XP 증가에 따른 레벨 증가 확인
  - [ ] 최대 레벨 99 클램핑
  - [ ] 이차 성장 곡선 (`floor(sqrt(xp/50))`) 정확성
- [ ] **XP 저장/로드**
  - [ ] `addXP()` 누적 정확성
  - [ ] `loadUserXP()` Hive Box 읽기
  - [ ] `saveUserXP()` Hive Box 쓰기
  - [ ] 레벨업 시 새 레벨 정확성

### 3.9 유틸리티 — 업적 (`core/services/achievement_service.dart`) — ~18개

- [ ] **업적 정의 (20+개)**
  - [ ] 모든 업적 ID 고유성
  - [ ] 업적별 조건 정의 정확성
  - [ ] 4개 카테고리 분류 정확성
- [ ] **업적 평가**
  - [ ] 첫 승리 (firstWin) → 첫 게임 완료 시 해금
  - [ ] 퍼펙트 게임 (perfectGame) → 실수 0 완료 시 해금
  - [ ] 스피드 러너 (speedRunner) → 5분 이내 완료 시 해금
  - [ ] 연속 출석 7일 (streak7Days) → streak 7 도달 시 해금
  - [ ] 마스터 100판 (master100) → master 난이도 100판 완료 시 해금
  - [ ] 모든 변형 클리어 (allVariants) → 7종 변형 각 1판 완료 시 해금
  - [ ] 이미 해금된 업적 → 중복 해금 안 함
- [ ] **업적 상태 영속화**
  - [ ] 해금 시 Hive Box에 저장
  - [ ] 앱 재시작 시 해금 상태 유지
  - [ ] 해금 일시(DateTime) 정확성
- [ ] **진행률 추적**
  - [ ] progress/target 업데이트 정확성
  - [ ] target 도달 시 자동 해금
- [ ] **알림**
  - [ ] 새로 해금된 업적 리스트 반환
  - [ ] 게임 완료 후 `checkAfterGame()` 호출 시 정확한 평가

### 3.10 유틸리티 — 칭호 (`core/services/title_service.dart`) — ~10개

- [ ] **칭호 정의**
  - [ ] 12개 칭호 (8 레벨 기반 + 4 업적 기반)
  - [ ] 칭호 ID 고유성
  - [ ] 해금 조건 정확성
- [ ] **칭호 해금**
  - [ ] 레벨 도달 시 자동 해금 (8개)
  - [ ] 업적 해금 시 자동 해금 (4개)
  - [ ] 이미 해금된 칭호 → 중복 안 함
- [ ] **활성 칭호**
  - [ ] `setActiveTitle()` 저장 정확성
  - [ ] 미해금 칭호 설정 시도 → 거부
  - [ ] `getActiveTitle()` 로드 정확성
  - [ ] 기본 칭호 (없을 때) 처리

### 3.11 유틸리티 — 시드 (`core/services/daily_seed_service.dart`, `weekly_seed_service.dart`) — ~12개

- [ ] **일일 시드**
  - [ ] 같은 날짜 → 같은 시드
  - [ ] 다른 날짜 → 다른 시드
  - [ ] 시드 → 동일한 퍼즐 생성 (결정론적)
  - [ ] 날짜 형식 (YYYY-MM-DD) 정확성
  - [ ] 타임존 처리 (로컬 날짜 기준)
- [ ] **주간 시드**
  - [ ] 같은 주 → 같은 시드
  - [ ] 다른 주 → 다른 시드
  - [ ] 요일별 변형 로테이션 매핑 (월=standard, 화=diagonal, ...)
  - [ ] 주간 난이도 결정 정확성
- [ ] **엣지 케이스**
  - [ ] 연도 경계 (12/31 → 1/1) 처리
  - [ ] 윤년 (2/29) 처리
  - [ ] 주간 경계 (일요일/월요일) 처리

### 3.12 유틸리티 — 점수 / 퍼즐 공유 — ~12개

- [ ] **퍼즐 인코딩/디코딩 (`puzzle_share_service.dart`)**
  - [ ] `encodePuzzle()` → Base64 문자열 생성
  - [ ] `decodePuzzle()` → 원본 Puzzle 복원
  - [ ] encode → decode 라운드트립 일치
  - [ ] 킬러 변형 케이지 데이터 포함
  - [ ] 잘못된 Base64 입력 → 에러 처리
  - [ ] 빈 문자열 → 에러 처리
- [ ] **결과 공유 (`share_service.dart`)**
  - [ ] Wordle 스타일 이모지 그리드 생성
  - [ ] given 셀 → 특정 이모지 (예: 🟩)
  - [ ] 유저 입력 셀 → 다른 이모지 (예: ⬛)
  - [ ] 보드 크기별 그리드 크기 정확성
  - [ ] 공유 텍스트에 점수/시간/난이도 포함
  - [ ] 빈칸 셀 → 추가 이모지 처리

### 3.13 저장소 — Hive TypeAdapter / Repository — ~15개

- [ ] **TypeAdapter 직렬화**
  - [ ] Board → binary → Board 라운드트립
  - [ ] Cage → binary → Cage 라운드트립
  - [ ] GameRecord → binary → GameRecord 라운드트립
  - [ ] Stats → binary → Stats 라운드트립
  - [ ] HistoryEntry → binary → HistoryEntry 라운드트립
- [ ] **StorageService**
  - [ ] `saveGame()` → `loadGame()` 일치
  - [ ] `clearGame()` → `loadGame()` null
  - [ ] `addGameRecord()` 저장 + 200개 초과 시 삭제
  - [ ] `loadGameHistory()` 날짜순 정렬
  - [ ] `loadStats()` 기본값 반환 (첫 실행)
  - [ ] `saveStats()` 업데이트 정확성
- [ ] **마이그레이션**
  - [ ] 버전 확인 로직 (없으면 v2 설정)
  - [ ] v1 → v2 마이그레이션 (해당 시)
- [ ] **SharedPreferences**
  - [ ] 설정값 저장/로드 (모든 키)
  - [ ] 기본값 fallback 처리

### 3.14 Provider — Riverpod Notifier 로직 — ~20개

- [ ] **GameNotifier**
  - [ ] `newGame()` 퍼즐 생성 + 상태 초기화
  - [ ] `inputNumber()` 셀 값 변경 + 검증 + 점수 업데이트
  - [ ] `selectCell()` 선택 셀 + 강조 업데이트
  - [ ] `undo()` 히스토리 팝 + 상태 복원
  - [ ] `erase()` 선택 셀 초기화
  - [ ] `useHint()` 힌트 소비 + 셀 채우기
  - [ ] `autoNotes()` 모든 빈 셀에 가능한 숫자 노트 추가
  - [ ] `pause()` / `resume()` 타이머 제어
  - [ ] `saveGame()` Hive 저장
  - [ ] `loadSavedGame()` Hive 복원
- [ ] **SettingsNotifier**
  - [ ] 설정 변경 → SharedPreferences 저장
  - [ ] 앱 시작 시 설정 로드
  - [ ] 사운드 토글 → SoundService 연동
  - [ ] 테마 변경 → ThemeProvider 연동
  - [ ] 로케일 변경 → LocaleProvider 연동
- [ ] **StatsNotifier**
  - [ ] 게임 완료 시 통계 업데이트
  - [ ] 난이도별 통계 분리 누적
  - [ ] 최고 점수 / 최단 시간 갱신
- [ ] **XPNotifier**
  - [ ] XP 추가 → 레벨 계산 → 레벨업 감지
  - [ ] 레벨업 시 칭호 자동 해금 체크

### 3.15 서비스 — Hint (`core/services/hint_service.dart`) — ~20개

- [ ] **힌트 전략 우선순위**
  - [ ] findLastInRow: 행에 1칸만 비어있을 때
  - [ ] findLastInCol: 열에 1칸만 비어있을 때
  - [ ] findLastInBlock: 블록에 1칸만 비어있을 때
  - [ ] findLastInVariantGroup: 변형 그룹에 1칸만 비어있을 때
  - [ ] findHiddenSingle: 후보 중 유일한 위치
  - [ ] findNakedSingle: 후보가 1개뿐인 셀
  - [ ] findNakedPair: 두 셀이 동일한 2개 후보
  - [ ] findPointingPair: 블록 내 후보가 한 행/열에만
  - [ ] fallback: 빈 셀에 정답 직접 제공
- [ ] **반환값 검증**
  - [ ] Hint.row, Hint.col, Hint.value 정확성
  - [ ] Hint.type 정확성
  - [ ] Hint.message (한국어) 비어있지 않음
- [ ] **보드 크기별**
  - [ ] 4x4 보드에서 힌트 동작
  - [ ] 16x16 보드에서 힌트 동작
- [ ] **변형별**
  - [ ] diagonal 보드에서 대각선 기반 힌트
  - [ ] killer 보드에서 케이지 기반 힌트
- [ ] **엣지 케이스**
  - [ ] 이미 완성된 보드 → null 반환
  - [ ] 모든 빈칸이 given → null 반환
  - [ ] 힌트 없음 (복잡한 보드) → fallback 사용

### 3.16 서비스 — Timer (`core/services/timer_service.dart`) — ~8개

- [ ] 타이머 시작 → 1초 간격 증가
- [ ] 타이머 일시정지 → 증가 멈춤
- [ ] 타이머 재개 → 증가 재개
- [ ] 타이머 리셋 → 0으로 초기화
- [ ] 타이머 포맷 (초 → mm:ss)
- [ ] 타임어택: 카운트다운 모드
- [ ] 타임어택: 0 도달 시 콜백
- [ ] dispose 시 Timer 정리

---

## 4. Widget Test 종합 체크리스트

### 4.1 UI 컴포넌트 — SudokuGrid — ~18개

- [ ] **기본 렌더링**
  - [ ] 9x9 그리드 정상 렌더링 (81셀)
  - [ ] 4x4 그리드 정상 렌더링 (16셀)
  - [ ] 6x6 그리드 정상 렌더링 (36셀)
  - [ ] 12x12 CustomPainter 렌더링
  - [ ] 16x16 CustomPainter 렌더링
  - [ ] given 셀 스타일 (볼드, 다크)
  - [ ] user-input 셀 스타일 (컬러)
  - [ ] error 셀 스타일 (빨강)
- [ ] **셀 선택/강조**
  - [ ] 셀 탭 → 선택 상태 활성화
  - [ ] 선택 셀 → 배경색 변경
  - [ ] 같은 행/열 → 관련 셀 하이라이트
  - [ ] 같은 블록 → 관련 셀 하이라이트
  - [ ] 같은 숫자 셀 → 숫자 하이라이트
  - [ ] 충돌 셀 → 충돌 하이라이트 (빨강 계열)
- [ ] **변형 시각 요소**
  - [ ] diagonal: 대각선 셀 배경 음영
  - [ ] windoku: 4개 윈도우 영역 배경
  - [ ] even-odd: 짝수 원 / 홀수 마름모 마커
  - [ ] killer: 점선 케이지 경계 + 합계 텍스트

### 4.2 UI 컴포넌트 — Numberpad — ~10개

- [ ] 1~N 버튼 렌더링 (N = boardSize)
- [ ] 버튼 탭 → `inputNumber()` 콜백
- [ ] 사용 완료 숫자 → 비활성(페이드) 스타일
- [ ] 숫자 우선 모드: 숫자 먼저 선택 → 셀 선택
- [ ] 4x4 보드 → 1~4 버튼만 표시
- [ ] 12x12 보드 → 1~12 버튼 (2행 배치)
- [ ] 16x16 보드 → 1~16 버튼 (2행 배치)
- [ ] 선택된 숫자 강조 표시
- [ ] 메모 모드에서 숫자 탭 → 노트 토글
- [ ] 게임 일시정지 상태 → 버튼 비활성

### 4.3 UI 컴포넌트 — Toolbar — ~12개

- [ ] 6개 도구 버튼 렌더링 (되돌리기, 지우기, 메모, 마킹, 힌트, 자동메모)
- [ ] 되돌리기 탭 → `undo()` 호출
- [ ] 지우기 탭 → `erase()` 호출
- [ ] 메모 토글 → 활성/비활성 상태 전환
- [ ] 마킹 토글 → 색상 팔레트 표시
- [ ] 마킹 색상 6종 선택 가능
- [ ] 힌트 탭 → `useHint()` 호출
- [ ] 힌트 잔여 수 뱃지 표시
- [ ] 힌트 0개 → 비활성 또는 보상형 광고 프롬프트
- [ ] 자동메모 탭 → `autoNotes()` 호출
- [ ] 히스토리 비어있을 때 되돌리기 비활성
- [ ] given 셀 선택 시 지우기 비활성

### 4.4 UI 컴포넌트 — 기타 — ~10개

- [ ] **GameHeader**: 타이머 표시 (mm:ss), 점수, 실수 카운터, 난이도 라벨
- [ ] **PauseOverlay**: 일시정지 시 보드 가림, 재개 버튼
- [ ] **DifficultyModal**: 5개 난이도 옵션, 선택 시 콜백
- [ ] **AnimatedCounter**: 점수 증가 애니메이션
- [ ] **AdBannerWidget**: 프리미엄 시 숨김, 로딩 실패 시 SizedBox.shrink
- [ ] **LoadingIndicator**: 퍼즐 생성 중 표시
- [ ] **BottomNavBar**: 3개 탭 (메인, 일일도전, 프로필) 활성 탭 강조
- [ ] **ToggleSetting**: 토글 스위치 on/off 동작
- [ ] **ThemePicker**: 6개 테마 미리보기 + 선택
- [ ] **LanguagePicker**: 한국어/영어 선택

### 4.5 화면 위젯 — 13개 화면 — ~40개

- [ ] **MainMenuScreen** (~5)
  - [ ] 레벨 뱃지 + 칭호 표시
  - [ ] 새 게임 버튼 → mode-select 네비게이션
  - [ ] 계속하기 카드 (저장된 게임 있을 때만 표시)
  - [ ] 일일도전 카드 (오늘 날짜 + 진행 상태)
  - [ ] 주간챌린지 카드 표시
- [ ] **ModeSelectScreen** (~5)
  - [ ] 게임 모드 선택 (classic / timeAttack)
  - [ ] 보드 크기 5종 표시 + 선택
  - [ ] 변형 7종 표시 + 9x9 전용 제약 (비활성)
  - [ ] 타임어택 선택 시 시간 옵션 표시
  - [ ] 다음 버튼 → 난이도 모달
- [ ] **GameScreen** (~4)
  - [ ] 그리드 + 넘버패드 + 툴바 + 헤더 구성
  - [ ] 일시정지 오버레이 동작
  - [ ] 게임 완료 시 complete 화면 전환
  - [ ] 자동저장 트리거 (30초)
- [ ] **CompleteScreen** (~4)
  - [ ] 점수/시간/등수 표시
  - [ ] XP 획득 + 레벨 진행률
  - [ ] 업적 달성 알림 팝업
  - [ ] 공유/새게임/홈 버튼 동작
- [ ] **DailyScreen** (~3)
  - [ ] 오늘의 도전 카드
  - [ ] 연속 달성 streak 표시
  - [ ] 캘린더 뷰 (완료 날짜 마킹)
- [ ] **ProfileScreen** (~3)
  - [ ] 레벨 + XP 진행률 바
  - [ ] 활성 칭호 선택 UI
  - [ ] 통계 요약 카드
- [ ] **StatsScreen** (~3)
  - [ ] 난이도별 탭 (5개)
  - [ ] 통계 카드 (게임수, 승률, 최고점수, 평균시간)
  - [ ] 시간 분포 차트 (TimeChartWidget)
- [ ] **AwardsScreen** (~2)
  - [ ] 업적 그리드 (잠금/해제 상태)
  - [ ] 칭호 목록 + 장착 기능
- [ ] **SettingsScreen** (~3)
  - [ ] 게임 설정 토글 (사운드, 진동 등)
  - [ ] UI 설정 (테마, 다크모드, 고대비)
  - [ ] 언어 설정 전환
- [ ] **HistoryScreen** (~2)
  - [ ] 게임 기록 리스트 (최대 200개)
  - [ ] 기록 카드 (난이도, 변형, 점수, 시간) + 재생 버튼
- [ ] **TutorialScreen** (~2)
  - [ ] 4x4 인터랙티브 그리드 렌더링
  - [ ] 단계별 힌트 박스 표시 + 입력 검증
- [ ] **PrintScreen** (~2)
  - [ ] 5가지 레이아웃 선택
  - [ ] 모범답안 토글 + 변형별 시각 요소 미리보기
- [ ] **RankingScreen** (~2)
  - [ ] 난이도별 등수 리스트
  - [ ] 현재 사용자 위치 강조

### 4.6 테마 적용 검증 (6종) — ~12개

- [ ] **라이트 모드 6종**
  - [ ] default 테마 색상 일치 (bgMain: #F0F6FF, primary: #2979FF)
  - [ ] ocean 테마 색상 일치
  - [ ] forest 테마 색상 일치
  - [ ] sunset 테마 색상 일치
  - [ ] lavender 테마 색상 일치
  - [ ] rose 테마 색상 일치
- [ ] **다크 모드 6종**
  - [ ] default 다크 테마 색상 일치 (bgMain: #1E1E30)
  - [ ] ocean 다크 테마
  - [ ] forest 다크 테마
  - [ ] sunset 다크 테마
  - [ ] lavender 다크 테마
  - [ ] rose 다크 테마

### 4.7 접근성 검증 (Semantics) — ~8개

- [ ] SudokuGrid 셀별 Semantics label (예: "행 3, 열 5, 값 7")
- [ ] Numberpad 버튼 Semantics label (예: "숫자 7 입력")
- [ ] Toolbar 버튼 Semantics label (예: "되돌리기", "힌트 사용")
- [ ] 점수/시간 Semantics liveRegion (업데이트 시 읽기)
- [ ] 모달 Semantics (난이도 선택 모달 focus trap)
- [ ] 네비게이션 Semantics (화면 제목 announce)
- [ ] 고대비 모드 → 텍스트/배경 대비 4.5:1 이상
- [ ] 색맹 모드 → 색상만으로 정보 전달 안 함 (아이콘/텍스트 보조)

### 4.8 반응형 레이아웃 — ~8개

- [ ] **폰 세로 모드** (360~428px 너비)
  - [ ] 그리드 화면 너비에 맞춤
  - [ ] 넘버패드 하단 배치
  - [ ] 툴바 그리드와 넘버패드 사이 배치
- [ ] **폰 가로 모드** (640~926px 너비)
  - [ ] 그리드 좌측 / 넘버패드+툴바 우측 사이드 레이아웃
- [ ] **태블릿 세로** (768~834px 너비)
  - [ ] 그리드 크게 + 하단 패드 넓게
  - [ ] 통계 화면 2열 카드
- [ ] **태블릿 가로** (1024~1366px 너비)
  - [ ] 사이드 패널 레이아웃 (그리드 + 사이드 패널)
  - [ ] 더 큰 셀 크기 + 넉넉한 여백
- [ ] **반응형 분기점**
  - [ ] LayoutBuilder 기반 breakpoint 동작 확인
  - [ ] 화면 회전 시 레이아웃 전환
  - [ ] 그리드 크기가 화면에 맞게 조정
  - [ ] 16x16 보드 태블릿에서 가독성 확인

### 4.9 Golden Test (스크린샷 비교) — ~20개

- [ ] **메인 화면 Golden**
  - [ ] 라이트/다크 x default 테마 (2개)
  - [ ] 저장된 게임 있을 때 / 없을 때 (2개)
- [ ] **게임 화면 Golden**
  - [ ] 9x9 standard 게임 중 (1개)
  - [ ] 9x9 killer 변형 (케이지 시각화) (1개)
  - [ ] 4x4 보드 (1개)
  - [ ] 16x16 보드 CustomPainter (1개)
  - [ ] 메모 표시 상태 (1개)
  - [ ] 마킹 색상 적용 상태 (1개)
  - [ ] 충돌 하이라이트 상태 (1개)
- [ ] **완료 화면 Golden** (1개)
- [ ] **모드 선택 화면 Golden** (1개)
- [ ] **설정 화면 Golden** (라이트/다크) (2개)
- [ ] **통계 화면 Golden** (시간 차트 포함) (1개)
- [ ] **업적 화면 Golden** (1개)
- [ ] **튜토리얼 화면 Golden** (1개)
- [ ] **인쇄 미리보기 Golden** (1개)
- [ ] **디바이스 프리셋별** (iPhone SE, iPad Pro) (2개)

---

## 5. Integration Test 종합 체크리스트

### 5.1 핵심 게임 플로우 (시작 → 풀기 → 완료) — ~15개

- [ ] **새 게임 시작 플로우**
  - [ ] 메인 → 새 게임 → 모드 선택 → 난이도 선택 → 게임 화면
  - [ ] classic 모드 + standard 변형 + 9x9 + normal 난이도
  - [ ] timeAttack 모드 + 시간 제한 선택 → 카운트다운 시작
  - [ ] 퍼즐 로딩 인디케이터 표시 → 게임 화면 전환
- [ ] **게임 플레이 플로우**
  - [ ] 셀 탭 → 숫자 입력 → 점수 증가
  - [ ] 오답 입력 → 실수 카운트 증가 + 셀 흔들림 애니메이션
  - [ ] 메모 모드 → 숫자 탭 → 노트 추가/제거
  - [ ] 되돌리기 → 이전 상태 복원
  - [ ] 힌트 사용 → 셀 자동 채우기 + 힌트 수 감소
- [ ] **게임 완료 플로우**
  - [ ] 모든 셀 정답 → 완료 화면 전환
  - [ ] 축포 애니메이션 표시
  - [ ] 최종 점수 + 소요 시간 + 등수 표시
  - [ ] XP 획득 + 레벨 진행률 업데이트
  - [ ] 업적 해금 팝업 (해당 시)
  - [ ] 새 게임 / 홈으로 버튼 동작

### 5.2 설정 변경 플로우 — ~10개

- [ ] 사운드 토글 → 효과음 재생/미재생
- [ ] 진동 토글 → 햅틱 피드백 발생/미발생
- [ ] 다크 모드 토글 → 즉시 테마 변경
- [ ] 다크 모드 자동 → 시스템 설정 따름
- [ ] 테마 변경 → 즉시 색상 변경 (게임 화면 포함)
- [ ] 고대비 모드 → 색상 대비 증가
- [ ] 언어 변경 (ko → en) → 모든 텍스트 전환
- [ ] 실수 제한 토글 → 3회 실수 시 게임 오버 (활성 시)
- [ ] 자동 실수 체크 토글 → 즉시 오답 표시 (활성 시)
- [ ] 숫자 우선 모드 → 입력 방식 전환

### 5.3 일일 도전 / 주간 챌린지 플로우 — ~8개

- [ ] **일일 도전**
  - [ ] 메인 → 일일도전 카드 탭 → 게임 시작
  - [ ] 오늘의 퍼즐 고유성 (시드 기반)
  - [ ] 완료 시 → streak 증가
  - [ ] 이미 완료한 날 → 재도전 불가 또는 재도전 가능 (설정)
  - [ ] 캘린더 뷰에서 완료 날짜 표시
- [ ] **주간 챌린지**
  - [ ] 메인 → 주간챌린지 카드 탭 → 게임 시작
  - [ ] 이번 주 변형/난이도 표시
  - [ ] 완료 시 → XP 보너스 (주간 배율)

### 5.4 저장/복원 플로우 — ~8개

- [ ] 게임 중 30초 자동저장 동작
- [ ] 앱 종료 → 재시작 → 메인 화면 "계속하기" 표시
- [ ] 계속하기 탭 → 저장된 게임 복원 (보드, 점수, 시간, 노트)
- [ ] 저장 후 새 게임 시작 → 이전 저장 데이터 덮어쓰기
- [ ] 게임 완료 → 저장 데이터 삭제 (계속하기 안 보임)
- [ ] 킬러 변형 게임 저장/복원 (케이지 데이터 포함)
- [ ] 마킹 상태 저장/복원 (cellColors)
- [ ] 노트 상태 저장/복원

### 5.5 업적 해금 플로우 — ~5개

- [ ] 첫 게임 완료 → "첫 승리" 업적 해금 팝업
- [ ] 실수 0 완료 → "퍼펙트 게임" 업적 해금
- [ ] 7일 연속 → "7일 연속" 업적 해금
- [ ] 프로필 → 업적 화면 → 해금 상태 확인
- [ ] 업적 기반 칭호 → 자동 해금 + 프로필에서 장착

### 5.6 인쇄 플로우 — ~5개

- [ ] 메인 → 인쇄 → 모드 선택 (forPrint) → 난이도 → 인쇄 화면
- [ ] 레이아웃 선택 (single, dual, quad, six, eight)
- [ ] 모범답안 토글 → 미리보기 업데이트
- [ ] 변형별 시각 요소 (killer 케이지, diagonal 배경)
- [ ] PDF 생성 + 공유 동작

### 5.7 보드 크기별 게임 플로우 — ~5개

- [ ] 4x4 게임: 시작 → 풀기 → 완료 (빠른 테스트)
- [ ] 6x6 게임: 시작 → 풀기 → 완료
- [ ] 9x9 게임: 시작 → 부분 풀기 → 저장 → 복원 → 완료
- [ ] 12x12 게임: Isolate 생성 → CustomPainter 렌더링 → 완료
- [ ] 16x16 게임: 진행률 표시 → CustomPainter 렌더링

### 5.8 변형별 게임 플로우 — ~10개

- [ ] standard: 기본 플로우
- [ ] diagonal: 대각선 강조 + 대각선 충돌 감지
- [ ] anti-knight: 나이트 이동 충돌 감지
- [ ] anti-king: 킹 이동 충돌 감지
- [ ] even-odd: 짝홀 마커 표시 + 입력 제약
- [ ] windoku: 윈도우 영역 배경 + 추가 제약
- [ ] killer: 케이지 점선 + 합계 표시 + 중복/합계 검증
- [ ] 변형 + 큰 보드 조합 (diagonal 9x9)
- [ ] 타임어택 + 변형 조합
- [ ] 일일 도전 + 요일별 변형

### 5.9 퍼즐 공유/가져오기 플로우 — ~5개

- [ ] 게임 완료 → 공유 버튼 → 이모지 그리드 텍스트 생성
- [ ] 퍼즐 공유 → URL 생성 → 클립보드 복사
- [ ] 딥링크 URL → 앱 열림 → 퍼즐 로드 → 게임 시작
- [ ] 퍼즐 가져오기 모달 → Base64 입력 → 디코딩 → 게임 시작
- [ ] 잘못된 퍼즐 데이터 → 에러 메시지 표시

### 5.10 에러 핸들링 — ~4개

- [ ] 퍼즐 생성 실패 → 재시도 또는 에러 메시지
- [ ] Hive Box 열기 실패 → 기본값 사용 + 경고
- [ ] 잘못된 딥링크 파라미터 → 메인 화면 fallback
- [ ] 타임어택 시간 초과 → 게임 오버 화면

---

## 6. 성능 테스트 체크리스트

### 6.1 앱 시작 시간

- [ ] Cold start (앱 최초 실행) < 2초 (Android mid-range)
- [ ] Cold start < 1.5초 (Android flagship)
- [ ] Cold start < 1초 (iOS)
- [ ] Warm start (백그라운드 복귀) < 500ms
- [ ] Hive Box 초기화 시간 측정 (100개 기록 시)
- [ ] Hive Box 초기화 시간 측정 (200개 기록 시)
- [ ] Provider 초기화 완료 시간 측정

### 6.2 그리드 렌더링 FPS

- [ ] 4x4 Widget 기반 렌더링 ≥ 60fps
- [ ] 6x6 Widget 기반 렌더링 ≥ 60fps
- [ ] 9x9 Widget 기반 렌더링 ≥ 60fps
- [ ] 12x12 CustomPainter 렌더링 ≥ 60fps
- [ ] 16x16 CustomPainter 렌더링 ≥ 60fps
- [ ] 셀 탭 → 강조 업데이트 < 16ms (1프레임)
- [ ] 숫자 입력 → 그리드 리페인트 < 16ms
- [ ] 메모 표시 → 그리드 리페인트 < 16ms
- [ ] 셀 웨이브 완료 애니메이션 jank 없음

### 6.3 퍼즐 생성 시간

- [ ] 4x4 easy: < 50ms (메인 스레드)
- [ ] 6x6 easy: < 100ms (메인 스레드)
- [ ] 9x9 easy: < 500ms (메인 스레드)
- [ ] 9x9 master: < 2초
- [ ] 9x9 killer: < 3초 (케이지 생성 포함)
- [ ] 12x12 normal: < 3초 (Isolate)
- [ ] 16x16 easy: < 5초 (Isolate)
- [ ] 16x16 master: < 10초 (Isolate + 진행률)
- [ ] Isolate 생성 오버헤드 < 50ms

### 6.4 메모리 사용량

- [ ] 게임 중 (9x9): < 80MB
- [ ] 게임 중 (16x16): < 120MB
- [ ] 게임 기록 200개 로드 시: < 50MB 추가
- [ ] 10개 게임 연속 플레이 후 메모리 안정 (누수 없음)
- [ ] Provider autoDispose 후 메모리 해제 확인
- [ ] 화면 전환 반복 (50회) 후 메모리 안정

### 6.5 배터리 소모율

- [ ] 30분 연속 게임 플레이 → 배터리 소모 < 5%
- [ ] 게임 일시정지 상태 → 배터리 소모 최소
- [ ] 화면 잠금 방지(wakelock) 해제 시 절전 전환

### 6.6 Isolate 성능 벤치마크

- [ ] Isolate.run() 단발성 호출 오버헤드 측정
- [ ] Isolate.spawn() 재사용 패턴 vs 매번 생성 비교
- [ ] 데이터 전송 크기별 지연 (Board 객체 크기)
- [ ] 16x16 퍼즐 생성 시 메인 스레드 UI 프레임 드롭 없음

---

## 7. 호환성 테스트 체크리스트

### 7.1 Android 버전별

- [ ] Android 7.0 (API 24) — 최소 지원 버전
- [ ] Android 8.0 (API 26)
- [ ] Android 10 (API 29)
- [ ] Android 12 (API 31) — Material You
- [ ] Android 13 (API 33) — 알림 권한
- [ ] Android 14 (API 34)
- [ ] Android 15 (API 35) — 타겟 API

### 7.2 iOS 버전별

- [ ] iOS 14 — 최소 지원 버전
- [ ] iOS 15
- [ ] iOS 16
- [ ] iOS 17
- [ ] iOS 18

### 7.3 화면 크기 (실제 디바이스 / 에뮬레이터)

- [ ] 5.0" (1080x1920) — 소형 Android
- [ ] 6.1" (1170x2532) — iPhone 13/14/15 표준
- [ ] 6.7" (1290x2796) — iPhone 15 Pro Max
- [ ] 7.9" (2048x1536) — iPad mini
- [ ] 10.2" (2160x1620) — iPad 기본
- [ ] 10.9" (2360x1640) — iPad Air
- [ ] 11.0" (2388x1668) — iPad Pro 11"
- [ ] 12.9" (2732x2048) — iPad Pro 12.9"

### 7.4 화면 해상도 / DPI

- [ ] mdpi (160dpi) — 저해상도 Android
- [ ] hdpi (240dpi)
- [ ] xhdpi (320dpi)
- [ ] xxhdpi (480dpi)
- [ ] xxxhdpi (640dpi) — 최신 플래그십

### 7.5 다크 모드 / 라이트 모드

- [ ] 라이트 모드 전체 화면 정상 표시
- [ ] 다크 모드 전체 화면 정상 표시
- [ ] 시스템 다크 모드 전환 시 즉시 반영 (auto 설정)
- [ ] 테마 6종 x 다크 모드 2종 = 12 조합 모두 확인

### 7.6 언어 (ko / en)

- [ ] 한국어: 모든 텍스트 올바른 번역 (~200개 키)
- [ ] 영어: 모든 텍스트 올바른 번역
- [ ] 런타임 전환 시 모든 화면 즉시 업데이트
- [ ] 긴 텍스트 오버플로 없음 (영어가 한국어보다 긴 경우)
- [ ] 숫자/날짜 포맷 로케일 적용

### 7.7 네트워크 상태

- [ ] 완전 오프라인: 모든 게임 기능 정상 (Phase 1~2)
- [ ] 오프라인: 광고 미표시 → 레이아웃 깨짐 없음
- [ ] 저속 네트워크 (3G): 광고 로딩 지연 → UI 블로킹 없음
- [ ] 네트워크 전환 (Wi-Fi → 셀룰러): 앱 안정
- [ ] 비행기 모드 → 해제: 광고 자동 재로드

---

## 8. 보안 테스트 체크리스트

### 8.1 로컬 데이터 보호

- [ ] Hive Box 데이터가 앱 전용 디렉토리에 저장
- [ ] 루팅/탈옥 기기에서 Hive 데이터 접근 시 암호화 적용 (선택)
- [ ] SharedPreferences 민감 데이터 없음 확인 (설정값만)
- [ ] 게임 데이터에 개인 식별 정보 없음

### 8.2 API 통신 보안 (Phase 3+)

- [ ] 모든 Firebase 통신 HTTPS
- [ ] Firebase Security Rules 적용 (Firestore, Auth)
- [ ] API 키 하드코딩 없음 (환경변수 / gradle.properties)
- [ ] 광고 SDK 통신 HTTPS

### 8.3 인증 토큰 안전 저장 (Phase 3+)

- [ ] Firebase Auth 토큰 flutter_secure_storage 사용
- [ ] 로그아웃 시 토큰 완전 삭제
- [ ] 토큰 만료 시 자동 갱신

### 8.4 입력값 검증

- [ ] 숫자 입력: 1~boardSize 범위만 허용
- [ ] 셀 좌표: 0~boardSize-1 범위만 허용
- [ ] 퍼즐 가져오기: Base64 디코딩 에러 핸들링
- [ ] 딥링크 파라미터: 비정상 값 → 기본값 fallback
- [ ] 설정값: 허용 범위 밖 → 기본값

### 8.5 앱 위변조 탐지

- [ ] ProGuard/R8 난독화 적용 (Android release)
- [ ] 비트코드 제거 확인 (iOS)
- [ ] 디버그 빌드 감지 → 테스트 광고 자동 사용
- [ ] 릴리스 빌드에서 DevTools 접근 차단

---

## 9. 접근성 테스트 체크리스트

### 9.1 TalkBack / VoiceOver 호환

- [ ] 모든 인터랙티브 요소에 Semantics label 존재
- [ ] SudokuGrid 셀: "행 {r}, 열 {c}, 값 {v}" (빈칸: "비어 있음")
- [ ] Numberpad: "숫자 {n} 입력" / "숫자 {n}, 모두 사용됨"
- [ ] Toolbar: "되돌리기", "지우기", "메모 모드 켜기" 등
- [ ] 화면 전환 시 새 화면 제목 announce
- [ ] 모달 열림/닫힘 시 focus 이동
- [ ] 점수/시간 변경 시 liveRegion announce
- [ ] 업적 팝업 → 스크린 리더 알림

### 9.2 색맹 모드

- [ ] 색상만으로 정보를 전달하지 않음 (충돌 → 색 + 밑줄/아이콘)
- [ ] 고대비 모드에서 충분한 대비 (WCAG AA: 4.5:1)
- [ ] given/userInput/error 구분이 색 외에 스타일로도 구분
- [ ] 셀 마킹 6색 → 색맹 모드에서 패턴/아이콘 보조

### 9.3 텍스트 크기 조절

- [ ] 시스템 텍스트 크기 "보통" → 정상
- [ ] 시스템 텍스트 크기 "크게" → 오버플로 없음
- [ ] 시스템 텍스트 크기 "매우 크게" → 핵심 기능 사용 가능
- [ ] 그리드 내 숫자: 텍스트 크기 조절 영향 없음 (셀 크기 기반)

### 9.4 터치 타겟 최소 크기

- [ ] 모든 버튼 최소 48x48dp (Material Design 가이드라인)
- [ ] Numberpad 버튼 ≥ 48x48dp
- [ ] Toolbar 아이콘 ≥ 48x48dp
- [ ] SudokuGrid 셀 (9x9): ≥ 36x36dp (작지만 수용 가능)
- [ ] SudokuGrid 셀 (16x16): ≥ 20x20dp → 줌 기능 필요 여부

### 9.5 키보드 네비게이션

- [ ] 물리 키보드 방향키로 셀 이동
- [ ] 숫자키로 숫자 입력
- [ ] Tab 키로 UI 요소 간 이동
- [ ] Enter 키로 버튼 활성화
- [ ] Escape 키로 모달 닫기
- [ ] 포커스 표시 (Focus ring) 명확

---

## 10. 스토어 심사 대비 테스트

### 10.1 Google Play 정책 준수

- [ ] 타겟 API 최신 (API 35)
- [ ] 64비트 지원 (arm64-v8a, x86_64)
- [ ] 백그라운드 위치 접근 없음
- [ ] 불필요한 권한 요청 없음
- [ ] 앱 번들(AAB) 형식 제출
- [ ] Deceptive behavior 없음 (광고/기능 설명 일치)
- [ ] User Data 정책 준수 (데이터 수집 최소화)
- [ ] Families Policy 비대상 확인 (어린이 타겟 아님)

### 10.2 App Store Review Guidelines 준수

- [ ] 최소 기능 제공 (단순 웹뷰 아닌 네이티브 기능)
- [ ] 앱 내 구매 항목 명확 설명
- [ ] 구독 자동 갱신 고지
- [ ] IPv6 네트워크 호환
- [ ] UIRequiredDeviceCapabilities 적절 설정
- [ ] App Transport Security (HTTPS) 준수
- [ ] 크래시/ANR 없음 (심사 시 자동 검사)

### 10.3 개인정보 처리방침 링크

- [ ] privacy.html URL 유효 확인
- [ ] 수집 데이터 항목 명시 (광고 ID 등)
- [ ] 데이터 사용 목적 명시
- [ ] 한국어/영어 버전 제공
- [ ] 스토어 등록 시 링크 설정

### 10.4 데이터 안전 선언 정확성

- [ ] **Google Play 데이터 안전**
  - [ ] 수집 데이터: 광고 ID (AdMob), 기기 정보 (Analytics — Phase 3)
  - [ ] 공유 데이터: 광고 네트워크에 광고 ID
  - [ ] 데이터 암호화: 전송 중 암호화 (HTTPS)
  - [ ] 데이터 삭제: 앱 삭제 시 로컬 데이터 삭제
- [ ] **Apple 개인정보 영양 라벨**
  - [ ] "데이터 수집 안 함" (Phase 1~2, 로컬 전용)
  - [ ] Phase 3+ 시 업데이트 필요 (Firebase Analytics)

### 10.5 광고 정책 준수 (COPPA, GDPR)

- [ ] GDPR 동의 폼 (UMP SDK) 표시 (EU 사용자)
- [ ] COPPA 비대상 확인 (13세 미만 타겟 아님)
- [ ] App Tracking Transparency (iOS 14+) 프롬프트
- [ ] 동의 거부 시 → 비개인화 광고 또는 광고 미표시
- [ ] 테스트 광고 ID → 프로덕션 ID 교체 확인

### 10.6 콘텐츠 등급 적절성

- [ ] IARC 콘텐츠 등급 신청 완료
- [ ] "모든 연령" / "4+" 등급 적합 확인
- [ ] 폭력/성적 콘텐츠 없음
- [ ] 인앱 구매 포함 표시
- [ ] 광고 포함 표시

---

## 11. 회귀 테스트 전략

### 11.1 Phase별 회귀 테스트 범위

| Phase 완료 시 | 회귀 테스트 범위 | 예상 시간 |
|-------------|---------------|----------|
| **Phase 1 완료** | 전체 Unit (335) + Widget (80) + Integration (45) | ~10분 |
| **Phase 2 완료** | Phase 1 전체 + Phase 2 전체 | ~15분 |
| **Phase 3 완료** | Phase 1~2 전체 + Phase 3 전체 + Firebase Mock | ~20분 |
| **Phase 4 완료** | Phase 1~3 전체 + Phase 4 전체 | ~25분 |

### 11.2 자동화 vs 수동 테스트 비율

| 테스트 유형 | 자동화 | 수동 | 근거 |
|-----------|--------|------|------|
| **Unit Test** | 100% | 0% | 순수 로직, 완전 자동화 |
| **Widget Test** | 95% | 5% | Golden 갱신 시 수동 확인 |
| **Integration Test** | 85% | 15% | 실기기 특이사항 수동 확인 |
| **성능 테스트** | 60% | 40% | 벤치마크 자동, 체감 성능 수동 |
| **호환성 테스트** | 40% | 60% | Firebase Test Lab + 실기기 수동 |
| **접근성 테스트** | 50% | 50% | Semantics 자동, 스크린 리더 수동 |
| **보안 테스트** | 30% | 70% | 도구 스캔 + 수동 점검 |
| **스토어 심사** | 10% | 90% | 주로 수동 점검 + 체크리스트 |

### 11.3 릴리스 전 체크리스트

- [ ] **코드 품질**
  - [ ] `flutter analyze` 경고 0개
  - [ ] 전체 테스트 Pass (Unit + Widget + Integration)
  - [ ] 커버리지 80%+ 확인
  - [ ] Golden test 일치 확인
- [ ] **기능 확인**
  - [ ] 핵심 게임 플로우 E2E 통과
  - [ ] 7종 변형 x 5 난이도 조합 확인
  - [ ] 5종 보드 크기 확인
  - [ ] 저장/복원 동작
  - [ ] 설정 영속성
- [ ] **성능 확인**
  - [ ] DevTools Timeline 프로파일링
  - [ ] 메모리 누수 검사 (Observatory)
  - [ ] 앱 시작 시간 측정
- [ ] **실기기 확인**
  - [ ] Android 실기기 1대+ 테스트
  - [ ] iOS 실기기 1대+ 테스트 (또는 TestFlight)
  - [ ] 태블릿 실기기 1대+ 테스트
- [ ] **스토어 준비**
  - [ ] 스크린샷 최신 버전
  - [ ] 릴리스 노트 작성
  - [ ] 버전 번호 범프

---

## 12. 테스트 메트릭스 및 리포팅

### 12.1 커버리지 리포트 생성 (lcov)

- [ ] `flutter test --coverage` → `coverage/lcov.info` 생성
- [ ] `genhtml` 또는 `lcov` 도구로 HTML 리포트 생성
- [ ] 디렉토리별 커버리지 확인
  - [ ] `core/engine/` ≥ 90%
  - [ ] `core/models/` ≥ 90%
  - [ ] `core/services/` ≥ 85%
  - [ ] `core/providers/` ≥ 80%
  - [ ] `core/storage/` ≥ 80%
  - [ ] `features/` ≥ 70%
- [ ] CI 파이프라인에서 자동 생성 + 아티팩트 업로드
- [ ] codecov 또는 coveralls 뱃지 설정

### 12.2 테스트 실행 시간 기준

| 테스트 레벨 | 최대 허용 시간 | 초과 시 조치 |
|-----------|-------------|-----------|
| **Unit Test 전체** | < 30초 | 느린 테스트 분리 |
| **Widget Test 전체** | < 2분 | Golden 테스트 병렬화 |
| **Integration Test 전체** | < 10분 | 시나리오 최적화 |
| **개별 Unit Test** | < 100ms | Mock 추가 또는 로직 분리 |
| **개별 Widget Test** | < 2초 | pump 횟수 최소화 |
| **개별 Integration Test** | < 30초 | 불필요한 대기 제거 |
| **CI 전체 파이프라인** | < 15분 | 병렬 Job 활용 |

### 12.3 Pass / Fail 대시보드

- [ ] GitHub Actions 워크플로우 상태 배지 (README)
- [ ] 테스트 결과 요약 (pass/fail/skip 수)
- [ ] 실패 테스트 스택 트레이스 자동 수집
- [ ] Flaky test 추적 (동일 테스트 3회 중 1회 이상 실패)
- [ ] 주간 테스트 리포트 자동 생성 (선택)

### 12.4 결함 추적 프로세스

| 단계 | 내용 |
|------|------|
| **발견** | CI 실패, 수동 테스트, 사용자 리포트 |
| **등록** | GitHub Issues에 라벨(`bug`, `P0~P3`) 부착 |
| **분류** | P0(크래시)=즉시, P1(기능 불가)=1일, P2(비정상)=3일, P3(개선)=백로그 |
| **수정** | PR + 테스트 추가 (재발 방지) |
| **검증** | PR 리뷰 + CI 통과 + 수동 확인 |
| **배포** | 핫픽스(P0~P1) 또는 다음 릴리스(P2~P3) |

---

## 13. 웹앱 Playwright 테스트 매핑

### 13.1 현재 웹앱 Playwright E2E → Flutter 테스트 매핑 표

| 웹앱 Playwright 파일 | 테스트 수 | Flutter Unit | Flutter Widget | Flutter Integration | 비고 |
|---------------------|----------|-------------|---------------|-------------------|------|
| `01-navigation.spec.js` | ~15 | — | 5 | 5 | GoRouter + BottomNavBar |
| `02-game-basics.spec.js` | ~20 | 10 | 5 | 5 | Solver/Generator Unit + GameScreen |
| `03-input-and-tools.spec.js` | ~25 | 10 | 8 | 5 | Validator Unit + Toolbar Widget |
| `04-game-completion.spec.js` | ~15 | 8 | 4 | 3 | Scorer Unit + CompleteScreen |
| `05-persistence.spec.js` | ~10 | 8 | — | 5 | Hive Storage Unit + Save/Load E2E |
| `06-screens.spec.js` | ~15 | — | 10 | 3 | 각 화면 Widget |
| `07-dark-mode.spec.js` | ~8 | — | 6 | 2 | 테마 Widget + Golden |
| `08-keyboard.spec.js` | ~12 | — | 6 | 3 | 키보드 입력 Widget |
| `09-enhanced-ui.spec.js` | ~10 | — | 6 | 2 | 애니메이션 Widget |
| `10-mode-select.spec.js` | ~12 | — | 5 | 3 | ModeSelectScreen Widget |
| `11-time-attack.spec.js` | ~8 | 4 | 2 | 2 | Timer Unit + TimeAttack E2E |
| `12-multi-size.spec.js` | ~10 | 8 | 4 | 5 | BoardConfig Unit + Grid Widget |
| `13-scorer-timer.spec.js` | ~10 | 10 | — | 2 | Scorer Unit |
| `14-game-history.spec.js` | ~12 | 6 | 4 | 3 | GameRecord Unit + History Widget |
| `15-replay-mode.spec.js` | ~5 | 2 | 2 | 2 | 리플레이 로직 |
| `16-daily-future.spec.js` | ~8 | 6 | — | 3 | DailySeed Unit + Daily E2E |
| `17-print-screen.spec.js` | ~10 | 3 | 4 | 3 | PDF Unit + Print Widget |
| `18-integration.spec.js` | ~15 | — | — | 10 | 전체 플로우 Integration |
| `19-diagonal-variant.spec.js` | ~22 | 10 | 4 | 3 | DiagonalVariant Unit |
| `20-anti-knight.spec.js` | ~10 | 6 | 2 | 2 | AntiKnightVariant Unit |
| `20-auto-notes.spec.js` | ~8 | 5 | 2 | 1 | AutoNotes 로직 Unit |
| `20-cell-marking.spec.js` | ~8 | 3 | 4 | 1 | Marking Widget |
| `20-streak.spec.js` | ~6 | 4 | — | 2 | Streak 로직 Unit |
| `21-anti-king.spec.js` | ~10 | 6 | 2 | 2 | AntiKingVariant Unit |
| `21-auto-mistake.spec.js` | ~6 | 4 | 2 | 1 | AutoCheck 로직 |
| `22-animations.spec.js` | ~8 | — | 6 | 1 | 애니메이션 Widget |
| `22-even-odd.spec.js` | ~10 | 6 | 3 | 2 | EvenOddVariant Unit |
| `22-share-result.spec.js` | ~8 | 5 | 2 | 2 | Share Service Unit |
| `22-windoku.spec.js` | ~10 | 6 | 3 | 2 | WindokuVariant Unit |
| `22-xp-system.spec.js` | ~12 | 10 | 2 | 2 | XP Service Unit |
| `23-time-chart.spec.js` | ~5 | — | 3 | 1 | TimeChart Widget |
| `23-titles.spec.js` | ~8 | 6 | 2 | 1 | Title Service Unit |
| `23-weekly-challenge.spec.js` | ~8 | 5 | — | 3 | WeeklySeed Unit + E2E |
| `24-accessibility.spec.js` | ~10 | — | 6 | 2 | Semantics Widget |
| `24-daily-calendar.spec.js` | ~6 | 2 | 3 | 1 | Calendar Widget |
| `24-i18n.spec.js` | ~10 | 4 | 4 | 2 | ARB 로드 + 전환 |
| `24-progress.spec.js` | ~5 | 3 | 2 | 1 | 진행률 표시 |
| `24-pwa.spec.js` | ~5 | — | — | — | 해당 없음 (네이티브 앱) |
| `24-sound.spec.js` | ~8 | 4 | 2 | 1 | SoundService Unit |
| `24-stats-filter.spec.js` | ~8 | 4 | 3 | 1 | Stats Widget |
| `25-puzzle-share.spec.js` | ~10 | 6 | 2 | 2 | PuzzleShare Unit |
| `25-tutorial.spec.js` | ~8 | 2 | 4 | 2 | Tutorial Widget |
| `26-hints.spec.js` | ~15 | 12 | 2 | 2 | HintService Unit |
| `26-killer.spec.js` | ~15 | 10 | 3 | 2 | KillerVariant Unit |
| `27-print-variants.spec.js` | ~18 | 5 | 6 | 3 | 변형 인쇄 Widget |
| **합계** | **~427** | **~221** | **~153** | **~111** | — |

### 13.2 커버리지 갭 분석

| 영역 | 웹앱 E2E 커버리지 | Flutter 테스트 커버리지 | 갭 |
|------|------------------|---------------------|-----|
| **코어 엔진** | 간접 테스트 (UI 통해) | **직접 Unit Test** | 개선 (더 세밀) |
| **변형 규칙** | 6종 E2E | **Unit + Widget + Integration** | 개선 |
| **보드 크기** | 기본 테스트 | **크기별 독립 테스트** | 개선 |
| **데이터 직렬화** | 간접 (저장/로드) | **TypeAdapter 직접 테스트** | 신규 |
| **Provider 로직** | 없음 (웹앱은 직접 DOM) | **Notifier Unit Test** | 신규 |
| **접근성** | 기본 확인 | **Semantics Widget Test** | 개선 |
| **성능** | 없음 | **벤치마크 테스트** | 신규 |
| **PWA / SW** | 있음 | **해당 없음** (네이티브) | 제거 |
| **네이티브 기능** | 없음 | **햅틱/wakelock/AdMob** | 신규 |
| **Golden Test** | 스크린샷 없음 | **스크린샷 비교** | 신규 |

**주요 개선점**:
1. 코어 엔진을 UI 없이 독립적으로 테스트 → 결함 조기 발견
2. TypeAdapter 직렬화 테스트 → 데이터 손실 방지
3. Provider 로직 단위 테스트 → 상태 관리 버그 방지
4. Golden test → 시각적 회귀 자동 감지
5. 성능 벤치마크 → 대형 보드 성능 보장

---

## 14. 총 테스트 수량 요약

### 14.1 Phase별, 레벨별 테스트 수

| Phase | Unit | Widget | Integration | 소계 |
|-------|------|--------|-------------|------|
| **Phase 1 (MVP)** | 220 | 80 | 45 | **345** |
| **Phase 2 (기능 강화)** | 45 | 25 | 15 | **85** |
| **Phase 3 (소셜/수익화)** | 50 | 25 | 18 | **93** |
| **Phase 4 (고급 기능)** | 20 | 10 | 7 | **37** |
| **합계** | **335** | **140** | **85** | **560** |

### 14.2 Phase 1 상세 분류

| 테스트 영역 | Unit | Widget | Integration | 소계 |
|-----------|------|--------|-------------|------|
| Solver | 30 | — | — | 30 |
| Validator | 30 | — | — | 30 |
| Generator | 25 | — | — | 25 |
| Scorer | 20 | — | — | 20 |
| Variant Rules | 45 | — | — | 45 |
| Board 모델 | 25 | — | — | 25 |
| 기타 모델 | 15 | — | — | 15 |
| Hint Service | 20 | — | — | 20 |
| Timer Service | 8 | — | — | 8 |
| XP Service | 18 | — | — | 18 |
| Achievement Service | 18 | — | — | 18 |
| Title Service | 10 | — | — | 10 |
| Seed Service | 12 | — | — | 12 |
| Share Service | 12 | — | — | 12 |
| Hive Storage | 15 | — | — | 15 |
| Provider (Notifier) | 20 | — | — | 20 |
| SudokuGrid | — | 18 | — | 18 |
| Numberpad | — | 10 | — | 10 |
| Toolbar | — | 12 | — | 12 |
| 기타 UI | — | 10 | — | 10 |
| 화면 Widget | — | 40 | — | 40 |
| 테마/접근성/반응형 | — | 28 | — | 28 |
| Golden Test | — | 20 | — | 20 |
| 게임 플로우 E2E | — | — | 15 | 15 |
| 설정 플로우 | — | — | 10 | 10 |
| 일일/주간 플로우 | — | — | 8 | 8 |
| 저장/복원 | — | — | 8 | 8 |
| 보드/변형별 | — | — | 15 | 15 |
| 기타 E2E | — | — | 14 | 14 |
| **소계** | **323** | **138** | **70** | **531** |

> Phase 1이 가장 많은 테스트를 포함 (전체의 약 62%)

### 14.3 Phase 2 상세 분류

| 테스트 영역 | Unit | Widget | Integration | 소계 |
|-----------|------|--------|-------------|------|
| AI 힌트 전략 설명 | 15 | 5 | 3 | 23 |
| 데일리/위클리 미션 | 12 | 6 | 4 | 22 |
| 변형별 튜토리얼 | 5 | 8 | 3 | 16 |
| 릴레이 모드 | 5 | 2 | 2 | 9 |
| 소셜 공유 카드 | 4 | 2 | 1 | 7 |
| 접근성 강화 | 2 | 4 | 1 | 7 |
| 푸시 알림 | 2 | — | 1 | 3 |
| **소계** | **45** | **27** | **15** | **87** |

### 14.4 Phase 3 상세 분류

| 테스트 영역 | Unit | Widget | Integration | 소계 |
|-----------|------|--------|-------------|------|
| Apple/Google 로그인 | 8 | 4 | 3 | 15 |
| 클라우드 동기화 | 10 | 3 | 4 | 17 |
| 글로벌 리더보드 | 8 | 5 | 3 | 16 |
| 프리미엄 구독 | 6 | 4 | 2 | 12 |
| 인앱 결제 | 4 | 2 | 2 | 8 |
| 시즌 시스템 | 6 | 3 | 2 | 11 |
| 친구 시스템 | 4 | 3 | 2 | 9 |
| 홈 화면 위젯 | 2 | — | — | 2 |
| 컬렉션 시스템 | 2 | 1 | — | 3 |
| **소계** | **50** | **25** | **18** | **93** |

### 14.5 Phase 4 상세 분류

| 테스트 영역 | Unit | Widget | Integration | 소계 |
|-----------|------|--------|-------------|------|
| 실시간 1:1 대전 | 5 | 3 | 3 | 11 |
| Thermo 변형 | 4 | 2 | 1 | 7 |
| Arrow 변형 | 4 | 2 | 1 | 7 |
| Sandwich 변형 | 4 | 2 | 1 | 7 |
| Fog of War | 3 | 2 | 1 | 6 |
| 배틀패스 | 2 | 1 | — | 3 |
| 토너먼트 | 2 | 1 | — | 3 |
| 전략 백과사전 | 2 | 1 | — | 3 |
| **소계** | **26** | **14** | **7** | **47** |

### 14.6 예상 실행 시간

| 테스트 레벨 | 테스트 수 | 개별 평균 | 총 시간 |
|-----------|---------|---------|--------|
| **Unit Test** | 335 | ~10ms | ~3초 |
| **Widget Test** | 140 | ~200ms | ~28초 |
| **Integration Test** | 85 | ~15초 | ~21분 |
| **Golden Test** | 20 | ~3초 | ~1분 |
| **합계** | **560+20** | — | **~23분** |

> CI 전체 파이프라인 (분석 + 테스트 + 빌드): ~15분 (병렬 실행 시)

### 14.7 최종 요약

```
┌──────────────────────────────────────────────────┐
│          총 예상 테스트 수: ~560개                  │
│                                                    │
│  Unit Test:        335개 (60%)  ← 코어 엔진 중심   │
│  Widget Test:      140개 (25%)  ← UI 컴포넌트      │
│  Integration Test:  85개 (15%)  ← E2E 시나리오     │
│                                                    │
│  Phase 1 (MVP):     345개 (62%)                    │
│  Phase 2 (강화):      85개 (15%)                    │
│  Phase 3 (소셜):      93개 (17%)                    │
│  Phase 4 (고급):      37개 ( 6%)                    │
│                                                    │
│  커버리지 목표: 전체 80%+ (코어 90%+)               │
│  CI 실행 시간: ~15분 (병렬)                         │
│  자동화 비율: ~88%                                  │
│                                                    │
│  + 성능 테스트:    ~25개 (별도 벤치마크)             │
│  + 호환성 테스트:  ~30개 (Firebase Test Lab)        │
│  + 접근성 테스트:  ~15개 (수동 포함)                │
│  + 보안 테스트:    ~15개 (주로 수동)                │
│  + 스토어 심사:    ~20개 (주로 수동)                │
│                                                    │
│  비기능 테스트 포함 총계: ~665개                     │
└──────────────────────────────────────────────────┘
```

---

**문서 끝**
