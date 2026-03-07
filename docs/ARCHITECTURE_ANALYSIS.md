# 스도쿠 리그(Sudoku League) - 전체 기능 및 아키텍처 분석

**분석 날짜**: 2026-03-05
**분석 대상**: src/js, src/css 모든 모듈
**테스트**: 427개 E2E 테스트 (26/27 파일)

---

## 1. 화면(Screen) 구조

### 1.1 라우팅 시스템 (app.js)

**중앙 라우터 구현**:
- `navigate(screenName, params)`: 화면 전환
- `goBack()`: 히스토리 스택 기반 뒤로가기
- `screenHistory[]`: 이전 화면 기록 (스택 방식)
- `currentScreen`: 현재 활성 화면 이름

**화면 전환 로직**:
```javascript
showScreen(screenName, params, direction)
├─ HTML #screen-{screenName}에서 DOM 찾기
├─ 애니메이션 분기 (forward/back/없음)
├─ 네비바 가시성 제어 (NAVBAR_SCREENS = {main, daily, profile})
├─ 광고 슬롯 새로고침
└─ 자동저장 관리 (게임 화면에서만 활성)
```

**네비게이션 주요 특징**:
- 탭 화면(main/daily/profile) 간 전환 시 애니메이션 안 함
- 비탭 화면 진입 시 `screen-enter` / `screen-enter-back` 애니메이션
- 애니메이션 중복 방지: `transitionGen` 카운터로 stale cleanup 방지
- 모달과 스크린은 별도 관리 (pause-overlay, difficulty-modal)

### 1.2 난이도 모달 (Difficulty Modal)

**목적**: 게임 모드 선택 후 난이도 최종 선택
**데이터 흐름**:
```
mode-select → app._pendingModeParams → showDifficultyModal()
           → 난이도선택 → navigate('game', params)
           → 인쇄: navigate('print', {entries})
```

**모달 파라미터**:
- `difficulty`: 'easy'|'normal'|'hard'|'expert'|'master'
- `forPrint`: 인쇄 모드 여부
- `boardSize`, `variant`, `printCount`, `mode`, `duration` 등

**타임어택 특수 처리**:
```javascript
const RECOMMENDED_DURATION = {
    easy: 600,     // 10분
    normal: 900,   // 15분
    hard: 1200,    // 20분
    expert: 1500,  // 25분
    master: 1800   // 30분
};
```

### 1.3 11개 화면별 역할

| 화면 | 모듈 | 목적 | 주요 상태 |
|------|------|------|----------|
| **main** | screens/main.js | 홈, 일일도전/주간챌린지/계속하기 카드 | dailyDate, levelNumber, streakCount |
| **daily** | screens/daily.js | 일일 도전 (난이도/변형 고정) | isDaily=true, dailyDate |
| **game** | screens/game.js | 실제 게임 플레이 | board, timer, score, mistakes |
| **complete** | screens/complete.js | 게임 완료 후 결과/등수/랭킹 | score, time, rank |
| **mode-select** | screens/mode-select.js | 게임모드/시간/보드크기/변형 선택 | selectedMode, selectedBoardSize, selectedVariant |
| **profile** | screens/profile.js | 사용자 프로필, 레벨, 칭호, 통계 | userXP, level, activeTitle |
| **stats** | screens/stats.js | 난이도별 통계 (게임수, 최고점수, 평균시간) | stats[difficulty] |
| **awards** | screens/awards.js | 업적 및 칭호 표시 | achievements[], titles[] |
| **settings** | screens/settings.js | 음성, 진동, 테마, 언어, 고대비 모드 | settings 객체 수정 |
| **tutorial** | screens/tutorial.js | 4x4 인터랙티브 튜토리얼 | targetCell, hints |
| **history** | screens/history.js | 게임 기록 (최대 200개), 재생 기능 | gameHistory 배열 |
| **ranking** | screens/ranking.js | 전체 난이도별 등수 표시 | stats 정렬 |
| **print** | screens/print.js | 퍼즐 인쇄/PDF 생성 (5가지 레이아웃) | entries[], showAnswers |

---

## 2. 게임 엔진 (Core Game Logic)

### 2.1 Board 클래스 (game/board.js)

**핵심 속성**:
```javascript
{
    boardSize: 9,              // 4, 6, 9, 12, 16 지원
    blockSize: {rows, cols},   // 블록 크기
    _board: number[][],        // 플레이어 입력 (0=빈칸)
    _solution: number[][],     // 정답
    _given: boolean[][],       // 고정셀 플래그
    _difficulty: string,       // 'easy'|'normal'|'hard'|'expert'|'master'
    _score: number,            // 누적 점수
    _mistakes: number,         // 실수 개수
    _hints: number,            // 남은 힌트 (기본 3개)
    _gameOver: boolean,        // 완료 또는 3실수 이상

    // 변형 지원
    variant: string,           // 'standard'|'diagonal'|...|'killer'
    _evenOddMap: number[][],   // even-odd 변형 맵
    _cages: Cage[],           // killer 변형 케이지
    _cellColors: number[][],   // 사용자 마킹색상 (1-6)

    // 메타데이터
    mode: string,              // 'classic'|'timeAttack'
    _dailyDate: string|null,   // 일일도전 날짜

    // 매니저
    notes: Notes,              // 연필자국 관리
    history: History,          // 실행취소 스택
    timer: Timer,              // 타이머
}
```

**주요 메서드**:

#### 게임 생성
```javascript
newGame(difficulty, dailyDate?, mode?, options?)
├─ 일일도전: dailyDate 있으면 시드된 퍼즐 생성
├─ 퍼즐 생성: generatePuzzle(difficulty, boardSize, null, variant)
├─ 상태 초기화: 점수, 실수, 힌트 리셋
└─ 타이머 시작

newGameFromPuzzle(puzzle, solution, given, difficulty, mode?, options?)
└─ 기록 재생 또는 공유 퍼즐 로드

async newGameAsync(difficulty, dailyDate?, mode?, options?)
└─ Web Worker로 대형 보드(12x12, 16x16) 비동기 생성
```

#### 셀 입력
```javascript
setCellValue(row, col, num) → {valid, complete, conflicts, score}
├─ 유효성 검사: validateMove() + variant 규칙
├─ 히스토리 기록: history.push()
├─ 점수 계산: calculateCellScore() + 완료보너스
├─ 충돌 감지: checkConflicts()
├─ 자동메모 제거: notes.removeFromRelated()
└─ 게임오버 판정: 3실수 또는 완료
```

#### 영속성
```javascript
getState() → {board, solution, given, difficulty, score, mistakes, ...}
loadState(savedState) ← LocalStorage에서 복원
toJSON() → getState() 호출 (app.js 자동저장용)
```

### 2.2 Solver (core/solver.js)

**알고리즘**: 백트래킹 + MRV(Minimum Remaining Values) 휴리스틱

```javascript
isValid(board, row, col, num, boardSize?, blockSize?, variant?)
├─ 행 중복 검사
├─ 열 중복 검사
├─ 블록 중복 검사
└─ 변형 규칙 (대각선, 안티나이트, 등) 검사

getCandidates(board, row, col, boardSize?, blockSize?, variant?)
└─ 해당 셀의 유효한 숫자 집합 반환 (Set<number>)

findBestEmptyCell(board, boardSize?, blockSize?, variant?)
└─ MRV: 후보가 가장 적은 셀 반환 (검색 가지치기)

solve(board, boardSize?, blockSize?, variant?)
└─ 백트래킹으로 유일한 해 찾기

countSolutions(board, boardSize?, blockSize?, variant?, limit=2)
└─ 해의 개수 세기 (limit=2로 유일성 검사)
```

### 2.3 Generator (core/generator.js)

**퍼즐 생성 3단계**:

1. **완전 보드 생성** (`generateCompleteBoard`)
   ```javascript
   fill(pos) // 0~(n²-1) 위치에 무작위로 1~n 채우기
   ├─ 각 위치마다 shuffle된 숫자 1~n 시도
   ├─ isValid() 체크
   └─ 백트래킹
   ```

2. **셀 제거** (`removeClues`)
   ```javascript
   for each cell in shuffled order:
       Remove cell
       Check countSolutions == 1
       Keep removed if unique ✓, restore if not ✗
   ```

3. **목표 셀 개수 도달**
   ```javascript
   DIFFICULTY_RANGES = {
       easy: [36, 40],     // 9x9 기준 36~40개 제거
       normal: [41, 46],
       hard: [47, 51],
       expert: [52, 55],
       master: [56, 60]
   }
   ```

**변형별 특수 처리**:
- `even-odd`: evenOddMap 생성
- `killer`: cage 생성 (BFS 기반 2~4셀 그룹)
- 기타: generatePuzzle 내부에서 variant 매개변수 전달

### 2.4 Validator (core/validator.js)

**셀 그룹 추출**:
```javascript
getRowCells(row) → [{row, col}, ...]
getColCells(col) → [{row, col}, ...]
getBlockCells(row, col) → [{row, col}, ...]
getDiagonalCells(row, col, boardSize) → [{row, col}, ...] (대각선)
```

**이동 검증**:
```javascript
validateMove(board, solution, row, col, num, boardSize?, blockSize?)
├─ 정답과 일치: solution[row][col] === num
└─ 반환: {valid, complete}

checkConflicts(board, row, col, num, boardSize?, blockSize?, variant?, extraData?)
├─ 행/열/블록/변형 중복 감지
└─ 반환: 충돌하는 셀 배열 [{row, col}, ...]

isBoardComplete(board, solution, boardSize?)
└─ 모든 셀이 정답과 일치하는지
```

### 2.5 Scorer (core/scorer.js)

**셀 점수**:
```javascript
calculateCellScore(difficulty, hasNotes, time) → score
= 250 * diffMultiplier * notesFactor * timeFactor

diffMultiplier: {easy:1, normal:1.5, hard:2, expert:2.5, master:3}
notesFactor: hasNotes ? 0.75 : 1.0     // 연필자국 사용 시 25% 감소
timeFactor: Math.max(0.5, exp(-0.001 * time))  // 시간이 오래 걸릴수록 감소
```

**완료 보너스**:
```javascript
calculateCompletionBonus(difficulty, mistakes, time) → bonus
= 1000 * diffMultiplier * mistakeFactor * timeFactor

mistakeFactor: Math.max(0, 1 - 0.2 * mistakes)  // 실수마다 20% 감소
timeFactor: Math.max(0.3, exp(-0.0005 * time))  // 30분 후 최소값 수렴
```

**타임어택 보너스**:
```javascript
calculateTimeAttackBonus(difficulty, remainingSeconds, totalSeconds, mistakes)
= 1500 * diffMultiplier * (1 + 2 * timeRatio) * mistakeFactor
```

---

## 3. 변형 시스템 (Variant System)

### 3.1 레지스트리 패턴 (core/variant-rules.js)

**중앙화된 변형 관리**:
```javascript
VARIANT_REGISTRY = Map<variantKey, VariantRule>

registerVariant(rule) → 전역 레지스트리에 등록
getVariantRule(key) → VariantRule 객체 반환
getExtraCells(variantKey, row, col, boardSize, extraData) → [{row, col}, ...]
getCSSClass(variantKey, row, col, boardSize) → string | null
getAllVariants() → VariantRule[]
```

**VariantRule 구조**:
```typescript
{
    key: string,                              // 'standard'
    label: string,                            // '기본' (한글)
    description: string,                      // 규칙 설명
    getExtraCells: (row, col, boardSize, extraData?) => Cell[],
    getCSSClass: (row, col, boardSize) => string | null,
    supportedSizes: number[],                 // [4, 6, 9, 12, 16]
    hasExtraData?: boolean                    // even-odd, killer는 true
}
```

### 3.2 내장 7가지 변형

#### 1. **standard (기본)**
- 규칙: 행/열/블록에 각 숫자 1회
- 크기: 4, 6, 9, 12, 16 전체
- 추가 데이터: 없음

#### 2. **diagonal (대각선)**
- 규칙: 주대각선, 부대각선에도 각 숫자 1회
- 크기: 9x9만 (지원 4, 6, 9, 12, 16이지만 UI에서 9만 활성)
- getExtraCells: 같은 대각선 셀들
- CSS: 대각선 셀에 `diagonal` 클래스

#### 3. **anti-knight (안티나이트)**
- 규칙: 체스 나이트 이동 위치에 같은 숫자 불가
- 크기: 9x9만
- getExtraCells: 8개 나이트 이동 위치
```javascript
offsets = [[-2,-1],[-2,1],[-1,-2],[-1,2],[1,-2],[1,2],[2,-1],[2,1]]
```

#### 4. **anti-king (안티킹)**
- 규칙: 대각선 인접 셀에 같은 숫자 불가 (체스 킹)
- 크기: 9x9만
- getExtraCells: 4개 대각 인접 셀

#### 5. **even-odd (짝홀)**
- 규칙: 표시된 셀은 짝수 또는 홀수만 가능
- 크기: 9x9만
- extraData: `evenOddMap[r][c]` (0=없음, 1=홀수, 2=짝수)
- 생성: puzzle-worker.js에서 랜덤 생성
- 검증: validator에서 evenOddMap 체크

#### 6. **windoku (윈도쿠)**
- 규칙: 표준 3x3 + 추가 4개 3x3 윈도우 영역
- 크기: 9x9만
- 윈도우 위치: (1-3, 1-3), (1-3, 5-7), (5-7, 1-3), (5-7, 5-7)
- CSS: 각 윈도우에 `windoku-window` 클래스

#### 7. **killer (킬러)**
- 규칙: 점선 케이지 내 숫자의 합이 표시 값과 일치
- 크기: 9x9만
- extraData: `cages[]` 배열
```javascript
cage = {
    cells: [{row, col}, ...],    // 케이지의 셀들
    sum: number                  // 목표 합계
}
```
- 생성: puzzle-worker.js 내 BFS 기반 케이지 생성
- 검증: validator에서 케이지 합계 및 중복 검사
- 렌더: grid.js에서 `cage-border-*` CSS 클래스로 경계선 표시

### 3.3 변형-보드 크기 제약

**UI에서 강제 (mode-select.js)**:
```javascript
NINE_ONLY_VARIANTS = {'anti-knight', 'anti-king', 'even-odd', 'windoku', 'killer'}

updateBoardSizeRestriction(variant)
├─ 제약이 있으면 9x9 제외 모두 disabled
├─ 현재 선택이 제약 위반 시 자동으로 9x9로 변경
```

---

## 4. 데이터 모델 및 직렬화

### 4.1 LocalStorage 키 (utils/storage.js)

| 키 | 타입 | 설명 |
|----|------|------|
| `sudoku_currentGame` | Board.getState() | 진행 중인 게임 상태 |
| `sudoku_stats` | StatsByDifficulty | 난이도별 통계 |
| `sudoku_stats_timeAttack` | StatsByDifficulty | 타임어택 통계 |
| `sudoku_settings` | Settings | 음성/진동/테마/언어 설정 |
| `sudoku_dailyChallenge` | DailyChallenge | 일일도전 진행상황 |
| `sudoku_gameHistory` | GameRecord[] | 게임 기록 (max 200개) |
| `sudoku_streak` | Streak | 연속 일일도전 달성 |
| `sudoku_userXP` | UserXP | XP, 레벨 |
| `sudoku_weekly` | WeeklyProgress | 주간챌린지 진행상황 |
| `sudoku_activeTitle` | string | 현재 표시 중인 칭호 ID |
| `sudoku_achievements` | AchievementUnlocks | 업적 잠금해제 타임스탬프 |
| `sudoku_version` | 'v2' | 마이그레이션 플래그 |

### 4.2 Board.getState() 구조

```javascript
{
    // 보드 데이터
    board: number[][],          // 플레이어 입력
    solution: number[][],       // 정답
    given: boolean[][],         // 고정셀
    initialPuzzle: number[][]|null,

    // 게임 메타데이터
    boardSize: number,
    variant: string,
    difficulty: string,
    mode: string,               // 'classic' | 'timeAttack'

    // 게임 진행상태
    score: number,
    mistakes: number,
    maxMistakes: 3,
    hints: number,
    time: number,               // 경과시간(초)
    gameOver: boolean,

    // 사용자 입력 상태
    notes: NotesJSON,           // {r_c: [1,2,3], ...}
    history: HistoryJSON,       // [{type, row, col, ...}, ...]

    // 날짜/특수 모드
    dailyDate: string|null,

    // 변형 데이터
    cellColors: number[][]|null,
    evenOddMap: number[][]|null,
    cages: {cells: Cell[], sum: number}[]|null
}
```

### 4.3 통계 구조 (Stats)

```javascript
// 난이도별 (easy, normal, hard, expert, master)
{
    [difficulty]: {
        totalGames: number,
        totalWins: number,
        totalWinsNoMistake: number,
        totalWinsTimeAttack: number,
        bestScore: number,
        bestTime: number,
        averageTime: number,
        totalTime: number,
        dailyCompleted: number,
        weeklyCompleted: number
    }
}
```

### 4.4 Settings 구조

```javascript
{
    // 게임 설정
    sound: boolean,
    vibration: boolean,
    autoLock: boolean,           // 화면 자동 잠금 방지
    timer: boolean,
    scoreAnimation: boolean,
    statsMessage: boolean,
    smartHints: boolean,
    numberFirst: boolean,        // 숫자-셀 입력 순서
    mistakeLimit: boolean,       // 3실수 제한
    autoCheckMistakes: boolean,

    // UI 설정
    darkMode: boolean,
    theme: string,               // 'default'|'ocean'|'forest'|...|'rose'
    animations: boolean,
    highContrast: boolean,

    // i18n
    locale: string,              // 'ko' | 'en'

    // 기타
    volume: number               // 0-100
}
```

---

## 5. UI 컴포넌트

### 5.1 GridUI (ui/grid.js)

**목적**: 수도쿠 격자 렌더링 및 상호작용

```javascript
constructor(containerEl, gridSize=9, variant='standard')
├─ _gridSize: 4, 6, 9, 12, 16 지원
├─ _blockSize: {rows, cols}
├─ _cells[]: 플랫 배열 (r * gridSize + c 인덱싱)
└─ _buildGrid(): DOM 생성

renderBoard(board, given)
├─ 모든 셀 업데이트
└─ 연필자국 초기화

updateCell(row, col, value, state)
├─ state: 'given'|'user-input'|'error'|''
├─ 숫자 표시
└─ CSS 클래스 업데이트

renderNotes(row, col, notes)
└─ 연필자국 표시 (작은 숫자)

highlightCell(row, col, cssClass)
├─ cssClass: 'selected'|'related'|'conflict'|...
└─ 시각적 강조

clearHighlight()
```

**셀 마킹 색상 (6가지)**:
```javascript
MARKING_COLORS = [
    null,                    // 0: 없음
    'rgba(255, 235, 59, 0.35)',    // 1: 노랑
    'rgba(76, 175, 80, 0.35)',     // 2: 초록
    'rgba(33, 150, 243, 0.35)',    // 3: 파랑
    'rgba(255, 152, 0, 0.35)',     // 4: 주황
    'rgba(156, 39, 176, 0.35)',    // 5: 보라
    'rgba(244, 67, 54, 0.35)',     // 6: 빨강
]
```

### 5.2 NumberpadUI (ui/numberpad.js)

**목적**: 1-9 숫자 버튼 제어

```javascript
constructor(containerEl, maxNumber=9)
├─ _buttons[]: 캐시된 버튼 요소들
└─ ARIA 레이블 추가

updateCounts(board)
├─ 각 숫자의 사용 횟수 계산
└─ 9개 이상이면 'completed' 클래스 추가 (페이드아웃)

onNumberClick(callback)
└─ 이벤트 위임으로 클릭 감지

highlightNumber(num)
└─ 선택된 숫자 강조

clearHighlight()
```

### 5.3 HighlightUI (ui/highlight.js)

**목적**: 셀 강조 (선택, 관련셀, 같은 숫자, 충돌)

```javascript
highlightSelection(row, col, board)
├─ 선택셀 강조
├─ 같은 행/열/블록 강조
├─ 같은 숫자 강조
└─ 변형 추가 셀 강조

highlightConflicts(conflictCells)

clearAll()
```

### 5.4 ToolbarUI (ui/toolbar.js)

**목적**: 도구 모음 (실행취소, 지우기, 메모, 마킹, 힌트, 자동메모)

```javascript
setNoteMode(isOn)
setMarkingMode(isOn)
setAutoNotesMode(isOn)
setMarkingColor(colorIdx)
updateHintBadge(hintCount)
```

### 5.5 기타 UI

- **ConfettiUI**: 게임 완료 시 축포 애니메이션
- **TimeChartUI**: 통계 화면에서 시간 분포 차트
- **AnimationsUI**: 셀 파동, 입력 튕김, 완료 웨이브 애니메이션

---

## 6. 유틸리티 모듈

### 6.1 Storage (utils/storage.js)

```javascript
// 게임 저장/로드
loadGame() → Board.getState() | null
saveGame(state) → void
clearGame() → void

// 통계
loadStats() → Stats | defaultStats
saveStats(stats) → void

// 설정
loadSettings() → Settings | defaultSettings
saveSettings(settings) → void

// 일일도전
loadDailyChallenge() → DailyChallenge | null
saveDailyChallenge(data) → void

// 기록
loadGameHistory() → GameRecord[]
saveGameHistory(records) → void

// 마이그레이션
migrateStorageIfNeeded() → void  // v1 → v2
```

### 6.2 I18n (utils/i18n.js)

```javascript
setLocale(locale: 'ko' | 'en') → void
t(key: string) → string        // 번역 조회
applyTranslations() → void      // DOM [data-i18n] 속성 스캔

// 딕셔너리: TRANSLATIONS.ko 및 TRANSLATIONS.en
// 약 200개 키 (nav, main, game, difficulty, complete, profile, stats, ...)
```

### 6.3 XP/레벨 (utils/xp.js)

**XP 배율 (누적)**:
```javascript
XP_MULTIPLIERS = {
    timeAttackMode: 1.5,
    nonStandardVariant: 1.3,
    largeBoardSize12: 1.2,
    largeBoardSize16: 1.5,
    perfectNoMistakes: 1.5,
    speedBonus: 1.2
}

BASE_XP = {
    easy: 20,
    normal: 40,
    hard: 70,
    expert: 100,
    master: 150
}
```

**레벨 테이블** (이차 성장):
```javascript
Level N: cumulative_xp = sum(k*50 + (k-1)*25) for k=2..N
Level 1: 0 XP
Level 2: 100 XP
Level 3: 225 XP
...
Level 99: 최대
```

**API**:
```javascript
getLevelFromXP(xp) → {level, xp, nextLevelXP}
addXP(xp, multipliers?) → {newXP, newLevel, leveledUp}
loadUserXP() → {xp, level}
saveUserXP({xp, level}) → void
```

### 6.4 업적 (utils/achievements.js)

**20개 업적 (4 카테고리)**:

1. **첫걸음 (4)**
   - firstWin: 1회 승리
   - firstDaily: 일일도전 1회
   - firstPerfect: 완벽 1회 (0실수)
   - firstTimeAttack: 타임어택 1회

2. **실력 (6)**
   - win10/50/100: 10/50/100회 승리
   - perfect5/20: 완벽 5/20회
   - (추가: master-streak, speed-demon, etc.)

3. **일일도전 (5)**
   - daily1/7/30: 연속 1/7/30일
   - dailyMaster: 모든 난이도 완료

4. **도전 (5)**
   - allVariants: 모든 변형 1회 완료
   - largeBoard: 12x12 또는 16x16 완료
   - ...

**평가 로직**:
```javascript
checkAchievement(id) → {achieved, unlockedAt}
├─ 통계, 기록, 스트릭 데이터 로드
├─ ACHIEVEMENTS[id].check(data) 실행
└─ 조건 충족 시 타임스탬프 저장
```

### 6.5 칭호 (utils/titles.js)

**12개 칭호**:
- **8개 레벨 칭호**: Lv. 1-8 도달 시 자동 획득
  - "초심자", "솔버", "마스터", ..., "레전드"
- **4개 업적 칭호**: 특정 업적 완료 시
  - "완벽주의자", "스피드매니아", ...

**API**:
```javascript
getActiveTitleLabel() → string (현재 표시 중인 칭호)
setActiveTitle(titleId) → void
getUnlockedTitles() → Title[]
```

### 6.6 일일/주간 시드 (utils/daily-seed.js, utils/weekly-seed.js)

**일일 도전**:
```javascript
getDailySeed(date) → number  // 날짜 → 시드값 (연결 변환)
seededRandom(seed) → () => number  // 시드된 Math.random 대체
// 모든 플레이어가 같은 날에 같은 퍼즐을 풀도록 보장
```

**주간 챌린지**:
```javascript
getWeekNumber() → number
getWeeklyConfig(week) → {difficulty, variant, boardSize}
// 주 단위로 변형과 난이도가 변함
```

### 6.7 퍼즐 공유 (utils/puzzle-share.js)

**인코딩/디코딩**:
```javascript
encodePuzzle(puzzle, solution, boardSize, variant) → Base64 code
├─ 퍼즐/정답을 평면화
├─ 숫자를 16진수로 변환 (boardSize > 9는 2글자)
├─ JSON {p, s, b, v} 구성
└─ Base64 인코딩

decodePuzzle(code) → {puzzle, solution, given, boardSize, variant}
└─ 역과정 수행

// URL 사용: ?puzzle=eyJwIjoiMDA3MDAyMDMwMDAwMDAwMDAwLi4uIiwiYiI6OX0=
```

### 6.8 내보내기 (utils/export.js)

**지원 포맷**: Canvas (PNG) + SVG

**레이아웃**: single, dual, quad, six, eight (여러 퍼즐)

**특징**:
- 보드 크기별 셀 크기 조정 (4px ~ 80px)
- 변형별 시각 요소
  - 대각선: 배경 음영
  - 윈도쿠: 윈도우 경계선
  - 짝홀: 마커 표시
  - 킬러: 케이지 경계선 + 합계
- 정답 표시/숨김 토글

### 6.9 사운드 (utils/sound.js)

**Web Audio API 기반 프로그래밍 톤**:
```javascript
SoundManager = class {
    play(name: 'tap'|'correct'|'wrong'|'complete'|'hint'|'undo')
    setEnabled(bool)
    setVolume(0-100)
}
```

**음성 특성**:
- tap: 짧은 클릭음 (200Hz)
- correct: 상승음 (440→880Hz)
- wrong: 하강음 (880→220Hz)
- complete: 팬파레 (다중 톤)
- hint: 신호음 (1000Hz)
- undo: 역재생 톤

### 6.10 상수 (utils/constants.js)

```javascript
DIFFICULTY_LABELS = {
    easy: '쉬움', normal: '보통', hard: '어려움',
    expert: '전문가', master: '마스터'
}

VARIANT_LABELS = {
    standard: '기본', diagonal: '대각선', 'anti-knight': '안티나이트',
    ...
}
```

---

## 7. CSS/테마 시스템

### 7.1 CSS 구조 (css/)

| 파일 | 목적 |
|------|------|
| **main.css** | 기본 스타일, CSS 변수, 레이아웃 |
| **grid.css** | 수도쿠 격자 세부 스타일 |
| **screens.css** | 화면별 스타일 |
| **animations.css** | 애니메이션 (inputBounce, cellWave, 등) |
| **print.css** | 인쇄 레이아웃 |
| **themes.css** | 6가지 테마 |
| **ads.css** | 광고 슬롯 스타일 |

### 7.2 CSS 변수 (6가지 테마)

**테마**: default, ocean, forest, sunset, lavender, rose

```css
/* main.css (기본값) */
:root {
    --bg-main: #F0F6FF;
    --bg-white: #FFFFFF;
    --primary: #2979FF;
    --text-given: #1A1A2E;
    --text-input: #2979FF;
    --text-error: #E53935;
    --cell-selected: #BBDEFB;
    --cell-highlight: #E3F2FD;
    /* ... 약 20개 더 ... */
}

/* themes.css에서 오버라이드 */
body[data-theme="ocean"] { --primary: #006994; ... }
body[data-theme="forest"] { --primary: #2D5016; ... }
/* ... */

/* 다크 모드 */
body.dark-mode { --bg-main: #1E1E30; ... }
```

### 7.3 반응형 설계

```css
/* 기본: 428px 이하 (모바일) */
body { max-width: 428px; }

/* 태블릿/데스크톱 */
@media (min-width: 768px) {
    /* 격자 크기 조정 */
    #sudoku-grid { font-size: 32px; }
}
```

### 7.4 격자 스타일 (grid.css)

```css
#sudoku-grid {
    display: grid;
    grid-template-columns: repeat(9, 1fr);
    gap: 0;
}

.cell {
    aspect-ratio: 1;
    display: flex;
    align-items: center;
    justify-content: center;
    border: 1px solid var(--cell-border);
}

/* 블록 경계선 (3배 굵음) */
.cell:nth-child(3n) { border-right: 3px solid var(--block-border); }
.cell:nth-child(n+19):nth-child(-n+27) { border-bottom: 3px solid var(--block-border); }
/* ... 9x9의 경우 3, 6, 9 행/열 */

/* 상태 */
.cell.given { color: var(--text-given); font-weight: bold; }
.cell.user-input { color: var(--text-input); }
.cell.error { background-color: var(--error-bg); }
.cell.selected { background-color: var(--cell-selected); }
.cell.related { background-color: var(--cell-highlight); }
```

---

## 8. 테스트 구조 (E2E)

### 8.1 테스트 파일 (27개)

```
tests/
├─ 01-main-screen.spec.js          // 메인 화면, 계속하기, 새게임
├─ 02-mode-select-screen.spec.js    // 게임모드, 보드크기, 변형
├─ 03-game-screen.spec.js           // 게임 플레이, 입력, 검증
├─ 04-complete-screen.spec.js       // 완료 화면, 통계, 등수
├─ 05-notes.spec.js                 // 연필자국 토글
├─ 06-undo.spec.js                  // 실행취소
├─ 07-hints.spec.js                 // 힌트 사용
├─ 08-marking.spec.js               // 셀 마킹/색상
├─ 09-daily-challenge.spec.js       // 일일도전
├─ 10-settings.spec.js              // 설정 변경
├─ 11-keyboard-input.spec.js        // 키보드 제어
├─ 12-difficulty-levels.spec.js     // 난이도별 검증
├─ 13-board-sizes.spec.js           // 4x4, 6x6, 12x12, 16x16
├─ 14-variants.spec.js              // 7가지 변형 기본
├─ 15-variant-diagonal.spec.js      // 대각선 상세
├─ 16-variant-killer.spec.js        // 킬러 상세
├─ 17-print-screen.spec.js          // 인쇄 모드
├─ 18-xp-levels.spec.js             // XP/레벨 시스템
├─ 19-achievements.spec.js          // 업적 잠금해제
├─ 20-stats-tab.spec.js             // 통계 탭
├─ 21-history-tab.spec.js           // 게임 기록, 재생
├─ 22-share-puzzle.spec.js          // 퍼즐 공유 (URL)
├─ 23-themes-colors.spec.js         // 테마 전환
├─ 24-dark-mode.spec.js             // 다크 모드
├─ 25-import-puzzle.spec.js         // 퍼즐 불러오기
├─ 26-touch-input.spec.js           // 터치 이벤트
└─ 27-error-handling.spec.js        // 에러 처리, 경계 케이스
```

### 8.2 헬퍼 함수 (tests/helpers.js)

```javascript
resetApp()                   // 모든 상태 초기화
startNewGame(difficulty?, boardSize?, variant?)
solveEntirePuzzle()         // 자동으로 모든 셀 채우기
getAppState()               // 현재 상태 스냅샷
```

### 8.3 Playwright 설정

```javascript
// playwright.config.js
{
    use: { screenshot: 'only-on-failure', video: 'retain-on-failure' },
    webServer: { command: 'npx http-server src -p 3000', ... },
    testMatch: 'tests/*.spec.js'
}
```

---

## 9. 주요 데이터 흐름

### 9.1 게임 시작부터 완료까지

```
main.js (메인 화면)
  ↓ [새게임 버튼]
mode-select.js (게임모드/크기/변형 선택)
  ↓ [다음 버튼]
app.js (난이도모달 show)
  ↓ [난이도 선택]
game.js (initGameScreen)
  ├─ board.newGame(difficulty, null, mode, {boardSize, variant})
  ├─ gridUI.renderBoard(board.getBoard(), board.getGiven())
  ├─ input 이벤트 리스너 설정
  ├─ timer.start()
  └─ refreshAd('ad-main')

[게임 중]
  ├─ 셀 클릭 → input.selectCell(r, c) → gridUI.highlight()
  ├─ 숫자 입력 → input.inputNumber(num) → board.setCellValue()
  │           → score 계산 → gridUI.updateCell()
  ├─ 실수 감지 → board._mistakes++
  ├─ 30초마다 auto-save → saveGame(board.toJSON())
  └─ [계속 반복...]

게임 완료 (3실수 또는 전체 완료)
  ├─ board._gameOver = true
  ├─ timer.pause()
  ├─ stats 업데이트 → saveStats()
  ├─ gameHistory 기록 → saveGameHistory()
  ├─ XP 계산 & 업적 확인 → saveUserXP(), saveAchievements()
  └─ navigate('complete', {score, time, stats})

complete.js (완료 화면)
  ├─ 점수, 시간, 등수 표시
  ├─ 새게임 또는 뒤로가기 옵션
  └─ 광고 새로고침 → refreshAd('ad-complete')
```

### 9.2 입력 흐름 상세

```
클릭 또는 터치
  ↓
input.selectCell(row, col)
  ├─ _selectedCell = {row, col}
  └─ CustomEvent 'cell-selected' 발송

숫자 패드 또는 키보드
  ↓
input.inputNumber(num) 또는 app.js 키보드 이벤트
  ├─ noteMode 확인
  ├─ noteMode:
  │   └─ notes.toggle(row, col, num) → gridUI.renderNotes()
  └─ normalMode:
      ├─ board.setCellValue(row, col, num)
      ├─ {valid, complete, conflicts, score} 반환
      ├─ valid:
      │   ├─ score 계산 & 누적
      │   ├─ 관련 노트 제거
      │   ├─ complete: 게임오버 & 보너스 추가
      │   └─ CustomEvent 'cell-updated' 발송
      └─ invalid:
          ├─ mistakes++
          ├─ 시각적 피드백 (에러 상태)
          └─ CustomEvent 'mistake' 발송
```

### 9.3 변형 검증 흐름

```
setCellValue(row, col, num)
  ├─ validateMove()
  │   ├─ board[row][col] === solution[row][col]
  │   └─ {valid: bool, complete: bool}
  │
  └─ checkConflicts(board, row, col, num, ..., variant, extraData)
      ├─ 행 중복
      ├─ 열 중복
      ├─ 블록 중복
      └─ variant 규칙:
          ├─ getExtraCells(variant, row, col, boardSize, extraData)
          └─ 추가 셀들에 num 존재 여부 확인
                ├─ diagonal: 대각선 셀들
                ├─ anti-knight: 나이트 이동 셀들
                ├─ killer: 같은 케이지 셀들 + 합계 검사
                └─ ...

예시 (killer):
  1. getExtraCells('killer', r, c, 9, {cages})
  2. → r,c를 포함하는 cage 찾기
  3. → cage 내 다른 셀들 반환
  4. 그 셀들에 num이 있는지 확인
  5. cage 내 합계 검사 (모두 채워졌을 때만)
```

---

## 10. 성능 및 최적화

### 10.1 Web Worker (large boards)

```javascript
// board.newGameAsync()에서 사용
const worker = new Worker('./js/core/puzzle-worker.js')
worker.postMessage({difficulty, boardSize, variant})
worker.onmessage = (e) => {
    if (e.data.success) {
        this._board = e.data.puzzle.board
        // ...
    }
}
```

**이유**: 12x12, 16x16 퍼즐 생성이 메인 스레드를 블록할 수 있음

### 10.2 메모리 최적화

- **노트 저장소**: Set<number> (불필요한 배열 피함)
- **히스토리**: 스택 기반 (전체 보드 복사 안 함, 델타만 저장)
- **게임 기록**: 최대 200개 제한 (localStorage 크기 관리)

### 10.3 렌더링 최적화

- **이벤트 위임**: 모든 셀 클릭 → 단일 리스너
- **배치 업데이트**: renderBoard()로 한 번에 모든 셀 업데이트
- **CSS 클래스**: DOM 직접 조작 최소화

---

## 11. 알려진 제약 및 주의사항

### 11.1 변형-보드 크기 호환성

| 변형 | 지원 크기 | 비고 |
|------|---------|------|
| standard | 4, 6, 9, 12, 16 | 모든 크기 |
| diagonal | 4, 6, 9, 12, 16 | UI에선 9만 활성 |
| anti-knight | 9 | 9x9만 |
| anti-king | 9 | 9x9만 |
| even-odd | 9 | 9x9만, extraData 필수 |
| windoku | 9 | 9x9만, 고정 윈도우 위치 |
| killer | 9 | 9x9만, extraData(cages) 필수 |

### 11.2 Service Worker 캐시

```javascript
const CACHE_NAME = 'sudoku-v32'
// 새로운 파일 추가 시:
// 1. PRECACHE_URLS에 경로 추가
// 2. CACHE_NAME 버전 범프 (v32 → v33)
// 3. 기존 캐시 자동 정리 (activate 이벤트)
```

### 11.3 Playwright 테스트 주의

- **Toggle-switch 테스트**: hidden checkbox → `toBeAttached()` + label 클릭
- **셀렉터 충돌**: `[data-difficulty]`는 stats탭과 난이도모달에서 중복 → `#difficulty-modal .difficulty-option` 사용
- **비동기 대기**: 퍼즐 생성 완료 → `await page.waitForNavigation()`

### 11.4 광고 통합

- **Publisher ID**: `pub-XXXXXXXXXXXXXXXX` (플레이스홀더)
- **독 위치**: index.html 4곳, ads.txt 1곳
- **Standalone PWA**: 광고 자동 숨김
- **CORS**: pagead2.googlesyndication.com 바이패스 (SW에서)

---

## 12. 핵심 의존성 및 외부 통합

### 12.1 라이브러리 없음

- **번들러 없음**: 브라우저 ES Module 직접 로드
- **프레임워크 없음**: 바닐라 JavaScript + DOM API
- **빌드 도구 없음**: 개발, 배포 모두 소스 파일 직접 사용

### 12.2 외부 서비스

- **Google AdSense**: 광고 렌더링 (선택적)
- **Web APIs**: Web Audio (사운드), Service Worker (캐시), Vibration (진동)

### 12.3 로컬 리소스

- **폰트**: 시스템 폰트만 사용 (외부 import 없음)
- **이미지**: SVG 인라인 또는 emoji 유니코드
- **CSS 변수**: 모든 색상, 크기를 CSS 변수로 관리

---

## 13. 코드 품질 메트릭

### 13.1 파일 구성

```
src/js/
├─ app.js                     (721줄, 중앙 라우터)
├─ sw.js                      (150줄, 서비스 워커)
├─ game/
│  ├─ board.js                (800줄, 핵심 상태)
│  ├─ input.js                (300줄, 입력 처리)
│  ├─ notes.js                (250줄, 연필자국)
│  ├─ history.js              (200줄, 실행취소)
│  ├─ timer.js                (100줄, 타이머)
│  └─ hints.js                (300줄, 힌트 엔진)
├─ core/
│  ├─ generator.js            (300줄, 퍼즐 생성)
│  ├─ solver.js               (400줄, 백트래킹)
│  ├─ validator.js            (300줄, 검증)
│  ├─ variant-rules.js        (250줄, 변형 레지스트리)
│  ├─ puzzle-worker.js        (600줄, Web Worker)
│  ├─ scorer.js               (120줄, 점수 계산)
│  └─ board-config.js         (50줄, 크기 설정)
├─ ui/
│  ├─ grid.js                 (350줄, 격자 렌더링)
│  ├─ numberpad.js            (150줄, 숫자패드)
│  ├─ highlight.js            (200줄, 강조)
│  ├─ toolbar.js              (150줄, 도구)
│  ├─ animations.js           (150줄, 애니메이션)
│  ├─ confetti.js             (100줄, 축포)
│  └─ time-chart.js           (150줄, 차트)
├─ screens/
│  ├─ game.js                 (500줄)
│  ├─ main.js                 (350줄)
│  ├─ complete.js             (300줄)
│  ├─ profile.js              (200줄)
│  ├─ stats.js                (200줄)
│  ├─ awards.js               (150줄)
│  ├─ settings.js             (250줄)
│  ├─ mode-select.js          (200줄)
│  ├─ daily.js                (150줄)
│  ├─ history.js              (200줄)
│  ├─ ranking.js              (150줄)
│  ├─ tutorial.js             (200줄)
│  └─ print.js                (250줄)
└─ utils/
   ├─ storage.js              (400줄, LocalStorage 래퍼)
   ├─ i18n.js                 (400줄, 번역)
   ├─ xp.js                   (200줄, XP/레벨)
   ├─ achievements.js         (250줄, 업적)
   ├─ titles.js               (150줄, 칭호)
   ├─ sound.js                (200줄, 사운드)
   ├─ constants.js            (50줄, 상수)
   ├─ puzzle-share.js         (120줄, URL 공유)
   ├─ daily-seed.js           (100줄, 일일 시드)
   ├─ weekly-seed.js          (150줄, 주간 시드)
   ├─ export.js               (400줄, PNG/SVG)
   └─ ads.js                  (60줄, AdSense)

총: ~10,000줄 JavaScript
총: ~800줄 CSS (7개 파일)
총: ~300줄 HTML
```

### 13.2 순환 의존성

**없음** (모듈 구조가 계층화됨):
- app.js (최상위)
  ↓ (여러 screens/ 로드)
- screens/* (game.js, main.js, ...)
  ↓ (Board, InputHandler, utils 사용)
- game/, core/, ui/, utils (리프 모듈)

---

## 14. 최근 개선 사항 (커밋 히스토리)

| 커밋 | 날짜 | 변경사항 |
|------|------|---------|
| `42e04b7` | 2026-03-05 | Google AdSense 통합 (+290줄) |
| `462f88b` | 2026-03-05 | 인쇄 모드 변형 선택 (+546줄, 18 테스트) |
| `c52b13b` | 2026-03-04 | 하드코딩 정리 → constants.js (+150줄) |
| `833ddfa` | 2026-03-04 | 23개 기능 + 261 E2E 테스트 (+14823줄) |
| 이전 | 2026-02-28 | 초기 개발 (4x4~16x16 멀티크기 지원) |

---

## 15. 결론

### 15.1 아키텍처 강점

1. **명확한 계층 구조**: 라우터 → 화면 → 게임엔진 → UI
2. **느슨한 결합**: 변형 레지스트리, 이벤트 기반 통신
3. **확장성**: 새로운 변형/테마/화면 추가 용이
4. **성능**: Web Worker, 이벤트 위임, CSS 변수
5. **테스트 가능**: 비즈니스 로직 분리, 427개 E2E 테스트

### 15.2 주요 설계 패턴

- **레지스트리 패턴**: variant-rules.js
- **이벤트 주도**: CustomEvent 기반 화면 간 통신
- **싱글톤**: Board, InputHandler, SoundManager (global app 객체)
- **팩토리**: generatePuzzle(), generateCompleteBoard()
- **빌더**: Notes, History, Stats 초기화

### 15.3 유지보수성

- **단일 책임**: 각 모듈이 명확한 역할
- **문서화**: 상세한 JSDoc 주석
- **명명 규칙**: 일관된 네이밍 (camelCase, _private)
- **스타일 일관성**: prettier 수준의 포맷

### 15.4 향후 개선 방향

1. **TypeScript**: JSDoc → 타입 안정성
2. **컴포넌트 프레임워크**: 화면 상태 관리 강화
3. **국제화 확장**: 중국어, 일본어 지원
4. **오프라인 동기화**: IndexedDB로 더 많은 데이터 저장
5. **모바일 최적화**: 터치 제스처, 홈스크린 앱 아이콘

---

**문서 끝**
