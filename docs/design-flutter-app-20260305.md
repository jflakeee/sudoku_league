# 스도쿠 리그(Sudoku League) Flutter 앱 상세 설계 문서

**작성일**: 2026-03-05
**버전**: 1.0
**대상**: 웹앱 → Flutter 크로스플랫폼 앱 전환

---

## 1. 개요

### 1.1 프로젝트 목표

현재 바닐라 JavaScript + CSS로 구현된 스도쿠 리그 웹앱(PWA)을 Flutter 기반 크로스플랫폼 네이티브 앱으로 전환한다. 웹앱의 모든 기능을 100% 이식하면서, 네이티브 앱 특유의 성능과 사용자 경험을 제공한다.

### 1.2 현재 웹앱 요약

| 항목 | 내용 |
|------|------|
| **화면 수** | 11개 (main, daily, game, complete, mode-select, profile, stats, awards, settings, tutorial, history) + print, ranking |
| **변형 규칙** | 7종 (standard, diagonal, anti-knight, anti-king, even-odd, windoku, killer) |
| **보드 크기** | 5종 (4x4, 6x6, 9x9, 12x12, 16x16) |
| **게임 모드** | 2종 (classic, timeAttack) |
| **코드 규모** | ~10,000줄 JS + ~800줄 CSS + ~300줄 HTML |
| **테스트** | 427개 Playwright E2E (27개 파일) |
| **다국어** | 한국어(기본), 영어 |
| **테마** | 6개 (default, ocean, forest, sunset, lavender, rose) + 다크 모드 |

### 1.3 Flutter 전환 이점

1. **네이티브 성능**: 12x12, 16x16 대형 보드 렌더링 시 CustomPainter로 60fps 유지
2. **스토어 배포**: Google Play + App Store 동시 출시
3. **네이티브 기능**: 진동, 화면 잠금 방지, 푸시 알림 등 직접 접근
4. **광고 수익**: AdMob 네이티브 광고 (배너 + 전면 + 보상형)
5. **오프라인 퍼스트**: 로컬 DB 기반으로 네트워크 의존 제거
6. **일관된 UX**: 플랫폼별 네이티브 느낌 + 동일한 기능 세트

---

## 2. 기술 스택

### 2.1 상세 기술 선정

| 영역 | 기술 | 선택 근거 |
|------|------|----------|
| **상태관리** | Riverpod 3.0 (flutter_riverpod + riverpod_annotation + riverpod_generator) | 컴파일 타임 안전성, code generation으로 보일러플레이트 최소화, Provider 대비 테스트 용이성 |
| **프로젝트 구조** | Feature-First + Clean Architecture 하이브리드 | 화면별 독립 개발 가능 + 도메인 로직 재사용성 |
| **로컬 저장소** | SharedPreferences (설정) + Hive CE (게임 상태/기록) | SharedPreferences: 단순 key-value 설정에 적합, Hive: 구조화된 게임 데이터 고속 직렬화 |
| **퍼즐 생성** | Dart Isolate (Isolate.run + Isolate.spawn) | Web Worker 1:1 대응, UI 스레드 블로킹 방지 |
| **사운드** | just_audio | 에셋 기반 효과음 재생, 크로스플랫폼 일관성 (Web Audio API 대체) |
| **광고** | google_mobile_ads (AdMob) | 배너/전면/보상형 광고 통합 지원, Google 공식 패키지 |
| **다국어** | flutter_localizations + intl | ARB 파일 기반, 컴파일 타임 키 검증, Flutter 표준 |
| **테마** | ThemeData + ThemeExtension | CSS 변수 → Flutter 테마 변수 1:1 매핑, 다크 모드 기본 지원 |
| **테스트** | Unit 60% + Widget 25% + Integration 15% | 게임 로직은 Unit, UI 컴포넌트는 Widget, 전체 흐름은 Integration |
| **라우팅** | GoRouter | 선언적 라우팅, 딥링크(퍼즐 공유 URL) 지원, Navigator 2.0 기반 |
| **성능** | CustomPainter | 12x12/16x16 그리드 렌더링에 위젯 트리 대신 캔버스 직접 그리기 |
| **오프라인** | 로컬 DB 우선 아키텍처 | 모든 데이터 Hive 로컬 저장, 네트워크 불필요 |

### 2.2 pubspec.yaml 패키지 목록

```yaml
dependencies:
  flutter:
    sdk: flutter
  flutter_localizations:
    sdk: flutter

  # 상태관리
  flutter_riverpod: ^3.0.0
  riverpod_annotation: ^3.0.0

  # 라우팅
  go_router: ^14.0.0

  # 저장소
  shared_preferences: ^2.3.0
  hive_ce: ^2.6.0
  hive_ce_flutter: ^2.1.0

  # 사운드
  just_audio: ^0.9.40

  # 광고
  google_mobile_ads: ^5.2.0

  # 다국어
  intl: ^0.19.0

  # 유틸리티
  uuid: ^4.5.0
  share_plus: ^10.0.0      # 퍼즐 공유
  wakelock_plus: ^1.2.0    # 화면 잠금 방지
  vibration: ^2.0.0        # 진동 피드백
  url_launcher: ^6.3.0     # 외부 링크
  confetti: ^0.7.0         # 완료 축포
  path_provider: ^2.1.0    # 파일 경로
  collection: ^1.18.0      # 리스트 유틸

dev_dependencies:
  flutter_test:
    sdk: flutter
  riverpod_generator: ^3.0.0
  build_runner: ^2.4.0
  hive_ce_generator: ^1.6.0
  flutter_lints: ^5.0.0
  integration_test:
    sdk: flutter
  mockito: ^5.4.0
  mocktail: ^1.0.0

flutter:
  generate: true   # intl 코드 생성
  assets:
    - assets/sounds/
    - assets/images/
```

---

## 3. 프로젝트 구조

### 3.1 디렉토리 트리

```
lib/
├── main.dart                          # 앱 진입점, ProviderScope, MaterialApp.router
├── app.dart                           # GoRouter 설정, 글로벌 테마
│
├── core/                              # 공유 도메인 로직 (웹앱 core/ + utils/ 대응)
│   ├── constants/
│   │   └── game_constants.dart        # ← utils/constants.js (DIFFICULTY_LABELS, VARIANT_LABELS)
│   │
│   ├── engine/                        # ← core/*.js (게임 엔진)
│   │   ├── solver.dart                # ← core/solver.js (백트래킹 + MRV)
│   │   ├── generator.dart             # ← core/generator.js (퍼즐 생성)
│   │   ├── validator.dart             # ← core/validator.js (이동 검증, 충돌 감지)
│   │   ├── scorer.dart                # ← core/scorer.js (점수 계산)
│   │   ├── board_config.dart          # ← core/board-config.js (크기별 블록 설정)
│   │   ├── variant_rules.dart         # ← core/variant-rules.js (변형 레지스트리)
│   │   ├── variants/                  # 각 변형 규칙 구현
│   │   │   ├── standard_variant.dart
│   │   │   ├── diagonal_variant.dart
│   │   │   ├── anti_knight_variant.dart
│   │   │   ├── anti_king_variant.dart
│   │   │   ├── even_odd_variant.dart
│   │   │   ├── windoku_variant.dart
│   │   │   └── killer_variant.dart
│   │   └── puzzle_isolate.dart        # ← core/puzzle-worker.js (Dart Isolate)
│   │
│   ├── models/                        # 도메인 엔티티
│   │   ├── board.dart                 # ← game/board.js (Board 클래스)
│   │   ├── cell.dart                  # 셀 데이터 (row, col, value, state)
│   │   ├── puzzle.dart                # 퍼즐 데이터 (board, solution, given, variant 데이터)
│   │   ├── game_state.dart            # 게임 진행 상태 (score, mistakes, hints, timer)
│   │   ├── notes.dart                 # ← game/notes.js (연필자국)
│   │   ├── history_entry.dart         # ← game/history.js (실행취소 엔트리)
│   │   ├── cage.dart                  # 킬러 케이지 {cells, sum}
│   │   ├── game_record.dart           # 게임 기록 엔트리
│   │   ├── stats.dart                 # 통계 데이터
│   │   ├── settings.dart              # 설정 데이터
│   │   ├── achievement.dart           # 업적 정의
│   │   ├── title.dart                 # 칭호 정의
│   │   ├── user_xp.dart              # XP/레벨 데이터
│   │   ├── daily_challenge.dart       # 일일도전 데이터
│   │   └── weekly_challenge.dart      # 주간챌린지 데이터
│   │
│   ├── services/                      # 비즈니스 서비스
│   │   ├── hint_service.dart          # ← game/hints.js (힌트 알고리즘)
│   │   ├── timer_service.dart         # ← game/timer.js (타이머)
│   │   ├── sound_service.dart         # ← utils/sound.js (사운드 매니저)
│   │   ├── xp_service.dart            # ← utils/xp.js (XP 계산/레벨)
│   │   ├── achievement_service.dart   # ← utils/achievements.js (업적 평가)
│   │   ├── title_service.dart         # ← utils/titles.js (칭호 관리)
│   │   ├── daily_seed_service.dart    # ← utils/daily-seed.js (시드 생성)
│   │   ├── weekly_seed_service.dart   # ← utils/weekly-seed.js (주간 시드)
│   │   ├── puzzle_share_service.dart  # ← utils/puzzle-share.js (인코딩/디코딩)
│   │   └── export_service.dart        # ← utils/export.js (PNG/SVG 내보내기)
│   │
│   ├── providers/                     # 글로벌 Riverpod Provider
│   │   ├── game_provider.dart         # 게임 상태 Notifier
│   │   ├── settings_provider.dart     # 설정 Provider
│   │   ├── stats_provider.dart        # 통계 Provider
│   │   ├── sound_provider.dart        # 사운드 매니저 Provider
│   │   ├── theme_provider.dart        # 테마 Provider
│   │   ├── locale_provider.dart       # 로케일 Provider
│   │   ├── xp_provider.dart           # XP/레벨 Provider
│   │   └── ad_provider.dart           # 광고 Provider
│   │
│   ├── storage/                       # ← utils/storage.js
│   │   ├── storage_service.dart       # Hive + SharedPreferences 래퍼
│   │   ├── hive_boxes.dart            # Hive Box 이름 상수
│   │   └── type_adapters/             # Hive TypeAdapter
│   │       ├── game_state_adapter.dart
│   │       ├── game_record_adapter.dart
│   │       ├── stats_adapter.dart
│   │       └── user_xp_adapter.dart
│   │
│   └── theme/                         # ← css/main.css, css/themes.css
│       ├── app_theme.dart             # ThemeData 정의
│       ├── app_colors.dart            # ThemeExtension<AppColors>
│       └── theme_constants.dart       # 6개 테마 색상 맵
│
├── features/                          # Feature-First 화면 모듈
│   ├── main_menu/                     # ← screens/main.js
│   │   ├── main_menu_screen.dart
│   │   ├── widgets/
│   │   │   ├── game_cards.dart        # 일일도전/주간챌린지/계속하기 카드
│   │   │   ├── level_badge.dart       # 레벨 뱃지 + 칭호
│   │   │   └── menu_buttons.dart      # 새게임/기록/인쇄 버튼
│   │   └── providers/
│   │       └── main_menu_provider.dart
│   │
│   ├── mode_select/                   # ← screens/mode-select.js
│   │   ├── mode_select_screen.dart
│   │   ├── widgets/
│   │   │   ├── game_mode_selector.dart
│   │   │   ├── board_size_selector.dart
│   │   │   ├── variant_selector.dart
│   │   │   └── time_limit_selector.dart
│   │   └── providers/
│   │       └── mode_select_provider.dart
│   │
│   ├── game/                          # ← screens/game.js + game/*.js + ui/*.js
│   │   ├── game_screen.dart
│   │   ├── widgets/
│   │   │   ├── sudoku_grid.dart       # ← ui/grid.js (CustomPainter or Widget)
│   │   │   ├── sudoku_painter.dart    # CustomPainter 구현
│   │   │   ├── numberpad.dart         # ← ui/numberpad.js
│   │   │   ├── toolbar.dart           # ← ui/toolbar.js
│   │   │   ├── game_header.dart       # 타이머, 점수, 실수, 난이도 표시
│   │   │   ├── pause_overlay.dart     # 일시정지 오버레이
│   │   │   └── cell_note_widget.dart  # 연필자국 표시
│   │   └── providers/
│   │       ├── game_notifier.dart     # ← game/board.js (Board 상태 관리)
│   │       ├── input_provider.dart    # ← game/input.js (셀 선택/입력)
│   │       └── highlight_provider.dart # ← ui/highlight.js (강조 로직)
│   │
│   ├── complete/                      # ← screens/complete.js
│   │   ├── complete_screen.dart
│   │   ├── widgets/
│   │   │   ├── score_display.dart
│   │   │   ├── rank_display.dart
│   │   │   ├── xp_progress.dart
│   │   │   ├── achievement_popup.dart
│   │   │   └── share_button.dart
│   │   └── providers/
│   │       └── complete_provider.dart
│   │
│   ├── daily/                         # ← screens/daily.js
│   │   ├── daily_screen.dart
│   │   ├── widgets/
│   │   │   ├── daily_calendar.dart
│   │   │   └── streak_display.dart
│   │   └── providers/
│   │       └── daily_provider.dart
│   │
│   ├── profile/                       # ← screens/profile.js
│   │   ├── profile_screen.dart
│   │   ├── widgets/
│   │   │   ├── level_progress.dart
│   │   │   ├── title_selector.dart
│   │   │   └── stats_summary.dart
│   │   └── providers/
│   │       └── profile_provider.dart
│   │
│   ├── stats/                         # ← screens/stats.js + screens/ranking.js
│   │   ├── stats_screen.dart
│   │   ├── widgets/
│   │   │   ├── difficulty_tabs.dart
│   │   │   ├── stats_card.dart
│   │   │   ├── time_chart.dart        # ← ui/time-chart.js
│   │   │   └── ranking_list.dart
│   │   └── providers/
│   │       └── stats_provider.dart
│   │
│   ├── awards/                        # ← screens/awards.js
│   │   ├── awards_screen.dart
│   │   ├── widgets/
│   │   │   ├── achievement_grid.dart
│   │   │   └── title_list.dart
│   │   └── providers/
│   │       └── awards_provider.dart
│   │
│   ├── settings/                      # ← screens/settings.js
│   │   ├── settings_screen.dart
│   │   ├── widgets/
│   │   │   ├── toggle_setting.dart
│   │   │   ├── theme_picker.dart
│   │   │   └── language_picker.dart
│   │   └── providers/
│   │       └── settings_notifier.dart
│   │
│   ├── history/                       # ← screens/history.js
│   │   ├── history_screen.dart
│   │   ├── widgets/
│   │   │   ├── history_list.dart
│   │   │   └── history_card.dart
│   │   └── providers/
│   │       └── history_provider.dart
│   │
│   ├── tutorial/                      # ← screens/tutorial.js
│   │   ├── tutorial_screen.dart
│   │   ├── widgets/
│   │   │   ├── tutorial_grid.dart     # 4x4 인터랙티브 그리드
│   │   │   └── hint_box.dart          # 단계별 힌트
│   │   └── providers/
│   │       └── tutorial_provider.dart
│   │
│   ├── print/                         # ← screens/print.js
│   │   ├── print_screen.dart
│   │   ├── widgets/
│   │   │   ├── print_layout.dart      # 5가지 레이아웃
│   │   │   └── print_preview.dart
│   │   └── providers/
│   │       └── print_provider.dart
│   │
│   └── import_puzzle/                 # 퍼즐 가져오기
│       ├── import_dialog.dart
│       └── providers/
│           └── import_provider.dart
│
├── shared/                            # 공유 위젯
│   ├── widgets/
│   │   ├── bottom_nav_bar.dart        # 하단 네비게이션 (main/daily/profile)
│   │   ├── difficulty_modal.dart      # 난이도 선택 모달
│   │   ├── loading_indicator.dart
│   │   ├── ad_banner_widget.dart      # AdMob 배너
│   │   └── animated_counter.dart      # 점수 애니메이션
│   └── extensions/
│       └── context_extensions.dart    # BuildContext 확장
│
├── l10n/                              # 다국어 리소스
│   ├── app_ko.arb                     # 한국어 (~200개 키)
│   └── app_en.arb                     # 영어
│
assets/
├── sounds/
│   ├── tap.wav
│   ├── correct.wav
│   ├── wrong.wav
│   ├── complete.wav
│   ├── hint.wav
│   └── undo.wav
└── images/
    └── app_icon.png
```

### 3.2 각 레이어 역할

| 레이어 | 역할 | 웹앱 대응 |
|--------|------|----------|
| `core/models/` | 순수 Dart 데이터 클래스, 불변 객체 | Board.getState(), 각 모듈의 데이터 구조 |
| `core/engine/` | 퍼즐 생성/풀이/검증 순수 함수 | core/*.js |
| `core/services/` | 비즈니스 로직 (힌트, XP, 업적 등) | game/hints.js, utils/xp.js 등 |
| `core/storage/` | 데이터 영속화 | utils/storage.js |
| `core/providers/` | Riverpod 글로벌 상태 | app.js 글로벌 객체 |
| `features/*/` | 화면별 UI + 로컬 상태 | screens/*.js + ui/*.js |
| `shared/` | 공용 위젯 | 공통 DOM 요소 |

---

## 4. 화면별 설계

### 4.1 GoRouter 라우트 테이블

```dart
final router = GoRouter(
  initialLocation: '/',
  routes: [
    // 하단 탭 네비게이션 (ShellRoute)
    ShellRoute(
      builder: (context, state, child) => ScaffoldWithNavBar(child: child),
      routes: [
        GoRoute(
          path: '/',
          name: 'main',
          builder: (_, __) => const MainMenuScreen(),
        ),
        GoRoute(
          path: '/daily',
          name: 'daily',
          builder: (_, __) => const DailyScreen(),
        ),
        GoRoute(
          path: '/profile',
          name: 'profile',
          builder: (_, __) => const ProfileScreen(),
        ),
      ],
    ),

    // 독립 화면 (네비바 없음)
    GoRoute(
      path: '/mode-select',
      name: 'mode-select',
      builder: (_, state) => ModeSelectScreen(
        forPrint: state.extra?['forPrint'] ?? false,
      ),
    ),
    GoRoute(
      path: '/game',
      name: 'game',
      builder: (_, state) => GameScreen(params: state.extra as GameParams),
    ),
    GoRoute(
      path: '/complete',
      name: 'complete',
      builder: (_, state) => CompleteScreen(result: state.extra as GameResult),
    ),
    GoRoute(
      path: '/stats',
      name: 'stats',
      builder: (_, __) => const StatsScreen(),
    ),
    GoRoute(
      path: '/awards',
      name: 'awards',
      builder: (_, __) => const AwardsScreen(),
    ),
    GoRoute(
      path: '/settings',
      name: 'settings',
      builder: (_, __) => const SettingsScreen(),
    ),
    GoRoute(
      path: '/history',
      name: 'history',
      builder: (_, __) => const HistoryScreen(),
    ),
    GoRoute(
      path: '/tutorial',
      name: 'tutorial',
      builder: (_, __) => const TutorialScreen(),
    ),
    GoRoute(
      path: '/print',
      name: 'print',
      builder: (_, state) => PrintScreen(entries: state.extra as List<PrintEntry>),
    ),
    GoRoute(
      path: '/ranking',
      name: 'ranking',
      builder: (_, __) => const RankingScreen(),
    ),
  ],
);
```

### 4.2 화면별 상세 설계

#### 4.2.1 MainMenuScreen (`/`)

**웹앱 대응**: `screens/main.js`

**기능**:
- 레벨 뱃지 + 활성 칭호 표시
- 새 게임 버튼 → mode-select로 이동
- 계속하기 카드 (저장된 게임이 있을 때)
- 일일도전 카드 (오늘 날짜, 진행 상태)
- 주간챌린지 카드 (이번 주 변형/난이도)
- 게임 기록, 인쇄 버튼
- 하단 광고 배너 (ad-main)

**위젯 구조**:
```
MainMenuScreen
├── LevelBadge (레벨 + 칭호)
├── NewGameButton → navigate('/mode-select')
├── ContinueCard (조건부) → navigate('/game', loadSaved: true)
├── DailyChallengeCard → navigate('/game', isDaily: true)
├── WeeklyChallengeCard → navigate('/game', isWeekly: true)
├── Row[HistoryButton, PrintButton]
└── AdBannerWidget (ad-main)
```

**Provider**:
```dart
@riverpod
class MainMenuNotifier extends _$MainMenuNotifier {
  bool get hasSavedGame;          // sudoku_currentGame 존재 여부
  DailyChallenge? get dailyChallenge;
  WeeklyChallenge? get weeklyChallenge;
  UserXP get userXP;
  String get activeTitle;
  int get bestScore;
}
```

#### 4.2.2 ModeSelectScreen (`/mode-select`)

**웹앱 대응**: `screens/mode-select.js`

**기능**:
- 게임 모드 선택 (classic / timeAttack)
- 타임어택 시 제한 시간 선택
- 보드 크기 선택 (4x4 ~ 16x16)
- 변형 규칙 선택 (7종, 9x9 전용 제약)
- 인쇄 모드 (forPrint=true)일 때 출력 갯수 선택
- 다음 버튼 → 난이도 모달 표시

**Provider**:
```dart
@riverpod
class ModeSelectNotifier extends _$ModeSelectNotifier {
  String selectedMode = 'classic';
  int selectedBoardSize = 9;
  String selectedVariant = 'standard';
  int? selectedDuration;              // 타임어택용
  int printCount = 1;                 // 인쇄 모드용

  void selectBoardSize(int size);
  void selectVariant(String variant);
  bool isVariantAvailable(String variant, int boardSize);  // 9x9 전용 제약
}
```

#### 4.2.3 GameScreen (`/game`)

**웹앱 대응**: `screens/game.js` + `game/board.js` + `ui/grid.js` + `ui/numberpad.js` + `ui/highlight.js` + `ui/toolbar.js`

**기능**:
- 수도쿠 그리드 렌더링 (모든 크기/변형)
- 셀 선택 → 강조 → 숫자 입력
- 연필자국 모드 (메모)
- 셀 마킹 (6색)
- 실행취소
- 힌트 사용
- 자동메모
- 타이머/점수/실수 카운터
- 일시정지
- 30초마다 자동저장

**Provider**:
```dart
@riverpod
class GameNotifier extends _$GameNotifier {
  // ← Board 클래스 전체 상태
  late Board board;
  Cell? selectedCell;
  bool noteMode = false;
  bool markingMode = false;
  int markingColor = 1;
  Set<Cell> highlightedCells = {};
  Set<Cell> conflictCells = {};

  void selectCell(int row, int col);
  void inputNumber(int num);
  void toggleNoteMode();
  void toggleMarkingMode(int color);
  void undo();
  void erase();
  void useHint();
  void autoNotes();
  void pause();
  void resume();
  void saveGame();
}
```

#### 4.2.4 CompleteScreen (`/complete`)

**웹앱 대응**: `screens/complete.js`

**기능**:
- 최종 점수, 소요 시간, 등수 표시
- XP 획득 + 레벨업 애니메이션
- 업적 잠금해제 알림
- 새 게임 / 홈으로 버튼
- 결과 공유 (Wordle 스타일 이모지 그리드)
- 광고 배너 (ad-complete)

#### 4.2.5 DailyScreen (`/daily`)

**웹앱 대응**: `screens/daily.js`

**기능**:
- 오늘의 도전 (난이도/변형 고정)
- 연속 달성 (streak) 표시
- 캘린더 뷰 (완료한 날 표시)

#### 4.2.6 ProfileScreen (`/profile`)

**웹앱 대응**: `screens/profile.js`

**기능**:
- 레벨 + XP 진행률 바
- 활성 칭호 선택
- 통계 요약 (승률, 최고점수)
- 업적/통계/설정/튜토리얼 링크
- 광고 배너 (ad-profile)

#### 4.2.7 StatsScreen (`/stats`)

**웹앱 대응**: `screens/stats.js`

**기능**:
- 난이도별 탭 (5개)
- 게임 수, 승률, 최고점수, 평균시간
- 시간 분포 차트 (TimeChartWidget)

#### 4.2.8 AwardsScreen (`/awards`)

**웹앱 대응**: `screens/awards.js`

**기능**:
- 업적 그리드 (4 카테고리)
- 잠금/해제 상태 표시
- 칭호 목록 + 장착 기능

#### 4.2.9 SettingsScreen (`/settings`)

**웹앱 대응**: `screens/settings.js`

**기능**:
- 게임 설정 (사운드, 진동, 자동잠금, 타이머, 실수제한 등)
- UI 설정 (다크 모드, 테마, 고대비)
- 언어 설정 (한국어/영어)
- 데이터 초기화

#### 4.2.10 HistoryScreen (`/history`)

**웹앱 대응**: `screens/history.js`

**기능**:
- 게임 기록 목록 (최대 200개)
- 기록별 정보 (난이도, 변형, 점수, 시간)
- 재생 기능 (동일 퍼즐 다시 풀기)

#### 4.2.11 TutorialScreen (`/tutorial`)

**웹앱 대응**: `screens/tutorial.js`

**기능**:
- 4x4 인터랙티브 학습
- 단계별 힌트 박스
- targetCell 지정 + 입력 검증

#### 4.2.12 PrintScreen (`/print`)

**웹앱 대응**: `screens/print.js`

**기능**:
- 5가지 레이아웃 (single, dual, quad, six, eight)
- 모범답안 토글
- 변형별 시각 요소 (대각선 배경, 킬러 케이지 등)
- PDF 생성 + 공유

---

## 5. 핵심 도메인 모델

### 5.1 Board (게임 보드)

**웹앱 대응**: `game/board.js` Board 클래스

```dart
@HiveType(typeId: 0)
class Board {
  @HiveField(0)  final int boardSize;                    // 4, 6, 9, 12, 16
  @HiveField(1)  final BlockSize blockSize;              // {rows, cols}
  @HiveField(2)  final List<List<int>> cells;            // 현재 보드 (0=빈칸)
  @HiveField(3)  final List<List<int>> solution;         // 정답
  @HiveField(4)  final List<List<bool>> given;           // 고정셀 플래그
  @HiveField(5)  final List<List<int>>? initialPuzzle;   // 초기 퍼즐 스냅샷
  @HiveField(6)  final String difficulty;                // 'easy' ~ 'master'
  @HiveField(7)  final String variant;                   // 'standard' ~ 'killer'
  @HiveField(8)  final String mode;                      // 'classic' | 'timeAttack'
  @HiveField(9)  final int score;
  @HiveField(10) final int mistakes;
  @HiveField(11) final int hints;                        // 남은 힌트 (기본 3)
  @HiveField(12) final int elapsedSeconds;               // 경과 시간
  @HiveField(13) final bool gameOver;
  @HiveField(14) final String? dailyDate;                // 일일도전 날짜
  @HiveField(15) final Map<String, List<int>> notes;     // 'r_c': [1,2,3]
  @HiveField(16) final List<HistoryEntry> history;       // 실행취소 스택
  @HiveField(17) final List<List<int>>? cellColors;      // 마킹 색상 (0-6)
  @HiveField(18) final List<List<int>>? evenOddMap;      // 짝홀 맵
  @HiveField(19) final List<Cage>? cages;                // 킬러 케이지
}
```

### 5.2 Cell (셀)

```dart
class Cell {
  final int row;
  final int col;
  final int value;        // 0 = 빈칸, 1~N = 숫자
  final CellState state;  // given, userInput, error, empty
  final Set<int> notes;   // 연필자국
  final int colorIndex;   // 마킹 색상 (0=없음)
}

enum CellState { empty, given, userInput, error }
```

### 5.3 Puzzle (생성된 퍼즐)

```dart
class Puzzle {
  final List<List<int>> board;       // 힌트셀만 있는 초기 보드
  final List<List<int>> solution;    // 완전한 정답
  final List<List<bool>> given;      // 고정셀 플래그
  final String difficulty;
  final int boardSize;
  final String variant;
  final List<List<int>>? evenOddMap; // even-odd 변형
  final List<Cage>? cages;           // killer 변형
}
```

### 5.4 GameState (게임 진행 상태)

```dart
class GameState {
  final Board board;
  final Cell? selectedCell;
  final bool noteMode;
  final bool markingMode;
  final int markingColor;
  final Set<CellPosition> highlightedCells;
  final Set<CellPosition> relatedCells;
  final Set<CellPosition> sameNumberCells;
  final Set<CellPosition> conflictCells;
  final bool isPaused;
  final bool isGenerating;     // 퍼즐 생성 중 로딩
}
```

### 5.5 기타 모델

```dart
@HiveType(typeId: 1)
class Cage {
  @HiveField(0) final List<CellPosition> cells;
  @HiveField(1) final int sum;
}

@HiveType(typeId: 2)
class BlockSize {
  @HiveField(0) final int rows;
  @HiveField(1) final int cols;
}

@HiveType(typeId: 3)
class HistoryEntry {
  @HiveField(0) final String type;       // 'input' | 'erase' | 'note' | 'color'
  @HiveField(1) final int row;
  @HiveField(2) final int col;
  @HiveField(3) final int prevValue;
  @HiveField(4) final int newValue;
  @HiveField(5) final List<int> prevNotes;
  @HiveField(6) final List<int> newNotes;
}

@HiveType(typeId: 4)
class GameRecord {
  @HiveField(0) final DateTime playedAt;
  @HiveField(1) final String difficulty;
  @HiveField(2) final String variant;
  @HiveField(3) final int boardSize;
  @HiveField(4) final String mode;
  @HiveField(5) final int score;
  @HiveField(6) final int time;
  @HiveField(7) final int mistakes;
  @HiveField(8) final bool completed;
  @HiveField(9) final List<List<int>>? initialPuzzle;
  @HiveField(10) final List<List<int>>? solution;
  @HiveField(11) final List<List<bool>>? given;
  @HiveField(12) final List<List<int>>? evenOddMap;
  @HiveField(13) final List<Cage>? cages;
}

@HiveType(typeId: 5)
class Stats {
  @HiveField(0) final Map<String, DifficultyStats> byDifficulty;
}

@HiveType(typeId: 6)
class DifficultyStats {
  @HiveField(0) final int totalGames;
  @HiveField(1) final int totalWins;
  @HiveField(2) final int totalWinsNoMistake;
  @HiveField(3) final int totalWinsTimeAttack;
  @HiveField(4) final int bestScore;
  @HiveField(5) final int bestTime;
  @HiveField(6) final double averageTime;
  @HiveField(7) final int totalTime;
  @HiveField(8) final int dailyCompleted;
  @HiveField(9) final int weeklyCompleted;
}

class Settings {
  // 게임 설정
  final bool sound;
  final bool vibration;
  final bool autoLock;
  final bool timer;
  final bool scoreAnimation;
  final bool statsMessage;
  final bool smartHints;
  final bool numberFirst;
  final bool mistakeLimit;
  final bool autoCheckMistakes;

  // UI 설정
  final bool darkMode;
  final String theme;            // 'default' ~ 'rose'
  final bool animations;
  final bool highContrast;

  // i18n
  final String locale;           // 'ko' | 'en'

  // 기타
  final int volume;              // 0-100
}
```

### 5.6 웹앱 데이터 모델 매핑 표

| 웹앱 (JS) | Flutter (Dart) | 비고 |
|-----------|---------------|------|
| `Board._board` (number[][]) | `Board.cells` (List<List<int>>) | 동일 |
| `Board._solution` | `Board.solution` | 동일 |
| `Board._given` (boolean[][]) | `Board.given` (List<List<bool>>) | 동일 |
| `Board._difficulty` (string) | `Board.difficulty` (String) | 동일 키값 |
| `Board.notes` (Notes 클래스) | `Board.notes` (Map<String, List<int>>) | Notes.toJSON() 형식 |
| `Board.history` (History 클래스) | `Board.history` (List<HistoryEntry>) | 각 엔트리 직렬화 |
| `Board._cages` (Array) | `Board.cages` (List<Cage>) | Hive TypeAdapter |
| `Board._evenOddMap` (number[][]) | `Board.evenOddMap` (List<List<int>>) | 동일 |
| `Board._cellColors` (number[][]) | `Board.cellColors` (List<List<int>>) | 동일 |

---

## 6. 게임 엔진 이식

### 6.1 Board 클래스 → Riverpod Notifier

**웹앱**: `game/board.js` Board 클래스 (800줄, 싱글톤)

**Flutter**: `GameNotifier` (Riverpod `@riverpod` Notifier)

```dart
@riverpod
class GameNotifier extends _$GameNotifier {
  @override
  GameState build() => GameState.empty();

  // ← Board.newGame()
  Future<void> newGame({
    required String difficulty,
    required int boardSize,
    required String variant,
    String mode = 'classic',
    String? dailyDate,
    int? duration,
  }) async {
    state = state.copyWith(isGenerating: true);

    // 대형 보드는 Isolate 사용
    final puzzle = boardSize >= 12
        ? await PuzzleIsolate.generate(difficulty, boardSize, variant, dailyDate)
        : _generateSync(difficulty, boardSize, variant, dailyDate);

    final board = Board.fromPuzzle(puzzle, mode: mode, dailyDate: dailyDate);
    state = GameState.fromBoard(board);
    _startTimer();
    _scheduleAutoSave();
  }

  // ← Board.setCellValue()
  CellResult inputNumber(int num) {
    // ... 유효성 검사, 점수 계산, 충돌 감지
  }

  // ← Board.erase()
  void erase() { /* ... */ }

  // ← game/input.js selectCell()
  void selectCell(int row, int col) { /* ... 강조 업데이트 */ }

  // ← Board.loadState()
  void loadSavedGame() { /* ... Hive에서 복원 */ }
}
```

### 6.2 Solver / Validator / Generator → 순수 Dart 함수

**웹앱**: `core/solver.js`, `core/validator.js`, `core/generator.js`

**Flutter**: `core/engine/` 디렉토리, 상태 없는 순수 함수

```dart
// solver.dart ← core/solver.js
class SudokuSolver {
  /// 백트래킹 + MRV 풀이
  static List<List<int>>? solve(
    List<List<int>> board, {
    int boardSize = 9,
    BlockSize? blockSize,
    String variant = 'standard',
  });

  /// 후보 숫자 집합
  static Set<int> getCandidates(
    List<List<int>> board, int row, int col, {
    int boardSize = 9,
    BlockSize? blockSize,
    String variant = 'standard',
  });

  /// 해의 개수 (limit 제한)
  static int countSolutions(
    List<List<int>> board, {
    int boardSize = 9,
    int limit = 2,
    String variant = 'standard',
  });
}

// validator.dart ← core/validator.js
class SudokuValidator {
  static MoveResult validateMove(
    List<List<int>> board,
    List<List<int>> solution,
    int row, int col, int num, {
    int boardSize = 9,
    BlockSize? blockSize,
  });

  static List<CellPosition> checkConflicts(
    List<List<int>> board,
    int row, int col, int num, {
    int boardSize = 9,
    BlockSize? blockSize,
    String variant = 'standard',
    Map<String, dynamic>? extraData,
  });

  static bool isBoardComplete(
    List<List<int>> board,
    List<List<int>> solution, {
    int boardSize = 9,
  });
}

// generator.dart ← core/generator.js
class PuzzleGenerator {
  static Puzzle generate(
    String difficulty, {
    int boardSize = 9,
    String variant = 'standard',
    int? seed,   // 일일도전용
  });
}

// scorer.dart ← core/scorer.js
class Scorer {
  static int calculateCellScore(String difficulty, bool hasNotes, int time);
  static int calculateCompletionBonus(String difficulty, int mistakes, int time);
  static int calculateTimeAttackBonus(String difficulty, int remaining, int total, int mistakes);
}
```

### 6.3 Variant Rules → 레지스트리 패턴 유지

**웹앱**: `core/variant-rules.js` (registerVariant/getExtraCells/getCSSClass)

**Flutter**: 동일한 레지스트리 패턴, CSS 대신 Paint 속성 반환

```dart
// variant_rules.dart ← core/variant-rules.js
abstract class VariantRule {
  String get key;
  String get label;
  String get description;
  List<int> get supportedSizes;
  bool get hasExtraData;

  /// 추가 제약 셀 반환 ← getExtraCells()
  List<CellPosition> getExtraCells(int row, int col, int boardSize, [Map<String, dynamic>? extraData]);

  /// CustomPainter 시각 표시 정보 ← getCSSClass()
  VariantPaintInfo? getPaintInfo(int row, int col, int boardSize);
}

class VariantPaintInfo {
  final Color? backgroundColor;
  final BorderSide? extraBorder;
  final String? overlayText;      // cage sum 등
}

// 레지스트리
class VariantRegistry {
  static final Map<String, VariantRule> _registry = {};

  static void register(VariantRule rule) => _registry[rule.key] = rule;
  static VariantRule? get(String key) => _registry[key];
  static List<VariantRule> getAll() => _registry.values.toList();

  static List<CellPosition> getExtraCells(
    String key, int row, int col, int boardSize, [Map<String, dynamic>? extraData]
  ) {
    return _registry[key]?.getExtraCells(row, col, boardSize, extraData) ?? [];
  }
}

// 초기화 (main.dart에서 호출)
void registerAllVariants() {
  VariantRegistry.register(StandardVariant());
  VariantRegistry.register(DiagonalVariant());
  VariantRegistry.register(AntiKnightVariant());
  VariantRegistry.register(AntiKingVariant());
  VariantRegistry.register(EvenOddVariant());
  VariantRegistry.register(WindokuVariant());
  VariantRegistry.register(KillerVariant());
}
```

**각 변형 구현 예시 (DiagonalVariant)**:

```dart
class DiagonalVariant extends VariantRule {
  @override String get key => 'diagonal';
  @override String get label => '대각선';
  @override String get description => '주대각선/부대각선에도 같은 숫자 불가';
  @override List<int> get supportedSizes => [4, 6, 9, 12, 16];
  @override bool get hasExtraData => false;

  @override
  List<CellPosition> getExtraCells(int row, int col, int boardSize, [Map<String, dynamic>? extraData]) {
    final cells = <CellPosition>[];
    // 주대각선 (row == col)
    if (row == col) {
      for (int i = 0; i < boardSize; i++) {
        if (i != row) cells.add(CellPosition(i, i));
      }
    }
    // 부대각선 (row + col == boardSize - 1)
    if (row + col == boardSize - 1) {
      for (int i = 0; i < boardSize; i++) {
        if (i != row) cells.add(CellPosition(i, boardSize - 1 - i));
      }
    }
    return cells;
  }

  @override
  VariantPaintInfo? getPaintInfo(int row, int col, int boardSize) {
    if (row == col || row + col == boardSize - 1) {
      return VariantPaintInfo(backgroundColor: Colors.blue.withOpacity(0.05));
    }
    return null;
  }
}
```

### 6.4 Puzzle Worker → Dart Isolate

**웹앱**: `core/puzzle-worker.js` (Web Worker, 600줄)

**Flutter**: `core/engine/puzzle_isolate.dart`

```dart
class PuzzleIsolate {
  /// 단순 퍼즐 생성 (Isolate.run)
  static Future<Puzzle> generate(
    String difficulty,
    int boardSize,
    String variant, [
    String? dailyDate,
  ]) async {
    return await Isolate.run(() {
      // 일일도전 시드 처리
      final seed = dailyDate != null ? DailySeedService.getSeed(dailyDate) : null;
      return PuzzleGenerator.generate(
        difficulty,
        boardSize: boardSize,
        variant: variant,
        seed: seed,
      );
    });
  }

  /// 장기 실행용 (16x16 등) - 진행률 콜백
  static Future<Puzzle> generateWithProgress(
    String difficulty,
    int boardSize,
    String variant, {
    void Function(double progress)? onProgress,
  }) async {
    final receivePort = ReceivePort();

    await Isolate.spawn(
      _generateWorker,
      _GenerateParams(
        difficulty: difficulty,
        boardSize: boardSize,
        variant: variant,
        sendPort: receivePort.sendPort,
      ),
    );

    Puzzle? result;
    await for (final message in receivePort) {
      if (message is double) {
        onProgress?.call(message);
      } else if (message is Puzzle) {
        result = message;
        break;
      }
    }
    receivePort.close();
    return result!;
  }

  static void _generateWorker(_GenerateParams params) {
    final puzzle = PuzzleGenerator.generate(
      params.difficulty,
      boardSize: params.boardSize,
      variant: params.variant,
    );
    params.sendPort.send(puzzle);
  }
}
```

### 6.5 Hints → 동일 알고리즘 포팅

**웹앱**: `game/hints.js` (8가지 힌트 전략, 우선순위 기반)

**Flutter**: `core/services/hint_service.dart`

```dart
class HintService {
  /// 최적 힌트 반환 (우선순위순)
  static Hint? findBestHint(
    List<List<int>> board,
    List<List<int>> solution,
    List<List<bool>> given, {
    int boardSize = 9,
    BlockSize? blockSize,
    String variant = 'standard',
    Map<String, dynamic>? extraData,
  }) {
    // 우선순위:
    // 1. findLastInRow()
    // 2. findLastInCol()
    // 3. findLastInBlock()
    // 3.5. findLastInVariantGroup()
    // 4. findHiddenSingle()
    // 5. findNakedSingle()
    // 6. findNakedPair()
    // 7. findPointingPair()
    // 8. fallback: reveal random empty cell
  }
}

class Hint {
  final HintType type;
  final int row;
  final int col;
  final int value;
  final String message;   // 한국어 설명
}

enum HintType {
  lastInRow, lastInCol, lastInBlock, lastInVariantGroup,
  hiddenSingle, nakedSingle, nakedPair, pointingPair, direct,
}
```

---

## 7. UI 컴포넌트 설계

### 7.1 SudokuGrid (핵심 그리드 위젯)

**웹앱 대응**: `ui/grid.js` + CSS grid

**렌더링 전략 분기**:

| 보드 크기 | 렌더링 방식 | 이유 |
|-----------|-----------|------|
| 4x4, 6x6, 9x9 | Widget-based (GridView) | 16~81 위젯, 터치 이벤트 자연스러움 |
| 12x12, 16x16 | CustomPainter | 144~256 셀, 위젯 오버헤드 회피 |

```dart
class SudokuGrid extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(gameNotifierProvider);
    final boardSize = gameState.board.boardSize;

    if (boardSize >= 12) {
      return SudokuCanvasGrid(gameState: gameState);  // CustomPainter
    } else {
      return SudokuWidgetGrid(gameState: gameState);   // Widget 기반
    }
  }
}
```

**CustomPainter 구현**:

```dart
class SudokuPainter extends CustomPainter {
  final GameState gameState;

  @override
  void paint(Canvas canvas, Size size) {
    final cellSize = size.width / gameState.board.boardSize;

    // 1. 셀 배경 (선택, 강조, 오류, 변형 특수 배경)
    _drawCellBackgrounds(canvas, cellSize);

    // 2. 변형 시각 요소
    _drawVariantOverlays(canvas, cellSize);  // 대각선 배경, 윈도쿠 영역

    // 3. 킬러 케이지 경계선 + 합계
    if (gameState.board.cages != null) {
      _drawKillerCages(canvas, cellSize);
    }

    // 4. 짝홀 마커
    if (gameState.board.evenOddMap != null) {
      _drawEvenOddMarkers(canvas, cellSize);
    }

    // 5. 셀 마킹 색상
    _drawCellColors(canvas, cellSize);

    // 6. 그리드 라인 (일반 + 블록 경계 굵게)
    _drawGridLines(canvas, cellSize);

    // 7. 숫자 텍스트 (given 굵게, user-input 파랑, error 빨강)
    _drawNumbers(canvas, cellSize);

    // 8. 연필자국 (작은 숫자)
    _drawNotes(canvas, cellSize);
  }
}
```

### 7.2 Numberpad

**웹앱 대응**: `ui/numberpad.js`

```dart
class NumberpadWidget extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(gameNotifierProvider);
    final maxNumber = gameState.board.boardSize;

    return Wrap(
      children: List.generate(maxNumber, (i) {
        final num = i + 1;
        final count = gameState.board.getNumberCount(num);
        final isCompleted = count >= maxNumber;

        return NumberButton(
          number: num,
          isCompleted: isCompleted,
          isHighlighted: gameState.selectedNumber == num,
          onTap: () => ref.read(gameNotifierProvider.notifier).inputNumber(num),
        );
      }),
    );
  }
}
```

### 7.3 Toolbar

**웹앱 대응**: `ui/toolbar.js`

```dart
class ToolbarWidget extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        ToolButton(icon: Icons.undo, label: '되돌리기', onTap: () => ref.read(...).undo()),
        ToolButton(icon: Icons.delete_outline, label: '지우기', onTap: () => ref.read(...).erase()),
        ToolButton(icon: Icons.edit_note, label: '메모', isActive: noteMode, onTap: () => ...),
        ToolButton(icon: Icons.palette, label: '마킹', isActive: markingMode, onTap: () => ...),
        ToolButton(icon: Icons.lightbulb, label: '힌트', badge: hintCount, onTap: () => ...),
        ToolButton(icon: Icons.auto_fix_high, label: '자동메모', onTap: () => ...),
      ],
    );
  }
}
```

### 7.4 변형별 시각 요소

| 변형 | 시각 요소 | 구현 방식 |
|------|----------|----------|
| **diagonal** | 대각선 셀 배경 음영 | CustomPainter: 대각선 셀에 반투명 색상 |
| **windoku** | 4개 윈도우 영역 배경 | CustomPainter: 지정 영역에 색상 |
| **even-odd** | 짝수(원)/홀수(마름모) 마커 | CustomPainter: 셀 중앙에 도형 |
| **killer** | 점선 케이지 경계 + 좌상단 합계 | CustomPainter: DashPath + TextPainter |
| **anti-knight** | 없음 (규칙만 적용) | - |
| **anti-king** | 없음 (규칙만 적용) | - |

### 7.5 애니메이션

**웹앱 대응**: `css/animations.css` + `ui/animations.js` + `ui/confetti.js`

| 애니메이션 | 웹앱 CSS/JS | Flutter |
|-----------|-----------|---------|
| 셀 입력 바운스 | `inputBounce` keyframes | `ScaleTransition` (0.8 → 1.0, 200ms) |
| 셀 웨이브 (완료) | `cellWave` keyframes | `AnimationController` 순차 딜레이 |
| 노트 페이드인 | `noteFadeIn` keyframes | `FadeTransition` (200ms) |
| 셀 흔들림 (오류) | `cellShake` keyframes | `ShakeAnimation` 커스텀 |
| 점수 팝업 | `scoreFloat` keyframes | `SlideTransition` + `FadeTransition` |
| 축포 (완료) | confetti.js Canvas | `confetti` 패키지 |
| 화면 전환 | `screen-enter` CSS | GoRouter + `CustomTransitionPage` |

---

## 8. 테마 시스템

### 8.1 ThemeData + ThemeExtension 구조

**웹앱 대응**: CSS 변수 (`:root`, `body[data-theme]`, `body.dark-mode`)

```dart
// app_colors.dart
@immutable
class AppColors extends ThemeExtension<AppColors> {
  final Color bgMain;
  final Color bgWhite;
  final Color primary;
  final Color textGiven;
  final Color textInput;
  final Color textError;
  final Color cellSelected;
  final Color cellHighlight;
  final Color cellRelated;
  final Color cellConflict;
  final Color cellBorder;
  final Color blockBorder;
  final Color noteColor;
  final Color scoreBg;
  final Color diagonalBg;
  final Color windokuBg;
  final Color killerBorder;
  final Color evenMarker;
  final Color oddMarker;

  const AppColors({
    required this.bgMain,
    required this.bgWhite,
    // ... 모든 필드
  });

  @override
  ThemeExtension<AppColors> copyWith({...});

  @override
  ThemeExtension<AppColors> lerp(covariant AppColors? other, double t);
}
```

### 8.2 6개 테마 색상 매핑

| CSS 변수 | Default | Ocean | Forest | Sunset | Lavender | Rose |
|---------|---------|-------|--------|--------|----------|------|
| `--bg-main` | #F0F6FF | #E8F4F8 | #E8F5E9 | #FFF3E0 | #F3E5F5 | #FCE4EC |
| `--primary` | #2979FF | #006994 | #2D5016 | #E65100 | #7B1FA2 | #C62828 |
| `--text-given` | #1A1A2E | #0D3B4F | #1B3409 | #3E2723 | #311B92 | #4A0E0E |
| `--text-input` | #2979FF | #006994 | #388E3C | #EF6C00 | #9C27B0 | #D32F2F |
| `--cell-selected` | #BBDEFB | #B2EBF2 | #C8E6C9 | #FFE0B2 | #E1BEE7 | #F8BBD0 |

```dart
// theme_constants.dart
const themeMap = {
  'default': AppColors(bgMain: Color(0xFFF0F6FF), primary: Color(0xFF2979FF), ...),
  'ocean':   AppColors(bgMain: Color(0xFFE8F4F8), primary: Color(0xFF006994), ...),
  'forest':  AppColors(bgMain: Color(0xFFE8F5E9), primary: Color(0xFF2D5016), ...),
  'sunset':  AppColors(bgMain: Color(0xFFFFF3E0), primary: Color(0xFFE65100), ...),
  'lavender': AppColors(bgMain: Color(0xFFF3E5F5), primary: Color(0xFF7B1FA2), ...),
  'rose':    AppColors(bgMain: Color(0xFFFCE4EC), primary: Color(0xFFC62828), ...),
};
```

### 8.3 다크 모드 지원

```dart
ThemeData buildTheme(String themeName, bool isDark) {
  final colors = isDark ? darkThemeMap[themeName]! : themeMap[themeName]!;

  return ThemeData(
    brightness: isDark ? Brightness.dark : Brightness.light,
    colorScheme: ColorScheme.fromSeed(
      seedColor: colors.primary,
      brightness: isDark ? Brightness.dark : Brightness.light,
    ),
    scaffoldBackgroundColor: colors.bgMain,
    extensions: [colors],
  );
}
```

**다크 모드 색상** (웹앱 `body.dark-mode` 대응):

```dart
const darkThemeMap = {
  'default': AppColors(bgMain: Color(0xFF1E1E30), bgWhite: Color(0xFF2A2A40), ...),
  // ... 각 테마별 다크 버전
};
```

---

## 9. 사운드 시스템

### 9.1 효과음 에셋 목록

**웹앱 대응**: `utils/sound.js` (Web Audio API 프로그래밍 톤 → 에셋 파일로 대체)

| 사운드 | 파일명 | 웹앱 주파수/특성 | 용도 |
|--------|--------|----------------|------|
| tap | `tap.wav` | 200Hz, 짧은 클릭음 | 셀 선택, 버튼 터치 |
| correct | `correct.wav` | 440→880Hz, 상승음 | 정답 입력 |
| wrong | `wrong.wav` | 880→220Hz, 하강음 | 오답 입력 |
| complete | `complete.wav` | 다중 톤, 팬파레 | 게임 완료 |
| hint | `hint.wav` | 1000Hz, 신호음 | 힌트 사용 |
| undo | `undo.wav` | 역재생 톤 | 실행취소 |

### 9.2 SoundService Riverpod Provider

```dart
@riverpod
class SoundService extends _$SoundService {
  late AudioPlayer _player;
  bool _enabled = true;
  double _volume = 1.0;

  @override
  FutureOr<void> build() async {
    _player = AudioPlayer();
    final settings = ref.watch(settingsProvider);
    _enabled = settings.sound;
    _volume = settings.volume / 100.0;
  }

  Future<void> play(SoundEffect effect) async {
    if (!_enabled) return;
    await _player.setAsset('assets/sounds/${effect.fileName}');
    await _player.setVolume(_volume);
    await _player.play();
  }

  void setEnabled(bool enabled) => _enabled = enabled;
  void setVolume(int volumePercent) => _volume = volumePercent / 100.0;
}

enum SoundEffect {
  tap('tap.wav'),
  correct('correct.wav'),
  wrong('wrong.wav'),
  complete('complete.wav'),
  hint('hint.wav'),
  undo('undo.wav');

  final String fileName;
  const SoundEffect(this.fileName);
}
```

### 9.3 음량 조절, 활성화/비활성화

```dart
// settings_notifier.dart에서 연동
void toggleSound(bool enabled) {
  state = state.copyWith(sound: enabled);
  ref.read(soundServiceProvider.notifier).setEnabled(enabled);
  _saveSettings();
}

void setVolume(int volume) {
  state = state.copyWith(volume: volume);
  ref.read(soundServiceProvider.notifier).setVolume(volume);
  _saveSettings();
}
```

---

## 10. 다국어(i18n)

### 10.1 ARB 파일 구조

**웹앱 대응**: `utils/i18n.js` TRANSLATIONS 딕셔너리 (~200개 키)

```
lib/l10n/
├── app_ko.arb    # 한국어 (기본)
└── app_en.arb    # 영어
```

**app_ko.arb** 예시:

```json
{
  "@@locale": "ko",
  "navHome": "메인",
  "navDaily": "일일 도전",
  "navProfile": "나",

  "mainNewGame": "새 게임",
  "mainContinue": "게임 계속하기",
  "mainDaily": "일일 도전",
  "mainWeekly": "주간 챌린지",
  "mainHistory": "게임 기록",
  "mainPrint": "인쇄",
  "mainBestScore": "통산 최고 점수",

  "modeTitle": "게임 모드",
  "modeClassic": "클래식",
  "modeClassicDesc": "무제한 시간",
  "modeTimeAttack": "타임어택",
  "modeTimeAttackDesc": "제한 시간 도전",
  "modeBoardSize": "보드 크기",
  "modeVariant": "변형 규칙",
  "modeNext": "다음",

  "variantStandard": "기본",
  "variantDiagonal": "대각선",
  "variantAntiKnight": "안티나이트",
  "variantAntiKing": "안티킹",
  "variantEvenOdd": "짝홀",
  "variantWindoku": "윈도쿠",
  "variantKiller": "킬러",

  "difficultyEasy": "쉬움",
  "difficultyNormal": "보통",
  "difficultyHard": "어려움",
  "difficultyExpert": "전문가",
  "difficultyMaster": "마스터",

  "gameScore": "점수",
  "gameMistakes": "실수",
  "gameTimer": "시간",
  "gameHint": "힌트",
  "gameUndo": "되돌리기",
  "gameErase": "지우기",
  "gameNotes": "메모",
  "gameMarking": "마킹",
  "gameAutoNotes": "자동메모",
  "gamePause": "일시정지",
  "gameResume": "계속하기",

  "completeCongrats": "축하합니다!",
  "completeScore": "최종 점수",
  "completeTime": "소요 시간",
  "completeNewGame": "새 게임",
  "completeHome": "홈으로",
  "completeShare": "결과 공유",

  "settingsSound": "효과음",
  "settingsVibration": "진동",
  "settingsDarkMode": "다크 모드",
  "settingsTheme": "테마",
  "settingsLanguage": "언어",
  "settingsHighContrast": "고대비 모드",

  "statsGames": "게임 수",
  "statsWins": "승리",
  "statsBestScore": "최고 점수",
  "statsAvgTime": "평균 시간",

  "tutorialTitle": "튜토리얼"
}
```

### 10.2 주요 번역 키 카테고리

| 카테고리 | 키 접두사 | 개수 | 웹앱 대응 |
|---------|----------|------|----------|
| 네비게이션 | `nav*` | 3 | `nav.*` |
| 메인 화면 | `main*` | 8 | `main.*` |
| 모드 선택 | `mode*` | 10 | `mode.*` |
| 변형 이름 | `variant*` | 14 | `variant.*` |
| 난이도 | `difficulty*` | 5 | `difficulty.*` |
| 게임 화면 | `game*` | 15 | `game.*` |
| 완료 화면 | `complete*` | 8 | `complete.*` |
| 프로필 | `profile*` | 6 | `profile.*` |
| 통계 | `stats*` | 8 | `stats.*` |
| 업적 | `achievement*` | 25 | `achievement.*` |
| 설정 | `settings*` | 12 | `settings.*` |
| 공통 | `common*` | 10 | `common.*` |
| **합계** | | **~124+** | |

### 10.3 런타임 로케일 전환

```dart
@riverpod
class LocaleNotifier extends _$LocaleNotifier {
  @override
  Locale build() {
    final settings = ref.watch(settingsProvider);
    return Locale(settings.locale);  // 'ko' or 'en'
  }

  void setLocale(String localeCode) {
    ref.read(settingsProvider.notifier).updateLocale(localeCode);
  }
}

// main.dart
MaterialApp.router(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  locale: ref.watch(localeNotifierProvider),
  // ...
)
```

---

## 11. 광고 시스템 (AdMob)

### 11.1 광고 슬롯 매핑 (웹 → 모바일)

| 웹앱 슬롯 | AdMob 유형 | 화면 | 배치 위치 |
|-----------|-----------|------|----------|
| `ad-main` | **배너** (BannerAd) | 메인 화면 | 하단 |
| `ad-complete` | **전면** (InterstitialAd) | 완료 화면 전환 시 | 화면 전환 |
| `ad-profile` | **배너** (BannerAd) | 프로필 화면 | 하단 |
| (신규) | **보상형** (RewardedAd) | 힌트 추가 획득 | 힌트 0개일 때 |

### 11.2 광고 Provider

```dart
@riverpod
class AdService extends _$AdService {
  BannerAd? _mainBanner;
  BannerAd? _profileBanner;

  @override
  FutureOr<void> build() async {
    await MobileAds.instance.initialize();
  }

  /// 배너 광고 로드
  BannerAd loadBanner(String adUnitId) {
    return BannerAd(
      adUnitId: adUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) => state = AsyncData(null),
        onAdFailedToLoad: (ad, error) => ad.dispose(),
      ),
    )..load();
  }

  /// 전면 광고 표시 (게임 완료 시)
  Future<void> showInterstitial() async {
    await InterstitialAd.load(
      adUnitId: _interstitialId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => ad.show(),
        onAdFailedToLoad: (error) {},
      ),
    );
  }

  /// 보상형 광고 (힌트 추가)
  Future<bool> showRewarded() async {
    final completer = Completer<bool>();
    await RewardedAd.load(
      adUnitId: _rewardedId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          ad.show(onUserEarnedReward: (_, reward) {
            completer.complete(true);
          });
        },
        onAdFailedToLoad: (error) => completer.complete(false),
      ),
    );
    return completer.future;
  }
}
```

### 11.3 광고 없는 모드 (프리미엄)

```dart
@riverpod
class PremiumStatus extends _$PremiumStatus {
  @override
  bool build() {
    // 인앱 구매 상태 확인
    return ref.watch(purchaseProvider).isPremium;
  }
}

// 광고 위젯에서 사용
class AdBannerWidget extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(premiumStatusProvider)) return const SizedBox.shrink();
    // ... 배너 광고 표시
  }
}
```

---

## 12. 데이터 저장/마이그레이션

### 12.1 Storage 키 매핑 (LocalStorage → Hive Box)

| 웹앱 LocalStorage 키 | Hive Box | Hive Key | 데이터 타입 |
|---------------------|----------|----------|-----------|
| `sudoku_currentGame` | `gameBox` | `currentGame` | `Board` |
| `sudoku_stats` | `statsBox` | `stats` | `Stats` |
| `sudoku_stats_timeAttack` | `statsBox` | `statsTimeAttack` | `Stats` |
| `sudoku_settings` | - | SharedPreferences | `Settings` (단순 키-값) |
| `sudoku_dailyChallenge` | `gameBox` | `dailyChallenge` | `DailyChallenge` |
| `sudoku_gameHistory` | `historyBox` | 인덱스 키 | `List<GameRecord>` (max 200) |
| `sudoku_streak` | `gameBox` | `streak` | `Streak` |
| `sudoku_userXP` | `gameBox` | `userXP` | `UserXP` |
| `sudoku_weekly` | `gameBox` | `weekly` | `WeeklyProgress` |
| `sudoku_activeTitle` | - | SharedPreferences | `String` |
| `sudoku_achievements` | `gameBox` | `achievements` | `Map<String, DateTime>` |
| `sudoku_version` | - | SharedPreferences | `String` ('v2') |

### 12.2 SharedPreferences 항목

```dart
// 단순 설정값 (즉시 접근 필요)
class PrefsKeys {
  static const sound = 'pref_sound';
  static const vibration = 'pref_vibration';
  static const autoLock = 'pref_autoLock';
  static const timer = 'pref_timer';
  static const scoreAnimation = 'pref_scoreAnimation';
  static const statsMessage = 'pref_statsMessage';
  static const smartHints = 'pref_smartHints';
  static const numberFirst = 'pref_numberFirst';
  static const mistakeLimit = 'pref_mistakeLimit';
  static const autoCheckMistakes = 'pref_autoCheckMistakes';
  static const darkMode = 'pref_darkMode';
  static const theme = 'pref_theme';
  static const animations = 'pref_animations';
  static const highContrast = 'pref_highContrast';
  static const locale = 'pref_locale';
  static const volume = 'pref_volume';
  static const activeTitle = 'pref_activeTitle';
  static const version = 'pref_version';
}
```

### 12.3 Hive Box 설정

```dart
// hive_boxes.dart
class HiveBoxes {
  static const gameBox = 'game_box';        // 현재 게임, 일일도전, XP 등
  static const historyBox = 'history_box';  // 게임 기록 (max 200)
  static const statsBox = 'stats_box';      // 통계

  static Future<void> init() async {
    // TypeAdapter 등록
    Hive.registerAdapter(BoardAdapter());
    Hive.registerAdapter(CageAdapter());
    Hive.registerAdapter(BlockSizeAdapter());
    Hive.registerAdapter(HistoryEntryAdapter());
    Hive.registerAdapter(GameRecordAdapter());
    Hive.registerAdapter(StatsAdapter());
    Hive.registerAdapter(DifficultyStatsAdapter());

    // Box 열기
    await Hive.openBox(gameBox);
    await Hive.openBox(historyBox);
    await Hive.openBox(statsBox);
  }
}
```

### 12.4 StorageService (래퍼)

```dart
// storage_service.dart ← utils/storage.js
class StorageService {
  // 게임 저장/로드
  static Board? loadGame() {
    final box = Hive.box(HiveBoxes.gameBox);
    return box.get('currentGame') as Board?;
  }

  static void saveGame(Board board) {
    Hive.box(HiveBoxes.gameBox).put('currentGame', board);
  }

  static void clearGame() {
    Hive.box(HiveBoxes.gameBox).delete('currentGame');
  }

  // 통계
  static Stats loadStats() {
    final box = Hive.box(HiveBoxes.statsBox);
    return box.get('stats') as Stats? ?? Stats.defaultStats();
  }

  static void saveStats(Stats stats) {
    Hive.box(HiveBoxes.statsBox).put('stats', stats);
  }

  // 게임 기록 (최대 200개)
  static List<GameRecord> loadGameHistory() {
    final box = Hive.box(HiveBoxes.historyBox);
    return box.values.cast<GameRecord>().toList()
      ..sort((a, b) => b.playedAt.compareTo(a.playedAt));
  }

  static void addGameRecord(GameRecord record) {
    final box = Hive.box(HiveBoxes.historyBox);
    box.add(record);
    // 200개 초과 시 가장 오래된 것 삭제
    if (box.length > 200) {
      box.deleteAt(0);
    }
  }

  // 마이그레이션 (v1 → v2 불필요, 새 설치)
  static Future<void> migrateIfNeeded() async {
    final prefs = await SharedPreferences.getInstance();
    final version = prefs.getString(PrefsKeys.version);
    if (version == null) {
      prefs.setString(PrefsKeys.version, 'v2');
    }
  }
}
```

---

## 13. 성능 최적화

### 13.1 보드 크기별 렌더링 전략

| 보드 크기 | 셀 수 | 전략 | 예상 FPS |
|-----------|-------|------|---------|
| 4x4 | 16 | Widget GridView | 60fps |
| 6x6 | 36 | Widget GridView | 60fps |
| 9x9 | 81 | Widget GridView | 60fps |
| 12x12 | 144 | CustomPainter | 60fps |
| 16x16 | 256 | CustomPainter | 60fps |

### 13.2 CustomPainter 최적화

```dart
class SudokuPainter extends CustomPainter {
  final GameState gameState;
  final GameState? _previousState;  // shouldRepaint 비교용

  @override
  bool shouldRepaint(covariant SudokuPainter oldDelegate) {
    // 변경된 부분만 체크
    return oldDelegate.gameState != gameState;
  }

  @override
  void paint(Canvas canvas, Size size) {
    // 레이어 분리로 불필요한 재그리기 최소화
    // 1. 정적 레이어 (격자선, 변형 배경) - 보드 변경 시만
    // 2. 동적 레이어 (강조, 숫자) - 입력 시마다
  }
}
```

**RepaintBoundary 활용**:
```dart
// 그리드, 넘버패드, 툴바를 각각 RepaintBoundary로 감싸기
RepaintBoundary(
  child: SudokuGrid(...),
)
```

### 13.3 Isolate 퍼즐 생성 최적화

```dart
// 보드 크기별 생성 시간 예상
// 4x4:  즉시 (~10ms)  → 메인 스레드
// 6x6:  즉시 (~50ms)  → 메인 스레드
// 9x9:  빠름 (~200ms) → 메인 스레드 (variant에 따라 Isolate)
// 12x12: 느림 (~2s)   → Isolate 필수
// 16x16: 느림 (~5s+)  → Isolate + 진행률 표시

Future<void> generatePuzzle(GameParams params) async {
  state = state.copyWith(isGenerating: true);

  final puzzle = params.boardSize >= 12
      ? await PuzzleIsolate.generateWithProgress(
          params.difficulty, params.boardSize, params.variant,
          onProgress: (p) => state = state.copyWith(generateProgress: p),
        )
      : PuzzleGenerator.generate(
          params.difficulty,
          boardSize: params.boardSize,
          variant: params.variant,
        );

  state = GameState.fromPuzzle(puzzle);
}
```

### 13.4 메모리 최적화

- **Hive LazyBox**: 게임 기록은 LazyBox로 필요 시만 로드
- **이미지 캐싱**: 없음 (모든 UI는 코드 생성)
- **Provider 해제**: `autoDispose`로 화면 벗어날 때 상태 정리
- **히스토리 제한**: 실행취소 스택 최대 100개 엔트리

---

## 14. 테스트 전략

### 14.1 테스트 피라미드

```
                    ┌────────┐
                    │ Integ. │  15%  (~60개)
                    │  Test  │
                ┌───┴────────┴───┐
                │  Widget Test   │  25%  (~100개)
            ┌───┴────────────────┴───┐
            │      Unit Test         │  60%  (~250개)
            └────────────────────────┘
```

### 14.2 Unit Test (~250개)

**대상**: `core/engine/`, `core/services/`, `core/models/`

| 테스트 영역 | 테스트 수 | 웹앱 E2E 대응 |
|-----------|----------|-------------|
| Solver (풀이) | ~30 | 03-game, 14-variants |
| Generator (생성) | ~20 | 12-difficulty, 13-board-sizes |
| Validator (검증) | ~30 | 03-game |
| Scorer (점수) | ~15 | 04-complete |
| Variant Rules (변형) | ~40 | 14-variants, 15-diagonal, 16-killer |
| Board 모델 | ~25 | 03-game, 06-undo |
| Notes (연필자국) | ~15 | 05-notes |
| Hint Service | ~20 | 07-hints |
| XP/Level | ~15 | 18-xp-levels |
| Achievement | ~15 | 19-achievements |
| Title | ~10 | 19-achievements |
| Daily/Weekly Seed | ~10 | 09-daily-challenge |
| Puzzle Share (인코딩) | ~10 | 22-share-puzzle |

### 14.3 Widget Test (~100개)

**대상**: `features/*/widgets/`

| 위젯 | 테스트 수 | 웹앱 E2E 대응 |
|------|----------|-------------|
| SudokuGrid | ~15 | 03-game, 13-board-sizes |
| Numberpad | ~10 | 03-game, 11-keyboard |
| Toolbar | ~10 | 06-undo, 07-hints, 08-marking |
| MainMenuScreen | ~8 | 01-main-screen |
| ModeSelectScreen | ~10 | 02-mode-select |
| CompleteScreen | ~8 | 04-complete |
| SettingsScreen | ~10 | 10-settings |
| DifficultyModal | ~8 | 12-difficulty |
| ThemePicker | ~6 | 23-themes |
| DarkModeToggle | ~5 | 24-dark-mode |
| HistoryList | ~5 | 21-history |
| PrintScreen | ~5 | 17-print |

### 14.4 Integration Test (~60개)

**대상**: 전체 화면 흐름

| 시나리오 | 테스트 수 | 웹앱 E2E 대응 |
|---------|----------|-------------|
| 새 게임 시작 → 플레이 → 완료 | ~10 | 01~04 |
| 일일도전 흐름 | ~5 | 09-daily |
| 게임 저장/복원 | ~5 | 01-main (continue) |
| 설정 변경 반영 | ~8 | 10-settings |
| 변형별 게임 플레이 | ~10 | 14~16 |
| 보드 크기별 플레이 | ~5 | 13-board-sizes |
| 업적/XP 흐름 | ~5 | 18-xp, 19-achievements |
| 퍼즐 공유/가져오기 | ~5 | 22-share, 25-import |
| 인쇄 흐름 | ~3 | 17-print |
| 에러 핸들링 | ~4 | 27-error-handling |

### 14.5 CI/CD 파이프라인

```yaml
# .github/workflows/flutter_ci.yml
name: Flutter CI

on:
  push:
    branches: [main]
  pull_request:
    branches: [main]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.27.x'
      - run: flutter pub get
      - run: dart run build_runner build --delete-conflicting-outputs
      - run: flutter analyze
      - run: flutter test --coverage
      - run: flutter test integration_test/

  build-android:
    needs: test
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
      - run: flutter build apk --release

  build-ios:
    needs: test
    runs-on: macos-latest
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
      - run: flutter build ios --release --no-codesign
```

---

## 15. 배포 계획

### 15.1 Google Play Store 요구사항

| 항목 | 상세 |
|------|------|
| **패키지 이름** | `com.sudokuleague.app` |
| **최소 API** | Android 5.0 (API 21) |
| **타겟 API** | Android 15 (API 35) |
| **앱 번들** | AAB (Android App Bundle) |
| **등급** | 전체 이용가 |
| **카테고리** | 게임 > 퍼즐 |
| **콘텐츠 등급** | IARC - 모든 연령 |
| **광고 포함** | 예 (배너, 전면, 보상형) |
| **인앱 구매** | 예 (광고 제거) |
| **데이터 안전** | 개인정보 수집 안 함 (로컬 전용) |

### 15.2 Apple App Store 요구사항

| 항목 | 상세 |
|------|------|
| **번들 ID** | `com.sudokuleague.app` |
| **최소 iOS** | iOS 14.0 |
| **카테고리** | 게임 > 퍼즐 |
| **연령 등급** | 4+ |
| **App Transport Security** | HTTPS only (기본) |
| **개인정보 영양 라벨** | 데이터 수집 안 함 |
| **App Tracking Transparency** | 필요 (AdMob IDFA 사용 시) |

### 15.3 앱 아이콘, 스플래시, 스크린샷

**앱 아이콘**:
- Android: `flutter_launcher_icons` 패키지
- iOS: `flutter_launcher_icons` 동일
- 크기: 1024x1024 마스터 아이콘

**스플래시 화면**:
- `flutter_native_splash` 패키지
- 배경: `--bg-main` 색상
- 로고: 앱 아이콘 중앙 배치

**스크린샷 (스토어 등록)**:
- Android: 1080x1920 (phone), 1200x1920 (7"), 1600x2560 (10")
- iOS: 1290x2796 (6.7"), 1242x2208 (5.5"), 2048x2732 (12.9" iPad)
- 주요 장면: 메인 화면, 게임 플레이, 변형 목록, 테마 목록, 통계

---

## 16. 구현 체크리스트

### Phase 1: 핵심 게임 (4주)

- [ ] **프로젝트 셋업**
  - [ ] Flutter 프로젝트 생성 + pubspec.yaml 구성
  - [ ] Feature-First 디렉토리 구조 생성
  - [ ] Riverpod + GoRouter + Hive 초기화
  - [ ] 테마 시스템 (ThemeData + AppColors ThemeExtension)
  - [ ] 다국어 기본 구조 (ARB 파일, AppLocalizations)

- [ ] **도메인 모델**
  - [ ] Board, Cell, Puzzle, GameState 모델 정의
  - [ ] BlockSize, Cage, HistoryEntry 모델
  - [ ] Hive TypeAdapter 구현 + 등록
  - [ ] Settings 모델 + SharedPreferences 매핑

- [ ] **게임 엔진 (core/engine/)**
  - [ ] board_config.dart (5개 보드 크기 매핑)
  - [ ] solver.dart (백트래킹 + MRV)
  - [ ] generator.dart (퍼즐 생성 3단계)
  - [ ] validator.dart (이동 검증, 충돌 감지)
  - [ ] scorer.dart (셀 점수, 완료 보너스, 타임어택 보너스)
  - [ ] variant_rules.dart (레지스트리 기본 구조)
  - [ ] variants/standard_variant.dart
  - [ ] puzzle_isolate.dart (Isolate 기본)

- [ ] **핵심 Provider**
  - [ ] GameNotifier (Board 상태 관리)
  - [ ] SettingsNotifier (설정 저장/로드)
  - [ ] ThemeProvider
  - [ ] LocaleProvider

- [ ] **핵심 UI**
  - [ ] SudokuGrid (Widget 기반, 9x9)
  - [ ] Numberpad
  - [ ] Toolbar (실행취소, 지우기, 메모)
  - [ ] GameHeader (타이머, 점수, 실수)
  - [ ] DifficultyModal

- [ ] **핵심 화면**
  - [ ] MainMenuScreen (기본)
  - [ ] ModeSelectScreen (classic 모드만)
  - [ ] GameScreen (standard variant, 9x9)
  - [ ] CompleteScreen (기본)

- [ ] **Unit Test (Phase 1)**
  - [ ] Solver 테스트 (~15)
  - [ ] Generator 테스트 (~10)
  - [ ] Validator 테스트 (~15)
  - [ ] Scorer 테스트 (~10)
  - [ ] Board 모델 테스트 (~15)

### Phase 2: 전체 변형 + UI 완성 (4주)

- [ ] **변형 규칙 (6종)**
  - [ ] diagonal_variant.dart
  - [ ] anti_knight_variant.dart
  - [ ] anti_king_variant.dart
  - [ ] even_odd_variant.dart
  - [ ] windoku_variant.dart
  - [ ] killer_variant.dart (케이지 생성 포함)

- [ ] **보드 크기 지원**
  - [ ] 4x4, 6x6 Widget 기반 렌더링
  - [ ] 12x12, 16x16 CustomPainter 렌더링
  - [ ] SudokuPainter 구현
  - [ ] Isolate 대형 보드 생성

- [ ] **게임 모드 확장**
  - [ ] 타임어택 모드 (카운트다운)
  - [ ] 일일도전 (시드 기반)
  - [ ] 주간챌린지

- [ ] **UI 완성**
  - [ ] 변형별 시각 요소 (대각선 배경, 킬러 케이지 등)
  - [ ] 셀 마킹 (6색 팔레트)
  - [ ] 자동메모
  - [ ] 힌트 시스템
  - [ ] 애니메이션 (바운스, 웨이브, 흔들림, 축포)
  - [ ] 일시정지 오버레이
  - [ ] 키보드 입력 (물리 키보드)

- [ ] **추가 화면**
  - [ ] DailyScreen
  - [ ] SettingsScreen (전체 설정)
  - [ ] TutorialScreen (4x4 인터랙티브)

- [ ] **다국어 완성**
  - [ ] app_ko.arb 전체 키
  - [ ] app_en.arb 전체 키
  - [ ] 런타임 전환 동작

- [ ] **테마 완성**
  - [ ] 6개 테마 라이트 모드 색상
  - [ ] 6개 테마 다크 모드 색상
  - [ ] 고대비 모드

- [ ] **Unit/Widget Test (Phase 2)**
  - [ ] Variant Rules 테스트 (~40)
  - [ ] Notes, Hint 테스트 (~35)
  - [ ] Widget 테스트 (~50)

### Phase 3: 부가 기능 (3주)

- [ ] **데이터 영속화**
  - [ ] 게임 자동저장 (30초)
  - [ ] 게임 기록 저장/조회 (max 200)
  - [ ] 통계 누적/조회

- [ ] **XP/레벨 시스템**
  - [ ] xp_service.dart (calculateGameXP, addXP, getLevelFromXP)
  - [ ] 레벨 테이블 (이차 성장, 99레벨)
  - [ ] 레벨업 애니메이션

- [ ] **업적 시스템**
  - [ ] 20+ 업적 정의 (4 카테고리)
  - [ ] achievement_service.dart (조건 평가)
  - [ ] 잠금해제 알림 UI

- [ ] **칭호 시스템**
  - [ ] 12개 칭호 (8 레벨 + 4 업적)
  - [ ] 칭호 선택/표시

- [ ] **추가 화면 완성**
  - [ ] ProfileScreen
  - [ ] StatsScreen + TimeChart
  - [ ] AwardsScreen
  - [ ] HistoryScreen + 재생
  - [ ] RankingScreen
  - [ ] PrintScreen (PDF 생성)

- [ ] **퍼즐 공유**
  - [ ] puzzle_share_service.dart (인코딩/디코딩)
  - [ ] 딥링크 처리 (GoRouter)
  - [ ] 결과 공유 (이모지 그리드)
  - [ ] 퍼즐 가져오기

- [ ] **사운드 시스템**
  - [ ] 6종 효과음 에셋 제작/구매
  - [ ] SoundService + just_audio
  - [ ] 설정 연동

- [ ] **기타**
  - [ ] 진동 피드백
  - [ ] 화면 잠금 방지
  - [ ] 내보내기 (PNG/PDF)

- [ ] **Test (Phase 3)**
  - [ ] XP, Achievement, Title 테스트 (~40)
  - [ ] 추가 Widget 테스트 (~50)
  - [ ] Integration 테스트 (~30)

### Phase 4: 광고 + 스토어 출시 (2주)

- [ ] **광고 통합**
  - [ ] google_mobile_ads 설정
  - [ ] 배너 광고 (메인, 프로필)
  - [ ] 전면 광고 (게임 완료)
  - [ ] 보상형 광고 (힌트 추가)
  - [ ] 프리미엄 (광고 제거 인앱 구매)

- [ ] **스토어 준비**
  - [ ] 앱 아이콘 (flutter_launcher_icons)
  - [ ] 스플래시 화면 (flutter_native_splash)
  - [ ] 스토어 스크린샷 (각 해상도)
  - [ ] 스토어 설명문 (한국어/영어)
  - [ ] 개인정보 처리방침
  - [ ] IARC 콘텐츠 등급

- [ ] **Android 배포**
  - [ ] 서명 키 생성
  - [ ] AAB 빌드
  - [ ] Google Play Console 등록
  - [ ] 내부 테스트 → 공개 테스트 → 프로덕션

- [ ] **iOS 배포**
  - [ ] Apple Developer 계정
  - [ ] 인증서 + Provisioning Profile
  - [ ] App Store Connect 등록
  - [ ] TestFlight → App Store 제출

- [ ] **최종 테스트**
  - [ ] 전체 Integration 테스트 (~60)
  - [ ] 실기기 테스트 (Android + iOS)
  - [ ] 성능 프로파일링 (DevTools)
  - [ ] 메모리 누수 검사

---

## 부록 A: 웹앱 모듈 → Flutter 모듈 전체 매핑

| 웹앱 모듈 | 경로 | Flutter 모듈 | 경로 |
|----------|------|-------------|------|
| app.js | src/js/app.js | app.dart + GoRouter | lib/app.dart |
| board.js | src/js/game/board.js | Board 모델 + GameNotifier | lib/core/models/board.dart + lib/features/game/providers/game_notifier.dart |
| input.js | src/js/game/input.js | InputProvider | lib/features/game/providers/input_provider.dart |
| notes.js | src/js/game/notes.js | Notes 모델 | lib/core/models/notes.dart |
| history.js | src/js/game/history.js | HistoryEntry 모델 | lib/core/models/history_entry.dart |
| timer.js | src/js/game/timer.js | TimerService | lib/core/services/timer_service.dart |
| hints.js | src/js/game/hints.js | HintService | lib/core/services/hint_service.dart |
| solver.js | src/js/core/solver.js | SudokuSolver | lib/core/engine/solver.dart |
| generator.js | src/js/core/generator.js | PuzzleGenerator | lib/core/engine/generator.dart |
| validator.js | src/js/core/validator.js | SudokuValidator | lib/core/engine/validator.dart |
| scorer.js | src/js/core/scorer.js | Scorer | lib/core/engine/scorer.dart |
| board-config.js | src/js/core/board-config.js | BoardConfig | lib/core/engine/board_config.dart |
| variant-rules.js | src/js/core/variant-rules.js | VariantRegistry | lib/core/engine/variant_rules.dart |
| puzzle-worker.js | src/js/core/puzzle-worker.js | PuzzleIsolate | lib/core/engine/puzzle_isolate.dart |
| grid.js | src/js/ui/grid.js | SudokuGrid + SudokuPainter | lib/features/game/widgets/sudoku_grid.dart |
| numberpad.js | src/js/ui/numberpad.js | NumberpadWidget | lib/features/game/widgets/numberpad.dart |
| highlight.js | src/js/ui/highlight.js | HighlightProvider | lib/features/game/providers/highlight_provider.dart |
| toolbar.js | src/js/ui/toolbar.js | ToolbarWidget | lib/features/game/widgets/toolbar.dart |
| animations.js | src/js/ui/animations.js | AnimationControllers 내장 | 각 위젯 내 |
| confetti.js | src/js/ui/confetti.js | confetti 패키지 | lib/features/complete/ |
| time-chart.js | src/js/ui/time-chart.js | TimeChartWidget | lib/features/stats/widgets/time_chart.dart |
| main.js | src/js/screens/main.js | MainMenuScreen | lib/features/main_menu/ |
| daily.js | src/js/screens/daily.js | DailyScreen | lib/features/daily/ |
| game.js | src/js/screens/game.js | GameScreen | lib/features/game/ |
| complete.js | src/js/screens/complete.js | CompleteScreen | lib/features/complete/ |
| mode-select.js | src/js/screens/mode-select.js | ModeSelectScreen | lib/features/mode_select/ |
| profile.js | src/js/screens/profile.js | ProfileScreen | lib/features/profile/ |
| stats.js | src/js/screens/stats.js | StatsScreen | lib/features/stats/ |
| awards.js | src/js/screens/awards.js | AwardsScreen | lib/features/awards/ |
| settings.js | src/js/screens/settings.js | SettingsScreen | lib/features/settings/ |
| history.js | src/js/screens/history.js | HistoryScreen | lib/features/history/ |
| tutorial.js | src/js/screens/tutorial.js | TutorialScreen | lib/features/tutorial/ |
| ranking.js | src/js/screens/ranking.js | RankingScreen | lib/features/stats/ 내 |
| print.js | src/js/screens/print.js | PrintScreen | lib/features/print/ |
| storage.js | src/js/utils/storage.js | StorageService | lib/core/storage/storage_service.dart |
| i18n.js | src/js/utils/i18n.js | flutter_localizations + ARB | lib/l10n/ |
| xp.js | src/js/utils/xp.js | XpService | lib/core/services/xp_service.dart |
| achievements.js | src/js/utils/achievements.js | AchievementService | lib/core/services/achievement_service.dart |
| titles.js | src/js/utils/titles.js | TitleService | lib/core/services/title_service.dart |
| sound.js | src/js/utils/sound.js | SoundService | lib/core/services/sound_service.dart |
| constants.js | src/js/utils/constants.js | GameConstants | lib/core/constants/game_constants.dart |
| daily-seed.js | src/js/utils/daily-seed.js | DailySeedService | lib/core/services/daily_seed_service.dart |
| weekly-seed.js | src/js/utils/weekly-seed.js | WeeklySeedService | lib/core/services/weekly_seed_service.dart |
| puzzle-share.js | src/js/utils/puzzle-share.js | PuzzleShareService | lib/core/services/puzzle_share_service.dart |
| share.js | src/js/utils/share.js | share_plus 패키지 | 직접 호출 |
| export.js | src/js/utils/export.js | ExportService | lib/core/services/export_service.dart |
| ads.js | src/js/utils/ads.js | AdService | lib/core/providers/ad_provider.dart |
| sw.js | src/sw.js | 해당 없음 | 네이티브 앱은 SW 불필요 |
| main.css | src/css/main.css | AppTheme | lib/core/theme/app_theme.dart |
| grid.css | src/css/grid.css | SudokuPainter/GridWidget 내 | 위젯 스타일 |
| themes.css | src/css/themes.css | ThemeConstants | lib/core/theme/theme_constants.dart |
| animations.css | src/css/animations.css | AnimationController | 각 위젯 내 |
| print.css | src/css/print.css | PrintScreen 내 | PDF 렌더링 |
| ads.css | src/css/ads.css | AdBannerWidget 내 | 위젯 스타일 |
| screens.css | src/css/screens.css | 각 Screen 위젯 | 분산 |

---

## 부록 B: 킬러 변형 케이지 생성 알고리즘

**웹앱**: `puzzle-worker.js` 내 BFS 기반 케이지 생성 (인라인)

**Flutter 포팅 주의사항**:

```dart
/// 킬러 스도쿠 케이지 생성
/// 1. 완성된 보드에서 인접 셀 2~4개를 BFS로 그룹화
/// 2. 각 그룹의 합계를 계산하여 Cage 생성
/// 3. 모든 셀이 정확히 하나의 케이지에 속하도록 보장
List<Cage> generateKillerCages(List<List<int>> solution, int boardSize) {
  final visited = List.generate(boardSize, (_) => List.filled(boardSize, false));
  final cages = <Cage>[];
  final positions = <CellPosition>[];

  // 모든 위치를 셔플
  for (int r = 0; r < boardSize; r++) {
    for (int c = 0; c < boardSize; c++) {
      positions.add(CellPosition(r, c));
    }
  }
  positions.shuffle();

  for (final start in positions) {
    if (visited[start.row][start.col]) continue;

    // BFS로 인접 셀 2~4개 그룹화
    final cageSize = 2 + Random().nextInt(3); // 2, 3, or 4
    final cells = <CellPosition>[start];
    visited[start.row][start.col] = true;
    final queue = Queue<CellPosition>()..add(start);

    while (cells.length < cageSize && queue.isNotEmpty) {
      final current = queue.removeFirst();
      for (final dir in [[-1,0],[1,0],[0,-1],[0,1]]) {
        final nr = current.row + dir[0];
        final nc = current.col + dir[1];
        if (nr >= 0 && nr < boardSize && nc >= 0 && nc < boardSize
            && !visited[nr][nc] && cells.length < cageSize) {
          visited[nr][nc] = true;
          cells.add(CellPosition(nr, nc));
          queue.add(CellPosition(nr, nc));
        }
      }
    }

    final sum = cells.fold<int>(0, (s, c) => s + solution[c.row][c.col]);
    cages.add(Cage(cells: cells, sum: sum));
  }

  return cages;
}
```

---

**문서 끝**
