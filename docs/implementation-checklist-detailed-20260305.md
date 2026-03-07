# 스도쿠 리그(Sudoku League) Flutter 앱 — 상세 구현 체크리스트

**작성일**: 2026-03-05
**버전**: 1.0
**참고 문서**:
- `docs/feature-review-20260305.md` — 최종 기능 목록 (4 Phase, 65개 기능)
- `docs/design-flutter-app-20260305.md` — Flutter 상세 설계 (16섹션)
- `docs/research-flutter-implementation-20260305.md` — 구현 사례 조사

---

## 목차

1. [Phase 1: MVP — 핵심 게임](#phase-1-mvp--핵심-게임)
   - [1.1 프로젝트 셋업](#11-프로젝트-셋업)
   - [1.2 도메인 모델](#12-도메인-모델)
   - [1.3 코어 엔진](#13-코어-엔진)
   - [1.4 변형 규칙 (7종)](#14-변형-규칙-7종)
   - [1.5 Puzzle Worker (Isolate)](#15-puzzle-worker-isolate)
   - [1.6 상태관리 (Providers)](#16-상태관리-providers)
   - [1.7 저장소 서비스](#17-저장소-서비스)
   - [1.8 테마 시스템](#18-테마-시스템)
   - [1.9 다국어 (i18n)](#19-다국어-i18n)
   - [1.10 사운드 시스템](#110-사운드-시스템)
   - [1.11 UI 컴포넌트 — 수도쿠 그리드](#111-ui-컴포넌트--수도쿠-그리드)
   - [1.12 UI 컴포넌트 — 숫자 패드](#112-ui-컴포넌트--숫자-패드)
   - [1.13 UI 컴포넌트 — 도구 모음](#113-ui-컴포넌트--도구-모음)
   - [1.14 UI 컴포넌트 — 강조 시스템](#114-ui-컴포넌트--강조-시스템)
   - [1.15 UI 컴포넌트 — 애니메이션](#115-ui-컴포넌트--애니메이션)
   - [1.16 힌트 시스템](#116-힌트-시스템)
   - [1.17 XP/레벨 시스템](#117-xp레벨-시스템)
   - [1.18 업적/칭호 시스템](#118-업적칭호-시스템)
   - [1.19 화면 — MainMenuScreen](#119-화면--mainmenuscreen)
   - [1.20 화면 — ModeSelectScreen](#120-화면--modeselectscreen)
   - [1.21 화면 — GameScreen](#121-화면--gamescreen)
   - [1.22 화면 — CompleteScreen](#122-화면--completescreen)
   - [1.23 화면 — DailyScreen](#123-화면--dailyscreen)
   - [1.24 화면 — ProfileScreen](#124-화면--profilescreen)
   - [1.25 화면 — StatsScreen](#125-화면--statsscreen)
   - [1.26 화면 — AwardsScreen](#126-화면--awardsscreen)
   - [1.27 화면 — SettingsScreen](#127-화면--settingsscreen)
   - [1.28 화면 — HistoryScreen](#128-화면--historyscreen)
   - [1.29 화면 — TutorialScreen](#129-화면--tutorialscreen)
   - [1.30 화면 — PrintScreen](#130-화면--printscreen)
   - [1.31 화면 — RankingScreen](#131-화면--rankingscreen)
   - [1.32 GoRouter 라우팅](#132-gorouter-라우팅)
   - [1.33 퍼즐 공유/가져오기](#133-퍼즐-공유가져오기)
   - [1.34 일일 도전/주간 챌린지](#134-일일-도전주간-챌린지)
   - [1.35 인쇄/PDF](#135-인쇄pdf)
   - [1.36 AdMob 광고](#136-admob-광고)
   - [1.37 네이티브 기능](#137-네이티브-기능)
   - [1.38 태블릿 최적화](#138-태블릿-최적화)
   - [1.39 CI/CD 파이프라인](#139-cicd-파이프라인)
   - [1.40 스토어 배포 준비](#140-스토어-배포-준비)
2. [Phase 2: 기능 강화](#phase-2-기능-강화)
3. [Phase 3: 소셜/수익화](#phase-3-소셜수익화)
4. [Phase 4: 고급 기능](#phase-4-고급-기능)

---

## Phase 1: MVP — 핵심 게임

> 목표: 스토어 출시 가능한 완전한 스도쿠 게임 (41개 기능)
> 웹앱 62개 기능 1:1 이식 + 네이티브 필수 8개

---

### 1.1 프로젝트 셋업

**파일**: `pubspec.yaml`, `analysis_options.yaml`, `lib/main.dart`, `lib/app.dart`, 전체 디렉토리 구조
**의존성**: 없음 (최초 작업)
**예상 작업량**: M

- [ ] Flutter 프로젝트 생성
  - [ ] `flutter create --org com.sudokuleague sudoku_league` 실행
  - [ ] `pubspec.yaml`에 dependencies 추가: `flutter_riverpod`, `riverpod_annotation`, `go_router`, `hive_ce`, `hive_ce_flutter`, `shared_preferences`, `just_audio`, `google_mobile_ads`, `intl`, `uuid`, `share_plus`, `wakelock_plus`, `vibration`, `url_launcher`, `confetti`, `path_provider`, `collection`, `pdf`, `printing`
  - [ ] `pubspec.yaml`에 dev_dependencies 추가: `riverpod_generator`, `build_runner`, `hive_ce_generator`, `flutter_lints`, `mockito`, `mocktail`
  - [ ] `flutter: generate: true` 설정 (intl 코드 생성)
  - [ ] `assets/sounds/`, `assets/images/` 디렉토리 등록
- [ ] Feature-First 디렉토리 구조 생성
  - [ ] `lib/core/` — `constants/`, `engine/`, `engine/variants/`, `models/`, `services/`, `providers/`, `storage/`, `storage/type_adapters/`, `theme/`
  - [ ] `lib/features/` — `main_menu/`, `mode_select/`, `game/`, `complete/`, `daily/`, `profile/`, `stats/`, `awards/`, `settings/`, `history/`, `tutorial/`, `print/`, `import_puzzle/` (각각 `widgets/`, `providers/` 하위 폴더)
  - [ ] `lib/shared/widgets/`, `lib/shared/extensions/`
  - [ ] `lib/l10n/`
  - [ ] `test/unit/`, `test/widget/`, `integration_test/`
- [ ] 린트 설정
  - [ ] `analysis_options.yaml`에 `flutter_lints` 기반 커스텀 규칙 설정
  - [ ] `prefer_const_constructors`, `prefer_const_declarations` 활성화
- [ ] `lib/main.dart` 앱 진입점 작성
  - [ ] `WidgetsFlutterBinding.ensureInitialized()`
  - [ ] Hive 초기화 (`HiveBoxes.init()`)
  - [ ] MobileAds 초기화
  - [ ] `registerAllVariants()` 호출
  - [ ] `ProviderScope` + `MaterialApp.router` 구성
- [ ] `lib/app.dart` GoRouter 설정 (기본 라우트만 우선)
- [ ] `build_runner` 코드 생성 스크립트 확인: `dart run build_runner build --delete-conflicting-outputs`

---

### 1.2 도메인 모델

**파일**: `lib/core/models/` 하위 14개 파일
**의존성**: 1.1 프로젝트 셋업
**예상 작업량**: L

- [ ] `lib/core/models/cell.dart` — Cell 데이터 클래스
  - [ ] 필드: `row`, `col`, `value`, `state` (CellState enum), `notes` (Set<int>), `colorIndex`
  - [ ] `CellState` enum: `empty`, `given`, `userInput`, `error`
  - [ ] `CellPosition` 클래스: `row`, `col` (경량 좌표)
- [ ] `lib/core/models/cage.dart` — Killer 케이지
  - [ ] `@HiveType(typeId: 1)`: `cells` (List<CellPosition>), `sum` (int)
- [ ] `lib/core/models/board.dart` — Board 중앙 게임 상태
  - [ ] `@HiveType(typeId: 0)`: boardSize, blockSize (BlockSize), cells, solution, given, initialPuzzle, difficulty, variant, mode, score, mistakes, hints, elapsedSeconds, gameOver, dailyDate, notes, history, cellColors, evenOddMap, cages
  - [ ] `BlockSize` 클래스 (`@HiveType(typeId: 2)`): rows, cols
  - [ ] `Board.fromPuzzle(Puzzle puzzle, {String mode, String? dailyDate})` 팩토리
  - [ ] `toJson()`, `fromJson()` 직렬화 메서드
- [ ] `lib/core/models/puzzle.dart` — 생성된 퍼즐 데이터
  - [ ] 필드: board, solution, given, difficulty, boardSize, variant, evenOddMap?, cages?
- [ ] `lib/core/models/game_state.dart` — 게임 진행 상태 (UI 레이어)
  - [ ] 필드: board, selectedCell, noteMode, markingMode, markingColor, highlightedCells, relatedCells, sameNumberCells, conflictCells, isPaused, isGenerating, generateProgress
  - [ ] `GameState.empty()` 팩토리
  - [ ] `GameState.fromBoard(Board board)` 팩토리
  - [ ] `copyWith()` 메서드
- [ ] `lib/core/models/notes.dart` — 연필자국 모델
  - [ ] `Map<String, Set<int>>` 래퍼 ('r_c' 키 형식)
  - [ ] `toggle(row, col, num)`, `get(row, col)`, `clear(row, col)`, `removeNumberFromRelated()` 메서드
- [ ] `lib/core/models/history_entry.dart` — 실행취소 엔트리
  - [ ] `@HiveType(typeId: 3)`: type (input/erase/note/color), row, col, prevValue, newValue, prevNotes, newNotes, prevColor, newColor
- [ ] `lib/core/models/game_record.dart` — 게임 기록
  - [ ] `@HiveType(typeId: 4)`: playedAt, difficulty, variant, boardSize, mode, score, time, mistakes, completed, initialPuzzle?, solution?, given?, evenOddMap?, cages?
- [ ] `lib/core/models/stats.dart` — 통계
  - [ ] `@HiveType(typeId: 5)`: `byDifficulty` (Map<String, DifficultyStats>)
  - [ ] `DifficultyStats` (`@HiveType(typeId: 6)`): totalGames, totalWins, totalWinsNoMistake, totalWinsTimeAttack, bestScore, bestTime, averageTime, totalTime, dailyCompleted, weeklyCompleted
  - [ ] `Stats.defaultStats()` 팩토리
- [ ] `lib/core/models/settings.dart` — 설정
  - [ ] 게임: sound, vibration, autoLock, timer, scoreAnimation, statsMessage, smartHints, numberFirst, mistakeLimit, autoCheckMistakes
  - [ ] UI: darkMode, theme, animations, highContrast
  - [ ] i18n: locale
  - [ ] 기타: volume
  - [ ] `Settings.defaults()` 팩토리
  - [ ] `toPrefs()`, `fromPrefs()` SharedPreferences 매핑
- [ ] `lib/core/models/achievement.dart` — 업적
  - [ ] `AchievementType` enum (20+개)
  - [ ] 필드: type, name, description, category, unlocked, unlockedAt?, progress?, target?
- [ ] `lib/core/models/title.dart` — 칭호
  - [ ] `TitleType` enum (12개)
  - [ ] 필드: type, name, condition, unlocked
- [ ] `lib/core/models/user_xp.dart` — XP/레벨
  - [ ] 필드: totalXP, level, xpForNextLevel
  - [ ] `@HiveType(typeId: 7)`
- [ ] `lib/core/models/daily_challenge.dart` — 일일도전
  - [ ] 필드: date, difficulty, variant, completed, score, time, streakCount
- [ ] `lib/core/models/weekly_challenge.dart` — 주간챌린지
  - [ ] 필드: weekStart, difficulty, variant, completed, score, time

---

### 1.3 코어 엔진

**파일**: `lib/core/engine/` 하위 6개 파일
**의존성**: 1.2 도메인 모델
**예상 작업량**: L

- [ ] `lib/core/engine/board_config.dart` — 보드 크기 설정 (`core/board-config.js` 이식)
  - [ ] `BoardConfig.getBlockSize(int boardSize)` → BlockSize 반환
  - [ ] 매핑: 4→(2,2), 6→(2,3), 9→(3,3), 12→(3,4), 16→(4,4)
  - [ ] `BoardConfig.supportedSizes` → [4, 6, 9, 12, 16]
  - [ ] `BoardConfig.getEmptyCellRange(String difficulty, int boardSize)` → (min, max)
- [ ] `lib/core/engine/solver.dart` — 퍼즐 풀이 (`core/solver.js` 이식)
  - [ ] `SudokuSolver.solve(board, {boardSize, blockSize, variant})` → List<List<int>>?
  - [ ] `SudokuSolver.getCandidates(board, row, col, {boardSize, blockSize, variant})` → Set<int>
  - [ ] `SudokuSolver.countSolutions(board, {boardSize, limit, variant})` → int
  - [ ] MRV (Minimum Remaining Values) 휴리스틱 구현
  - [ ] 변형 규칙 통합: `VariantRegistry.getExtraCells()` 호출
- [ ] `lib/core/engine/generator.dart` — 퍼즐 생성 (`core/generator.js` 이식)
  - [ ] `PuzzleGenerator.generate(difficulty, {boardSize, variant, seed})` → Puzzle
  - [ ] 3단계: (1) 완전 솔루션 생성, (2) 셀 제거 (difficulty별 빈 셀 수), (3) 유일해 검증
  - [ ] 시드 기반 결정론적 생성 (일일도전/주간챌린지용)
  - [ ] Killer 변형: BFS 기반 케이지 생성 (2~4셀 그룹화)
  - [ ] Even-Odd 변형: evenOddMap 생성
- [ ] `lib/core/engine/validator.dart` — 이동 검증 (`core/validator.js` 이식)
  - [ ] `SudokuValidator.validateMove(board, solution, row, col, num, {boardSize, blockSize})` → MoveResult
  - [ ] `SudokuValidator.checkConflicts(board, row, col, num, {boardSize, blockSize, variant, extraData})` → List<CellPosition>
  - [ ] `SudokuValidator.isBoardComplete(board, solution, {boardSize})` → bool
  - [ ] 행/열/블록/변형 그룹 충돌 감지
  - [ ] Killer: 케이지 내 중복 + 합계 검증
- [ ] `lib/core/engine/scorer.dart` — 점수 계산 (`core/scorer.js` 이식)
  - [ ] `Scorer.calculateCellScore(difficulty, hasNotes, elapsedSeconds)` → int
  - [ ] `Scorer.calculateCompletionBonus(difficulty, mistakes, elapsedSeconds)` → int
  - [ ] `Scorer.calculateTimeAttackBonus(difficulty, remainingTime, totalTime, mistakes)` → int
  - [ ] 난이도별 기본 점수: easy=10, normal=20, hard=30, expert=50, master=80
- [ ] `lib/core/constants/game_constants.dart` — 공유 상수 (`utils/constants.js` 이식)
  - [ ] `DIFFICULTY_LABELS` Map<String, String> (ko/en)
  - [ ] `VARIANT_LABELS` Map<String, String> (ko/en)
  - [ ] `DIFFICULTY_ORDER` List<String>: ['easy', 'normal', 'hard', 'expert', 'master']
  - [ ] `MARKING_COLORS` List<Color> (6색)
  - [ ] `MAX_HISTORY_RECORDS` = 200
  - [ ] `AUTO_SAVE_INTERVAL` = 30 (초)
  - [ ] `MAX_UNDO_STACK` = 100
  - [ ] `DEFAULT_HINTS` = 3

---

### 1.4 변형 규칙 (7종)

**파일**: `lib/core/engine/variant_rules.dart`, `lib/core/engine/variants/` 하위 7개 파일
**의존성**: 1.3 코어 엔진
**예상 작업량**: M

- [ ] `lib/core/engine/variant_rules.dart` — 레지스트리 (`core/variant-rules.js` 이식)
  - [ ] `VariantRule` abstract 클래스: key, label, description, supportedSizes, hasExtraData, `getExtraCells()`, `getPaintInfo()`
  - [ ] `VariantPaintInfo` 클래스: backgroundColor?, extraBorder?, overlayText?
  - [ ] `VariantRegistry` 클래스: `register()`, `get()`, `getAll()`, `getExtraCells()` static 메서드
  - [ ] `registerAllVariants()` 함수 (main.dart에서 호출)
- [ ] `lib/core/engine/variants/standard_variant.dart`
  - [ ] key='standard', supportedSizes=[4,6,9,12,16]
  - [ ] `getExtraCells()` → 빈 리스트 (추가 규칙 없음)
  - [ ] `getPaintInfo()` → null
- [ ] `lib/core/engine/variants/diagonal_variant.dart`
  - [ ] key='diagonal', supportedSizes=[9]
  - [ ] `getExtraCells()`: 주대각선 (row==col), 부대각선 (row+col==boardSize-1) 셀 반환
  - [ ] `getPaintInfo()`: 대각선 셀에 반투명 배경색
- [ ] `lib/core/engine/variants/anti_knight_variant.dart`
  - [ ] key='anti-knight', supportedSizes=[9]
  - [ ] `getExtraCells()`: 나이트 이동 위치 (L자) 8방향 셀 반환
  - [ ] `getPaintInfo()` → null (시각 요소 없음)
- [ ] `lib/core/engine/variants/anti_king_variant.dart`
  - [ ] key='anti-king', supportedSizes=[9]
  - [ ] `getExtraCells()`: 킹 이동 위치 (대각선 인접) 4방향 셀 반환
  - [ ] `getPaintInfo()` → null
- [ ] `lib/core/engine/variants/even_odd_variant.dart`
  - [ ] key='even-odd', supportedSizes=[9]
  - [ ] `getExtraCells()` → 빈 리스트 (추가 영역 규칙 없음, evenOddMap으로 검증)
  - [ ] `getPaintInfo()`: 짝수 셀→원 마커, 홀수 셀→마름모 마커
  - [ ] `generateEvenOddMap(solution)` → List<List<int>> (0=none, 1=even, 2=odd)
- [ ] `lib/core/engine/variants/windoku_variant.dart`
  - [ ] key='windoku', supportedSizes=[9]
  - [ ] `getExtraCells()`: 4개 윈도우 영역 (rows 1-3,5-7 x cols 1-3,5-7) 셀 반환
  - [ ] `getPaintInfo()`: 윈도우 영역 셀에 반투명 배경색
- [ ] `lib/core/engine/variants/killer_variant.dart`
  - [ ] key='killer', supportedSizes=[9]
  - [ ] `getExtraCells()`: 케이지 내 다른 셀 반환 (cages extraData 필요)
  - [ ] `getPaintInfo()`: 점선 케이지 경계 + 좌상단 합계 텍스트
  - [ ] `generateCages(solution, boardSize)` → List<Cage>: BFS 기반 2~4셀 그룹화, 합계 계산

---

### 1.5 Puzzle Worker (Isolate)

**파일**: `lib/core/engine/puzzle_isolate.dart`
**의존성**: 1.3 코어 엔진, 1.4 변형 규칙
**예상 작업량**: M

- [ ] `lib/core/engine/puzzle_isolate.dart` — Dart Isolate (`core/puzzle-worker.js` 이식)
  - [ ] `PuzzleIsolate.generate(difficulty, boardSize, variant, [dailyDate])` — `Isolate.run()` 기반 단순 생성
  - [ ] `PuzzleIsolate.generateWithProgress(difficulty, boardSize, variant, {onProgress})` — `Isolate.spawn()` + SendPort/ReceivePort 양방향 통신
  - [ ] `_GenerateParams` 내부 클래스: difficulty, boardSize, variant, sendPort
  - [ ] `_generateWorker(params)` static 함수: Isolate 내부 실행
  - [ ] 보드 크기별 분기: 4x4~9x9은 메인 스레드, 12x12~16x16은 Isolate 필수
  - [ ] Isolate 내 변형 규칙 인라인 (메모리 비공유 제약)
  - [ ] 진행률 보고: ProgressUpdate(double) 메시지 전송 (16x16 대형 보드)

---

### 1.6 상태관리 (Providers)

**파일**: `lib/core/providers/` 하위 8개 파일, `lib/features/game/providers/` 하위 3개 파일
**의존성**: 1.2 모델, 1.3 엔진, 1.7 저장소
**예상 작업량**: L

- [ ] `lib/features/game/providers/game_notifier.dart` — 게임 상태 Notifier (`game/board.js` Board 클래스 이식)
  - [ ] `@riverpod class GameNotifier extends _$GameNotifier`
  - [ ] `build()` → `GameState.empty()`
  - [ ] `newGame({difficulty, boardSize, variant, mode, dailyDate, duration})` — 퍼즐 생성 + 상태 초기화
  - [ ] `loadSavedGame()` — Hive에서 Board 복원
  - [ ] `selectCell(row, col)` — 셀 선택 + 강조 업데이트
  - [ ] `inputNumber(num)` — 숫자 입력 + 검증 + 점수 + 충돌 감지 + 메모 자동 제거 + 완료 체크
  - [ ] `erase()` — 선택 셀 지우기
  - [ ] `toggleNoteMode()`, `toggleMarkingMode(color)` — 모드 전환
  - [ ] `addNote(num)` — 연필자국 토글
  - [ ] `undo()` — 실행취소 (history 스택 pop)
  - [ ] `useHint()` — HintService 호출 + 힌트 카운트 차감
  - [ ] `autoNotes()` — 전체 빈 셀 후보 자동 메모
  - [ ] `pause()`, `resume()` — 일시정지
  - [ ] `saveGame()` — StorageService로 Board 저장
  - [ ] `_startTimer()`, `_stopTimer()` — Timer.periodic 관리
  - [ ] `_scheduleAutoSave()` — 30초 간격 자동저장
  - [ ] `ref.onDispose()`: Timer, autoSave 정리
- [ ] `lib/features/game/providers/input_provider.dart` — 입력 모드 (`game/input.js` 이식)
  - [ ] numberFirst 모드 지원: 숫자 먼저 선택 → 셀 터치 시 즉시 입력
  - [ ] 선택된 숫자 상태 관리
- [ ] `lib/features/game/providers/highlight_provider.dart` — 강조 로직 (`ui/highlight.js` 이식)
  - [ ] 선택 셀, 같은 행/열/블록, 같은 숫자, 충돌 셀 계산
  - [ ] 변형별 추가 하이라이트 (대각선, 윈도쿠 윈도우, 킬러 케이지)
- [ ] `lib/core/providers/settings_provider.dart` — 설정 Provider
  - [ ] `@riverpod class SettingsNotifier extends _$SettingsNotifier`
  - [ ] `build()`: SharedPreferences에서 Settings 로드
  - [ ] `updateSetting(key, value)` → 즉시 저장
  - [ ] 각 설정 항목별 토글/변경 메서드
- [ ] `lib/core/providers/theme_provider.dart` — 테마 Provider
  - [ ] 현재 테마명 + 다크 모드 상태 → ThemeData 생성
  - [ ] `ref.watch(settingsProvider)` 연동
- [ ] `lib/core/providers/locale_provider.dart` — 로케일 Provider
  - [ ] Locale 객체 관리, 설정 연동
- [ ] `lib/core/providers/xp_provider.dart` — XP/레벨 Provider
  - [ ] Hive에서 UserXP 로드/저장
  - [ ] `addXP(amount)` → 레벨업 체크
- [ ] `lib/core/providers/stats_provider.dart` — 통계 Provider
  - [ ] Hive에서 Stats 로드/저장
  - [ ] `recordGame(GameRecord)` → 난이도별 통계 업데이트
- [ ] `lib/core/providers/sound_provider.dart` — 사운드 Provider
  - [ ] SoundService 래핑, 설정 연동
- [ ] `lib/core/providers/ad_provider.dart` — 광고 Provider
  - [ ] AdMob 초기화, 배너/전면/보상형 광고 관리
  - [ ] 프리미엄 상태 체크 (광고 숨김)

---

### 1.7 저장소 서비스

**파일**: `lib/core/storage/storage_service.dart`, `lib/core/storage/hive_boxes.dart`, `lib/core/storage/type_adapters/` 하위 파일
**의존성**: 1.2 모델
**예상 작업량**: M

- [ ] `lib/core/storage/hive_boxes.dart` — Hive Box 상수 + 초기화
  - [ ] Box 이름 상수: `gameBox`, `historyBox`, `statsBox`
  - [ ] `HiveBoxes.init()`: TypeAdapter 등록 (Board, Cage, BlockSize, HistoryEntry, GameRecord, Stats, DifficultyStats, UserXP) + Box 열기
- [ ] `lib/core/storage/type_adapters/` — Hive TypeAdapter
  - [ ] `board_adapter.dart` (TypeId: 0)
  - [ ] `cage_adapter.dart` (TypeId: 1)
  - [ ] `block_size_adapter.dart` (TypeId: 2)
  - [ ] `history_entry_adapter.dart` (TypeId: 3)
  - [ ] `game_record_adapter.dart` (TypeId: 4)
  - [ ] `stats_adapter.dart` (TypeId: 5, 6)
  - [ ] `user_xp_adapter.dart` (TypeId: 7)
- [ ] `lib/core/storage/storage_service.dart` — 통합 래퍼 (`utils/storage.js` 이식)
  - [ ] `loadGame()`, `saveGame(Board)`, `clearGame()` — 현재 게임
  - [ ] `loadStats()`, `saveStats(Stats)` — 통계
  - [ ] `loadGameHistory()`, `addGameRecord(GameRecord)` — 게임 기록 (max 200)
  - [ ] `loadUserXP()`, `saveUserXP(UserXP)` — XP
  - [ ] `loadAchievements()`, `saveAchievements()` — 업적
  - [ ] `loadDailyChallenge()`, `saveDailyChallenge()` — 일일도전
  - [ ] `loadWeeklyChallenge()`, `saveWeeklyChallenge()` — 주간챌린지
  - [ ] `loadStreak()`, `saveStreak()` — 연속 출석
  - [ ] `migrateIfNeeded()` — 데이터 버전 마이그레이션
  - [ ] `clearAllData()` — 초기화 (설정 화면용)
- [ ] SharedPreferences 키 상수 클래스 (`PrefsKeys`)

---

### 1.8 테마 시스템

**파일**: `lib/core/theme/app_theme.dart`, `lib/core/theme/app_colors.dart`, `lib/core/theme/theme_constants.dart`
**의존성**: 1.1 프로젝트 셋업
**예상 작업량**: M

- [ ] `lib/core/theme/app_colors.dart` — ThemeExtension
  - [ ] `AppColors extends ThemeExtension<AppColors>`
  - [ ] 18+ 색상 필드: bgMain, bgWhite, primary, textGiven, textInput, textError, cellSelected, cellHighlight, cellRelated, cellConflict, cellBorder, blockBorder, noteColor, scoreBg, diagonalBg, windokuBg, killerBorder, evenMarker, oddMarker
  - [ ] `copyWith()`, `lerp()` 메서드 구현
- [ ] `lib/core/theme/theme_constants.dart` — 6개 테마 색상 매핑
  - [ ] `themeMap` (라이트): default, ocean, forest, sunset, lavender, rose
  - [ ] `darkThemeMap` (다크): 6개 테마 다크 버전
  - [ ] 웹앱 CSS 변수 → Color 1:1 매핑
- [ ] `lib/core/theme/app_theme.dart` — ThemeData 빌더
  - [ ] `buildTheme(String themeName, bool isDark)` → ThemeData
  - [ ] ColorScheme.fromSeed 사용
  - [ ] scaffoldBackgroundColor, extensions 설정
  - [ ] 고대비 모드 별도 색상셋

---

### 1.9 다국어 (i18n)

**파일**: `lib/l10n/app_ko.arb`, `lib/l10n/app_en.arb`
**의존성**: 1.1 프로젝트 셋업
**예상 작업량**: M

- [ ] `lib/l10n/app_ko.arb` — 한국어 번역 (~130+ 키)
  - [ ] 네비게이션: nav* (3키)
  - [ ] 메인 화면: main* (8키)
  - [ ] 모드 선택: mode* (10키)
  - [ ] 변형 이름: variant* (14키)
  - [ ] 난이도: difficulty* (5키)
  - [ ] 게임 화면: game* (15키)
  - [ ] 완료 화면: complete* (8키)
  - [ ] 프로필: profile* (6키)
  - [ ] 통계: stats* (8키)
  - [ ] 업적: achievement* (25키)
  - [ ] 칭호: title* (12키)
  - [ ] 설정: settings* (12키)
  - [ ] 공통: common* (10키)
- [ ] `lib/l10n/app_en.arb` — 영어 번역 (동일 키 구조)
- [ ] `l10n.yaml` 설정 파일 (arb-dir, template-arb-file, output-localization-file)
- [ ] `lib/core/providers/locale_provider.dart`에서 런타임 로케일 전환 연동

---

### 1.10 사운드 시스템

**파일**: `lib/core/services/sound_service.dart`, `assets/sounds/` 6개 파일
**의존성**: 1.6 Providers (settings 연동)
**예상 작업량**: S

- [ ] 효과음 에셋 6종 준비 (wav 포맷)
  - [ ] `assets/sounds/tap.wav` — 셀 선택/버튼 터치
  - [ ] `assets/sounds/correct.wav` — 정답 입력 (상승음)
  - [ ] `assets/sounds/wrong.wav` — 오답 입력 (하강음)
  - [ ] `assets/sounds/complete.wav` — 게임 완료 (팬파레)
  - [ ] `assets/sounds/hint.wav` — 힌트 사용 (신호음)
  - [ ] `assets/sounds/undo.wav` — 실행취소
- [ ] `lib/core/services/sound_service.dart` — SoundService (`utils/sound.js` 이식)
  - [ ] `SoundEffect` enum: tap, correct, wrong, complete, hint, undo (각 fileName)
  - [ ] `@riverpod class SoundService extends _$SoundService`
  - [ ] `play(SoundEffect)` — just_audio AudioPlayer로 재생
  - [ ] `setEnabled(bool)`, `setVolume(int)` — 설정 연동
  - [ ] `ref.watch(settingsProvider)` → sound, volume 자동 반영

---

### 1.11 UI 컴포넌트 — 수도쿠 그리드

**파일**: `lib/features/game/widgets/sudoku_grid.dart`, `lib/features/game/widgets/sudoku_painter.dart`
**의존성**: 1.6 GameNotifier, 1.4 변형 규칙
**예상 작업량**: L

- [ ] `lib/features/game/widgets/sudoku_grid.dart` — 그리드 메인 위젯 (`ui/grid.js` 이식)
  - [ ] `SudokuGrid extends ConsumerWidget`
  - [ ] 보드 크기 분기: ≤9 → `SudokuWidgetGrid`, ≥12 → `SudokuCanvasGrid`
  - [ ] `LayoutBuilder`로 가용 크기 계산
  - [ ] `GestureDetector` onTapDown: 터치 좌표 → (row, col) 변환 → selectCell 호출
- [ ] Widget 기반 그리드 (4x4, 6x6, 9x9)
  - [ ] `GridView.builder`로 셀 위젯 배치
  - [ ] 각 셀: 배경색 (선택/강조/충돌/변형), 숫자 텍스트, 연필자국, 마킹 색상
  - [ ] 블록 경계 굵은 테두리 (blockSize 기반 계산)
  - [ ] given 셀 굵은 글꼴 + 기본색, userInput 셀 파란색
- [ ] `lib/features/game/widgets/sudoku_painter.dart` — CustomPainter (12x12, 16x16)
  - [ ] `SudokuPainter extends CustomPainter`
  - [ ] `paint(Canvas, Size)` 렌더링 순서:
    1. 셀 배경 (선택/강조/오류/변형 특수 배경)
    2. 변형 오버레이 (대각선 배경, 윈도쿠 영역)
    3. 킬러 케이지 점선 경계 + 합계 텍스트
    4. 짝홀 마커 (원/마름모)
    5. 셀 마킹 색상
    6. 그리드 라인 (일반 1px + 블록 경계 3px)
    7. 숫자 텍스트 (given/userInput/error 색상 분리)
    8. 연필자국 (작은 숫자 3x3 배치)
  - [ ] `shouldRepaint()`: cells, selectedRow/Col, boardSize 비교
  - [ ] `RepaintBoundary`로 감싸기
  - [ ] 레이어 분리: 정적 (격자선) vs 동적 (숫자/하이라이트)

---

### 1.12 UI 컴포넌트 — 숫자 패드

**파일**: `lib/features/game/widgets/numberpad.dart`
**의존성**: 1.6 GameNotifier
**예상 작업량**: S

- [ ] `NumberpadWidget extends ConsumerWidget` (`ui/numberpad.js` 이식)
  - [ ] `Wrap` 레이아웃으로 1~N 버튼 배치 (N = boardSize)
  - [ ] 각 `NumberButton`: 숫자, isCompleted (사용 완료 페이드아웃), isHighlighted
  - [ ] 사용 완료 숫자 감지: `board.getNumberCount(num) >= boardSize`
  - [ ] numberFirst 모드: 숫자 선택 → 강조 상태 유지 → 셀 터치 시 입력
  - [ ] 보드 크기별 버튼 크기 조절 (16x16일 때 더 작게)

---

### 1.13 UI 컴포넌트 — 도구 모음

**파일**: `lib/features/game/widgets/toolbar.dart`
**의존성**: 1.6 GameNotifier
**예상 작업량**: M

- [ ] `ToolbarWidget extends ConsumerWidget` (`ui/toolbar.js` 이식)
  - [ ] Row 레이아웃으로 6개 도구 버튼 배치
  - [ ] 되돌리기 (`Icons.undo`): `gameNotifier.undo()` 호출
  - [ ] 지우기 (`Icons.delete_outline`): `gameNotifier.erase()` 호출
  - [ ] 메모 (`Icons.edit_note`): `gameNotifier.toggleNoteMode()`, 활성 시 강조
  - [ ] 마킹 (`Icons.palette`): `gameNotifier.toggleMarkingMode(color)`, 6색 팔레트 서브메뉴
  - [ ] 힌트 (`Icons.lightbulb`): `gameNotifier.useHint()`, 남은 힌트 수 뱃지
  - [ ] 자동메모 (`Icons.auto_fix_high`): `gameNotifier.autoNotes()`
  - [ ] 각 버튼 사운드 + 햅틱 피드백 연동

---

### 1.14 UI 컴포넌트 — 강조 시스템

**파일**: `lib/features/game/providers/highlight_provider.dart` (1.6에서 선언), 그리드 위젯에서 사용
**의존성**: 1.4 변형 규칙
**예상 작업량**: M

- [ ] 강조 로직 구현 (`ui/highlight.js` 이식)
  - [ ] 선택 셀: 진한 배경
  - [ ] 관련 셀: 같은 행/열/블록 연한 배경
  - [ ] 변형 추가 관련 셀: 대각선, 윈도쿠 윈도우, 킬러 케이지 셀
  - [ ] 같은 숫자: 보드 전체에서 동일 숫자 강조
  - [ ] 충돌 셀: 빨간 배경 (오답 입력 시)
  - [ ] 하이라이트 Set<CellPosition> → GameState에 반영

---

### 1.15 UI 컴포넌트 — 애니메이션

**파일**: `lib/features/game/widgets/` 내 애니메이션 관련, `lib/shared/widgets/`
**의존성**: 1.11 그리드
**예상 작업량**: M

- [ ] 셀 입력 바운스 (`css/animations.css` inputBounce 이식)
  - [ ] `BounceCell` StatefulWidget + `AnimationController`
  - [ ] `ScaleTransition` 1.0 → 1.3 → 1.0 (200ms)
  - [ ] trigger 변경 시 forward(from: 0)
- [ ] 셀 웨이브 — 게임 완료 (`cellWave` 이식)
  - [ ] `CompletionWave` StatefulWidget
  - [ ] Staggered animation: 좌상단→우하단 순차 딜레이
  - [ ] `Interval` 커브로 시차 제어 (1500ms 전체)
- [ ] 노트 페이드인 (`noteFadeIn` 이식)
  - [ ] `FadeTransition` (200ms)
- [ ] 셀 흔들림 — 오류 (`cellShake` 이식)
  - [ ] 커스텀 `ShakeAnimation`: 좌우 -5px → +5px 반복 (300ms)
- [ ] 점수 팝업 (`scoreFloat` 이식)
  - [ ] `SlideTransition` 위로 이동 + `FadeTransition` 페이드아웃
  - [ ] `AnimatedCounter` — 숫자 카운트업 효과
- [ ] 축포 효과 — 게임 완료 (`ui/confetti.js` 이식)
  - [ ] `confetti` 패키지: `ConfettiController`, `ConfettiWidget`
  - [ ] blastDirectionality: explosive, 50 particles, 3초
- [ ] 화면 전환 애니메이션
  - [ ] GoRouter `CustomTransitionPage` + `SlideTransition`

---

### 1.16 힌트 시스템

**파일**: `lib/core/services/hint_service.dart`
**의존성**: 1.3 엔진, 1.4 변형 규칙
**예상 작업량**: M

- [ ] `lib/core/services/hint_service.dart` — 힌트 엔진 (`game/hints.js` 이식)
  - [ ] `HintService.findBestHint(board, solution, given, {boardSize, blockSize, variant, extraData})` → Hint?
  - [ ] 우선순위 기반 8가지 전략:
    1. `_findLastInRow()` — 행에 빈 셀 1개
    2. `_findLastInCol()` — 열에 빈 셀 1개
    3. `_findLastInBlock()` — 블록에 빈 셀 1개
    4. `_findLastInVariantGroup()` — 변형 그룹에 빈 셀 1개 (대각선, 윈도쿠 윈도우)
    5. `_findHiddenSingle()` — 영역 내 유일 후보
    6. `_findNakedSingle()` — 셀의 후보가 1개
    7. `_findNakedPair()` — 네이키드 페어
    8. `_findPointingPair()` — 포인팅 페어
  - [ ] fallback: 랜덤 빈 셀의 정답 공개
  - [ ] `Hint` 클래스: type (HintType enum), row, col, value, message (한국어)
  - [ ] `HintType` enum: lastInRow, lastInCol, lastInBlock, lastInVariantGroup, hiddenSingle, nakedSingle, nakedPair, pointingPair, direct

---

### 1.17 XP/레벨 시스템

**파일**: `lib/core/services/xp_service.dart`
**의존성**: 1.2 모델 (UserXP), 1.7 저장소
**예상 작업량**: M

- [ ] `lib/core/services/xp_service.dart` (`utils/xp.js` 이식)
  - [ ] `XPService.calculateGameXP(GameResult)` → int
    - [ ] 난이도별 base XP: easy=20, normal=40, hard=70, expert=100, master=150
    - [ ] XP_MULTIPLIERS: noMistakes(1.5), noHints(1.3), speedBonus(1.2), dailyChallenge(2.0), weeklyChallenge(1.5), streakBonus(1.1~1.5)
  - [ ] `XPService.getLevelFromXP(int totalXP)` → int
    - [ ] 이차 성장 테이블: level = floor(sqrt(totalXP / 50))
    - [ ] 최대 레벨 99
  - [ ] `XPService.getXPForLevel(int level)` → int (레벨 도달 필요 XP)
  - [ ] `XPService.getXPProgress(int totalXP)` → (currentLevelXP, nextLevelXP, progress%)

---

### 1.18 업적/칭호 시스템

**파일**: `lib/core/services/achievement_service.dart`, `lib/core/services/title_service.dart`
**의존성**: 1.2 모델, 1.7 저장소
**예상 작업량**: M

- [ ] `lib/core/services/achievement_service.dart` (`utils/achievements.js` 이식)
  - [ ] 20+ 업적 정의 (4카테고리: 클리어, 속도, 도전, 변형)
  - [ ] `checkAfterGame(GameResult, Stats)` → List<Achievement> (새로 달성된 업적)
  - [ ] 각 업적 조건 평가 로직 (예: 첫 승리, 퍼펙트 게임, 7일 연속, 모든 변형 클리어 등)
  - [ ] 진행률 추적 (progress/target)
- [ ] `lib/core/services/title_service.dart` (`utils/titles.js` 이식)
  - [ ] 12개 칭호 정의 (8 레벨 기반 + 4 업적 기반)
  - [ ] `getUnlockedTitles(int level, List<Achievement>)` → List<Title>
  - [ ] 활성 칭호 선택/저장

---

### 1.19 화면 — MainMenuScreen

**파일**: `lib/features/main_menu/main_menu_screen.dart`, `lib/features/main_menu/widgets/` 3개, `lib/features/main_menu/providers/main_menu_provider.dart`
**의존성**: 1.6 Providers, 1.7 저장소, 1.36 AdMob
**예상 작업량**: M

- [ ] `MainMenuScreen` (`screens/main.js` 이식)
  - [ ] 레벨 뱃지 + 활성 칭호 표시 (`LevelBadge` 위젯)
  - [ ] 새 게임 버튼 → `/mode-select` 네비게이션
  - [ ] 계속하기 카드 (저장 게임 존재 시) → `/game` (loadSaved: true)
  - [ ] 일일도전 카드 (날짜, 진행 상태) → `/daily`
  - [ ] 주간챌린지 카드 (변형/난이도) → `/game` (isWeekly: true)
  - [ ] Row: 게임 기록 버튼 → `/history`, 인쇄 버튼 → `/mode-select` (forPrint: true)
  - [ ] 하단 광고 배너 (`AdBannerWidget`)
- [ ] `lib/features/main_menu/widgets/game_cards.dart` — 일일도전/주간챌린지/계속하기 카드
- [ ] `lib/features/main_menu/widgets/level_badge.dart` — 레벨 뱃지 + 칭호
- [ ] `lib/features/main_menu/widgets/menu_buttons.dart` — 새게임/기록/인쇄 버튼
- [ ] `lib/features/main_menu/providers/main_menu_provider.dart`
  - [ ] `hasSavedGame`, `dailyChallenge`, `weeklyChallenge`, `userXP`, `activeTitle`, `bestScore`

---

### 1.20 화면 — ModeSelectScreen

**파일**: `lib/features/mode_select/mode_select_screen.dart`, `lib/features/mode_select/widgets/` 4개, `lib/features/mode_select/providers/mode_select_provider.dart`
**의존성**: 1.4 변형 규칙, 1.6 Providers
**예상 작업량**: M

- [ ] `ModeSelectScreen` (`screens/mode-select.js` 이식)
  - [ ] forPrint 파라미터 분기 (인쇄 모드 vs 게임 모드)
  - [ ] 게임 모드 선택: classic / timeAttack (`GameModeSelector`)
  - [ ] 타임어택 시 제한 시간 선택 (`TimeLimitSelector`)
  - [ ] 보드 크기 선택: 4x4~16x16 (`BoardSizeSelector`)
  - [ ] 변형 규칙 선택: 7종 (`VariantSelector`)
  - [ ] 9x9 전용 변형: non-9x9 크기 선택 시 standard 외 비활성
  - [ ] 인쇄 모드: 출력 갯수 선택
  - [ ] 다음 버튼 → `DifficultyModal` 표시
- [ ] `lib/features/mode_select/providers/mode_select_provider.dart`
  - [ ] selectedMode, selectedBoardSize, selectedVariant, selectedDuration, printCount
  - [ ] `isVariantAvailable(variant, boardSize)` 제약 체크

---

### 1.21 화면 — GameScreen

**파일**: `lib/features/game/game_screen.dart`, `lib/features/game/widgets/game_header.dart`, `lib/features/game/widgets/pause_overlay.dart`, `lib/features/game/widgets/cell_note_widget.dart`
**의존성**: 1.11~1.16 모든 UI 컴포넌트
**예상 작업량**: L

- [ ] `GameScreen` (`screens/game.js` 이식)
  - [ ] Column 레이아웃: GameHeader → SudokuGrid → Toolbar → Numberpad
  - [ ] params 수신: difficulty, boardSize, variant, mode, loadSaved, isDaily, isWeekly
  - [ ] 화면 진입 시 퍼즐 생성 (isGenerating → 로딩 인디케이터)
  - [ ] 보드 완료 감지 → `/complete` 네비게이션
  - [ ] 사이드 이펙트: `ref.listen()` → 사운드 재생, 햅틱 피드백
  - [ ] 자동저장 (30초 간격)
  - [ ] 일시정지 오버레이 (`PauseOverlay`)
  - [ ] 키보드 입력: `RawKeyboardListener` 방향키 이동 + 숫자키 입력
- [ ] `lib/features/game/widgets/game_header.dart`
  - [ ] 타이머 표시 (MM:SS), 점수, 실수 카운터, 난이도 뱃지
  - [ ] 일시정지 버튼, 메뉴 버튼
- [ ] `lib/features/game/widgets/pause_overlay.dart`
  - [ ] 일시정지 시 보드 가림 + 계속하기/포기 버튼
- [ ] `lib/features/game/widgets/cell_note_widget.dart`
  - [ ] 3x3 배치 작은 숫자, 보드 크기별 글꼴 크기 조절

---

### 1.22 화면 — CompleteScreen

**파일**: `lib/features/complete/complete_screen.dart`, `lib/features/complete/widgets/` 5개, `lib/features/complete/providers/complete_provider.dart`
**의존성**: 1.17 XP, 1.18 업적, 1.15 애니메이션
**예상 작업량**: M

- [ ] `CompleteScreen` (`screens/complete.js` 이식)
  - [ ] 최종 점수 표시 (`ScoreDisplay` — 카운트업 애니메이션)
  - [ ] 소요 시간, 등수 표시 (`RankDisplay`)
  - [ ] XP 획득 + 레벨업 애니메이션 (`XpProgress`)
  - [ ] 업적 잠금해제 알림 (`AchievementPopup`)
  - [ ] 새 게임 버튼 → `/mode-select`, 홈으로 버튼 → `/`
  - [ ] 결과 공유 버튼 (`ShareButton`)
  - [ ] 축포 효과 (`ConfettiWidget`)
  - [ ] 전면 광고 표시 (게임 완료 시)

---

### 1.23 화면 — DailyScreen

**파일**: `lib/features/daily/daily_screen.dart`, `lib/features/daily/widgets/` 2개, `lib/features/daily/providers/daily_provider.dart`
**의존성**: 1.34 일일 도전 서비스
**예상 작업량**: M

- [ ] `DailyScreen` (`screens/daily.js` 이식)
  - [ ] 오늘의 도전: 난이도, 변형 표시
  - [ ] 시작 버튼 → `/game` (isDaily: true)
  - [ ] 연속 달성 (streak) 표시 (`StreakDisplay`)
  - [ ] 캘린더 뷰: 이번 달 완료한 날 마킹 (`DailyCalendar`)

---

### 1.24 화면 — ProfileScreen

**파일**: `lib/features/profile/profile_screen.dart`, `lib/features/profile/widgets/` 3개, `lib/features/profile/providers/profile_provider.dart`
**의존성**: 1.17 XP, 1.18 업적/칭호, 1.36 AdMob
**예상 작업량**: M

- [ ] `ProfileScreen` (`screens/profile.js` 이식)
  - [ ] 레벨 + XP 진행률 바 (`LevelProgress`)
  - [ ] 활성 칭호 선택 (`TitleSelector`)
  - [ ] 통계 요약 (승률, 최고점수) (`StatsSummary`)
  - [ ] 버튼: 업적 → `/awards`, 통계 → `/stats`, 설정 → `/settings`, 튜토리얼 → `/tutorial`
  - [ ] 하단 광고 배너

---

### 1.25 화면 — StatsScreen

**파일**: `lib/features/stats/stats_screen.dart`, `lib/features/stats/widgets/` 4개, `lib/features/stats/providers/stats_provider.dart`
**의존성**: 1.6 Stats Provider
**예상 작업량**: M

- [ ] `StatsScreen` (`screens/stats.js` + `screens/ranking.js` 이식)
  - [ ] 난이도별 탭 5개 (`DifficultyTabs`)
  - [ ] 통계 카드: 게임 수, 승률, 최고점수, 평균시간 (`StatsCard`)
  - [ ] 시간 분포 차트 (`TimeChart` — `ui/time-chart.js` 이식)
  - [ ] 로컬 랭킹 목록 (`RankingList`)

---

### 1.26 화면 — AwardsScreen

**파일**: `lib/features/awards/awards_screen.dart`, `lib/features/awards/widgets/` 2개, `lib/features/awards/providers/awards_provider.dart`
**의존성**: 1.18 업적/칭호
**예상 작업량**: M

- [ ] `AwardsScreen` (`screens/awards.js` 이식)
  - [ ] 업적 그리드: 4카테고리 정렬, 잠금/해제 상태 (`AchievementGrid`)
  - [ ] 칭호 목록: 잠금/해제 상태, 활성 칭호 선택 (`TitleList`)
  - [ ] 업적 상세 팝업 (진행률, 설명)

---

### 1.27 화면 — SettingsScreen

**파일**: `lib/features/settings/settings_screen.dart`, `lib/features/settings/widgets/` 3개, `lib/features/settings/providers/settings_notifier.dart`
**의존성**: 1.6 Settings Provider
**예상 작업량**: M

- [ ] `SettingsScreen` (`screens/settings.js` 이식)
  - [ ] 게임 설정 섹션: 사운드, 진동, 자동잠금, 타이머, 점수 애니메이션, 통계 메시지, 스마트 힌트, 숫자우선모드, 실수 제한, 자동검증
  - [ ] UI 설정 섹션: 다크 모드 (auto/light/dark), 테마 선택 (`ThemePicker`), 고대비 모드, 애니메이션
  - [ ] 언어 설정: 한국어/영어 (`LanguagePicker`)
  - [ ] 음량 조절 슬라이더
  - [ ] 데이터 초기화 버튼 (확인 다이얼로그)
  - [ ] 각 `ToggleSetting` 위젯: SwitchListTile 형태

---

### 1.28 화면 — HistoryScreen

**파일**: `lib/features/history/history_screen.dart`, `lib/features/history/widgets/` 2개, `lib/features/history/providers/history_provider.dart`
**의존성**: 1.7 저장소
**예상 작업량**: M

- [ ] `HistoryScreen` (`screens/history.js` 이식)
  - [ ] 게임 기록 목록 (최대 200개) — `ListView.builder` (`HistoryList`)
  - [ ] 기록 카드: 날짜, 난이도, 변형, 보드 크기, 점수, 시간, 완료 여부 (`HistoryCard`)
  - [ ] 재생 버튼: 동일 퍼즐 다시 풀기 → `/game` (replay 데이터 전달)

---

### 1.29 화면 — TutorialScreen

**파일**: `lib/features/tutorial/tutorial_screen.dart`, `lib/features/tutorial/widgets/` 2개, `lib/features/tutorial/providers/tutorial_provider.dart`
**의존성**: 1.11 그리드 (4x4 버전)
**예상 작업량**: M

- [ ] `TutorialScreen` (`screens/tutorial.js` 이식)
  - [ ] 4x4 인터랙티브 학습 그리드 (`TutorialGrid`)
  - [ ] 단계별 진행: targetCell 지정 → 힌트 텍스트 표시 → 입력 검증
  - [ ] 힌트 박스 위젯 (`HintBox`): 현재 단계 설명
  - [ ] 진행 인디케이터 (현재 단계 / 전체 단계)
  - [ ] 완료 시 축하 메시지 + 홈으로 복귀

---

### 1.30 화면 — PrintScreen

**파일**: `lib/features/print/print_screen.dart`, `lib/features/print/widgets/` 2개, `lib/features/print/providers/print_provider.dart`
**의존성**: 1.35 인쇄/PDF
**예상 작업량**: M

- [ ] `PrintScreen` (`screens/print.js` 이식)
  - [ ] 5가지 레이아웃 선택: single, dual, quad, six, eight (`PrintLayout`)
  - [ ] 모범답안 토글
  - [ ] 변형별 시각 요소 렌더링 (대각선 배경, 킬러 케이지 점선 등)
  - [ ] PDF 미리보기 (`PrintPreview` — `printing` 패키지 `PdfPreview`)
  - [ ] 인쇄/공유 버튼

---

### 1.31 화면 — RankingScreen

**파일**: `lib/features/stats/widgets/ranking_list.dart` (StatsScreen 내 서브 위젯으로 통합)
**의존성**: 1.25 StatsScreen
**예상 작업량**: S

- [ ] 로컬 랭킹 리스트 (`screens/ranking.js` 이식)
  - [ ] 난이도별 최고 점수/시간 순위
  - [ ] 게임 기록 기반 랭킹 계산

---

### 1.32 GoRouter 라우팅

**파일**: `lib/app.dart`
**의존성**: 1.19~1.31 모든 화면
**예상 작업량**: M

- [ ] GoRouter 설정 (`app.js` navigate/goBack 이식)
  - [ ] `StatefulShellRoute.indexedStack`으로 하단 탭 네비게이션 (main/daily/profile)
  - [ ] `ScaffoldWithNavBar` 위젯: `NavigationBar` (3탭)
  - [ ] 독립 화면 라우트 (네비바 없음): mode-select, game, complete, stats, awards, settings, history, tutorial, print, ranking
  - [ ] 파라미터 전달: `state.extra` (GameParams, GameResult, PrintEntry 등)
  - [ ] 딥링크: `/puzzle?data=...` → 퍼즐 가져오기
  - [ ] 화면 전환 애니메이션: `CustomTransitionPage` + `SlideTransition`
- [ ] `lib/shared/widgets/bottom_nav_bar.dart` — 하단 네비게이션 바
- [ ] `lib/shared/widgets/difficulty_modal.dart` — 난이도 선택 모달
  - [ ] 5단계 난이도 버튼 (easy~master)
  - [ ] 선택 시 게임 시작 / 인쇄 시작

---

### 1.33 퍼즐 공유/가져오기

**파일**: `lib/core/services/puzzle_share_service.dart`, `lib/features/import_puzzle/import_dialog.dart`
**의존성**: 1.3 엔진
**예상 작업량**: S

- [ ] `lib/core/services/puzzle_share_service.dart` (`utils/puzzle-share.js` + `utils/share.js` 이식)
  - [ ] `encodePuzzle(Puzzle)` → String (Base64 JSON)
  - [ ] `decodePuzzle(String)` → Puzzle
  - [ ] `generateShareText(GameResult)` → String (Wordle 스타일 이모지 그리드)
  - [ ] `sharePuzzle(Puzzle)` — `share_plus` 패키지로 URL 공유
  - [ ] `shareResult(GameResult)` — 이모지 텍스트 공유
- [ ] `lib/features/import_puzzle/import_dialog.dart` — 퍼즐 가져오기 다이얼로그
  - [ ] URL/텍스트 입력 필드
  - [ ] 디코딩 + 유효성 검증
  - [ ] 확인 시 → `/game` (importedPuzzle 전달)

---

### 1.34 일일 도전/주간 챌린지

**파일**: `lib/core/services/daily_seed_service.dart`, `lib/core/services/weekly_seed_service.dart`
**의존성**: 1.3 엔진
**예상 작업량**: M

- [ ] `lib/core/services/daily_seed_service.dart` (`utils/daily-seed.js` 이식)
  - [ ] `getSeed(String dateString)` → int (결정론적 시드)
  - [ ] `getDailyConfig(String dateString)` → (difficulty, variant)
  - [ ] 요일별 변형 로테이션 (P1-39): 월=standard, 화=diagonal, 수=anti-knight, 목=even-odd, 금=windoku, 토=killer, 일=anti-king
- [ ] `lib/core/services/weekly_seed_service.dart` (`utils/weekly-seed.js` 이식)
  - [ ] `getWeekSeed(DateTime)` → int
  - [ ] `getWeeklyConfig(DateTime)` → (difficulty, variant)
  - [ ] 주간 변형/난이도 로테이션
- [ ] 연속 출석 보상 로직 (P1-38)
  - [ ] 연속 일수 추적 (streak)
  - [ ] 보상 체계: 3일→XP 보너스, 7일→칭호, 30일→업적

---

### 1.35 인쇄/PDF

**파일**: `lib/core/services/export_service.dart`
**의존성**: 1.4 변형 규칙
**예상 작업량**: M

- [ ] `lib/core/services/export_service.dart` (`utils/export.js` + `screens/print.js` 이식)
  - [ ] `generateSudokuPdf({puzzle, boardSize, blockRows, blockCols, title, showAnswer, solution, variant, cages, evenOddMap})` → Uint8List
  - [ ] 5가지 레이아웃: single(1), dual(2), quad(4), six(6), eight(8) 퍼즐/페이지
  - [ ] 블록 경계 굵은 테두리 (2.0 vs 0.5)
  - [ ] 변형별 PDF 렌더링:
    - [ ] Diagonal: 대각선 셀 배경 음영
    - [ ] Windoku: 윈도우 영역 배경 음영
    - [ ] Even-Odd: 짝/홀 셀 배경색 구분
    - [ ] Killer: 점선 cage 테두리 + 합계 텍스트
    - [ ] Anti-Knight/King: 규칙 텍스트 표시
  - [ ] 모범답안 페이지 (작은 그리드)
  - [ ] `printing` 패키지: `PdfPreview`, `Printing.layoutPdf()`, `Printing.sharePdf()`

---

### 1.36 AdMob 광고

**파일**: `lib/core/providers/ad_provider.dart`, `lib/shared/widgets/ad_banner_widget.dart`, Android/iOS 매니페스트
**의존성**: 1.1 프로젝트 셋업
**예상 작업량**: M

- [ ] Android 매니페스트 설정
  - [ ] `android/app/src/main/AndroidManifest.xml`에 `com.google.android.gms.ads.APPLICATION_ID` 메타데이터 추가
- [ ] iOS Info.plist 설정
  - [ ] `ios/Runner/Info.plist`에 `GADApplicationIdentifier` 추가
- [ ] `lib/shared/widgets/ad_banner_widget.dart` — 배너 광고 위젯
  - [ ] `BannerAd` 로드/표시/해제 라이프사이클
  - [ ] `AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize` 반응형 크기
  - [ ] 프리미엄 사용자 → `SizedBox.shrink()`
- [ ] 전면 광고 (InterstitialAd) — 게임 완료 시
  - [ ] `InterstitialAd.load()` + `ad.show()`
  - [ ] 실패 시 바로 진행 (graceful degradation)
- [ ] 보상형 광고 (RewardedAd) — 힌트 추가 (P1-35)
  - [ ] `RewardedAd.load()` + `ad.show()` + `onUserEarnedReward`
  - [ ] 보상: 힌트 1개 추가
  - [ ] 힌트 0개일 때 "광고 보고 힌트 받기" 버튼 표시
- [ ] GDPR/CCPA 동의 관리 (UMP SDK)
  - [ ] `ConsentInformation.instance.requestConsentInfoUpdate()`
  - [ ] 동의 폼 표시 필요 시 `ConsentForm.loadAndShowConsentFormIfRequired()`
- [ ] 테스트 광고 ID 사용 (개발 중), 프로덕션 ID 분리

---

### 1.37 네이티브 기능

**파일**: 기존 모듈에 통합
**의존성**: 1.6 Providers
**예상 작업량**: S

- [ ] 햅틱 피드백 (P1-36)
  - [ ] `HapticFeedback.lightImpact()` — 셀 선택, 버튼 터치
  - [ ] `HapticFeedback.mediumImpact()` — 정답 입력
  - [ ] `HapticFeedback.heavyImpact()` — 오답 입력
  - [ ] `HapticFeedback.vibrate()` — 게임 완료
  - [ ] 설정에서 ON/OFF
- [ ] 다크 모드 자동 전환 (P1-37)
  - [ ] `ThemeMode.system` 옵션 추가
  - [ ] `MediaQuery.platformBrightnessOf(context)` 감지
  - [ ] 설정: auto / light / dark 3모드
- [ ] 화면 잠금 방지 (P1-41)
  - [ ] `wakelock_plus` 패키지
  - [ ] 게임 화면 진입 시 `WakelockPlus.enable()`, 이탈 시 `WakelockPlus.disable()`

---

### 1.38 태블릿 최적화

**파일**: 화면 위젯들에 반응형 레이아웃 적용
**의존성**: 1.19~1.31 화면
**예상 작업량**: M

- [ ] 태블릿 레이아웃 (P1-40)
  - [ ] `LayoutBuilder` + `MediaQuery`로 화면 크기 감지
  - [ ] 브레이크포인트: phone (<600dp), tablet (600~900dp), largeTablet (>900dp)
  - [ ] GameScreen 태블릿: 사이드 패널 레이아웃 (좌: 그리드, 우: 넘버패드+툴바)
  - [ ] MainMenuScreen 태블릿: 2~3열 카드 그리드
  - [ ] 가로 모드 지원 (landscape)
  - [ ] 그리드 최대 크기 제한 (maxWidth: 600px)

---

### 1.39 CI/CD 파이프라인

**파일**: `.github/workflows/flutter_ci.yml`
**의존성**: 1.1 프로젝트 셋업
**예상 작업량**: S

- [ ] GitHub Actions CI 워크플로우
  - [ ] 트리거: push/PR to main
  - [ ] `flutter pub get`
  - [ ] `dart run build_runner build --delete-conflicting-outputs`
  - [ ] `flutter analyze`
  - [ ] `flutter test --coverage`
  - [ ] `flutter test integration_test/`
- [ ] Android 빌드 Job: `flutter build apk --release`
- [ ] iOS 빌드 Job: `flutter build ios --release --no-codesign`

---

### 1.40 스토어 배포 준비

**파일**: 네이티브 설정 파일, 에셋
**의존성**: 전체 Phase 1 완료
**예상 작업량**: M

- [ ] 앱 아이콘
  - [ ] 1024x1024 마스터 아이콘 제작
  - [ ] `flutter_launcher_icons` 패키지로 Android/iOS 아이콘 생성
- [ ] 스플래시 화면
  - [ ] `flutter_native_splash` 패키지
  - [ ] 배경색 `--bg-main`, 로고 중앙 배치
- [ ] Google Play Store 준비
  - [ ] 패키지 이름: `com.sudokuleague.app`
  - [ ] 서명 키 생성 (keystore)
  - [ ] AAB 빌드
  - [ ] 스토어 스크린샷: 1080x1920 (phone), 1200x1920 (7"), 1600x2560 (10")
  - [ ] 스토어 설명문 (한국어/영어)
  - [ ] 개인정보 처리방침 URL
  - [ ] IARC 콘텐츠 등급: 모든 연령
  - [ ] 내부 테스트 → 공개 테스트 → 프로덕션
- [ ] Apple App Store 준비
  - [ ] 번들 ID: `com.sudokuleague.app`
  - [ ] Apple Developer 계정 + 인증서 + Provisioning Profile
  - [ ] App Store Connect 등록
  - [ ] 스크린샷: 1290x2796 (6.7"), 1242x2208 (5.5"), 2048x2732 (iPad)
  - [ ] App Tracking Transparency (AdMob IDFA)
  - [ ] TestFlight → App Store 제출

---

## Phase 2: 기능 강화

> 목표: 경쟁 앱 대비 우위 확보, 리텐션 향상 (7개 기능)

---

### [Phase 2] P2-01: AI 힌트 — 전략 설명

**파일**: `lib/core/services/hint_service.dart` (확장), `lib/features/game/widgets/hint_explanation.dart`
**의존성**: Phase 1 힌트 엔진 (1.16)
**예상 작업량**: M

- [ ] 기존 8가지 힌트 전략에 설명 메시지 추가
  - [ ] 전략 이름 (한국어/영어): "마지막 남은 칸 (행)", "숨은 홑수", "벌거벗은 쌍" 등
  - [ ] 전략 설명 텍스트: 왜 이 숫자가 여기에 와야 하는지 2~3문장
  - [ ] 관련 셀 시각적 하이라이트 (힌트에 관련된 행/열/블록/셀 강조)
- [ ] `HintExplanation` 위젯
  - [ ] 전략 이름 + 아이콘
  - [ ] 설명 텍스트 애니메이션 (슬라이드인)
  - [ ] "이해했어요" 닫기 버튼
- [ ] 힌트 레벨 설정: 기본(셀+숫자만) / 상세(전략 설명 포함) — 설정에서 선택
- [ ] 다국어 힌트 메시지 (ARB에 hint_* 키 추가)

---

### [Phase 2] P2-02: 데일리/위클리 미션

**파일**: `lib/core/models/mission.dart`, `lib/core/services/mission_service.dart`, `lib/features/mission/mission_screen.dart`, `lib/features/mission/widgets/`
**의존성**: Phase 1 XP/업적 시스템 (1.17, 1.18)
**예상 작업량**: M

- [ ] `Mission` 모델
  - [ ] type (daily/weekly), id, title, description, target, progress, reward (XP), expiresAt
  - [ ] `MissionType` enum: completeGames, winWithoutMistakes, useNoHints, completeVariant, completeInTime, clearDifficulty, streakDays 등
- [ ] `MissionService`
  - [ ] `generateDailyMissions(date)` → List<Mission> (3개/일)
  - [ ] `generateWeeklyMissions(weekStart)` → List<Mission> (5개/주)
  - [ ] `checkMissionProgress(mission, GameResult)` → 진행률 업데이트
  - [ ] `claimReward(mission)` → XP 지급
- [ ] `MissionScreen` (신규 화면)
  - [ ] 일일 미션 섹션 (3개, 만료 카운트다운)
  - [ ] 주간 미션 섹션 (5개, 주말 만료)
  - [ ] 진행률 바 + 보상 표시
  - [ ] 완료 미션 보상 수령 버튼
- [ ] GoRouter에 `/missions` 라우트 추가
- [ ] MainMenuScreen에 미션 진입 카드 추가

---

### [Phase 2] P2-03: 변형별 튜토리얼

**파일**: `lib/features/tutorial/variant_tutorial_screen.dart`, `lib/features/tutorial/data/variant_tutorial_data.dart`
**의존성**: Phase 1 튜토리얼 (1.29), Phase 1 변형 규칙 (1.4)
**예상 작업량**: M

- [ ] 7종 변형 인터랙티브 튜토리얼 콘텐츠 설계
  - [ ] Standard: 기존 4x4 튜토리얼 확장 (행/열/블록 규칙)
  - [ ] Diagonal: 대각선 규칙 시각 설명 + 4x4 예제
  - [ ] Anti-Knight: 나이트 이동 시각화 + 예제
  - [ ] Anti-King: 킹 이동 시각화 + 예제
  - [ ] Even-Odd: 짝홀 마커 설명 + 예제
  - [ ] Windoku: 윈도우 영역 설명 + 예제
  - [ ] Killer: 케이지/합계 설명 + 예제
- [ ] `VariantTutorialScreen`
  - [ ] 변형 선택 → 인터랙티브 학습 단계
  - [ ] 각 변형 3~5단계 (규칙 설명 → 예제 풀기)
  - [ ] 완료 시 칭호/업적 가능
- [ ] TutorialScreen에서 변형 튜토리얼 진입점 추가

---

### [Phase 2] P2-04: 릴레이 모드

**파일**: `lib/features/game/providers/relay_provider.dart`, GameScreen 확장
**의존성**: Phase 1 게임 엔진 (1.3)
**예상 작업량**: S

- [ ] 릴레이 모드 로직
  - [ ] 연속 보드: 4x4 → 6x6 → 9x9 → 12x12 순서
  - [ ] 각 보드 클리어 시 다음 크기 자동 생성
  - [ ] 타이머 누적 (전체 릴레이 시간)
  - [ ] 점수 합산
  - [ ] 실수 누적 (3실수 → 게임 오버)
- [ ] ModeSelectScreen에 'relay' 모드 옵션 추가
- [ ] CompleteScreen에 릴레이 결과 (각 보드 시간/점수 분리 표시)

---

### [Phase 2] P2-05: 소셜 미디어 공유 카드

**파일**: `lib/core/services/share_card_service.dart`, `lib/features/complete/widgets/share_card.dart`
**의존성**: Phase 1 퍼즐 공유 (1.33)
**예상 작업량**: S

- [ ] 시각적 공유 카드 이미지 생성
  - [ ] Canvas로 결과 카드 렌더링: 점수, 시간, 난이도, 변형, 날짜
  - [ ] 앱 로고 + 브랜딩 포함
  - [ ] 보드 썸네일 (작은 완성된 그리드)
  - [ ] PNG 이미지 저장 → `share_plus`로 공유
- [ ] 기존 이모지 텍스트 공유와 이미지 공유 선택 옵션

---

### [Phase 2] P2-06: 접근성 강화

**파일**: 기존 위젯들에 Semantics 추가, `lib/core/theme/` 색맹 모드
**의존성**: Phase 1 전체 UI
**예상 작업량**: M

- [ ] Semantics 위젯 추가
  - [ ] 모든 인터랙티브 위젯에 `Semantics` 라벨
  - [ ] SudokuGrid: "행 3, 열 5, 숫자 7, given" 형식
  - [ ] Numberpad: "숫자 4 버튼, 사용 완료" 형식
  - [ ] Toolbar: 각 도구 기능 설명
- [ ] TalkBack/VoiceOver 테스트
- [ ] 색맹 모드
  - [ ] 적녹 색맹 대응 색상셋 (Deuteranopia)
  - [ ] 설정에서 색맹 모드 ON/OFF
- [ ] 큰 글씨 모드
  - [ ] `MediaQuery.textScaleFactorOf(context)` 대응
  - [ ] 셀 숫자 최소 크기 보장

---

### [Phase 2] P2-07: 푸시 알림

**파일**: 네이티브 알림 설정, `lib/core/services/notification_service.dart`
**의존성**: Phase 1 일일 도전 (1.34), Phase 2 미션 (P2-02)
**예상 작업량**: S

- [ ] `flutter_local_notifications` 패키지 설정
- [ ] 알림 유형
  - [ ] 일일 도전 리마인더 (매일 오전 9시)
  - [ ] 미션 만료 알림 (만료 1시간 전)
  - [ ] 연속 출석 위험 알림 (streak 끊길 위험)
- [ ] 설정에서 알림 ON/OFF
- [ ] Android: 알림 채널 설정
- [ ] iOS: 권한 요청

---

## Phase 3: 소셜/수익화

> 목표: 서버 인프라 도입, 소셜 기능, 안정적 수익 구조 (9개 기능)

---

### [Phase 3] P3-01: Apple/Google 로그인

**파일**: `lib/core/services/auth_service.dart`, `lib/features/auth/login_screen.dart`
**의존성**: Firebase 프로젝트 설정
**예상 작업량**: M

- [ ] Firebase 프로젝트 초기 설정
  - [ ] Firebase 콘솔에서 프로젝트 생성
  - [ ] `firebase_core`, `firebase_auth` 패키지 추가
  - [ ] Android: `google-services.json`, iOS: `GoogleService-Info.plist`
- [ ] Google 로그인
  - [ ] `google_sign_in` 패키지
  - [ ] `GoogleSignIn().signIn()` → Firebase Auth 연동
- [ ] Apple 로그인
  - [ ] `sign_in_with_apple` 패키지
  - [ ] iOS 전용, Android는 Firebase Apple Provider
- [ ] `AuthService`
  - [ ] `signInWithGoogle()`, `signInWithApple()`, `signOut()`, `getCurrentUser()`
  - [ ] `AuthState` Provider: 인증 상태 관리
- [ ] `LoginScreen`
  - [ ] Google/Apple 로그인 버튼
  - [ ] 게스트 모드 (로그인 건너뛰기)
  - [ ] 프로필 화면에서 로그인/로그아웃

---

### [Phase 3] P3-02: 크로스 플랫폼 세이브 동기화

**파일**: `lib/core/services/sync_service.dart`, Firestore 스키마
**의존성**: P3-01 소셜 로그인
**예상 작업량**: M

- [ ] Firestore 스키마 설계
  - [ ] `users/{uid}`: 프로필, XP, 레벨, 활성 칭호
  - [ ] `users/{uid}/gameState`: 현재 게임 상태
  - [ ] `users/{uid}/stats`: 통계
  - [ ] `users/{uid}/achievements`: 업적
  - [ ] `users/{uid}/history`: 게임 기록 (최근 200개)
- [ ] `SyncService`
  - [ ] `uploadLocalData()` → Firestore에 로컬 데이터 업로드
  - [ ] `downloadCloudData()` → Firestore에서 데이터 다운로드
  - [ ] 충돌 해결: 타임스탬프 기반 (최신 데이터 우선)
  - [ ] 오프라인 큐: 네트워크 복구 시 자동 동기화
- [ ] 자동 동기화 트리거: 게임 완료, 앱 포그라운드 복귀

---

### [Phase 3] P3-03: 글로벌 리더보드

**파일**: `lib/core/services/leaderboard_service.dart`, `lib/features/leaderboard/leaderboard_screen.dart`
**의존성**: P3-01 소셜 로그인, P3-02 동기화
**예상 작업량**: M

- [ ] Firestore 리더보드 컬렉션
  - [ ] `leaderboards/{difficulty}/entries`: score, time, userId, displayName, date
  - [ ] 난이도별/변형별/주간 랭킹 분리
  - [ ] Cloud Functions: 정기 집계 (상위 100명)
- [ ] `LeaderboardScreen` (신규 화면)
  - [ ] 탭: 전체, 난이도별, 변형별, 주간
  - [ ] 내 순위 하이라이트
  - [ ] 상위 100명 목록
- [ ] 안티치트 기본 검증
  - [ ] 비정상 점수 필터링 (시간 대비 점수 상한)

---

### [Phase 3] P3-04: 프리미엄 구독

**파일**: `lib/core/services/purchase_service.dart`, `lib/features/premium/premium_screen.dart`
**의존성**: P3-01 소셜 로그인 (구독 복원)
**예상 작업량**: M

- [ ] `in_app_purchase` 또는 `purchases_flutter` (RevenueCat) 패키지
- [ ] 구독 상품 정의
  - [ ] 월간 구독, 연간 구독
  - [ ] 프리미엄 혜택: 광고 제거, 무제한 힌트, 모든 테마 해제, 상세 통계
- [ ] `PurchaseService`
  - [ ] `purchaseSubscription(productId)`, `restorePurchases()`, `isPremium()`
  - [ ] 구독 상태 Provider
- [ ] `PremiumScreen`
  - [ ] 혜택 비교 (무료 vs 프리미엄)
  - [ ] 구독 버튼, 가격 표시
  - [ ] 구매 복원 버튼
- [ ] 기존 광고 위젯에 프리미엄 체크 (isPremium → 광고 숨김)

---

### [Phase 3] P3-05: 인앱 결제 아이템

**파일**: `PurchaseService` 확장, `lib/features/shop/shop_screen.dart`
**의존성**: P3-04 구독 인프라 (공유)
**예상 작업량**: M

- [ ] 상품 카탈로그
  - [ ] 테마 팩 (비소모성): 3개 추가 테마 번들
  - [ ] 사운드 팩 (비소모성): 추가 효과음 세트
  - [ ] 힌트 토큰 (소모성): 5개/10개 힌트 번들
- [ ] `ShopScreen` (신규 화면)
  - [ ] 상품 목록, 가격, 구매 버튼
  - [ ] 구매 완료 알림

---

### [Phase 3] P3-06: 시즌 시스템

**파일**: `lib/core/services/season_service.dart`, `lib/features/season/season_screen.dart`
**의존성**: P3-01 소셜 로그인 (선택적)
**예상 작업량**: L

- [ ] 시즌 모델
  - [ ] 시즌 기간 (월간), 시즌 번호, 전용 보상
  - [ ] 시즌 XP 트래킹 (시즌 레벨)
  - [ ] 시즌 종료 시 리셋 + 보상 지급
- [ ] `SeasonScreen`
  - [ ] 현재 시즌 정보, 남은 기간
  - [ ] 시즌 레벨 + 보상 미리보기
  - [ ] 시즌 전용 칭호/테마

---

### [Phase 3] P3-07: 친구 시스템

**파일**: `lib/core/services/friend_service.dart`, `lib/features/friends/friends_screen.dart`
**의존성**: P3-01 소셜 로그인, P3-03 리더보드
**예상 작업량**: L

- [ ] Firestore 친구 컬렉션
  - [ ] `users/{uid}/friends`: friendId, status (pending/accepted), addedAt
- [ ] `FriendService`
  - [ ] `sendFriendRequest(code)`, `acceptRequest()`, `removeFriend()`
  - [ ] 초대 코드/링크 생성
- [ ] `FriendsScreen`
  - [ ] 친구 목록, 요청 관리
  - [ ] 친구 랭킹 비교
  - [ ] 친구 초대 (share_plus)

---

### [Phase 3] P3-08: 홈 화면 위젯

**파일**: Android native (Kotlin), iOS native (Swift/WidgetKit)
**의존성**: Phase 1 일일 도전 (1.34)
**예상 작업량**: M

- [ ] `home_widget` 패키지 설정
- [ ] Android AppWidget
  - [ ] 일일 도전 진행 상태 표시
  - [ ] 탭 → 앱 열기 (일일 도전 화면)
- [ ] iOS WidgetKit
  - [ ] SwiftUI 위젯 구현
  - [ ] 일일 도전 진행 상태

---

### [Phase 3] P3-09: 컬렉션 시스템

**파일**: `lib/core/services/collection_service.dart`, `lib/features/collection/collection_screen.dart`
**의존성**: P3-05 인앱 결제
**예상 작업량**: M

- [ ] 컬렉션 모델
  - [ ] 테마 컬렉션, 아이콘 컬렉션, 숫자 폰트 컬렉션
  - [ ] 획득 조건: 구매, 업적 보상, 시즌 보상
- [ ] `CollectionScreen`
  - [ ] 수집 현황 그리드
  - [ ] 잠금/해제 상태
  - [ ] 적용 버튼

---

## Phase 4: 고급 기능

> 목표: "스도쿠 리그" 핵심 아이덴티티 완성 (8개 기능)

---

### [Phase 4] P4-01: 실시간 1:1 대전

**파일**: `lib/core/services/match_service.dart`, `lib/features/match/` 화면 + 위젯
**의존성**: P3-01 소셜 로그인, P3-07 친구 시스템
**예상 작업량**: XL

- [ ] 실시간 인프라
  - [ ] Firebase Realtime Database 또는 WebSocket 서버
  - [ ] 매칭 큐: 난이도/크기 기반 매칭
  - [ ] ELO 레이팅 시스템
- [ ] `MatchService`
  - [ ] `findMatch(config)` → 매칭 대기
  - [ ] `sendProgress(cellUpdate)` → 상대에게 진행 전송
  - [ ] `onOpponentProgress(callback)` → 상대 진행 수신
- [ ] 대전 화면
  - [ ] 듀얼 뷰: 내 보드 + 상대 진행률
  - [ ] 실시간 타이머 동기화
  - [ ] 완료 판정 + 결과
- [ ] 안티치트
  - [ ] 서버사이드 풀이 검증
  - [ ] 비정상 속도 감지
- [ ] 네트워크 오류 처리
  - [ ] 재연결 로직
  - [ ] 연결 끊김 시 타임아웃 패배

---

### [Phase 4] P4-02: Thermo 변형

**파일**: `lib/core/engine/variants/thermo_variant.dart`, 생성기/검증기/렌더러 확장
**의존성**: Phase 1 변형 레지스트리 (1.4)
**예상 작업량**: M

- [ ] Thermo 규칙 구현
  - [ ] 온도계 경로를 따라 숫자 증가
  - [ ] 경로 생성 알고리즘 (generator 확장)
  - [ ] 경로 검증 (validator 확장)
- [ ] 시각화
  - [ ] CustomPainter: 온도계 구 + 경로 선 렌더링
  - [ ] PDF 렌더링 추가

---

### [Phase 4] P4-03: Arrow 변형

**파일**: `lib/core/engine/variants/arrow_variant.dart`
**의존성**: Phase 1 변형 레지스트리 (1.4)
**예상 작업량**: M

- [ ] Arrow 규칙 구현
  - [ ] 화살표 합 = 원(circle) 숫자
  - [ ] 화살표 배치 생성 알고리즘
  - [ ] 합계 검증
- [ ] 시각화
  - [ ] CustomPainter: 원 + 화살표 선 + 화살촉 렌더링

---

### [Phase 4] P4-04: Sandwich 변형

**파일**: `lib/core/engine/variants/sandwich_variant.dart`
**의존성**: Phase 1 변형 레지스트리 (1.4)
**예상 작업량**: M

- [ ] Sandwich 규칙 구현
  - [ ] 행/열의 1과 9 사이 숫자 합 = 주어진 값
  - [ ] 클루(합) 생성 알고리즘
  - [ ] 합계 검증
- [ ] 시각화
  - [ ] 행/열 끝에 합계 숫자 표시

---

### [Phase 4] P4-05: Fog of War 변형

**파일**: `lib/core/engine/variants/fog_variant.dart`
**의존성**: Phase 1 변형 레지스트리 (1.4)
**예상 작업량**: L

- [ ] Fog of War 규칙 구현
  - [ ] 초기: 일부 셀만 보임
  - [ ] 정답 입력 시 인접 셀 공개
  - [ ] 공개/비공개 셀 상태 관리
- [ ] 시각화
  - [ ] 비공개 셀: 안개 오버레이 (불투명)
  - [ ] 공개 애니메이션: 페이드인

---

### [Phase 4] P4-06: 배틀패스

**파일**: `lib/core/services/battlepass_service.dart`, `lib/features/battlepass/battlepass_screen.dart`
**의존성**: P3-04 구독, P3-06 시즌 시스템
**예상 작업량**: L

- [ ] 배틀패스 모델
  - [ ] 무료 트랙 + 프리미엄 트랙
  - [ ] 레벨별 보상 (XP, 테마, 칭호, 힌트 토큰)
  - [ ] 시즌 연동
- [ ] `BattlepassScreen`
  - [ ] 보상 트랙 시각화 (가로 스크롤)
  - [ ] 현재 레벨 + 다음 보상
  - [ ] 프리미엄 트랙 구매 버튼

---

### [Phase 4] P4-07: 토너먼트/이벤트

**파일**: `lib/core/services/tournament_service.dart`, `lib/features/tournament/tournament_screen.dart`
**의존성**: P3-01 소셜 로그인, P3-03 리더보드
**예상 작업량**: L

- [ ] 토너먼트 인프라
  - [ ] Cloud Functions: 토너먼트 생성/관리/결과 집계
  - [ ] 참가 등록, 시간 동기화
  - [ ] 결과 순위 + 보상 지급
- [ ] `TournamentScreen`
  - [ ] 진행 중 토너먼트 목록
  - [ ] 참가/결과 확인
  - [ ] 과거 토너먼트 기록

---

### [Phase 4] P4-08: 전략 백과사전 + 학습 코스

**파일**: `lib/features/encyclopedia/encyclopedia_screen.dart`, `lib/features/encyclopedia/data/`
**의존성**: Phase 2 AI 힌트 (P2-01)
**예상 작업량**: L

- [ ] 전략 콘텐츠 설계
  - [ ] 초급: 행/열/블록 마지막 (Last Remaining)
  - [ ] 중급: Hidden Single, Naked Single
  - [ ] 상급: Naked Pair, Pointing Pair, Box/Line Reduction
  - [ ] 전문가: X-Wing, Swordfish, XY-Wing
- [ ] `EncyclopediaScreen`
  - [ ] 전략 목록 (난이도순)
  - [ ] 각 전략: 설명 + 인터랙티브 예제 퍼즐
  - [ ] 학습 진도 추적 (완료한 전략 마킹)
- [ ] 학습 코스 모드
  - [ ] 순차 진행 (초급 → 전문가)
  - [ ] 코스 완료 업적

---

**문서 끝**

---

## 부록: Phase별 파일 수 + 예상 테스트 수 요약

| Phase | 기능 수 | 생성 파일 수 | Unit Test | Widget Test | Integration Test |
|-------|---------|------------|-----------|-------------|-----------------|
| **Phase 1** | 41 | ~120 | ~250 | ~100 | ~60 |
| **Phase 2** | 7 | ~20 | ~40 | ~25 | ~15 |
| **Phase 3** | 9 | ~35 | ~50 | ~30 | ~20 |
| **Phase 4** | 8 | ~30 | ~40 | ~25 | ~15 |
| **합계** | **65** | **~205** | **~380** | **~180** | **~110** |
