# 스도쿠 리그(Sudoku League) Flutter 앱 — 종합 구현 계획

**작성일**: 2026-03-05
**버전**: 1.0
**참고 문서**:
- `docs/feature-review-20260305.md` — 최종 기능 목록 (4 Phase, 65개 기능)
- `docs/design-flutter-app-20260305.md` — Flutter 상세 설계 (16섹션)
- `docs/research-flutter-implementation-20260305.md` — 구현 사례 조사

---

## 목차

1. [프로젝트 개요](#1-프로젝트-개요)
2. [아키텍처 개요](#2-아키텍처-개요)
3. [Phase 1: MVP (핵심 게임) 구현 계획](#3-phase-1-mvp-핵심-게임-구현-계획)
4. [Phase 2: 기능 강화 구현 계획](#4-phase-2-기능-강화-구현-계획)
5. [Phase 3: 소셜/수익화 구현 계획](#5-phase-3-소셜수익화-구현-계획)
6. [Phase 4: 고급 기능 구현 계획](#6-phase-4-고급-기능-구현-계획)
7. [기술 인프라 계획](#7-기술-인프라-계획)
8. [품질 관리 전략](#8-품질-관리-전략)
9. [위험 관리](#9-위험-관리)
10. [전체 일정 로드맵](#10-전체-일정-로드맵)

---

## 1. 프로젝트 개요

### 1.1 목표

현재 바닐라 JavaScript + CSS로 구현된 스도쿠 리그 웹앱(PWA, ~10,000줄 JS)을 Flutter 기반 크로스플랫폼 네이티브 앱으로 전환한다. 웹앱의 62개 기능을 100% 이식하면서, 네이티브 앱 전용 기능 3개(햅틱 피드백, 다크 모드 자동 전환, 화면 잠금 방지)와 수익화 기능(AdMob, 보상형 광고)을 추가하여 총 65개 기능을 4단계에 걸쳐 구현한다.

### 1.2 범위

| 구분 | 범위 |
|------|------|
| **플랫폼** | Android (API 21+), iOS (14.0+) |
| **총 기능** | 65개 (Phase 1: 41, Phase 2: 7, Phase 3: 9, Phase 4: 8) |
| **예상 코드** | Dart ~29,000줄 + 테스트 ~16,500줄 |
| **지원 보드** | 5종 (4x4, 6x6, 9x9, 12x12, 16x16) |
| **지원 변형** | Phase 1: 7종, Phase 4: +4종 = 총 11종 |
| **다국어** | 한국어(기본), 영어 |
| **테마** | 6종 (default, ocean, forest, sunset, lavender, rose) + 다크 모드 |

### 1.3 기술 스택 요약

| 영역 | 기술 | 버전 |
|------|------|------|
| **프레임워크** | Flutter | 3.27.x |
| **언어** | Dart | 3.6.x |
| **상태관리** | Riverpod 3.0 (flutter_riverpod + riverpod_annotation) | ^3.0.0 |
| **라우팅** | GoRouter (StatefulShellRoute) | ^14.0.0 |
| **로컬 저장소** | Hive CE + SharedPreferences | ^2.6.0 / ^2.3.0 |
| **백그라운드 처리** | Dart Isolate (Isolate.run / Isolate.spawn) | Dart SDK |
| **광고** | google_mobile_ads (AdMob) | ^5.2.0 |
| **사운드** | just_audio | ^0.9.40 |
| **PDF/인쇄** | pdf + printing | 최신 |
| **테스트** | flutter_test + integration_test + mockito/mocktail | Flutter SDK |
| **CI/CD** | GitHub Actions | — |

### 1.4 Phase별 목표와 마일스톤

| Phase | 목표 | 기능 수 | 핵심 마일스톤 |
|-------|------|---------|-------------|
| **Phase 1: MVP** | 스토어 출시 가능한 완전한 스도쿠 게임 | 41 | 게임 엔진 완성, 전체 화면 구현, 스토어 제출 |
| **Phase 2: 기능 강화** | 경쟁 앱 대비 우위 확보, 리텐션 향상 | 7 | AI 힌트, 미션 시스템, 접근성 강화 |
| **Phase 3: 소셜/수익화** | 서버 인프라 도입, 소셜 기능, 안정적 수익 | 9 | Firebase 통합, 리더보드, 구독 모델 |
| **Phase 4: 고급 기능** | "스도쿠 리그" 핵심 아이덴티티 완성 | 8 | 실시간 대전, 변형 확장, 토너먼트 |

---

## 2. 아키텍처 개요

### 2.1 Clean Architecture + Feature-First 구조

프로젝트는 **Clean Architecture** 레이어 분리와 **Feature-First** 화면 모듈화를 결합한 하이브리드 구조를 채택한다. 도메인 로직은 `core/`에 집중하고, 각 화면은 `features/`에서 독립적으로 개발한다.

### 2.2 레이어별 역할

| 레이어 | 디렉토리 | 역할 | 웹앱 대응 |
|--------|---------|------|----------|
| **Domain** | `core/models/` | 순수 Dart 데이터 클래스 (불변 객체) | Board.getState(), 각 모듈의 데이터 구조 |
| **Domain** | `core/engine/` | 퍼즐 생성/풀이/검증 순수 함수 (외부 의존 없음) | core/*.js |
| **Domain** | `core/services/` | 비즈니스 로직 (힌트, XP, 업적, 사운드 등) | game/hints.js, utils/xp.js 등 |
| **Data** | `core/storage/` | 데이터 영속화 (Hive CE, SharedPreferences) | utils/storage.js |
| **Data** | `core/providers/` | Riverpod 글로벌 상태 (게임, 설정, 통계 등) | app.js 글로벌 객체 |
| **Presentation** | `features/*/` | 화면별 UI + 로컬 상태 | screens/*.js + ui/*.js |
| **Presentation** | `shared/` | 공용 위젯 (모달, 배너, 네비게이션) | 공통 DOM 요소 |
| **Infra** | `core/theme/` | ThemeData + ThemeExtension (6 테마 x 2 모드) | css/themes.css |
| **Infra** | `l10n/` | ARB 기반 다국어 리소스 (~200키) | utils/i18n.js |

### 2.3 핵심 의존성 다이어그램

```
┌─────────────────────────────────────────────────────────────┐
│                    Presentation Layer                        │
│  ┌───────────┐ ┌───────────┐ ┌───────────┐ ┌────────────┐  │
│  │ features/  │ │ features/  │ │ features/  │ │  shared/   │  │
│  │ main_menu/ │ │   game/   │ │ complete/  │ │  widgets/  │  │
│  └─────┬─────┘ └─────┬─────┘ └─────┬─────┘ └──────┬─────┘  │
│        │              │              │              │         │
│        └──────────────┴──────────────┴──────────────┘         │
│                              │                                │
│                  ┌───────────┴───────────┐                    │
│                  │  core/providers/      │  Riverpod          │
│                  │  (GameNotifier,       │  State             │
│                  │   SettingsNotifier,   │  Management        │
│                  │   ThemeProvider...)    │                    │
│                  └───────────┬───────────┘                    │
└──────────────────────────────┼────────────────────────────────┘
                               │
┌──────────────────────────────┼────────────────────────────────┐
│                    Domain Layer                                │
│  ┌──────────────┐  ┌────────┴─────────┐  ┌──────────────┐    │
│  │ core/models/  │  │  core/services/  │  │ core/engine/  │   │
│  │              │  │                  │  │              │    │
│  │ Board        │  │ HintService      │  │ Solver       │    │
│  │ Cell         │  │ XPService        │  │ Generator    │    │
│  │ Puzzle       │  │ AchievementSvc   │  │ Validator    │    │
│  │ GameState    │  │ SoundService     │  │ Scorer       │    │
│  │ Settings     │  │ TimerService     │  │ VariantRules │    │
│  │ GameRecord   │  │ DailySeedSvc     │  │ PuzzleIsolate│    │
│  └──────────────┘  └──────────────────┘  └──────────────┘    │
└──────────────────────────────┼────────────────────────────────┘
                               │
┌──────────────────────────────┼────────────────────────────────┐
│                     Data Layer                                 │
│  ┌──────────────────┐  ┌────┴────────────┐                    │
│  │ core/storage/     │  │ SharedPreferences│                   │
│  │                  │  │ (설정 key-value) │                   │
│  │ StorageService   │  └─────────────────┘                    │
│  │ HiveBoxes        │                                         │
│  │ TypeAdapters     │  ┌─────────────────┐                    │
│  │  ├ Board         │  │ Firebase (P3)   │  Phase 3 추가      │
│  │  ├ GameRecord    │  │ Auth, Firestore │                    │
│  │  ├ Stats         │  │ Functions       │                    │
│  │  └ UserXP        │  └─────────────────┘                    │
│  └──────────────────┘                                         │
└───────────────────────────────────────────────────────────────┘
```

### 2.4 데이터 흐름

```
사용자 탭 → GestureDetector → Provider.method() → state 변경
  → ref.watch() → 위젯 리빌드 → CustomPainter 리페인트
  → ref.listen() → 사이드 이펙트 (사운드, 햅틱, 저장)
```

### 2.5 주요 설계 원칙

1. **오프라인 퍼스트**: 모든 데이터는 Hive/SharedPreferences에 로컬 저장. Phase 3까지 네트워크 불필요.
2. **이벤트 기반**: 게임 루프 없이 사용자 이벤트 → 상태 변경 → UI 반응형 업데이트.
3. **불변 상태**: Riverpod Notifier의 state는 항상 `copyWith()`로 새 인스턴스 생성.
4. **변형 레지스트리**: 웹앱의 `registerVariant()` 패턴을 Dart abstract class로 1:1 이식.
5. **크기별 렌더링 분기**: 4~9x9는 Widget 기반, 12~16x16은 CustomPainter 기반.

---

## 3. Phase 1: MVP (핵심 게임) 구현 계획

### 3.1 목표

> 스토어 출시 가능한 완전한 스도쿠 게임. 웹앱의 핵심 기능 1:1 이식 + 네이티브 필수 기능.

### 3.2 기능 목록 (41개)

#### 3.2.1 웹앱 기존 기능 1:1 이식 (33개)

| # | 기능 | 복잡도 | 웹앱 소스 |
|---|------|--------|----------|
| P1-01 | 퍼즐 생성/풀이/검증 엔진 | L | core/*.js |
| P1-02 | Board 상태 관리 (Riverpod Notifier) | L | game/board.js |
| P1-03 | 7종 변형 규칙 + 레지스트리 | M | core/variant-rules.js |
| P1-04 | 5종 보드 크기 (4x4~16x16) | M | core/board-config.js |
| P1-05 | 5단계 난이도 | S | core/generator.js |
| P1-06 | 수도쿠 그리드 렌더링 (Widget + CustomPainter) | L | ui/grid.js |
| P1-07 | 숫자 패드 | S | ui/numberpad.js |
| P1-08 | 강조 시스템 (선택/관련/같은숫자/충돌) | M | ui/highlight.js |
| P1-09 | 도구 모음 (되돌리기/지우기/메모/마킹/힌트/자동메모) | M | ui/toolbar.js |
| P1-10 | 연필자국 (메모) | S | game/notes.js |
| P1-11 | 실행취소 | S | game/history.js |
| P1-12 | 힌트 엔진 (8전략) | M | game/hints.js |
| P1-13 | 타이머 + 점수 계산 | S | game/timer.js + core/scorer.js |
| P1-14 | 게임 모드 (classic + timeAttack) | S | 기존 모드 |
| P1-15 | 셀 마킹 6색 | S | 기존 기능 |
| P1-16 | 13개 화면 전체 | L | screens/*.js |
| P1-17 | 난이도 모달 | S | app.js |
| P1-18 | 일일 도전 (시드 기반) | M | utils/daily-seed.js |
| P1-19 | 주간 챌린지 | M | utils/weekly-seed.js |
| P1-20 | XP/레벨 시스템 | M | utils/xp.js |
| P1-21 | 업적 (20+개) + 칭호 (12개) | M | utils/achievements.js + titles.js |
| P1-22 | 통계 (난이도별 10지표) | M | 기존 통계 |
| P1-23 | 게임 기록 (최대 200개) + 리플레이 | M | utils/storage.js |
| P1-24 | 로컬 저장소 (Hive CE + SharedPreferences) | M | utils/storage.js |
| P1-25 | 다국어 (한국어/영어, ARB) | M | utils/i18n.js |
| P1-26 | 6개 테마 + 다크 모드 | M | css/themes.css |
| P1-27 | 퍼즐 공유 (URL + 이모지) | S | utils/puzzle-share.js + share.js |
| P1-28 | 퍼즐 가져오기 | S | 기존 기능 |
| P1-29 | 인쇄/PDF (5레이아웃, 변형 시각화) | M | screens/print.js + utils/export.js |
| P1-30 | 애니메이션 (셀 바운스/웨이브/흔들림/축포) | M | ui/animations.js + confetti.js |
| P1-31 | 사운드 (에셋 6종) | S | utils/sound.js |
| P1-32 | Dart Isolate (대형 보드 생성) | M | core/puzzle-worker.js |
| P1-33 | GoRouter 라우팅 + ShellRoute 탭 | M | app.js |

#### 3.2.2 Phase 1 네이티브 필수 기능 (8개)

| # | 기능 | 복잡도 | 근거 |
|---|------|--------|------|
| P1-34 | AdMob 배너 광고 | S | 기존 AdSense → AdMob 전환, 기본 수익 |
| P1-35 | 보상형 광고 | S | 리텐션 3.5배, 즉각 수익 |
| P1-36 | 햅틱 피드백 | S | Flutter HapticFeedback 네이티브, 사용자 만족도 40%+ |
| P1-37 | 다크 모드 자동 전환 | S | ThemeMode.system, 필수 기대 기능 |
| P1-38 | 연속 출석 보상 | S | 기존 streak 확장 |
| P1-39 | 요일별 변형 로테이션 | S | 코드 최소, 변형 노출 |
| P1-40 | 태블릿 최적화 레이아웃 | M | LayoutBuilder 반응형 필수 |
| P1-41 | 화면 잠금 방지 (wakelock_plus) | S | 게임 중 화면 꺼짐 방지 |

### 3.3 구현 순서 (13주, 4단계)

#### 단계 A: 프로젝트 셋업 + 게임 엔진 (1~3주)

**목표**: 프로젝트 기반 구축 및 핵심 게임 로직 포팅

**1주차 — 프로젝트 기반 구축**

| 작업 | 산출물 | 의존성 |
|------|--------|--------|
| Flutter 프로젝트 생성 | `pubspec.yaml` 완성 | 없음 |
| Feature-First 디렉토리 구조 생성 | `lib/` 전체 폴더 트리 | 없음 |
| Riverpod ProviderScope 초기화 | `main.dart`, `app.dart` | 없음 |
| Hive CE 초기화 + TypeAdapter 등록 | `core/storage/` | 없음 |
| SharedPreferences 설정 래퍼 | `PrefsKeys`, `SettingsNotifier` | 없음 |
| ThemeData + ThemeExtension 정의 | `core/theme/` (6테마 x 2모드) | 없음 |
| ARB 파일 기본 구조 | `l10n/app_ko.arb`, `l10n/app_en.arb` | 없음 |
| GoRouter 라우트 테이블 | `app.dart` (13개 라우트) | 없음 |
| CI/CD GitHub Actions 워크플로우 | `.github/workflows/flutter_ci.yml` | 없음 |

**2주차 — 게임 엔진 포팅**

| 작업 | 산출물 | 의존성 |
|------|--------|--------|
| 도메인 모델 정의 | Board, Cell, Puzzle, GameState, Settings 등 14개 모델 | 1주차 완료 |
| Hive TypeAdapter 구현 | Board, Cage, BlockSize, HistoryEntry, GameRecord, Stats, UserXP 7개 | 모델 정의 |
| `board_config.dart` 포팅 | 5개 보드 크기 → 블록 크기 매핑 | 없음 |
| `solver.dart` 포팅 | 백트래킹 + MRV 휴리스틱 | board_config |
| `generator.dart` 포팅 | 퍼즐 생성 3단계 (완전해 → 셀 제거 → 유일해 검증) | solver |
| `validator.dart` 포팅 | 이동 검증, 충돌 감지, 보드 완료 확인 | board_config |
| `scorer.dart` 포팅 | 셀 점수 + 완료 보너스 + 타임어택 보너스 | 없음 |
| Unit Test: Solver (~15개) | 풀이 정확성, 유일해 검증 | solver |
| Unit Test: Generator (~10개) | 크기별/난이도별 생성 | generator |
| Unit Test: Validator (~15개) | 충돌 감지, 정답 확인 | validator |

**3주차 — 변형 시스템 + Isolate**

| 작업 | 산출물 | 의존성 |
|------|--------|--------|
| `variant_rules.dart` (VariantRule abstract, VariantRegistry) | 레지스트리 기본 구조 | 없음 |
| `standard_variant.dart` | 기본 변형 구현 | variant_rules |
| `diagonal_variant.dart` | 대각선 제약 + 배경 음영 | variant_rules |
| `anti_knight_variant.dart` | 나이트 이동 제약 | variant_rules |
| `anti_king_variant.dart` | 킹 이동 제약 | variant_rules |
| `even_odd_variant.dart` | 짝홀 맵 생성/검증 + 마커 렌더링 정보 | variant_rules |
| `windoku_variant.dart` | 4개 윈도우 영역 제약 + 배경 | variant_rules |
| `killer_variant.dart` | BFS 케이지 생성, 합계 검증, 점선 경계 렌더링 정보 | variant_rules |
| `puzzle_isolate.dart` | Isolate.run (단순) + Isolate.spawn (진행률) | generator |
| `registerAllVariants()` | main.dart에서 7종 등록 | 모든 variant |
| Unit Test: Variant Rules (~40개) | 변형별 제약 셀 반환, 렌더링 정보 | 7개 variant |
| Unit Test: Scorer (~10개) | 점수 계산 정확성 | scorer |

#### 단계 B: 핵심 UI + 게임 화면 (4~7주)

**목표**: 게임 플레이가 가능한 화면 구현

**4주차 — 핵심 Provider + 그리드 렌더링**

| 작업 | 산출물 | 의존성 |
|------|--------|--------|
| `GameNotifier` (Riverpod) | 게임 전체 상태 관리 (newGame, inputNumber, selectCell, undo, erase, hint, autoNotes, pause/resume, saveGame) | 엔진 전체 |
| `SettingsNotifier` | 설정 로드/저장/변경 (SharedPreferences) | 없음 |
| `ThemeProvider` | 테마 선택 + 다크 모드 전환 | ThemeData 정의 |
| `LocaleProvider` | 런타임 로케일 전환 | ARB 파일 |
| `SudokuWidgetGrid` | Widget 기반 그리드 (4~9x9) — GestureDetector + GridView | GameNotifier |
| `SudokuCanvasGrid` + `SudokuPainter` | CustomPainter 기반 그리드 (12~16x16) — 레이어 분리 (정적 격자선 / 동적 숫자+강조) | GameNotifier |
| 터치 이벤트 → 셀 선택 | GestureDetector onTapDown → Provider.selectCell() | 그리드 |

**5주차 — Numberpad + Toolbar + GameScreen**

| 작업 | 산출물 | 의존성 |
|------|--------|--------|
| `NumberpadWidget` | 1~N 버튼, 사용 완료 숫자 페이드아웃 | GameNotifier |
| `ToolbarWidget` | 되돌리기, 지우기, 메모, 마킹, 힌트, 자동메모 6버튼 | GameNotifier |
| `GameHeader` | 타이머, 점수, 실수, 난이도 표시 | GameNotifier |
| `PauseOverlay` | 일시정지 오버레이 (보드 가림) | GameNotifier |
| `GameScreen` 통합 | Grid + Numberpad + Toolbar + Header 조합 | 모든 위젯 |
| 강조 시스템 구현 | 선택셀, 관련셀, 같은숫자, 충돌 하이라이트 | GameNotifier |
| 변형별 시각 요소 | 대각선 배경, 윈도쿠 영역, 짝홀 마커, 킬러 케이지 점선+합계 | variant_rules + Painter |
| 셀 마킹 6색 팔레트 | 마킹 모드 토글, 색상 선택, 배경 적용 | GameNotifier |

**6주차 — MainMenu + ModeSelect + DifficultyModal**

| 작업 | 산출물 | 의존성 |
|------|--------|--------|
| `MainMenuScreen` | 레벨 뱃지, 새 게임, 계속하기, 일일도전, 주간챌린지 카드 | XP/Level Provider |
| `ModeSelectScreen` | 게임 모드(classic/timeAttack), 보드 크기(5종), 변형(7종), 9x9 전용 제약 | ModeSelectNotifier |
| `DifficultyModal` | 5단계 난이도 선택 바텀시트 | 없음 |
| `CompleteScreen` | 점수, 시간, 등수, XP 획득, 업적 알림, 공유/새게임 버튼 | GameResult 모델 |
| StatefulShellRoute 하단 네비게이션 | main/daily/profile 3탭 | GoRouter |
| 화면 전환 애니메이션 | CustomTransitionPage (SlideTransition) | GoRouter |

**7주차 — 나머지 화면 (8개)**

| 작업 | 산출물 | 의존성 |
|------|--------|--------|
| `DailyScreen` | 오늘의 도전, 연속 달성(streak), 캘린더 뷰 | DailySeedService |
| `ProfileScreen` | 레벨+XP 진행률, 칭호 선택, 통계 요약 | XP/Title Provider |
| `StatsScreen` | 난이도별 탭(5개), 시간 분포 차트 | Stats Provider |
| `AwardsScreen` | 업적 그리드(4카테고리), 칭호 목록 | Achievement Provider |
| `SettingsScreen` | 게임/UI/언어 설정 (~15개 토글) | SettingsNotifier |
| `TutorialScreen` | 4x4 인터랙티브 학습, 단계별 힌트 | Tutorial Provider |
| `HistoryScreen` | 게임 기록 목록(max 200), 리플레이 | History Provider |
| `PrintScreen` | 5가지 레이아웃, 모범답안 토글, PDF 생성 | pdf + printing 패키지 |

#### 단계 C: 서비스 + 네이티브 기능 (8~10주)

**목표**: 비즈니스 로직 서비스와 네이티브 기능 통합

**8주차 — 핵심 서비스**

| 작업 | 산출물 | 의존성 |
|------|--------|--------|
| `HintService` | 8가지 힌트 전략 (lastInRow/Col/Block, hiddenSingle, nakedSingle, nakedPair, pointingPair, direct) | Solver, Validator |
| `TimerService` | 경과 시간, 일시정지/재개, ref.onDispose 정리 | 없음 |
| `XPService` | calculateGameXP (base + multipliers), addXP, getLevelFromXP (이차 성장) | 없음 |
| `AchievementService` | 20+개 업적 조건 평가, 잠금해제 이벤트 | 없음 |
| `TitleService` | 12개 칭호 (8레벨+4업적), 활성 칭호 관리 | XPService |
| `DailySeedService` | 날짜 → 시드 결정론적 생성 | 없음 |
| `WeeklySeedService` | 주간 변형/난이도 로테이션 | 없음 |
| Unit Test: Hint, XP, Achievement, Title (~55개) | 전략 검증, 레벨 계산, 업적 조건 | 서비스 전체 |

**9주차 — 저장/공유/사운드**

| 작업 | 산출물 | 의존성 |
|------|--------|--------|
| `StorageService` | 게임 저장/로드, 통계 누적, 기록 추가(max 200), 마이그레이션 | Hive TypeAdapters |
| 자동저장 (30초 주기) | Timer.periodic + StorageService.saveGame | GameNotifier |
| `PuzzleShareService` | Base64 인코딩/디코딩, URL 생성 | 없음 |
| 결과 공유 | Wordle 스타일 이모지 그리드, share_plus | share_plus 패키지 |
| 퍼즐 가져오기 | 딥링크 처리 (GoRouter query parameter) | GoRouter |
| `SoundService` | just_audio 6종 효과음, 볼륨/활성화 설정 연동 | just_audio 패키지 |
| `ExportService` | Canvas(PNG)/SVG 내보내기, 변형별 렌더링 | 없음 |
| Unit Test: Storage, Share (~20개) | 직렬화, 인코딩/디코딩 | 서비스 전체 |

**10주차 — 네이티브 기능 + 광고**

| 작업 | 산출물 | 의존성 |
|------|--------|--------|
| AdMob 초기화 | google_mobile_ads, AndroidManifest/Info.plist 설정 | 없음 |
| 배너 광고 (메인, 프로필 하단) | AdBannerWidget | AdMob |
| 전면 광고 (게임 완료 시) | InterstitialAdManager | AdMob |
| 보상형 광고 (힌트 추가) | RewardedAdManager, 힌트 0개일 때 표시 | AdMob |
| GDPR/CCPA 동의 관리 | UMP SDK ConsentInformation | AdMob |
| 햅틱 피드백 | HapticFeedback (입력/정답/오답/완료 4이벤트) | 없음 |
| 다크 모드 자동 전환 | ThemeMode.system + 설정에 auto/light/dark 3모드 | ThemeProvider |
| 화면 잠금 방지 | wakelock_plus (게임 화면에서만 활성) | 없음 |
| 연속 출석 보상 | 기존 streak 확장, 보상 체계 강화, UI 팝업 | StorageService |
| 요일별 변형 로테이션 | 요일 → variant 매핑 상수, 일일 도전 연동 | DailySeedService |

#### 단계 D: 태블릿/애니메이션/테스트/스토어 (11~13주)

**목표**: 품질 완성 및 스토어 제출

**11주차 — 태블릿 + 애니메이션 + 다국어 완성**

| 작업 | 산출물 | 의존성 |
|------|--------|--------|
| 태블릿 최적화 레이아웃 | LayoutBuilder 분기, 사이드 패널 레이아웃, 가로 모드 | 없음 |
| 셀 입력 바운스 | ScaleTransition (0.8 → 1.0, 200ms) | 없음 |
| 셀 웨이브 (완료) | Staggered Animation 순차 딜레이 | 없음 |
| 셀 흔들림 (오류) | ShakeAnimation 커스텀 | 없음 |
| 점수 팝업 | SlideTransition + FadeTransition | 없음 |
| 축포 (완료) | confetti 패키지 | 없음 |
| 화면 전환 | GoRouter CustomTransitionPage | 없음 |
| ARB 전체 키 완성 | ~200키 한국어/영어 | 없음 |
| 런타임 로케일 전환 확인 | 설정에서 즉시 전환 | LocaleProvider |

**12주차 — Widget Test + Integration Test**

| 작업 | 산출물 | 의존성 |
|------|--------|--------|
| Widget Test: SudokuGrid (~15개) | 렌더링, 터치, 크기별 | 없음 |
| Widget Test: Numberpad (~10개) | 버튼, 완료 숫자 | 없음 |
| Widget Test: Toolbar (~10개) | 기능 버튼 동작 | 없음 |
| Widget Test: 화면별 (~55개) | MainMenu, ModeSelect, Complete, Settings, Stats 등 | 없음 |
| Integration Test: 새 게임 흐름 (~10개) | 시작 → 플레이 → 완료 | 전체 |
| Integration Test: 일일도전 (~5개) | 시드 기반 퍼즐 동일성 | 전체 |
| Integration Test: 변형별 (~10개) | 7종 변형 게임 플레이 | 전체 |
| Integration Test: 기타 (~15개) | 저장/복원, 설정, 보드 크기 등 | 전체 |

**13주차 — 스토어 준비 + 제출**

| 작업 | 산출물 | 의존성 |
|------|--------|--------|
| 앱 아이콘 | flutter_launcher_icons (1024x1024 마스터) | 없음 |
| 스플래시 화면 | flutter_native_splash | 없음 |
| 스토어 스크린샷 | Android 3해상도 + iOS 3해상도 | 전체 완성 |
| 스토어 설명문 (한국어/영어) | Play Store + App Store 메타데이터 | 없음 |
| 개인정보 처리방침 | privacy.html 업데이트 | 없음 |
| Android 서명 키 생성 + AAB 빌드 | 릴리즈 APK/AAB | 없음 |
| Google Play Console 등록 + 내부 테스트 | 내부 테스트 트랙 배포 | 서명 키 |
| Apple Developer + App Store Connect | TestFlight 배포 | 인증서 |
| 실기기 테스트 (Android + iOS) | 버그 리포트 | 배포 |
| 성능 프로파일링 (Flutter DevTools) | 프로파일링 리포트 | 배포 |
| 프로덕션 배포 | 스토어 출시 | 테스트 통과 |

### 3.4 주요 모듈별 구현 전략

#### 3.4.1 게임 엔진 포팅 전략

웹앱의 `core/*.js` 파일을 Dart 순수 함수로 1:1 이식한다. JavaScript의 동적 타입을 Dart의 정적 타입으로 변환하면서, 핵심 알고리즘(백트래킹, MRV)은 동일하게 유지한다.

- **Solver**: `core/solver.js` → `core/engine/solver.dart` — 백트래킹 + MRV 휴리스틱, Set<int> 후보 관리
- **Generator**: `core/generator.js` → `core/engine/generator.dart` — 3단계 (완전해 생성 → 셀 제거 → 유일해 검증), 난이도별 빈 셀 수 범위 상수
- **Validator**: `core/validator.js` → `core/engine/validator.dart` — 행/열/블록/변형 충돌 감지, `getExtraCells()` 호출
- **Scorer**: `core/scorer.js` → `core/engine/scorer.dart` — 셀 점수 + 완료 보너스 + 타임어택 보너스, 난이도/시간/메모/실수 가중치

핵심 제약: **Isolate 내에서는 변형 규칙 인라인 필요** (웹앱의 puzzle-worker.js와 동일한 제약). Generator가 Isolate에서 실행될 때 VariantRegistry에 접근할 수 없으므로, 필요한 변형 로직을 파라미터로 전달하거나 Isolate 내부에서 재등록해야 한다.

#### 3.4.2 변형 시스템 구현 전략

웹앱의 `registerVariant()` 패턴을 Dart `abstract class VariantRule`로 이식한다. 각 변형은 독립 파일로 구현하여 레지스트리에 등록한다.

```
abstract class VariantRule
  ├─ key, label, description, supportedSizes, hasExtraData
  ├─ getExtraCells(row, col, boardSize, extraData?) → List<CellPosition>
  └─ getPaintInfo(row, col, boardSize) → VariantPaintInfo?
```

7종 변형: standard, diagonal, anti-knight, anti-king, even-odd, windoku, killer
- 9x9 전용 UI 제약: `isVariantAvailable(variant, boardSize)` 메서드로 mode-select에서 비활성화

#### 3.4.3 UI 구현 전략 (Grid, Numberpad, Toolbar)

**Grid**: 보드 크기에 따라 렌더링 방식을 분기한다.
- 4~9x9: Widget 기반 (`GridView.builder` + 개별 Cell 위젯) — 터치 이벤트 자연스러움, 애니메이션 적용 용이
- 12~16x16: CustomPainter 기반 — 144~256 셀의 위젯 오버헤드 회피, `RepaintBoundary`로 레이어 분리 (정적 격자선 / 동적 숫자+강조)

**Numberpad**: `Wrap` 위젯으로 1~N 버튼 배치, 사용 완료 숫자는 opacity 0.3으로 페이드아웃

**Toolbar**: `Row` 위젯 6버튼, isActive 상태로 토글 표시 (메모, 마킹), 힌트 버튼에 남은 횟수 뱃지

#### 3.4.4 화면 구현 순서

1. **GameScreen** — 게임의 핵심, 모든 UI 컴포넌트 통합
2. **MainMenuScreen** — 앱 진입점, 저장 게임 감지
3. **ModeSelectScreen** — 게임 설정 선택
4. **CompleteScreen** — 게임 결과 표시
5. **DailyScreen** — 일일 도전
6. **SettingsScreen** — 설정 관리
7. **ProfileScreen** — 사용자 정보
8. **StatsScreen** — 통계 차트
9. **AwardsScreen** — 업적/칭호
10. **HistoryScreen** — 기록/리플레이
11. **TutorialScreen** — 4x4 학습
12. **PrintScreen** — PDF 인쇄
13. **RankingScreen** — 등수

#### 3.4.5 데이터 저장 전략

| 저장소 | 용도 | 데이터 |
|--------|------|--------|
| **Hive CE Box (gameBox)** | 게임 진행 데이터 | currentGame, dailyChallenge, streak, userXP, weekly, achievements |
| **Hive CE Box (historyBox)** | 게임 기록 | GameRecord 최대 200개 (LazyBox) |
| **Hive CE Box (statsBox)** | 통계 | Stats (난이도별 10지표) |
| **SharedPreferences** | 단순 설정 | 사운드, 진동, 다크모드, 테마, 언어, 볼륨 등 18개 키 |

#### 3.4.6 사운드 전략

웹앱의 Web Audio API 프로그래밍 톤을 `just_audio` 패키지 + 에셋 파일(WAV)로 대체한다. 6종 효과음(tap, correct, wrong, complete, hint, undo)을 에셋으로 준비하고, `SoundService` Provider에서 설정(활성화/볼륨)과 연동한다.

#### 3.4.7 테마 전략

CSS 변수를 `ThemeExtension<AppColors>`로 1:1 매핑한다. 6개 테마 x 2개 모드(라이트/다크) = 12개 AppColors 인스턴스를 `theme_constants.dart`에 정의한다. 다크 모드 자동 전환은 `ThemeMode.system` 옵션을 추가하여 auto/light/dark 3모드를 지원한다.

#### 3.4.8 다국어 전략

웹앱의 `utils/i18n.js` TRANSLATIONS 딕셔너리(~200키)를 Flutter 표준 ARB 파일로 이식한다. `flutter_localizations` + `intl` 패키지로 컴파일 타임 키 검증을 확보하고, `LocaleNotifier` Provider로 런타임 전환을 구현한다.

### 3.5 마일스톤

| 마일스톤 | 시점 | 완료 조건 |
|---------|------|----------|
| **M1: 엔진 완성** | 3주차 | Solver/Generator/Validator/Scorer + 7종 변형 Unit Test 통과 |
| **M2: 게임 플레이 가능** | 5주차 | GameScreen에서 standard 9x9 퍼즐 풀이 가능 |
| **M3: 전체 화면 구현** | 7주차 | 13개 화면 네비게이션 동작 |
| **M4: 서비스 통합** | 10주차 | 힌트/XP/업적/저장/사운드/광고 동작 |
| **M5: 스토어 제출** | 13주차 | 내부 테스트 통과, 스토어 제출 완료 |

### 3.6 위험 요소

| 위험 | 영향 | 완화 |
|------|------|------|
| 16x16 퍼즐 생성 시간 | 사용자 이탈 | Isolate + 진행률 표시 (로딩 애니메이션) |
| Killer 케이지 렌더링 복잡도 | 개발 지연 | BFS 케이지 생성 알고리즘은 웹앱에서 검증됨, 점선 드로잉은 dashed_painter 패키지 활용 |
| AdMob 심사 지연 | 수익 지연 | 테스트 광고 ID로 개발, 심사 병렬 진행 |
| 7종 변형 x 5종 크기 조합 테스트 | 테스트 범위 누락 | 9x9 전용 변형(6종)은 9x9만 테스트, standard는 전체 크기 |

---

## 4. Phase 2: 기능 강화 구현 계획

### 4.1 목표

> 경쟁 앱 대비 우위 확보, 사용자 리텐션 향상. Phase 1의 기반 위에 차별화 기능을 추가한다.

### 4.2 기능 목록 (7개) 및 구현 순서

| 순서 | # | 기능 | 복잡도 | 의존성 |
|------|---|------|--------|--------|
| 1 | P2-01 | AI 힌트 — 전략 설명 | M | Phase 1 힌트 엔진 |
| 2 | P2-02 | 데일리/위클리 미션 | M | Phase 1 XP 시스템 |
| 3 | P2-03 | 변형별 튜토리얼 | M | Phase 1 튜토리얼 |
| 4 | P2-04 | 릴레이 모드 | S | Phase 1 게임 엔진 |
| 5 | P2-05 | 소셜 미디어 공유 카드 | S | Phase 1 공유 기능 |
| 6 | P2-06 | 접근성 강화 | M | Phase 1 UI 완성 |
| 7 | P2-07 | 푸시 알림 | S | Phase 1 일일 도전 |

### 4.3 상세 계획

#### P2-01: AI 힌트 — 전략 설명 (1순위)

기존 8가지 힌트 알고리즘에 전략 이름과 설명 텍스트를 추가한다. 힌트 사용 시 "이 셀은 Hidden Single 전략으로 풀 수 있습니다. 이 열에서 숫자 7이 들어갈 수 있는 셀은 여기뿐입니다."와 같은 교육적 메시지를 표시한다.

- **구현**: `HintService.findBestHint()` 반환값 `Hint`에 `strategy: String`, `explanation: String` 필드 추가
- **UI**: 힌트 사용 시 하단 시트로 전략명 + 설명 + 관련 셀 하이라이트 표시
- **다국어**: 전략 설명 번역 키 8개 추가

#### P2-02: 데일리/위클리 미션 (2순위)

매일/매주 갱신되는 미션 목록(예: "hard 난이도 2판 클리어", "실수 없이 1판 클리어")을 제공한다. 완료 시 추가 XP 보상.

- **구현**: `MissionService` — 미션 정의(10+종), 진행 추적, 보상 지급
- **저장**: Hive gameBox에 `dailyMissions`, `weeklyMissions` 키
- **UI**: 새 화면 `MissionScreen` + 메인 화면에 미션 진행 위젯

#### P2-03: 변형별 튜토리얼 (3순위)

7종 변형 각각에 대한 짧은 인터랙티브 튜토리얼. 기존 4x4 튜토리얼 프레임워크를 확장한다.

- **구현**: `TutorialProvider`에 variantTutorials 맵 추가, 변형당 3~5단계
- **UI**: 변형 선택 화면에서 (?) 아이콘 → 변형 튜토리얼 진입

#### P2-04: 릴레이 모드 (4순위)

4x4 → 6x6 → 9x9 → 12x12 연속 도전. 각 스테이지 클리어 시 다음 크기로 자동 진행. 총점 합산.

- **구현**: `RelayModeNotifier` — 현재 스테이지, 누적 점수, 스테이지 전환 로직
- **UI**: GameScreen에 릴레이 진행률 바 추가

#### P2-05: 소셜 미디어 공유 카드 (5순위)

기존 이모지 텍스트 공유를 시각적 이미지 카드로 업그레이드. Canvas에 결과 정보를 렌더링하여 PNG로 저장/공유.

- **구현**: `ShareCardService` — Canvas 렌더링 + share_plus로 이미지 공유

#### P2-06: 접근성 강화 (6순위)

TalkBack/VoiceOver 대응(Semantics 위젯), 색맹 모드(색상 대신 패턴/기호), 큰 글씨 모드.

- **구현**: 모든 인터랙티브 위젯에 `Semantics` 래핑, 색맹 모드 ThemeExtension, MediaQuery.textScaleFactor 대응

#### P2-07: 푸시 알림 (7순위)

일일 도전 리마인더, 미션 만료 알림. `flutter_local_notifications` 패키지로 로컬 알림.

- **구현**: `NotificationService` — 매일 정해진 시간에 일일 도전 알림, 미션 만료 3시간 전 알림

### 4.4 예상 기간: 5주

| 주차 | 작업 |
|------|------|
| 14주차 | P2-01 AI 힌트 + P2-02 미션 시스템 |
| 15주차 | P2-02 미션 UI 완성 + P2-03 변형별 튜토리얼 |
| 16주차 | P2-04 릴레이 모드 + P2-05 공유 카드 |
| 17주차 | P2-06 접근성 + P2-07 푸시 알림 |
| 18주차 | Phase 2 테스트 (~80개) + 스토어 업데이트 |

### 4.5 마일스톤

| 마일스톤 | 시점 | 완료 조건 |
|---------|------|----------|
| **M6: AI 힌트 + 미션** | 15주차 | 전략 설명 표시, 미션 진행/보상 동작 |
| **M7: Phase 2 완료** | 18주차 | 7개 기능 + 80개 테스트 통과, 스토어 업데이트 |

---

## 5. Phase 3: 소셜/수익화 구현 계획

### 5.1 목표

> 서버 인프라(Firebase) 도입, 소셜 기능(로그인, 리더보드, 친구), 안정적 수익 구조(구독, IAP).

### 5.2 기능 목록 (9개) 및 구현 순서

| 순서 | # | 기능 | 복잡도 | 서버 필요 |
|------|---|------|--------|----------|
| 1 | P3-01 | Apple/Google 로그인 | M | Firebase Auth |
| 2 | P3-02 | 크로스 플랫폼 세이브 동기화 | M | Cloud Firestore |
| 3 | P3-03 | 글로벌 리더보드 | M | Firestore + Cloud Functions |
| 4 | P3-04 | 프리미엄 구독 | M | IAP + 서버 검증 |
| 5 | P3-05 | 인앱 결제 아이템 | M | IAP (구독 인프라 공유) |
| 6 | P3-06 | 시즌 시스템 | L | 로컬 가능 (시즌 정의는 서버 옵션) |
| 7 | P3-07 | 친구 시스템 | L | Cloud Firestore |
| 8 | P3-08 | 홈 화면 위젯 | M | 없음 (네이티브) |
| 9 | P3-09 | 컬렉션 시스템 | M | 로컬 |

### 5.3 서버/백엔드 인프라 계획 (Firebase)

#### 5.3.1 Firebase 서비스 구성

| 서비스 | 용도 | 요금 |
|--------|------|------|
| **Firebase Auth** | Google/Apple 소셜 로그인 | 무료 (무제한) |
| **Cloud Firestore** | 유저 프로필, 게임 데이터 동기화, 리더보드, 친구 목록 | 무료 티어: 1GB 저장, 50K 읽기/20K 쓰기 per day |
| **Cloud Functions** | 리더보드 집계, 시즌 리셋, 구매 검증 | 무료 티어: 2M 호출/월 |
| **Firebase Messaging** | 푸시 알림 (서버 기반) | 무료 (무제한) |
| **Crashlytics** | 크래시 리포팅 | 무료 |
| **Analytics** | 사용자 행동 분석 | 무료 |

#### 5.3.2 Firestore 스키마 설계

```
users/{uid}
  ├─ profile: { displayName, photoURL, level, xp, activeTitle, createdAt }
  ├─ stats: { byDifficulty: { easy: {...}, normal: {...}, ... } }
  ├─ achievements: { [achievementId]: timestamp }
  └─ settings: { syncEnabled, lastSyncAt }

leaderboard/{difficulty}_{variant}_{period}
  └─ entries/{uid}: { displayName, score, time, rank, updatedAt }

friends/{uid}
  └─ list/{friendUid}: { status: 'pending'|'accepted', addedAt }

seasons/{seasonId}
  ├─ config: { startDate, endDate, theme, rewards }
  └─ progress/{uid}: { points, tier, claimedRewards }
```

#### 5.3.3 오프라인 → 온라인 동기화 패턴

1. 로컬 Hive에 항상 먼저 저장 (오프라인 퍼스트)
2. 네트워크 가용 시 Firestore에 동기화 (`connectivity_plus` 패키지)
3. 충돌 해결: `lastModifiedAt` 타임스탬프 기반, 최신 데이터 우선
4. 첫 로그인 시 로컬 데이터를 Firestore로 일괄 업로드

### 5.4 소셜 로그인 상세

- **Google Sign-In**: `google_sign_in` 패키지 → Firebase Auth
- **Apple Sign-In**: `sign_in_with_apple` 패키지 → Firebase Auth (iOS 필수, Android 옵션)
- **게스트 모드**: 로그인 없이 로컬 전용으로 사용 가능 (기존 기능 유지)
- **계정 연결**: 게스트 → 로그인 시 로컬 데이터를 계정에 연결

### 5.5 구독/IAP 상세

| 상품 | 유형 | 가격 (예상) | 혜택 |
|------|------|-----------|------|
| **프리미엄 구독 (월간)** | 구독 | $2.99/월 | 광고 제거, 무제한 힌트, 모든 테마, 상세 통계 |
| **프리미엄 구독 (연간)** | 구독 | $19.99/년 | 월간과 동일 (44% 할인) |
| **테마 팩** | 비소모성 | $0.99~$1.99 | 추가 테마 3~5개 |
| **힌트 토큰 10개** | 소모성 | $0.99 | 힌트 10회 추가 |

구현: `in_app_purchase` 패키지 또는 `RevenueCat` SDK, 서버 검증은 Cloud Functions

### 5.6 예상 기간: 8주

| 주차 | 작업 |
|------|------|
| 19주차 | Firebase 프로젝트 셋업 + P3-01 소셜 로그인 |
| 20주차 | P3-02 클라우드 싱크 (Firestore 스키마 + 동기화 로직) |
| 21주차 | P3-02 완료 (충돌 해결, 오프라인 큐) + P3-03 리더보드 |
| 22주차 | P3-03 리더보드 UI + Cloud Functions 집계 + P3-04 구독 시작 |
| 23주차 | P3-04 구독 완료 + P3-05 IAP 아이템 |
| 24주차 | P3-06 시즌 시스템 + P3-07 친구 시스템 시작 |
| 25주차 | P3-07 친구 시스템 완료 + P3-08 홈 화면 위젯 + P3-09 컬렉션 |
| 26주차 | Phase 3 테스트 (~100개) + 스토어 업데이트 |

### 5.7 마일스톤

| 마일스톤 | 시점 | 완료 조건 |
|---------|------|----------|
| **M8: 소셜 로그인 + 싱크** | 21주차 | Google/Apple 로그인, 클라우드 동기화 동작 |
| **M9: 수익화** | 23주차 | 구독 결제, IAP 동작, 프리미엄 기능 게이팅 |
| **M10: Phase 3 완료** | 26주차 | 9개 기능 + 100개 테스트 통과 |

---

## 6. Phase 4: 고급 기능 구현 계획

### 6.1 목표

> "스도쿠 리그" 핵심 아이덴티티 완성. 실시간 대전, 변형 확장, 토너먼트.

### 6.2 기능 목록 (8개) 및 구현 순서

| 순서 | # | 기능 | 복잡도 | 의존성 |
|------|---|------|--------|--------|
| 1 | P4-01 | 실시간 1:1 대전 | XL | 소셜 로그인, 서버 인프라 |
| 2 | P4-02 | Thermo 변형 | M | 변형 레지스트리 |
| 3 | P4-03 | Arrow 변형 | M | 변형 레지스트리 |
| 4 | P4-04 | Sandwich 변형 | M | 변형 레지스트리 |
| 5 | P4-05 | Fog of War 변형 | L | 변형 레지스트리 |
| 6 | P4-06 | 배틀패스 | L | 시즌 시스템, IAP |
| 7 | P4-07 | 토너먼트/이벤트 | L | 리더보드, Cloud Functions |
| 8 | P4-08 | 전략 백과사전 + 학습 코스 | L | AI 힌트 엔진 |

### 6.3 실시간 대전 상세 (P4-01)

앱 이름 "스도쿠 리그"의 핵심 기능. 두 플레이어가 동일한 퍼즐을 동시에 풀면서 경쟁한다.

#### 기술 스택

| 요소 | 기술 | 근거 |
|------|------|------|
| **실시간 동기화** | Firebase Realtime Database | Firestore보다 낮은 레이턴시 (~200ms) |
| **매칭** | Cloud Functions + Firestore queue | ELO 기반 매칭, 대기열 관리 |
| **안티치트** | 서버 측 퍼즐 검증 | 클라이언트 정답 직접 비교 차단 |
| **네트워크 오류** | 자동 재연결 + 게임 상태 복원 | 연결 끊김 30초 유예 |

#### 구현 단계

1. **매칭 시스템**: 큐 등록 → ELO 기반 상대 매칭 → 방 생성
2. **게임 동기화**: 동일 퍼즐 시드, 실시간 진행률 동기화 (완료 셀 수, 실수 수)
3. **승리 판정**: 먼저 완료한 플레이어 승리, 동시 완료 시 실수 수/점수로 판정
4. **ELO 레이팅**: 승패에 따른 레이팅 변동, 시즌별 리셋 옵션
5. **관전 모드**: 진행 중인 대전을 실시간 관전 (향후 확장)

#### 추가 변형 상세 (P4-02~05)

각 변형은 기존 `VariantRule` abstract class를 구현한다.

| 변형 | 규칙 | 특수 데이터 | 시각 요소 |
|------|------|-----------|----------|
| **Thermo** | 온도계 경로를 따라 숫자 증가 | thermoPath: List<List<CellPosition>> | 원형 시작점 + 경로 선 |
| **Arrow** | 화살표 선 위 숫자의 합 = 원 숫자 | arrowPath: List<{circle, shaft}> | 원 + 화살표 선 |
| **Sandwich** | 1과 9 사이 숫자의 합 = 클루 | sandwichClues: {rows, cols} | 격자 외부에 합계 표시 |
| **Fog of War** | 풀은 셀 주변만 공개 | visibilityMap: List<List<bool>> | 안개 오버레이 |

### 6.4 예상 기간: 10주

| 주차 | 작업 |
|------|------|
| 27~28주차 | P4-01 실시간 대전 — 매칭 시스템 + 게임 동기화 |
| 29주차 | P4-01 실시간 대전 — 승리 판정 + ELO + UI |
| 30주차 | P4-01 실시간 대전 — 안티치트 + 네트워크 오류 처리 + 테스트 |
| 31주차 | P4-02 Thermo + P4-03 Arrow 변형 |
| 32주차 | P4-04 Sandwich + P4-05 Fog of War 변형 |
| 33주차 | P4-06 배틀패스 (무료/프리미엄 트랙, 보상 아이템) |
| 34주차 | P4-07 토너먼트/이벤트 (주말 토너먼트, 참가/결과 집계) |
| 35주차 | P4-08 전략 백과사전 (초급~전문가 4단계 교육 콘텐츠) |
| 36주차 | Phase 4 테스트 (~80개) + 스토어 업데이트 |

### 6.5 마일스톤

| 마일스톤 | 시점 | 완료 조건 |
|---------|------|----------|
| **M11: 실시간 대전** | 30주차 | 1:1 매칭, 실시간 경쟁, ELO 동작 |
| **M12: 변형 확장** | 32주차 | 4종 신규 변형 (총 11종) 동작 |
| **M13: Phase 4 완료** | 36주차 | 8개 기능 + 80개 테스트 통과 |

---

## 7. 기술 인프라 계획

### 7.1 개발 환경

| 항목 | 도구/버전 |
|------|----------|
| **Flutter SDK** | 3.27.x (stable) |
| **Dart SDK** | 3.6.x |
| **IDE** | Android Studio + Flutter 플러그인 / VS Code + Flutter 확장 |
| **macOS** | Xcode 16+ (iOS 빌드 필수) |
| **Android** | Android Studio + Android SDK (API 21~35) |
| **에뮬레이터** | Android Emulator (Pixel 6a, Pixel Tablet) + iOS Simulator (iPhone 15, iPad Pro) |
| **실기기** | Android (최소 1대) + iOS (최소 1대) |

### 7.2 CI/CD (GitHub Actions)

```
[Push/PR to main]
  │
  ├─ flutter pub get
  ├─ dart run build_runner build
  ├─ flutter analyze (린트)
  ├─ flutter test --coverage (Unit + Widget)
  ├─ flutter test integration_test/ (Integration)
  │
  ├─ [main branch only]
  │   ├─ flutter build apk --release (Android)
  │   ├─ flutter build ios --release --no-codesign (iOS)
  │   └─ Artifact 업로드
  │
  └─ [tag push only]
      ├─ flutter build appbundle --release (AAB)
      ├─ Google Play 내부 트랙 배포 (fastlane)
      └─ App Store TestFlight 배포 (fastlane)
```

### 7.3 Firebase 서비스 계획

| Phase | 서비스 | 용도 |
|-------|--------|------|
| **Phase 1** | Crashlytics | 크래시 리포팅 |
| **Phase 1** | Analytics | 기본 사용자 행동 |
| **Phase 2** | Cloud Messaging | 로컬 → 서버 기반 푸시 알림 |
| **Phase 3** | Auth | Google/Apple 소셜 로그인 |
| **Phase 3** | Cloud Firestore | 데이터 동기화, 리더보드, 친구 |
| **Phase 3** | Cloud Functions | 리더보드 집계, 구매 검증, 시즌 리셋 |
| **Phase 4** | Realtime Database | 실시간 대전 동기화 |

**비용 예상**:
- Phase 1~2: 무료 (Spark Plan) — Crashlytics, Analytics만 사용
- Phase 3: 무료 티어로 초기 1만 DAU까지 커버
- Phase 4: Blaze Plan 예상 — Realtime Database 사용량에 따라 월 $10~$50

### 7.4 모니터링

| 도구 | 용도 | Phase |
|------|------|-------|
| **Firebase Crashlytics** | 크래시/ANR 자동 수집, 우선순위 분류 | Phase 1~ |
| **Firebase Analytics** | DAU, 리텐션, 화면 흐름, 이벤트 추적 | Phase 1~ |
| **Firebase Performance** | 앱 시작 시간, 화면 렌더링 시간, 네트워크 지연 | Phase 3~ |
| **Flutter DevTools** | 개발 시 성능 프로파일링, 메모리 분석 | 항상 |
| **Google Play Console Vitals** | ANR율, 크래시율, 시작 시간, 렌더링 시간 | Phase 1~ |
| **App Store Connect Analytics** | 다운로드, 리텐션, 크래시 | Phase 1~ |

### 7.5 스토어 배포 파이프라인

```
개발 → PR 리뷰 → main 머지 → CI 테스트 → 자동 빌드
  │
  ├─ Android: AAB → Google Play 내부 테스트 → 공개 테스트 → 프로덕션
  │   (검수: 보통 24시간 이내)
  │
  └─ iOS: IPA → TestFlight → App Store 제출 → 심사 → 프로덕션
      (심사: 보통 24~48시간, 첫 제출은 최대 7일)
```

**버전 관리**: Semantic Versioning (MAJOR.MINOR.PATCH+BUILD)
- Phase 1 출시: 1.0.0
- Phase 2 출시: 1.1.0
- Phase 3 출시: 2.0.0 (서버 기능 추가)
- Phase 4 출시: 3.0.0 (실시간 대전)

---

## 8. 품질 관리 전략

### 8.1 코드 리뷰, 린트, 포매팅

| 항목 | 도구/설정 |
|------|----------|
| **린트** | `flutter_lints` (또는 `very_good_analysis`) — CI에서 `flutter analyze` 자동 실행 |
| **포매팅** | `dart format` — 줄 길이 80자, CI에서 자동 검증 |
| **코드 리뷰** | PR 기반, 최소 1명 리뷰 후 머지 |
| **네이밍** | Dart effective 스타일 가이드 준수 (lowerCamelCase 변수, UpperCamelCase 클래스) |
| **코드 생성** | `build_runner` — Riverpod, Hive, freezed 코드 생성 후 커밋 |

### 8.2 테스트 피라미드

```
                    ┌────────────────┐
                    │  Integration   │  15%  (~85개)
                    │     Test       │  전체 화면 흐름
                ┌───┴────────────────┴───┐
                │     Widget Test        │  25%  (~140개)
                │   UI 컴포넌트 동작     │
            ┌───┴────────────────────────┴───┐
            │          Unit Test             │  60%  (~335개)
            │   게임 엔진, 서비스, 모델       │
            └────────────────────────────────┘
                     총 ~560개 테스트
```

#### Phase별 테스트 수

| Phase | Unit | Widget | Integration | 합계 |
|-------|------|--------|-------------|------|
| **Phase 1** | ~180 | ~80 | ~40 | ~300 |
| **Phase 2** | ~40 | ~25 | ~15 | ~80 |
| **Phase 3** | ~50 | ~30 | ~20 | ~100 |
| **Phase 4** | ~40 | ~25 | ~15 | ~80 |
| **합계** | **~310** | **~160** | **~90** | **~560** |

#### Unit Test 주요 대상

| 모듈 | 테스트 수 | 핵심 검증 사항 |
|------|----------|--------------|
| Solver | ~30 | 풀이 정확성, 유일해 검증, 변형별 제약 |
| Generator | ~20 | 크기별/난이도별 생성, 시드 결정론 |
| Validator | ~30 | 충돌 감지, 변형별 검증, 보드 완료 |
| Scorer | ~15 | 점수 공식 정확성, 보너스 계산 |
| Variant Rules | ~40 | 7종 변형 제약 셀 반환, 렌더링 정보 |
| Board 모델 | ~25 | 직렬화/역직렬화, 상태 변경 |
| HintService | ~20 | 8전략 우선순위, 힌트 정확성 |
| XP/Level | ~15 | 레벨 계산, XP 배율 |
| Achievement | ~15 | 조건 평가, 잠금해제 |
| Storage | ~15 | Hive 저장/로드, 마이그레이션 |
| PuzzleShare | ~10 | Base64 인코딩/디코딩 왕복 |

#### Widget Test 주요 대상

| 위젯 | 테스트 수 | 핵심 검증 사항 |
|------|----------|--------------|
| SudokuGrid | ~15 | 렌더링, 터치 이벤트, 크기별 분기 |
| Numberpad | ~10 | 버튼 동작, 완료 숫자 페이드아웃 |
| Toolbar | ~10 | 각 버튼 기능 동작 |
| 화면별 위젯 | ~90 | MainMenu, ModeSelect, Complete, Settings 등 |
| 공유 위젯 | ~15 | DifficultyModal, AdBanner, BottomNav |

#### Integration Test 주요 시나리오

| 시나리오 | 테스트 수 |
|---------|----------|
| 새 게임 시작 → 플레이 → 완료 | ~10 |
| 일일도전/주간챌린지 흐름 | ~8 |
| 게임 저장/복원 | ~5 |
| 변형별 게임 플레이 (7종) | ~10 |
| 보드 크기별 플레이 (5종) | ~5 |
| 설정 변경 → 반영 확인 | ~8 |
| 업적/XP 획득 흐름 | ~5 |
| 퍼즐 공유/가져오기 | ~5 |
| 인쇄/PDF 생성 | ~3 |
| 에러 핸들링 | ~4 |

### 8.3 성능 벤치마크 기준

| 지표 | 목표 | 측정 도구 |
|------|------|----------|
| **앱 시작 시간** | < 2초 (cold start) | Flutter DevTools Timeline |
| **9x9 퍼즐 생성** | < 500ms | Unit Test 시간 측정 |
| **16x16 퍼즐 생성** | < 10초 (Isolate) | Unit Test 시간 측정 |
| **그리드 렌더링 FPS** | 60fps (모든 크기) | Flutter DevTools Performance |
| **메모리 사용** | < 150MB (게임 중) | Flutter DevTools Memory |
| **Hive 저장** | < 50ms (게임 저장) | 프로파일링 |
| **화면 전환** | < 300ms | 프로파일링 |
| **터치 → 셀 반영** | < 16ms (1 프레임) | Flutter DevTools Timeline |
| **ANR율** | < 0.5% | Play Console Vitals |
| **크래시율** | < 1% | Crashlytics |

---

## 9. 위험 관리

### 9.1 기술적 위험

| 위험 | 확률 | 영향 | 완화 전략 |
|------|------|------|----------|
| **16x16 퍼즐 생성 시간 초과** | 중 | 상 | Isolate + 진행률 표시. 타임아웃 30초 설정 후 자동 재시도. 생성 알고리즘 최적화 (MRV + 제약 전파) |
| **Isolate 내 변형 규칙 접근 제한** | 높 | 중 | 변형 규칙을 파라미터로 직렬화하여 전달. 또는 Isolate 내부에서 재등록 (웹앱 puzzle-worker.js와 동일 패턴) |
| **CustomPainter 16x16 성능** | 중 | 중 | RepaintBoundary 레이어 분리, shouldRepaint 최적화, TextPainter 캐싱 |
| **Hive CE 대용량 데이터 성능** | 낮 | 중 | GameHistory LazyBox 사용, 200개 제한, 주기적 compact |
| **AdMob 정책 변경** | 낮 | 중 | 광고 의존도 분산 (구독 수익 병행), 광고 배치 가이드라인 준수 |
| **Riverpod 3.0 breaking changes** | 낮 | 중 | 공식 마이그레이션 가이드 따르기, riverpod_annotation 코드 생성 사용 |
| **Flutter 버전 업그레이드** | 중 | 낮 | stable 채널만 사용, CI에서 자동 테스트로 호환성 확인 |

### 9.2 일정 위험

| 위험 | 확률 | 영향 | 완화 전략 |
|------|------|------|----------|
| **Phase 1 범위 초과 (41개 기능)** | 중 | 상 | 기능 우선순위 명확화. 인쇄(P1-29), 키보드 입력 등 낮은 우선순위 기능은 Phase 1.1로 분리 가능 |
| **스토어 심사 반려** | 중 | 중 | Apple 가이드라인 사전 확인, 개인정보 처리방침 준비, IDFA 동의 구현, 테스트 계정 준비 |
| **킬러 스도쿠 케이지 생성 알고리즘 버그** | 중 | 중 | 웹앱의 검증된 BFS 알고리즘을 1:1 포팅. 광범위한 Unit Test (20+개) |
| **Firebase 무료 티어 한도 초과** | 낮 | 중 | Phase 3 초기에는 Spark Plan, DAU 증가에 따라 Blaze Plan 전환. 쿼리 최적화 |
| **효과음 에셋 제작 지연** | 낮 | 낮 | 무료 에셋 라이브러리(freesound.org) 활용, 후순위로 업그레이드 |

### 9.3 의존성 위험

| 위험 | 확률 | 영향 | 완화 전략 |
|------|------|------|----------|
| **google_mobile_ads 패키지 호환성** | 중 | 중 | Google 공식 패키지로 안정적이나, Flutter 버전 업그레이드 시 지연 가능. 광고 없이도 앱 동작하도록 설계 |
| **Hive CE 유지보수 중단** | 낮 | 상 | 커뮤니티 활발(2025년 기준). 대안: Isar, ObjectBox, Drift. 저장소 레이어 추상화로 교체 용이하게 설계 |
| **Firebase 서비스 중단/가격 인상** | 낮 | 상 | 오프라인 퍼스트 설계로 Firebase 없이도 핵심 기능 동작. Phase 3 기능만 영향 |
| **Apple 정책 변경 (IAP 수수료)** | 중 | 중 | 구독 외 수익(광고)으로 분산. 정책 변경 모니터링 |

---

## 10. 전체 일정 로드맵

### 10.1 Phase별 주 단위 간트 차트

```
주차  1  2  3  4  5  6  7  8  9  10  11  12  13  14  15  16  17  18  19  20  21  22  23  24  25  26  27  28  29  30  31  32  33  34  35  36
      │  │  │  │  │  │  │  │  │  │   │   │   │   │   │   │   │   │   │   │   │   │   │   │   │   │   │   │   │   │   │   │   │   │   │   │
P1    ████████████████████████████████████████████████████████████
      │셋업+엔진│  핵심 UI + 게임  │ 서비스+네이티브 │ 테스트+스토어│
      │ 1~3주  │    4~7주        │   8~10주       │  11~13주    │
      │        │                 │                │             │
P2    │        │                 │                │             ██████████████████████
      │        │                 │                │             │  AI힌트+미션+튜토리얼 │
      │        │                 │                │             │     14~18주          │
      │        │                 │                │             │                      │
P3    │        │                 │                │             │                      ████████████████████████████████████
      │        │                 │                │             │                      │    Firebase+소셜+수익화           │
      │        │                 │                │             │                      │         19~26주                  │
      │        │                 │                │             │                      │                                  │
P4    │        │                 │                │             │                      │                                  ██████████████████████████████████████
      │        │                 │                │             │                      │                                  │   실시간대전+변형+토너먼트          │
      │        │                 │                │             │                      │                                  │          27~36주                  │
```

### 10.2 마일스톤 타임라인

```
주차:  3       5       7       10      13       15       18       21       23       26       30       32       36
      │       │       │       │       │        │        │        │        │        │        │        │        │
      M1      M2      M3      M4      M5       M6       M7       M8       M9       M10      M11      M12      M13
      엔진    게임     전체     서비스   스토어    AI힌트   Phase2   소셜     수익화    Phase3   실시간    변형     Phase4
      완성    플레이   화면     통합     제출     +미션    완료     로그인   구독     완료     대전     확장     완료
              가능     구현                                       +싱크
```

### 10.3 의존성 관계

```
Phase 1 (독립 — 서버 불필요, 100% 오프라인 클라이언트)
  │
  ├── Phase 2 (Phase 1 완료 후 시작)
  │   ├─ P2-01 AI 힌트 ← Phase 1 힌트 엔진
  │   ├─ P2-02 미션 ← Phase 1 XP 시스템
  │   ├─ P2-03 변형 튜토리얼 ← Phase 1 튜토리얼
  │   ├─ P2-04~05 릴레이/공유 ← Phase 1 게임 엔진 (병렬 가능)
  │   └─ P2-06~07 접근성/알림 ← Phase 1 UI 완성 (병렬 가능)
  │
  ├── Phase 3 (Phase 1 완료 후 시작, Phase 2와 병렬 가능한 부분 존재)
  │   ├─ P3-01 소셜 로그인 ← Firebase 셋업
  │   ├─ P3-02 클라우드 싱크 ← P3-01
  │   ├─ P3-03 리더보드 ← P3-01
  │   ├─ P3-04 구독 ← P3-01
  │   ├─ P3-05 IAP ← P3-04 (인프라 공유)
  │   ├─ P3-06 시즌 ← 로컬 가능 (독립)
  │   ├─ P3-07 친구 ← P3-01 + P3-03
  │   ├─ P3-08 홈 위젯 ← Phase 1 일일 도전 (독립)
  │   └─ P3-09 컬렉션 ← 로컬 가능 (독립)
  │
  └── Phase 4 (Phase 3 완료 후 시작)
      ├─ P4-01 실시간 대전 ← P3-01 + P3-03 + P3-07
      ├─ P4-02~05 변형 확장 ← Phase 1 변형 레지스트리 (독립, 조기 착수 가능)
      ├─ P4-06 배틀패스 ← P3-06 시즌 + P3-05 IAP
      ├─ P4-07 토너먼트 ← P3-03 리더보드 + Cloud Functions
      └─ P4-08 전략 백과사전 ← P2-01 AI 힌트
```

### 10.4 병렬 개발 기회

1. **Phase 2 + Phase 3 일부**: P3-08 홈 화면 위젯, P3-09 컬렉션은 서버 불필요 → Phase 2와 병렬 착수 가능
2. **Phase 4 변형 확장**: P4-02~05 (Thermo, Arrow, Sandwich, Fog of War)는 Phase 1 변형 레지스트리만 필요 → Phase 2 이후 언제든 착수 가능
3. **콘텐츠 준비**: P4-08 전략 백과사전의 교육 콘텐츠 작성은 코드와 독립적 → Phase 2부터 병렬 준비 가능
4. **디자인 에셋**: 앱 아이콘, 스크린샷, 효과음 에셋은 코드와 독립 → 초기부터 병렬 준비

### 10.5 총 일정 요약

| 항목 | 기간 |
|------|------|
| **Phase 1: MVP** | 13주 |
| **Phase 2: 기능 강화** | 5주 |
| **Phase 3: 소셜/수익화** | 8주 |
| **Phase 4: 고급 기능** | 10주 |
| **총 합계** | **36주** |

---

**문서 끝**
