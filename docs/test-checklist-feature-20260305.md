# 스도쿠 리그(Sudoku League) Flutter 앱 - 기능별 테스트 체크리스트

**작성일**: 2026-03-05
**버전**: 1.0
**참고 문서**:
- `docs/feature-review-20260305.md` (최종 기능 목록)
- `docs/design-flutter-app-20260305.md` (Flutter 상세 설계)
- `docs/research-flutter-implementation-20260305.md` (구현 사례)

---

## 목차

1. [테스트 개요](#1-테스트-개요)
2. [Phase 1: MVP 테스트](#2-phase-1-mvp-테스트)
3. [Phase 2: 기능 강화 테스트](#3-phase-2-기능-강화-테스트)
4. [Phase 3: 소셜/수익화 테스트](#4-phase-3-소셜수익화-테스트)
5. [Phase 4: 고급 기능 테스트](#5-phase-4-고급-기능-테스트)
6. [웹앱 Playwright 테스트 매핑](#6-웹앱-playwright-테스트-매핑)
7. [테스트 데이터 및 Fixture](#7-테스트-데이터-및-fixture)

---

## 1. 테스트 개요

### 1.1 테스트 피라미드

```
                    +----------+
                    | Integr.  |  15%  (~84개)
                    |  Test    |
                +---+----------+---+
                |   Widget Test    |  25%  (~140개)
            +---+------------------+---+
            |       Unit Test          |  60%  (~336개)
            +--------------------------+
            총 예상 테스트: ~560개
```

### 1.2 Phase별 테스트 수량

| Phase | Unit | Widget | Integration | 합계 |
|-------|------|--------|-------------|------|
| **Phase 1: MVP** | 210 | 80 | 40 | **330** |
| **Phase 2: 기능 강화** | 50 | 25 | 15 | **90** |
| **Phase 3: 소셜/수익화** | 46 | 25 | 19 | **90** |
| **Phase 4: 고급 기능** | 30 | 10 | 10 | **50** |
| **합계** | **336** | **140** | **84** | **560** |

### 1.3 테스트 도구 및 라이브러리

| 도구 | 용도 |
|------|------|
| `flutter_test` | Unit + Widget 테스트 |
| `mockito` / `mocktail` | 의존성 모킹 |
| `integration_test` | E2E Integration 테스트 |
| `riverpod_test` | Provider 상태 테스트 |
| `golden_toolkit` | 위젯 골든 파일 스냅샷 (선택) |

### 1.4 테스트 파일 네이밍 규칙

```
test/
├── core/
│   ├── engine/
│   │   ├── solver_test.dart
│   │   ├── generator_test.dart
│   │   ├── validator_test.dart
│   │   ├── scorer_test.dart
│   │   ├── board_config_test.dart
│   │   └── variants/
│   │       ├── standard_variant_test.dart
│   │       ├── diagonal_variant_test.dart
│   │       └── ...
│   ├── models/
│   │   ├── board_test.dart
│   │   ├── cell_test.dart
│   │   └── ...
│   ├── services/
│   │   ├── hint_service_test.dart
│   │   ├── xp_service_test.dart
│   │   └── ...
│   └── storage/
│       └── storage_service_test.dart
├── features/
│   ├── game/
│   │   ├── widgets/
│   │   │   ├── sudoku_grid_test.dart
│   │   │   ├── numberpad_test.dart
│   │   │   └── toolbar_test.dart
│   │   └── providers/
│   │       ├── game_notifier_test.dart
│   │       └── highlight_provider_test.dart
│   ├── main_menu/
│   │   └── main_menu_screen_test.dart
│   └── ...
└── integration_test/
    ├── new_game_flow_test.dart
    ├── daily_challenge_flow_test.dart
    └── ...
```

---

## 2. Phase 1: MVP 테스트

### 2.1 코어 엔진 테스트

---

### [P1-01] 퍼즐 생성/풀이/검증 엔진

#### Unit Tests

- [ ] **Solver 테스트** (`test/core/engine/solver_test.dart`) — 30개
  - [ ] 빈 9x9 보드를 완전히 풀 수 있는지 검증
  - [ ] 사전 채워진 보드에서 나머지를 올바르게 풀기
  - [ ] 유일해가 있는 퍼즐에서 정확한 솔루션 반환
  - [ ] 해가 없는 보드에서 null 반환
  - [ ] 4x4 보드 풀이
  - [ ] 6x6 보드 풀이 (2x3 블록)
  - [ ] 9x9 보드 풀이
  - [ ] 12x12 보드 풀이 (3x4 블록)
  - [ ] 16x16 보드 풀이 (4x4 블록)
  - [ ] getCandidates(): 특정 셀의 후보 숫자 집합 반환
  - [ ] getCandidates(): 행/열/블록 제약 반영
  - [ ] getCandidates(): 변형 제약(diagonal 등) 반영
  - [ ] countSolutions(): 유일해 퍼즐에서 1 반환
  - [ ] countSolutions(): 복수해 퍼즐에서 2 이상 반환
  - [ ] countSolutions(): limit 파라미터 동작 검증
  - [ ] MRV 휴리스틱: 후보가 가장 적은 셀 우선 선택 검증
  - [ ] diagonal 변형 보드 풀이
  - [ ] anti-knight 변형 보드 풀이
  - [ ] anti-king 변형 보드 풀이
  - [ ] even-odd 변형 보드 풀이
  - [ ] windoku 변형 보드 풀이
  - [ ] killer 변형 보드 풀이 (cage 합계 제약)
  - [ ] 대형 보드(16x16) 성능: 10초 이내 풀이 완료
  - [ ] 이미 완성된 보드 입력 시 그대로 반환
  - [ ] 충돌 있는 보드 입력 시 null 반환
  - [ ] boardSize와 blockSize 불일치 시 에러 처리
  - [ ] 빈 셀이 없는 유효 보드 → 솔루션 = 입력
  - [ ] 숫자 범위 초과 입력 시 무시/에러
  - [ ] 변형별 getExtraCells 연동 확인
  - [ ] 시드 기반 결정론적 풀이 순서 (일일도전용)

- [ ] **Generator 테스트** (`test/core/engine/generator_test.dart`) — 20개
  - [ ] easy 난이도 퍼즐 생성: 빈 셀 수 범위 확인
  - [ ] normal 난이도 퍼즐 생성
  - [ ] hard 난이도 퍼즐 생성
  - [ ] expert 난이도 퍼즐 생성
  - [ ] master 난이도 퍼즐 생성
  - [ ] 생성된 퍼즐이 유일해를 가지는지 검증
  - [ ] 4x4 보드 생성 + 유일해 검증
  - [ ] 6x6 보드 생성 + 유일해 검증
  - [ ] 9x9 보드 생성 + 유일해 검증
  - [ ] 12x12 보드 생성 + 유일해 검증
  - [ ] 16x16 보드 생성 + 유일해 검증
  - [ ] diagonal 변형 퍼즐 생성 + 유일해 검증
  - [ ] killer 변형: cage 생성 (2~4셀, BFS 기반)
  - [ ] killer 변형: cage 합계가 솔루션과 일치
  - [ ] even-odd 변형: evenOddMap 생성 검증
  - [ ] 시드 기반 생성: 동일 시드 → 동일 퍼즐
  - [ ] 시드 없음: 매번 다른 퍼즐
  - [ ] given 배열: 빈 셀은 false, 채워진 셀은 true
  - [ ] solution 배열: 모든 셀 1~N 채워짐
  - [ ] 잘못된 난이도 문자열 시 기본값(normal) 적용

- [ ] **Validator 테스트** (`test/core/engine/validator_test.dart`) — 30개
  - [ ] validateMove(): 정답 입력 시 correct 반환
  - [ ] validateMove(): 오답 입력 시 wrong 반환
  - [ ] validateMove(): given 셀에 입력 시 거부
  - [ ] checkConflicts(): 같은 행 충돌 감지
  - [ ] checkConflicts(): 같은 열 충돌 감지
  - [ ] checkConflicts(): 같은 블록 충돌 감지
  - [ ] checkConflicts(): 충돌 없을 때 빈 리스트
  - [ ] checkConflicts(): diagonal 변형 — 주대각선 충돌
  - [ ] checkConflicts(): diagonal 변형 — 부대각선 충돌
  - [ ] checkConflicts(): anti-knight 변형 — 나이트 이동 충돌
  - [ ] checkConflicts(): anti-king 변형 — 킹 이동 충돌
  - [ ] checkConflicts(): even-odd 변형 — 짝홀 위반
  - [ ] checkConflicts(): windoku 변형 — 윈도우 영역 충돌
  - [ ] checkConflicts(): killer 변형 — cage 내 중복 숫자
  - [ ] checkConflicts(): killer 변형 — cage 합계 초과
  - [ ] checkConflicts(): 여러 규칙 동시 위반 시 모든 충돌 셀 반환
  - [ ] isBoardComplete(): 완성된 보드 → true
  - [ ] isBoardComplete(): 빈 셀 있으면 → false
  - [ ] isBoardComplete(): 오답 셀 있으면 → false
  - [ ] 4x4 보드 검증
  - [ ] 6x6 보드 검증 (2x3 블록)
  - [ ] 9x9 보드 검증
  - [ ] 12x12 보드 검증 (3x4 블록)
  - [ ] 16x16 보드 검증 (4x4 블록)
  - [ ] 경계 셀(0,0), (N-1,N-1) 검증
  - [ ] 빈 셀(value=0) 충돌 체크 무시
  - [ ] extraData(evenOddMap, cages) 누락 시 기본 동작
  - [ ] 행 완성 시 충돌 없음 확인
  - [ ] 블록 경계 셀에서 인접 블록과의 독립성 확인
  - [ ] 변형 + 보드 크기 조합별 검증 (9x9 diagonal 등)

- [ ] **Scorer 테스트** (`test/core/engine/scorer_test.dart`) — 15개
  - [ ] calculateCellScore(): easy 난이도 기본 점수
  - [ ] calculateCellScore(): master 난이도 기본 점수
  - [ ] calculateCellScore(): 메모 사용 시 감점
  - [ ] calculateCellScore(): 시간에 따른 점수 감소
  - [ ] calculateCompletionBonus(): 실수 0회 최대 보너스
  - [ ] calculateCompletionBonus(): 실수 증가에 따른 보너스 감소
  - [ ] calculateCompletionBonus(): 빠른 완료 시간 보너스
  - [ ] calculateCompletionBonus(): 난이도별 배율 적용
  - [ ] calculateTimeAttackBonus(): 남은 시간 비례 보너스
  - [ ] calculateTimeAttackBonus(): 시간 초과 시 0점
  - [ ] calculateTimeAttackBonus(): 실수에 따른 감점
  - [ ] 총점 = 셀 점수 합 + 완료 보너스 + 타임어택 보너스
  - [ ] 음수 점수 방지 (최소 0)
  - [ ] 난이도 문자열별 매핑 정확성 (easy~master)
  - [ ] 힌트 사용 시 해당 셀 점수 0

- [ ] **BoardConfig 테스트** (`test/core/engine/board_config_test.dart`) — 5개
  - [ ] 4x4 → blockSize(2,2) 매핑
  - [ ] 6x6 → blockSize(2,3) 매핑
  - [ ] 9x9 → blockSize(3,3) 매핑
  - [ ] 12x12 → blockSize(3,4) 매핑
  - [ ] 16x16 → blockSize(4,4) 매핑

---

### [P1-02] Board 상태 관리

#### Unit Tests

- [ ] **Board 모델 테스트** (`test/core/models/board_test.dart`) — 25개
  - [ ] Board 생성: 기본값 초기화 (score=0, mistakes=0, hints=3)
  - [ ] Board.fromPuzzle(): Puzzle 데이터에서 Board 생성
  - [ ] cells 직접 수정 불가 (불변성 검증)
  - [ ] copyWith(): 부분 필드 변경
  - [ ] JSON 직렬화: toJson() → 모든 필드 포함
  - [ ] JSON 역직렬화: fromJson() → 원본과 동일
  - [ ] 직렬화 → 역직렬화 라운드트립 무결성
  - [ ] notes 추가: 특정 셀에 후보 숫자 추가
  - [ ] notes 제거: 특정 셀의 특정 후보 제거
  - [ ] notes 토글: 있으면 제거, 없으면 추가
  - [ ] history 엔트리 push
  - [ ] history undo: 이전 상태 복원
  - [ ] history 빈 스택에서 undo 시 무동작
  - [ ] cellColors 마킹 설정/해제
  - [ ] evenOddMap nullable 처리
  - [ ] cages nullable 처리
  - [ ] gameOver 플래그 설정
  - [ ] dailyDate 설정 시 일일도전 모드 식별
  - [ ] mode: classic vs timeAttack 구분
  - [ ] getNumberCount(): 특정 숫자 사용 횟수
  - [ ] 빈 셀 개수 계산
  - [ ] difficulty 문자열 유지
  - [ ] variant 문자열 유지
  - [ ] boardSize/blockSize 일관성
  - [ ] elapsedSeconds 업데이트

- [ ] **Cell 모델 테스트** (`test/core/models/cell_test.dart`) — 8개
  - [ ] Cell 생성: row, col, value, state 초기화
  - [ ] CellState.empty: value=0
  - [ ] CellState.given: 수정 불가 상태
  - [ ] CellState.userInput: 사용자 입력 상태
  - [ ] CellState.error: 오류 상태
  - [ ] notes: Set<int> 연필자국
  - [ ] colorIndex: 마킹 색상 (0=없음)
  - [ ] equality: 동일 row/col/value → 동일 객체

- [ ] **HistoryEntry 모델 테스트** (`test/core/models/history_entry_test.dart`) — 5개
  - [ ] input 타입 엔트리 생성
  - [ ] erase 타입 엔트리 생성
  - [ ] note 타입 엔트리 생성 (이전/이후 notes 저장)
  - [ ] color 타입 엔트리 생성
  - [ ] 직렬화/역직렬화 라운드트립

#### Widget Tests

- [ ] **GameNotifier Provider 테스트** (`test/features/game/providers/game_notifier_test.dart`) — 15개
  - [ ] 초기 상태: GameState.empty()
  - [ ] newGame(): 퍼즐 생성 후 상태 업데이트
  - [ ] selectCell(): selectedCell 변경 + 하이라이트 갱신
  - [ ] inputNumber(): 정답 입력 → 점수 증가
  - [ ] inputNumber(): 오답 입력 → 실수 카운트 증가
  - [ ] inputNumber(): given 셀에 입력 거부
  - [ ] toggleNoteMode(): noteMode 토글
  - [ ] erase(): 선택 셀 값 삭제
  - [ ] undo(): 마지막 동작 되돌리기
  - [ ] useHint(): 힌트 적용 + 힌트 카운트 감소
  - [ ] autoNotes(): 빈 셀에 후보 자동 입력
  - [ ] pause()/resume(): isPaused 토글
  - [ ] saveGame(): StorageService 호출 검증
  - [ ] loadSavedGame(): 저장된 상태 복원
  - [ ] 보드 완성 시 gameOver=true + 완료 이벤트 발생

---

### [P1-03] 7종 변형 규칙 + 레지스트리

#### Unit Tests

- [ ] **VariantRegistry 테스트** (`test/core/engine/variant_rules_test.dart`) — 8개
  - [ ] 7종 변형 모두 등록 확인
  - [ ] get('standard') → StandardVariant 반환
  - [ ] get('nonexistent') → null 반환
  - [ ] getAll(): 7개 변형 리스트
  - [ ] 각 변형의 key, label, description 비어있지 않음
  - [ ] 각 변형의 supportedSizes 비어있지 않음
  - [ ] hasExtraData: killer=true, even-odd=true, 나머지=false
  - [ ] getExtraCells 위임 호출 검증

- [ ] **StandardVariant 테스트** (`test/core/engine/variants/standard_variant_test.dart`) — 3개
  - [ ] getExtraCells(): 빈 리스트 반환 (추가 제약 없음)
  - [ ] supportedSizes: [4, 6, 9, 12, 16] 모두 포함
  - [ ] getPaintInfo(): null 반환

- [ ] **DiagonalVariant 테스트** (`test/core/engine/variants/diagonal_variant_test.dart`) — 6개
  - [ ] getExtraCells(0,0): 주대각선 전체 셀 반환
  - [ ] getExtraCells(0,8): 부대각선 전체 셀 반환
  - [ ] getExtraCells(4,4): 주+부대각선 양쪽 셀 반환 (교차점)
  - [ ] getExtraCells(1,3): 대각선 아닌 셀 → 빈 리스트
  - [ ] getPaintInfo(0,0): 배경색 반환
  - [ ] getPaintInfo(1,3): null 반환

- [ ] **AntiKnightVariant 테스트** (`test/core/engine/variants/anti_knight_variant_test.dart`) — 4개
  - [ ] getExtraCells(4,4): 8개 나이트 위치 반환
  - [ ] getExtraCells(0,0): 경계에서 유효한 위치만 반환 (2개)
  - [ ] getExtraCells(0,1): 경계 근처에서 유효한 위치만
  - [ ] supportedSizes: 9 포함

- [ ] **AntiKingVariant 테스트** (`test/core/engine/variants/anti_king_variant_test.dart`) — 4개
  - [ ] getExtraCells(4,4): 8개 킹 이동 위치 반환
  - [ ] getExtraCells(0,0): 경계에서 유효한 위치만 (3개)
  - [ ] getExtraCells(8,8): 경계에서 유효한 위치만 (3개)
  - [ ] supportedSizes: 9 포함

- [ ] **EvenOddVariant 테스트** (`test/core/engine/variants/even_odd_variant_test.dart`) — 5개
  - [ ] getExtraCells(): 빈 리스트 (행/열 추가 제약 없음)
  - [ ] isValid(): 짝수 셀에 짝수 배치 → 유효
  - [ ] isValid(): 짝수 셀에 홀수 배치 → 무효
  - [ ] isValid(): 홀수 셀에 홀수 배치 → 유효
  - [ ] hasExtraData: true (evenOddMap 필요)

- [ ] **WindokuVariant 테스트** (`test/core/engine/variants/windoku_variant_test.dart`) — 5개
  - [ ] getExtraCells(1,1): 같은 윈도우 영역 셀 반환
  - [ ] getExtraCells(0,0): 윈도우 밖 → 빈 리스트
  - [ ] 4개 윈도우 영역 정의 정확성
  - [ ] getPaintInfo(1,1): 배경색 반환
  - [ ] supportedSizes: 9 포함

- [ ] **KillerVariant 테스트** (`test/core/engine/variants/killer_variant_test.dart`) — 7개
  - [ ] getExtraCells(): cage 내 다른 셀 반환
  - [ ] cage 내 중복 숫자 감지
  - [ ] cage 합계 검증: 올바른 합 → 유효
  - [ ] cage 합계 검증: 초과 → 무효
  - [ ] cage 생성: 2~4셀 크기 범위
  - [ ] cage 생성: 모든 셀이 하나의 cage에 포함
  - [ ] hasExtraData: true (cages 필요)

---

### [P1-04~05] 보드 크기 + 난이도

#### Unit Tests

- [ ] **보드 크기별 생성 테스트** (`test/core/engine/board_sizes_test.dart`) — 10개
  - [ ] 4x4 생성: 셀 값 범위 1~4
  - [ ] 6x6 생성: 셀 값 범위 1~6, 블록 2x3
  - [ ] 9x9 생성: 셀 값 범위 1~9, 블록 3x3
  - [ ] 12x12 생성: 셀 값 범위 1~12, 블록 3x4
  - [ ] 16x16 생성: 셀 값 범위 1~16, 블록 4x4
  - [ ] 4x4 easy: 빈 셀 수 범위 확인
  - [ ] 9x9 easy: 빈 셀 수 범위 확인
  - [ ] 9x9 master: 빈 셀 수 범위 확인
  - [ ] 12x12 hard: 빈 셀 수 범위 확인
  - [ ] 16x16 normal: 빈 셀 수 범위 확인

---

### [P1-06~09] UI 컴포넌트 (그리드, 넘버패드, 강조, 도구모음)

#### Widget Tests

- [ ] **SudokuGrid 위젯 테스트** (`test/features/game/widgets/sudoku_grid_test.dart`) — 15개
  - [ ] 9x9 그리드 렌더링: 81개 셀 표시
  - [ ] 4x4 그리드 렌더링: 16개 셀 표시
  - [ ] 16x16 그리드 렌더링 (CustomPainter 사용)
  - [ ] given 셀: 굵은 글씨 표시
  - [ ] userInput 셀: 파란색 글씨 표시
  - [ ] error 셀: 빨간색 글씨 표시
  - [ ] 셀 탭 → selectCell 호출
  - [ ] 선택된 셀 강조 배경색
  - [ ] 관련 셀(같은 행/열/블록) 하이라이트
  - [ ] 같은 숫자 셀 하이라이트
  - [ ] 충돌 셀 빨간 하이라이트
  - [ ] diagonal 변형: 대각선 배경 음영 표시
  - [ ] windoku 변형: 4개 윈도우 배경 표시
  - [ ] even-odd 변형: 짝수(원)/홀수(마름모) 마커 표시
  - [ ] killer 변형: cage 점선 테두리 + 합계 표시

- [ ] **Numberpad 위젯 테스트** (`test/features/game/widgets/numberpad_test.dart`) — 10개
  - [ ] 9x9 모드: 1~9 버튼 표시
  - [ ] 4x4 모드: 1~4 버튼만 표시
  - [ ] 16x16 모드: 1~16 버튼 표시
  - [ ] 버튼 탭 → inputNumber 호출
  - [ ] 사용 완료 숫자(9개 배치) 페이드아웃
  - [ ] 메모 모드 활성 시 시각 구분
  - [ ] numberFirst 모드: 숫자 먼저 선택 가능
  - [ ] 선택된 숫자 하이라이트
  - [ ] given 셀 선택 시 버튼 비활성화
  - [ ] 게임 종료 시 전체 비활성화

- [ ] **Toolbar 위젯 테스트** (`test/features/game/widgets/toolbar_test.dart`) — 10개
  - [ ] 6개 버튼 렌더링 (되돌리기/지우기/메모/마킹/힌트/자동메모)
  - [ ] 되돌리기 버튼 → undo() 호출
  - [ ] 지우기 버튼 → erase() 호출
  - [ ] 메모 버튼 토글 → noteMode 변경
  - [ ] 메모 활성 상태 시각 표시
  - [ ] 마킹 버튼 토글 → markingMode 변경
  - [ ] 힌트 버튼 → useHint() 호출
  - [ ] 힌트 카운트 배지 표시
  - [ ] 힌트 0개 시 버튼 비활성화 (또는 광고 안내)
  - [ ] 자동메모 버튼 → autoNotes() 호출

- [ ] **HighlightProvider 테스트** (`test/features/game/providers/highlight_provider_test.dart`) — 8개
  - [ ] 셀 선택 시 같은 행 하이라이트 계산
  - [ ] 셀 선택 시 같은 열 하이라이트 계산
  - [ ] 셀 선택 시 같은 블록 하이라이트 계산
  - [ ] 같은 숫자 하이라이트 계산
  - [ ] 충돌 셀 하이라이트 계산
  - [ ] 선택 해제 시 하이라이트 클리어
  - [ ] diagonal 변형: 대각선 관련 셀 추가
  - [ ] killer 변형: 같은 cage 셀 추가

---

### [P1-10~11] 연필자국 + 실행취소

#### Unit Tests

- [ ] **Notes 테스트** (`test/core/models/notes_test.dart`) — 10개
  - [ ] 빈 셀에 note 추가
  - [ ] 이미 있는 note 제거 (토글)
  - [ ] 숫자 입력 시 관련 셀의 해당 note 자동 제거
  - [ ] 행 내 관련 note 제거
  - [ ] 열 내 관련 note 제거
  - [ ] 블록 내 관련 note 제거
  - [ ] 변형(diagonal 등) 관련 셀 note 제거
  - [ ] note 최대 개수 = boardSize (예: 9x9에서 최대 9개)
  - [ ] erase 시 note 유지 (값만 삭제)
  - [ ] note가 있는 셀에 숫자 입력 → note 클리어

- [ ] **History 테스트** (`test/core/models/history_test.dart`) — 5개
  - [ ] input 동작 push → undo 시 이전 값 복원
  - [ ] erase 동작 push → undo 시 값 복원
  - [ ] note 동작 push → undo 시 이전 note 복원
  - [ ] 연속 undo: 여러 동작 순차 복원
  - [ ] 빈 스택 undo: 무동작

---

### [P1-12] 힌트 엔진

#### Unit Tests

- [ ] **HintService 테스트** (`test/core/services/hint_service_test.dart`) — 20개
  - [ ] findLastInRow(): 행에 1개 빈 셀 → 해당 셀 반환
  - [ ] findLastInCol(): 열에 1개 빈 셀 → 해당 셀 반환
  - [ ] findLastInBlock(): 블록에 1개 빈 셀 → 해당 셀 반환
  - [ ] findLastInVariantGroup(): diagonal 마지막 셀
  - [ ] findHiddenSingle(): 특정 숫자가 블록에서 1곳만 가능
  - [ ] findNakedSingle(): 후보가 1개뿐인 셀
  - [ ] findNakedPair(): 두 셀이 동일 후보 2개 공유
  - [ ] findPointingPair(): 블록 내 후보가 한 행/열에 집중
  - [ ] findBestHint(): 우선순위순 반환 (lastIn → hidden → naked)
  - [ ] findBestHint(): 힌트 없을 때 random 빈 셀 fallback
  - [ ] 4x4 보드에서 힌트 정확성
  - [ ] 9x9 보드에서 힌트 정확성
  - [ ] diagonal 변형에서 변형 그룹 힌트
  - [ ] killer 변형에서 cage 기반 힌트
  - [ ] 힌트 반환값: row, col, value, type, message 포함
  - [ ] message: 한국어 설명 텍스트 비어있지 않음
  - [ ] 이미 완성된 보드 → null 반환
  - [ ] 빈 셀 1개 남았을 때 → 해당 셀 반환
  - [ ] 모든 빈 셀이 여러 후보를 가질 때 → nakedSingle/hiddenSingle 또는 fallback
  - [ ] boardSize 파라미터에 따른 올바른 블록 크기 사용

---

### [P1-13] 타이머 + 점수

#### Unit Tests

- [ ] **TimerService 테스트** (`test/core/services/timer_service_test.dart`) — 6개
  - [ ] 시작 시 0초
  - [ ] 1초마다 카운트 증가
  - [ ] pause() → 카운트 정지
  - [ ] resume() → 카운트 재개
  - [ ] dispose() → Timer 해제
  - [ ] 경과 시간 초기값 설정 (loadSaved)

---

### [P1-16~17] 화면 + 난이도 모달

#### Widget Tests

- [ ] **MainMenuScreen 테스트** (`test/features/main_menu/main_menu_screen_test.dart`) — 8개
  - [ ] 레벨 뱃지 + 칭호 표시
  - [ ] '새 게임' 버튼 렌더링 + 탭 → mode-select 이동
  - [ ] 저장된 게임 있을 때 '계속하기' 카드 표시
  - [ ] 저장된 게임 없을 때 '계속하기' 카드 미표시
  - [ ] 일일도전 카드 표시 (오늘 날짜)
  - [ ] 주간챌린지 카드 표시
  - [ ] 게임 기록 버튼 → history 이동
  - [ ] 광고 배너 위치 (하단)

- [ ] **ModeSelectScreen 테스트** (`test/features/mode_select/mode_select_screen_test.dart`) — 10개
  - [ ] 게임 모드 선택: classic / timeAttack
  - [ ] 타임어택 선택 시 제한 시간 옵션 표시
  - [ ] 보드 크기 5종 버튼 표시
  - [ ] 변형 규칙 7종 버튼 표시
  - [ ] 9x9 외 크기 선택 시 변형 옵션 비활성화 (standard만 가능)
  - [ ] '다음' 버튼 → 난이도 모달 표시
  - [ ] forPrint=true일 때 인쇄 갯수 선택 표시
  - [ ] 기본 선택값: classic, 9x9, standard
  - [ ] 변형 버튼 data-variant 속성
  - [ ] 보드 크기 변경 시 변형 리셋

- [ ] **DifficultyModal 테스트** (`test/shared/widgets/difficulty_modal_test.dart`) — 5개
  - [ ] 5개 난이도 옵션 표시 (쉬움~마스터)
  - [ ] 난이도 선택 → 콜백 호출
  - [ ] 모달 외부 탭 → 닫기
  - [ ] 난이도별 레이블 한국어/영어 표시
  - [ ] 선택된 난이도 하이라이트

- [ ] **CompleteScreen 테스트** (`test/features/complete/complete_screen_test.dart`) — 8개
  - [ ] 최종 점수 표시
  - [ ] 소요 시간 표시 (mm:ss 형식)
  - [ ] XP 획득량 표시
  - [ ] 레벨업 시 레벨업 애니메이션
  - [ ] '새 게임' 버튼 → mode-select 이동
  - [ ] '홈으로' 버튼 → main 이동
  - [ ] '결과 공유' 버튼 동작
  - [ ] 업적 잠금해제 알림 표시

- [ ] **GameScreen 레이아웃 테스트** (`test/features/game/game_screen_test.dart`) — 5개
  - [ ] GameHeader(타이머/점수/실수) 렌더링
  - [ ] SudokuGrid 렌더링
  - [ ] Numberpad 렌더링
  - [ ] Toolbar 렌더링
  - [ ] 일시정지 오버레이 토글

---

### [P1-18~19] 일일 도전 + 주간 챌린지

#### Unit Tests

- [ ] **DailySeedService 테스트** (`test/core/services/daily_seed_service_test.dart`) — 6개
  - [ ] 같은 날짜 → 동일 시드
  - [ ] 다른 날짜 → 다른 시드
  - [ ] 시드에서 생성된 퍼즐 결정론적
  - [ ] 날짜 포맷 'YYYY-MM-DD' 파싱
  - [ ] 잘못된 날짜 형식 → 에러/기본값
  - [ ] 시드 범위: 양의 정수

- [ ] **WeeklySeedService 테스트** (`test/core/services/weekly_seed_service_test.dart`) — 5개
  - [ ] 같은 주차 → 동일 시드/변형/난이도
  - [ ] 다른 주차 → 다른 조합
  - [ ] 변형 로테이션: 7종 순환
  - [ ] 난이도 로테이션 매핑
  - [ ] 주차 계산 정확성

#### Widget Tests

- [ ] **DailyScreen 테스트** (`test/features/daily/daily_screen_test.dart`) — 5개
  - [ ] 오늘 날짜 표시
  - [ ] 연속 달성(streak) 카운트 표시
  - [ ] 완료 상태 표시 (오늘 이미 클리어)
  - [ ] 미완료 시 '도전하기' 버튼
  - [ ] 캘린더 뷰: 완료일 표시

---

### [P1-20~21] XP/레벨 + 업적/칭호

#### Unit Tests

- [ ] **XPService 테스트** (`test/core/services/xp_service_test.dart`) — 10개
  - [ ] calculateGameXP(): easy 기본 20 XP
  - [ ] calculateGameXP(): master 기본 150 XP
  - [ ] 실수 0회 배율: x1.5
  - [ ] 힌트 미사용 배율: x1.3
  - [ ] 빠른 클리어 배율: x1.2
  - [ ] 일일도전 배율: x2.0
  - [ ] 복합 배율 곱셈 적용
  - [ ] getLevelFromXP(0) → 레벨 1
  - [ ] getLevelFromXP(50) → 레벨 2 이상
  - [ ] addXP(): 총 XP 누적 + 레벨 재계산

- [ ] **AchievementService 테스트** (`test/core/services/achievement_service_test.dart`) — 10개
  - [ ] 첫 승리 업적 해금
  - [ ] 퍼펙트 게임 (실수 0) 업적
  - [ ] 스피드 클리어 (5분 이내) 업적
  - [ ] 7일 연속 달성 업적
  - [ ] 마스터 100판 업적 (진행도)
  - [ ] 모든 변형 클리어 업적
  - [ ] 중복 해금 방지
  - [ ] checkAfterGame(): 새로 달성된 업적 리스트 반환
  - [ ] 업적 저장/로드
  - [ ] 업적 진행도(progress/target) 업데이트

- [ ] **TitleService 테스트** (`test/core/services/title_service_test.dart`) — 5개
  - [ ] 레벨 기반 칭호 해금 (8개)
  - [ ] 업적 기반 칭호 해금 (4개)
  - [ ] 활성 칭호 설정/조회
  - [ ] 해금되지 않은 칭호 선택 불가
  - [ ] 칭호 목록 12개 전체 정의

---

### [P1-22~23] 통계 + 게임 기록

#### Unit Tests

- [ ] **Stats 모델 테스트** (`test/core/models/stats_test.dart`) — 8개
  - [ ] 난이도별 통계 독립 관리 (5개)
  - [ ] totalGames 증가
  - [ ] totalWins 증가 (완료 시)
  - [ ] bestScore 갱신 (더 높은 점수만)
  - [ ] bestTime 갱신 (더 빠른 시간만)
  - [ ] averageTime 재계산
  - [ ] 기본값: 모든 지표 0
  - [ ] JSON 직렬화/역직렬화

- [ ] **GameRecord 모델 테스트** (`test/core/models/game_record_test.dart`) — 5개
  - [ ] 기록 생성: 모든 필드 포함
  - [ ] 최대 200개 제한: 초과 시 가장 오래된 삭제
  - [ ] 날짜순 정렬 (최신 우선)
  - [ ] 리플레이 데이터 포함 (initialPuzzle, solution, given)
  - [ ] Hive 직렬화/역직렬화

---

### [P1-24] 로컬 저장소

#### Unit Tests

- [ ] **StorageService 테스트** (`test/core/storage/storage_service_test.dart`) — 10개
  - [ ] saveGame() → loadGame(): 라운드트립
  - [ ] clearGame(): 저장된 게임 삭제
  - [ ] loadGame() 없을 때 null 반환
  - [ ] saveStats() → loadStats(): 라운드트립
  - [ ] loadStats() 없을 때 기본값 반환
  - [ ] addGameRecord(): 기록 추가
  - [ ] addGameRecord(): 200개 초과 시 자동 삭제
  - [ ] loadGameHistory(): 날짜순 정렬
  - [ ] migrateIfNeeded(): 버전 설정
  - [ ] Hive Box 초기화 + TypeAdapter 등록

---

### [P1-25] 다국어 (i18n)

#### Unit Tests

- [ ] **i18n 테스트** (`test/core/i18n_test.dart`) — 5개
  - [ ] 한국어 로케일: 모든 키 존재
  - [ ] 영어 로케일: 모든 키 존재
  - [ ] 한국어/영어 키 세트 일치 (누락 없음)
  - [ ] 빈 문자열 값 없음
  - [ ] 런타임 로케일 전환 동작

#### Widget Tests

- [ ] **i18n 위젯 테스트** (`test/features/settings/widgets/language_picker_test.dart`) — 3개
  - [ ] 한국어/영어 옵션 표시
  - [ ] 언어 전환 → 화면 텍스트 변경
  - [ ] 설정 저장 후 앱 재시작 시 유지

---

### [P1-26] 테마 + 다크 모드

#### Unit Tests

- [ ] **테마 상수 테스트** (`test/core/theme/theme_constants_test.dart`) — 4개
  - [ ] 6개 테마 정의 존재
  - [ ] 각 테마별 필수 색상 속성 비어있지 않음
  - [ ] 다크 모드 테마 6개 정의 존재
  - [ ] AppColors ThemeExtension copyWith/lerp 동작

#### Widget Tests

- [ ] **테마 위젯 테스트** (`test/features/settings/widgets/theme_picker_test.dart`) — 5개
  - [ ] 6개 테마 옵션 표시
  - [ ] 테마 선택 → 색상 변경 반영
  - [ ] 다크 모드 토글 → Brightness 변경
  - [ ] 자동 다크 모드 (시스템 설정 연동)
  - [ ] 고대비 모드 토글

---

### [P1-27~28] 퍼즐 공유 + 가져오기

#### Unit Tests

- [ ] **PuzzleShareService 테스트** (`test/core/services/puzzle_share_service_test.dart`) — 6개
  - [ ] encodePuzzle(): Board → Base64 문자열
  - [ ] decodePuzzle(): Base64 → Board
  - [ ] 인코딩→디코딩 라운드트립 무결성
  - [ ] generateShareText(): Wordle 스타일 이모지 그리드
  - [ ] 잘못된 Base64 → null/에러
  - [ ] 다양한 보드 크기/변형 인코딩 지원

---

### [P1-29] 인쇄/PDF

#### Widget Tests

- [ ] **PrintScreen 테스트** (`test/features/print/print_screen_test.dart`) — 5개
  - [ ] 5개 레이아웃 옵션 (single/dual/quad/six/eight)
  - [ ] 모범답안 토글
  - [ ] 변형별 시각 요소 렌더링 (대각선, 킬러 등)
  - [ ] PDF 생성 호출
  - [ ] 인쇄 미리보기 표시

---

### [P1-30] 애니메이션

#### Widget Tests

- [ ] **애니메이션 테스트** (`test/features/game/widgets/animations_test.dart`) — 5개
  - [ ] 셀 입력 바운스: ScaleTransition 트리거
  - [ ] 셀 흔들림 (오류): ShakeAnimation 트리거
  - [ ] 완료 웨이브: Staggered 순차 애니메이션
  - [ ] 축포: ConfettiController play 호출
  - [ ] 애니메이션 off 설정 시 애니메이션 비활성화

---

### [P1-31] 사운드

#### Unit Tests

- [ ] **SoundService 테스트** (`test/core/services/sound_service_test.dart`) — 6개
  - [ ] play(tap): 에셋 재생 호출
  - [ ] play(correct): 정답 사운드
  - [ ] play(wrong): 오답 사운드
  - [ ] setEnabled(false) → play 시 무동작
  - [ ] setVolume(50) → 0.5 볼륨 적용
  - [ ] dispose(): 리소스 해제

---

### [P1-32] Dart Isolate

#### Unit Tests

- [ ] **PuzzleIsolate 테스트** (`test/core/engine/puzzle_isolate_test.dart`) — 5개
  - [ ] generate(): Isolate에서 퍼즐 반환
  - [ ] 12x12 보드 Isolate 생성 성공
  - [ ] 16x16 보드 Isolate 생성 성공
  - [ ] generateWithProgress(): 진행률 콜백 호출
  - [ ] 타임아웃 처리 (무한 루프 방지)

---

### [P1-33] GoRouter 라우팅

#### Widget Tests

- [ ] **라우팅 테스트** (`test/app_routing_test.dart`) — 5개
  - [ ] '/' → MainMenuScreen
  - [ ] '/game' → GameScreen (파라미터 전달)
  - [ ] '/complete' → CompleteScreen
  - [ ] '/settings' → SettingsScreen
  - [ ] 뒤로가기(goBack) 동작

---

### [P1-34~35] AdMob 광고

#### Unit Tests

- [ ] **AdService 테스트** (`test/core/providers/ad_provider_test.dart`) — 5개
  - [ ] 배너 광고 로드 성공 콜백
  - [ ] 배너 광고 로드 실패 → 에러 처리
  - [ ] 전면 광고 표시 + dismiss 콜백
  - [ ] 보상형 광고: 보상 지급 콜백
  - [ ] 프리미엄 사용자: 광고 비표시

---

### [P1-36~41] 네이티브 기능 (햅틱, 다크모드 자동, 출석, 요일변형, 태블릿, wakelock)

#### Unit Tests

- [ ] **햅틱 피드백 테스트** (`test/core/services/haptic_test.dart`) — 3개
  - [ ] 정답 입력 시 lightImpact 호출
  - [ ] 오답 입력 시 mediumImpact 호출
  - [ ] 설정 off 시 무동작

- [ ] **연속 출석 테스트** (`test/core/services/streak_test.dart`) — 5개
  - [ ] 첫 날 출석: streak=1
  - [ ] 연속 출석: streak 증가
  - [ ] 하루 건너뛰기: streak 리셋
  - [ ] streak 보너스 XP 계산
  - [ ] 저장/로드 무결성

- [ ] **요일별 변형 로테이션 테스트** (`test/core/services/daily_variant_test.dart`) — 3개
  - [ ] 월~일 요일별 변형 매핑
  - [ ] 같은 요일 → 같은 변형
  - [ ] 7종 변형 모두 포함

#### Widget Tests

- [ ] **태블릿 레이아웃 테스트** (`test/features/game/game_screen_tablet_test.dart`) — 3개
  - [ ] 768px+ 너비: 사이드 패널 레이아웃
  - [ ] 428px 이하: 세로 스택 레이아웃
  - [ ] 가로 모드: 좌측 그리드 + 우측 도구

---

### Phase 1 Integration Tests

#### Integration Tests

- [ ] **새 게임 전체 플로우** (`integration_test/new_game_flow_test.dart`) — 10개
  - [ ] 메인 → 모드선택 → 난이도 → 게임 시작
  - [ ] classic 9x9 standard easy 플레이 → 완료
  - [ ] 타임어택 모드 플레이 → 시간 초과
  - [ ] 4x4 easy 빠른 플레이 → 완료
  - [ ] 12x12 생성 로딩 → 게임 시작
  - [ ] diagonal 변형 게임 플레이
  - [ ] killer 변형 게임 플레이
  - [ ] 게임 중 실수 3회 → 게임 오버
  - [ ] 완료 화면에서 새 게임 시작
  - [ ] 완료 화면에서 홈으로 이동

- [ ] **일일도전 플로우** (`integration_test/daily_challenge_flow_test.dart`) — 5개
  - [ ] 메인 → 일일도전 → 게임 → 완료
  - [ ] 같은 날 재도전 시 동일 퍼즐
  - [ ] 연속 달성 카운트 증가
  - [ ] 일일도전 캘린더 표시
  - [ ] 요일별 변형 적용 확인

- [ ] **게임 저장/복원 플로우** (`integration_test/save_restore_flow_test.dart`) — 5개
  - [ ] 게임 중 앱 종료 → 계속하기 → 상태 복원
  - [ ] 점수, 시간, 실수 카운트 복원
  - [ ] 연필자국 복원
  - [ ] 셀 마킹 복원
  - [ ] 실행취소 히스토리 복원

- [ ] **설정 변경 플로우** (`integration_test/settings_flow_test.dart`) — 8개
  - [ ] 사운드 on/off → 게임 내 효과음 반영
  - [ ] 테마 변경 → 즉시 색상 변경
  - [ ] 다크 모드 토글 → 즉시 반영
  - [ ] 언어 변경 → 모든 화면 텍스트 변경
  - [ ] 고대비 모드 → 색상 변경
  - [ ] numberFirst 모드 → 입력 방식 변경
  - [ ] 자동 실수 체크 on/off
  - [ ] 설정 저장 후 앱 재시작 시 유지

- [ ] **변형별 게임 플레이** (`integration_test/variant_games_test.dart`) — 7개
  - [ ] standard 변형 전체 플레이
  - [ ] diagonal 변형: 대각선 시각 표시 + 검증
  - [ ] anti-knight 변형: 나이트 충돌 감지
  - [ ] anti-king 변형: 킹 충돌 감지
  - [ ] even-odd 변형: 짝홀 마커 + 검증
  - [ ] windoku 변형: 윈도우 영역 + 검증
  - [ ] killer 변형: cage 합계 표시 + 검증

- [ ] **업적/XP 플로우** (`integration_test/achievement_xp_flow_test.dart`) — 5개
  - [ ] 게임 완료 → XP 획득 → 레벨업
  - [ ] 퍼펙트 게임 → 업적 해금 알림
  - [ ] 업적 목록 화면에서 해금 상태 확인
  - [ ] 칭호 선택 → 메인 화면 반영
  - [ ] XP 배율 복합 적용

---

## 3. Phase 2: 기능 강화 테스트

---

### [P2-01] AI 힌트 - 전략 설명

#### Unit Tests

- [ ] **AI 힌트 전략 설명 테스트** (`test/core/services/ai_hint_service_test.dart`) — 12개
  - [ ] lastInRow 힌트: 전략 이름 + 설명 텍스트 포함
  - [ ] lastInCol 힌트: 전략 이름 + 설명 텍스트
  - [ ] lastInBlock 힌트: 전략 이름 + 설명 텍스트
  - [ ] hiddenSingle 힌트: 전략 이름 + 근거 셀 목록
  - [ ] nakedSingle 힌트: 전략 이름 + 후보 제거 과정
  - [ ] nakedPair 힌트: 페어 셀 + 제거 후보 설명
  - [ ] pointingPair 힌트: 포인팅 방향 + 영향 셀
  - [ ] 한국어 전략 설명 텍스트 정확성
  - [ ] 영어 전략 설명 텍스트 정확성
  - [ ] 하이라이트 대상 셀 목록 반환
  - [ ] 근거 셀(관련 셀) 목록 반환
  - [ ] 힌트 적용 후 보드 상태 변경 확인

#### Widget Tests

- [ ] **AI 힌트 UI 테스트** (`test/features/game/widgets/ai_hint_overlay_test.dart`) — 5개
  - [ ] 힌트 사용 시 전략 설명 오버레이 표시
  - [ ] 하이라이트 셀 시각적 강조
  - [ ] 근거 셀 다른 색상 강조
  - [ ] 설명 텍스트 표시 영역 렌더링
  - [ ] 오버레이 닫기 동작

#### Integration Tests

- [ ] **AI 힌트 플로우** (`integration_test/ai_hint_flow_test.dart`) — 3개
  - [ ] 힌트 버튼 → 전략 설명 → 적용 → 다음 동작
  - [ ] 연속 힌트 사용: 다른 전략 순차 적용
  - [ ] 힌트 0개 → 보상형 광고 → 힌트 추가 → 사용

---

### [P2-02] 데일리/위클리 미션

#### Unit Tests

- [ ] **미션 시스템 테스트** (`test/core/services/mission_service_test.dart`) — 10개
  - [ ] 데일리 미션 생성: 날짜 기반 결정론적
  - [ ] 위클리 미션 생성: 주차 기반 결정론적
  - [ ] 미션 조건 평가: "easy 3판 클리어" 진행도
  - [ ] 미션 조건 평가: "실수 0회 클리어" 완료 판단
  - [ ] 미션 보상 지급: XP 보너스
  - [ ] 미션 만료: 날짜/주차 변경 시 리셋
  - [ ] 여러 미션 동시 진행
  - [ ] 미션 완료 알림 트리거
  - [ ] 미션 저장/로드 무결성
  - [ ] 미션 카테고리: 플레이/도전/수집 분류

#### Widget Tests

- [ ] **미션 화면 테스트** (`test/features/mission/mission_screen_test.dart`) — 5개
  - [ ] 데일리 미션 목록 표시 (3개)
  - [ ] 위클리 미션 목록 표시 (5개)
  - [ ] 진행도 바 표시
  - [ ] 완료 미션 체크마크 + 보상 표시
  - [ ] 미션 만료 시간 카운트다운

#### Integration Tests

- [ ] **미션 플로우** (`integration_test/mission_flow_test.dart`) — 3개
  - [ ] 게임 완료 → 미션 진행도 갱신
  - [ ] 미션 완료 → 보상 수령 → XP 반영
  - [ ] 날짜 변경 시 새 미션 생성

---

### [P2-03] 변형별 튜토리얼

#### Unit Tests

- [ ] **변형 튜토리얼 콘텐츠 테스트** (`test/core/services/variant_tutorial_test.dart`) — 7개
  - [ ] 7종 변형 각각의 튜토리얼 데이터 존재
  - [ ] 각 튜토리얼: 단계 수 >= 3
  - [ ] 각 단계: targetCell, expectedValue, hintText 포함
  - [ ] diagonal 튜토리얼: 대각선 규칙 설명 포함
  - [ ] killer 튜토리얼: cage 합계 규칙 설명
  - [ ] even-odd 튜토리얼: 짝홀 마커 설명
  - [ ] 모든 hintText 비어있지 않음

#### Widget Tests

- [ ] **변형 튜토리얼 화면 테스트** (`test/features/tutorial/variant_tutorial_screen_test.dart`) — 5개
  - [ ] 변형 선택 목록 표시
  - [ ] 인터랙티브 그리드 렌더링
  - [ ] 단계별 힌트 박스 표시
  - [ ] targetCell 강조
  - [ ] 올바른 입력 → 다음 단계 진행

#### Integration Tests

- [ ] **변형 튜토리얼 플로우** (`integration_test/variant_tutorial_flow_test.dart`) — 3개
  - [ ] 튜토리얼 선택 → 단계별 진행 → 완료
  - [ ] 오답 입력 → 힌트 재표시
  - [ ] 완료 후 해당 변형 게임 시작 유도

---

### [P2-04] 릴레이 모드

#### Unit Tests

- [ ] **릴레이 모드 테스트** (`test/core/services/relay_service_test.dart`) — 5개
  - [ ] 릴레이 순서: 4x4 → 6x6 → 9x9 → 12x12
  - [ ] 각 단계 완료 시 다음 보드 자동 생성
  - [ ] 누적 점수 계산
  - [ ] 누적 시간 계산
  - [ ] 릴레이 전체 완료 판정

#### Widget Tests

- [ ] **릴레이 UI 테스트** (`test/features/game/widgets/relay_progress_test.dart`) — 3개
  - [ ] 릴레이 진행 단계 표시 (1/4, 2/4...)
  - [ ] 단계 전환 애니메이션
  - [ ] 릴레이 완료 화면

#### Integration Tests

- [ ] **릴레이 플로우** (`integration_test/relay_flow_test.dart`) — 2개
  - [ ] 릴레이 시작 → 4단계 순차 완료 → 최종 결과
  - [ ] 중간 단계 실패 → 릴레이 종료

---

### [P2-05] 소셜 미디어 공유 카드

#### Unit Tests

- [ ] **공유 카드 생성 테스트** (`test/core/services/share_card_service_test.dart`) — 5개
  - [ ] Canvas 이미지 생성: 비어있지 않은 바이트 반환
  - [ ] 카드에 점수, 시간, 난이도 텍스트 포함
  - [ ] 변형별 시각 요소 포함
  - [ ] 다크/라이트 모드별 카드 스타일
  - [ ] share_plus 호출 검증

---

### [P2-06] 접근성 강화

#### Widget Tests

- [ ] **접근성 테스트** (`test/features/game/widgets/accessibility_test.dart`) — 5개
  - [ ] Semantics 레이블: 셀 "행 3, 열 5, 값 7" 형식
  - [ ] Semantics 레이블: 빈 셀 "행 3, 열 5, 비어있음"
  - [ ] 큰 글씨 모드: 텍스트 크기 1.5배
  - [ ] 색맹 모드: 색상 대신 패턴/모양으로 구분
  - [ ] 터치 영역: 최소 48x48dp

---

### [P2-07] 푸시 알림

#### Unit Tests

- [ ] **알림 서비스 테스트** (`test/core/services/notification_service_test.dart`) — 6개
  - [ ] 일일도전 리마인더 스케줄링
  - [ ] 미션 만료 알림 스케줄링
  - [ ] 연속 출석 유지 알림
  - [ ] 알림 비활성화 시 스케줄 취소
  - [ ] 알림 탭 → 해당 화면 이동 딥링크
  - [ ] 권한 요청 처리

#### Widget Tests

- [ ] **알림 설정 테스트** (`test/features/settings/widgets/notification_settings_test.dart`) — 2개
  - [ ] 알림 on/off 토글
  - [ ] 리마인더 시간 설정

---

## 4. Phase 3: 소셜/수익화 테스트

---

### [P3-01] Apple/Google 로그인

#### Unit Tests

- [ ] **AuthService 테스트** (`test/core/services/auth_service_test.dart`) — 8개
  - [ ] Google 로그인 성공: 사용자 정보 반환
  - [ ] Google 로그인 취소: null 반환
  - [ ] Apple 로그인 성공: 사용자 정보 반환
  - [ ] Apple 로그인 취소: null 반환
  - [ ] 로그아웃: 세션 정리
  - [ ] 토큰 만료 → 자동 갱신
  - [ ] 네트워크 오류 → 에러 처리
  - [ ] 현재 사용자 상태 조회

#### Widget Tests

- [ ] **로그인 화면 테스트** (`test/features/auth/login_screen_test.dart`) — 5개
  - [ ] Google 로그인 버튼 렌더링
  - [ ] Apple 로그인 버튼 렌더링 (iOS에서만)
  - [ ] 게스트 모드 계속 버튼
  - [ ] 로그인 성공 → 메인 화면 이동
  - [ ] 로그인 실패 → 에러 메시지

#### Integration Tests

- [ ] **로그인 플로우** (`integration_test/auth_flow_test.dart`) — 3개
  - [ ] 게스트 → 로그인 → 데이터 마이그레이션
  - [ ] 로그인 → 로그아웃 → 게스트 모드
  - [ ] 자동 로그인 (토큰 유효 시)

---

### [P3-02] 크로스 플랫폼 세이브 동기화

#### Unit Tests

- [ ] **SyncService 테스트** (`test/core/services/sync_service_test.dart`) — 8개
  - [ ] 로컬 → 클라우드 업로드
  - [ ] 클라우드 → 로컬 다운로드
  - [ ] 충돌 감지: 로컬/클라우드 타임스탬프 비교
  - [ ] 충돌 해결: 최신 우선 전략
  - [ ] 충돌 해결: 사용자 선택 전략
  - [ ] 오프라인 큐: 동기화 실패 시 큐에 저장
  - [ ] 온라인 복귀 → 큐 자동 처리
  - [ ] 동기화 항목: 게임기록, 통계, XP, 업적, 설정

#### Widget Tests

- [ ] **동기화 UI 테스트** (`test/features/settings/widgets/sync_settings_test.dart`) — 3개
  - [ ] 동기화 상태 표시 (최종 동기화 시각)
  - [ ] 수동 동기화 버튼
  - [ ] 동기화 충돌 해결 다이얼로그

#### Integration Tests

- [ ] **동기화 플로우** (`integration_test/sync_flow_test.dart`) — 3개
  - [ ] 로그인 → 첫 동기화 → 클라우드 데이터 병합
  - [ ] 게임 완료 → 자동 동기화
  - [ ] 오프라인 플레이 → 온라인 복귀 → 동기화

---

### [P3-03] 글로벌 리더보드

#### Unit Tests

- [ ] **LeaderboardService 테스트** (`test/core/services/leaderboard_service_test.dart`) — 6개
  - [ ] 점수 제출: Firestore 문서 생성
  - [ ] 난이도별 랭킹 쿼리
  - [ ] 변형별 랭킹 쿼리
  - [ ] 주간 랭킹 쿼리 (이번 주만)
  - [ ] 내 순위 조회
  - [ ] 안티치트: 비정상 점수 필터링

#### Widget Tests

- [ ] **리더보드 화면 테스트** (`test/features/ranking/ranking_screen_test.dart`) — 5개
  - [ ] 난이도별 탭 표시
  - [ ] 상위 100명 목록
  - [ ] 내 순위 하이라이트
  - [ ] 주간/전체 기간 전환
  - [ ] 로딩/에러 상태 표시

#### Integration Tests

- [ ] **리더보드 플로우** (`integration_test/leaderboard_flow_test.dart`) — 3개
  - [ ] 게임 완료 → 점수 제출 → 랭킹 반영
  - [ ] 리더보드 화면 진입 → 데이터 로드
  - [ ] 오프라인 시 캐시된 랭킹 표시

---

### [P3-04~05] 프리미엄 구독 + 인앱 결제

#### Unit Tests

- [ ] **PurchaseService 테스트** (`test/core/services/purchase_service_test.dart`) — 8개
  - [ ] 구독 상품 목록 조회
  - [ ] 구독 구매 플로우
  - [ ] 구독 상태 확인: active/expired/cancelled
  - [ ] 구독 복원 (재설치 시)
  - [ ] 프리미엄 기능 게이팅: 광고 제거
  - [ ] 프리미엄 기능 게이팅: 무제한 힌트
  - [ ] 소모성 아이템 구매 (힌트 토큰)
  - [ ] 구매 영수증 검증

#### Widget Tests

- [ ] **구독 화면 테스트** (`test/features/subscription/subscription_screen_test.dart`) — 5개
  - [ ] 프리미엄 혜택 목록 표시
  - [ ] 구독 가격 표시
  - [ ] 구매 버튼 동작
  - [ ] 구독 상태별 UI 분기
  - [ ] 구독 복원 버튼

#### Integration Tests

- [ ] **구독 플로우** (`integration_test/subscription_flow_test.dart`) — 3개
  - [ ] 무료 → 구독 → 광고 제거 확인
  - [ ] 구독 만료 → 광고 재표시
  - [ ] 구독 복원 → 프리미엄 기능 활성화

---

### [P3-06] 시즌 시스템

#### Unit Tests

- [ ] **SeasonService 테스트** (`test/core/services/season_service_test.dart`) — 6개
  - [ ] 현재 시즌 기간 계산 (월간)
  - [ ] 시즌 포인트 누적
  - [ ] 시즌 보상 목록 (마일스톤별)
  - [ ] 시즌 종료 시 보상 수령
  - [ ] 시즌 리셋: 포인트 초기화, 보상 유지
  - [ ] 시즌 히스토리 저장

#### Widget Tests

- [ ] **시즌 UI 테스트** (`test/features/season/season_screen_test.dart`) — 3개
  - [ ] 시즌 진행도 바 표시
  - [ ] 보상 트랙 시각화
  - [ ] 시즌 남은 기간 표시

---

### [P3-07] 친구 시스템

#### Unit Tests

- [ ] **FriendService 테스트** (`test/core/services/friend_service_test.dart`) — 6개
  - [ ] 초대 코드 생성
  - [ ] 초대 수락 → 친구 추가
  - [ ] 친구 목록 조회
  - [ ] 친구 삭제
  - [ ] 친구 랭킹 조회
  - [ ] 프라이버시 설정 적용

#### Widget Tests

- [ ] **친구 UI 테스트** (`test/features/friends/friends_screen_test.dart`) — 3개
  - [ ] 친구 목록 표시
  - [ ] 초대 코드 공유 버튼
  - [ ] 친구 랭킹 비교 화면

#### Integration Tests

- [ ] **친구 플로우** (`integration_test/friends_flow_test.dart`) — 2개
  - [ ] 초대 코드 공유 → 상대 수락 → 친구 추가
  - [ ] 친구 랭킹 화면 진입 → 데이터 표시

---

### [P3-08] 홈 화면 위젯

#### Unit Tests

- [ ] **홈 위젯 데이터 테스트** (`test/core/services/home_widget_service_test.dart`) — 4개
  - [ ] 위젯 데이터 업데이트: 일일도전 상태
  - [ ] 위젯 데이터 업데이트: streak 카운트
  - [ ] 위젯 탭 → 앱 실행 딥링크
  - [ ] 위젯 레이아웃 데이터 직렬화

#### Widget Tests

- [ ] **위젯 설정 테스트** (`test/features/settings/widgets/home_widget_settings_test.dart`) — 1개
  - [ ] 홈 화면 위젯 활성화 안내

#### Integration Tests

- [ ] **홈 위젯 플로우** (`integration_test/home_widget_flow_test.dart`) — 2개
  - [ ] 일일도전 완료 → 위젯 상태 업데이트
  - [ ] 위젯 탭 → 앱 실행 → 일일도전 화면

---

### [P3-09] 컬렉션 시스템

#### Unit Tests

- [ ] **CollectionService 테스트** (`test/core/services/collection_service_test.dart`) — 4개
  - [ ] 컬렉션 아이템 해금
  - [ ] 컬렉션 목록 조회
  - [ ] 아이템 장착 (테마, 아이콘)
  - [ ] 중복 해금 방지

#### Widget Tests

- [ ] **컬렉션 화면 테스트** (`test/features/collection/collection_screen_test.dart`) — 3개
  - [ ] 카테고리별 아이템 그리드
  - [ ] 잠금/해금 상태 표시
  - [ ] 아이템 장착 동작

#### Integration Tests

- [ ] **컬렉션 플로우** (`integration_test/collection_flow_test.dart`) — 2개
  - [ ] 시즌 보상 → 컬렉션 아이템 해금
  - [ ] 인앱 구매 → 테마 팩 해금

---

## 5. Phase 4: 고급 기능 테스트

---

### [P4-01] 실시간 1:1 대전

#### Unit Tests

- [ ] **MatchService 테스트** (`test/core/services/match_service_test.dart`) — 10개
  - [ ] 매칭 요청: 대기열 등록
  - [ ] ELO 기반 매칭: 유사 레이팅 상대 매칭
  - [ ] 매칭 성공: 양측에 동일 퍼즐 전달
  - [ ] 실시간 진행도 동기화 (상대 완료 셀 수)
  - [ ] 게임 종료 판정: 선완료 승리
  - [ ] ELO 레이팅 업데이트 (승/패)
  - [ ] 네트워크 끊김 → 재접속 처리
  - [ ] 상대 이탈 → 자동 승리
  - [ ] 안티치트: 비정상 풀이 속도 감지
  - [ ] 매칭 타임아웃 → 취소

#### Integration Tests

- [ ] **대전 플로우** (`integration_test/match_flow_test.dart`) — 3개
  - [ ] 매칭 → 대전 → 결과 → ELO 변동
  - [ ] 대전 중 상대 진행도 실시간 표시
  - [ ] 네트워크 오류 → 재접속 → 게임 복원

---

### [P4-02~05] 추가 변형 (Thermo, Arrow, Sandwich, Fog of War)

#### Unit Tests

- [ ] **ThermoVariant 테스트** (`test/core/engine/variants/thermo_variant_test.dart`) — 5개
  - [ ] 온도계 경로 숫자 증가 검증
  - [ ] 경로 내 중복 방지
  - [ ] getExtraCells(): 경로 셀 반환
  - [ ] 퍼즐 생성 + 유일해 검증
  - [ ] getPaintInfo(): 온도계 경로 렌더링 정보

- [ ] **ArrowVariant 테스트** (`test/core/engine/variants/arrow_variant_test.dart`) — 5개
  - [ ] 화살표 합 = 원 숫자 검증
  - [ ] 화살표 방향별 셀 참조
  - [ ] 퍼즐 생성 + 유일해 검증
  - [ ] getExtraCells(): 화살표 경로 셀 반환
  - [ ] getPaintInfo(): 화살표 렌더링 정보

- [ ] **SandwichVariant 테스트** (`test/core/engine/variants/sandwich_variant_test.dart`) — 5개
  - [ ] 1과 9 사이 합 검증
  - [ ] 행별/열별 sandwich 합 독립 검증
  - [ ] 퍼즐 생성 + 유일해 검증
  - [ ] 경계 케이스: 1과 9 인접 (합=0)
  - [ ] getPaintInfo(): sandwich 합 표시

- [ ] **FogOfWarVariant 테스트** (`test/core/engine/variants/fog_of_war_variant_test.dart`) — 5개
  - [ ] 초기 상태: 일부 셀만 공개
  - [ ] 정답 입력 → 인접 셀 공개
  - [ ] 비공개 셀: 값 숨김
  - [ ] 모든 셀 공개 시 완료 판정
  - [ ] 공개 상태 저장/복원

#### Widget Tests

- [ ] **추가 변형 UI 테스트** (`test/features/game/widgets/extra_variants_test.dart`) — 5개
  - [ ] Thermo: 온도계 경로 시각화
  - [ ] Arrow: 화살표+원 시각화
  - [ ] Sandwich: 행/열 합계 표시
  - [ ] Fog of War: 비공개 셀 안개 효과
  - [ ] mode-select에서 Phase 4 변형 선택

#### Integration Tests

- [ ] **추가 변형 플로우** (`integration_test/extra_variant_flow_test.dart`) — 4개
  - [ ] Thermo 변형 전체 플레이
  - [ ] Arrow 변형 전체 플레이
  - [ ] Sandwich 변형 전체 플레이
  - [ ] Fog of War 변형 전체 플레이

---

### [P4-06] 배틀패스

#### Unit Tests

- [ ] **BattlePassService 테스트** (`test/core/services/battle_pass_service_test.dart`) — 5개
  - [ ] 무료 트랙 보상 목록
  - [ ] 프리미엄 트랙 보상 목록
  - [ ] 포인트 누적 → 레벨업
  - [ ] 보상 수령 가능 여부 판정
  - [ ] 시즌 종료 시 미수령 보상 처리

#### Widget Tests

- [ ] **배틀패스 UI 테스트** (`test/features/battle_pass/battle_pass_screen_test.dart`) — 3개
  - [ ] 무료/프리미엄 트랙 병렬 표시
  - [ ] 현재 레벨 하이라이트
  - [ ] 프리미엄 구매 버튼

---

### [P4-07] 토너먼트/이벤트

#### Unit Tests

- [ ] **TournamentService 테스트** (`test/core/services/tournament_service_test.dart`) — 5개
  - [ ] 토너먼트 목록 조회
  - [ ] 참가 등록
  - [ ] 제한 시간 내 풀이 → 점수 제출
  - [ ] 전체 결과 집계
  - [ ] 보상 지급

#### Integration Tests

- [ ] **토너먼트 플로우** (`integration_test/tournament_flow_test.dart`) — 3개
  - [ ] 토너먼트 참가 → 풀이 → 결과 확인
  - [ ] 토너먼트 리더보드 표시
  - [ ] 토너먼트 종료 → 보상 수령

---

### [P4-08] 전략 백과사전 + 학습 코스

#### Widget Tests

- [ ] **백과사전 UI 테스트** (`test/features/encyclopedia/encyclopedia_screen_test.dart`) — 2개
  - [ ] 전략 카테고리 목록 표시 (초급~전문가)
  - [ ] 전략 상세 페이지: 설명 + 인터랙티브 예제

---

## 6. 웹앱 Playwright 테스트 매핑

현재 웹앱의 45개 Playwright 테스트 파일(427+개 테스트)과 Flutter 테스트의 매핑입니다.

| 웹앱 Playwright 파일 | Flutter 테스트 매핑 |
|---------------------|-------------------|
| `01-navigation.spec.js` | `test/app_routing_test.dart` (Widget) |
| `02-game-basics.spec.js` | `test/features/game/providers/game_notifier_test.dart` (Unit) |
| `03-input-and-tools.spec.js` | `test/features/game/widgets/numberpad_test.dart` + `toolbar_test.dart` (Widget) |
| `04-game-completion.spec.js` | `test/core/engine/scorer_test.dart` (Unit) + `integration_test/new_game_flow_test.dart` |
| `05-persistence.spec.js` | `test/core/storage/storage_service_test.dart` (Unit) + `integration_test/save_restore_flow_test.dart` |
| `06-screens.spec.js` | `test/features/*/screen_test.dart` (Widget) |
| `07-dark-mode.spec.js` | `test/features/settings/widgets/theme_picker_test.dart` (Widget) |
| `08-keyboard.spec.js` | `test/features/game/widgets/numberpad_test.dart` (Widget) |
| `09-enhanced-ui.spec.js` | `test/features/game/widgets/sudoku_grid_test.dart` (Widget) |
| `10-mode-select.spec.js` | `test/features/mode_select/mode_select_screen_test.dart` (Widget) |
| `11-time-attack.spec.js` | `test/core/services/timer_service_test.dart` (Unit) + `integration_test/new_game_flow_test.dart` |
| `12-multi-size.spec.js` | `test/core/engine/board_sizes_test.dart` (Unit) |
| `13-scorer-timer.spec.js` | `test/core/engine/scorer_test.dart` (Unit) + `test/core/services/timer_service_test.dart` |
| `14-game-history.spec.js` | `test/core/models/game_record_test.dart` (Unit) + `test/features/history/` |
| `15-replay-mode.spec.js` | `integration_test/save_restore_flow_test.dart` |
| `16-daily-future.spec.js` | `test/core/services/daily_seed_service_test.dart` (Unit) |
| `17-print-screen.spec.js` | `test/features/print/print_screen_test.dart` (Widget) |
| `18-integration.spec.js` | `integration_test/new_game_flow_test.dart` + `integration_test/settings_flow_test.dart` |
| `19-diagonal-variant.spec.js` | `test/core/engine/variants/diagonal_variant_test.dart` (Unit) |
| `20-anti-knight.spec.js` | `test/core/engine/variants/anti_knight_variant_test.dart` (Unit) |
| `20-auto-notes.spec.js` | `test/features/game/providers/game_notifier_test.dart` (Unit: autoNotes) |
| `20-cell-marking.spec.js` | `test/features/game/widgets/toolbar_test.dart` (Widget: marking) |
| `20-streak.spec.js` | `test/core/services/streak_test.dart` (Unit) |
| `21-anti-king.spec.js` | `test/core/engine/variants/anti_king_variant_test.dart` (Unit) |
| `21-auto-mistake.spec.js` | `test/core/engine/validator_test.dart` (Unit) |
| `22-animations.spec.js` | `test/features/game/widgets/animations_test.dart` (Widget) |
| `22-even-odd.spec.js` | `test/core/engine/variants/even_odd_variant_test.dart` (Unit) |
| `22-share-result.spec.js` | `test/core/services/puzzle_share_service_test.dart` (Unit) |
| `22-windoku.spec.js` | `test/core/engine/variants/windoku_variant_test.dart` (Unit) |
| `22-xp-system.spec.js` | `test/core/services/xp_service_test.dart` (Unit) |
| `23-time-chart.spec.js` | `test/features/stats/widgets/time_chart_test.dart` (Widget) |
| `23-titles.spec.js` | `test/core/services/title_service_test.dart` (Unit) |
| `23-weekly-challenge.spec.js` | `test/core/services/weekly_seed_service_test.dart` (Unit) |
| `24-accessibility.spec.js` | `test/features/game/widgets/accessibility_test.dart` (Widget) |
| `24-daily-calendar.spec.js` | `test/features/daily/daily_screen_test.dart` (Widget) |
| `24-i18n.spec.js` | `test/core/i18n_test.dart` (Unit) |
| `24-progress.spec.js` | `test/core/services/xp_service_test.dart` (Unit) |
| `24-pwa.spec.js` | N/A (Flutter 네이티브 앱에서 불필요) |
| `24-sound.spec.js` | `test/core/services/sound_service_test.dart` (Unit) |
| `24-stats-filter.spec.js` | `test/features/stats/stats_screen_test.dart` (Widget) |
| `25-puzzle-share.spec.js` | `test/core/services/puzzle_share_service_test.dart` (Unit) |
| `25-tutorial.spec.js` | `test/features/tutorial/tutorial_screen_test.dart` (Widget) |
| `26-hints.spec.js` | `test/core/services/hint_service_test.dart` (Unit) |
| `26-killer.spec.js` | `test/core/engine/variants/killer_variant_test.dart` (Unit) |
| `27-print-variants.spec.js` | `test/features/print/print_screen_test.dart` (Widget) |

**매핑 요약**: 웹앱 45개 파일 → Flutter 약 60개 파일로 분산 (Unit/Widget/Integration 3계층)

---

## 7. 테스트 데이터 및 Fixture

### 7.1 공유 Fixture 파일

```
test/fixtures/
├── boards/
│   ├── solved_9x9_standard.dart      # 완성된 9x9 기본 보드
│   ├── solved_4x4.dart               # 완성된 4x4 보드
│   ├── solved_16x16.dart             # 완성된 16x16 보드
│   ├── partial_9x9_easy.dart         # 부분 완성 easy 보드
│   ├── partial_9x9_master.dart       # 부분 완성 master 보드
│   ├── invalid_board_duplicate.dart   # 중복 있는 유효하지 않은 보드
│   ├── diagonal_9x9.dart             # diagonal 변형 보드
│   ├── killer_9x9_with_cages.dart    # killer 변형 + cage 데이터
│   ├── even_odd_9x9_with_map.dart    # even-odd 변형 + evenOddMap
│   └── windoku_9x9.dart              # windoku 변형 보드
├── puzzles/
│   ├── easy_9x9_puzzle.dart          # 생성된 easy 퍼즐 (board+solution+given)
│   ├── hard_9x9_puzzle.dart          # hard 퍼즐
│   ├── daily_seed_puzzle.dart        # 시드 기반 일일도전 퍼즐
│   └── killer_puzzle_with_cages.dart # killer 퍼즐 + cage
├── game_states/
│   ├── mid_game_state.dart           # 게임 중간 상태 (저장/복원 테스트용)
│   ├── near_complete_state.dart      # 1~2셀 남은 상태 (완료 테스트용)
│   └── with_notes_and_history.dart   # 메모+히스토리 포함 상태
├── stats/
│   ├── sample_stats.dart             # 샘플 통계 데이터
│   └── sample_history.dart           # 샘플 게임 기록 (10개)
└── settings/
    └── default_settings.dart         # 기본 설정값
```

### 7.2 Fixture 예시

```dart
// test/fixtures/boards/solved_9x9_standard.dart
const solved9x9Standard = [
  [5, 3, 4, 6, 7, 8, 9, 1, 2],
  [6, 7, 2, 1, 9, 5, 3, 4, 8],
  [1, 9, 8, 3, 4, 2, 5, 6, 7],
  [8, 5, 9, 7, 6, 1, 4, 2, 3],
  [4, 2, 6, 8, 5, 3, 7, 9, 1],
  [7, 1, 3, 9, 2, 4, 8, 5, 6],
  [9, 6, 1, 5, 3, 7, 2, 8, 4],
  [2, 8, 7, 4, 1, 9, 6, 3, 5],
  [3, 4, 5, 2, 8, 6, 1, 7, 9],
];

// test/fixtures/boards/killer_9x9_with_cages.dart
const killerCages = [
  Cage(cells: [CellPosition(0,0), CellPosition(0,1)], sum: 8),
  Cage(cells: [CellPosition(0,2), CellPosition(1,2)], sum: 12),
  // ...
];
```

### 7.3 테스트 Helper 함수

```dart
// test/helpers/test_helpers.dart

/// ProviderScope 래핑 + 모킹된 StorageService 제공
Widget createTestApp({Widget? child, List<Override>? overrides}) {
  return ProviderScope(
    overrides: overrides ?? [],
    child: MaterialApp(home: child ?? const SizedBox()),
  );
}

/// 게임 상태를 특정 상태로 설정
GameState createGameState({
  int boardSize = 9,
  String difficulty = 'normal',
  String variant = 'standard',
  int mistakes = 0,
  int score = 0,
}) { /* ... */ }

/// 퍼즐 풀기 헬퍼 (테스트용)
void solvePuzzle(WidgetTester tester, List<List<int>> solution, List<List<bool>> given) {
  // given이 false인 셀을 순차 입력
}

/// 모킹된 Hive Box 생성
Box<dynamic> createMockBox() { /* ... */ }
```

### 7.4 Phase별 예상 테스트 실행 시간

| Phase | Unit | Widget | Integration | 총 시간 |
|-------|------|--------|-------------|---------|
| Phase 1 | ~30초 | ~60초 | ~180초 | **~4.5분** |
| Phase 2 | ~8초 | ~15초 | ~45초 | **~1분** |
| Phase 3 | ~8초 | ~15초 | ~60초 | **~1.5분** |
| Phase 4 | ~5초 | ~8초 | ~30초 | **~0.7분** |
| **합계** | **~51초** | **~98초** | **~315초** | **~7.7분** |

---

**문서 끝**
