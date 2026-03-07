# Flutter 스도쿠 앱 구현 기술 조사 보고서

> 작성일: 2026-03-05
> 목적: Flutter 기반 스도쿠 리그 앱 개발을 위한 기술 스택, 패턴, 예제 코드 조사

---

## 목차

1. [Riverpod 게임 상태관리 패턴](#1-riverpod-게임-상태관리-패턴)
2. [CustomPainter 그리드 렌더링](#2-custompainter-그리드-렌더링)
3. [Dart Isolate 백그라운드 처리](#3-dart-isolate-백그라운드-처리)
4. [Hive CE 데이터 저장](#4-hive-ce-데이터-저장)
5. [GoRouter 네비게이션](#5-gorouter-네비게이션)
6. [AdMob 통합 실제 사례](#6-admob-통합-실제-사례)
7. [Flutter 게임 앱 아키텍처 사례](#7-flutter-게임-앱-아키텍처-사례)
8. [오픈소스 스도쿠 앱 분석](#8-오픈소스-스도쿠-앱-분석)
9. [애니메이션 구현](#9-애니메이션-구현)
10. [인쇄(PDF) 기능](#10-인쇄pdf-기능)

---

## 1. Riverpod 게임 상태관리 패턴

### 1.1 현재 상태 (Riverpod 3.0 - 2025년 9월 릴리스)

Riverpod 3.0에서 `StateNotifier`, `StateProvider`, `ChangeNotifierProvider`는 **legacy API**로 분류됨. 신규 프로젝트에서는 **Notifier / AsyncNotifier** 사용 권장.

- 참고: [Riverpod 3.0 Released](https://medium.com/@lee645521797/flutter-riverpod-3-0-released-a-major-redesign-of-the-state-management-framework-f7e31f19b179)
- 참고: [Riverpod 공식 문서](https://riverpod.dev/)

### 1.2 Board 상태를 immutable로 관리하는 패턴

```dart
// Board 상태 정의 (immutable - freezed 사용 권장)
@freezed
class BoardState with _$BoardState {
  const factory BoardState({
    required List<List<int>> cells,
    required List<List<int>> solution,
    required Set<int> givenCells,
    required int selectedRow,
    required int selectedCol,
    required int mistakes,
    required bool isCompleted,
    @Default({}) Map<int, Set<int>> notes,
  }) = _BoardState;
}

// Notifier로 상태 관리
@riverpod
class BoardNotifier extends _$BoardNotifier {
  @override
  BoardState build() {
    return BoardState(
      cells: List.generate(9, (_) => List.filled(9, 0)),
      solution: [],
      givenCells: {},
      selectedRow: -1,
      selectedCol: -1,
      mistakes: 0,
      isCompleted: false,
    );
  }

  void selectCell(int row, int col) {
    state = state.copyWith(selectedRow: row, selectedCol: col);
  }

  void inputNumber(int number) {
    if (state.givenCells.contains(state.selectedRow * 9 + state.selectedCol)) return;

    final newCells = List<List<int>>.from(
      state.cells.map((row) => List<int>.from(row)),
    );
    newCells[state.selectedRow][state.selectedCol] = number;

    final isCorrect = state.solution[state.selectedRow][state.selectedCol] == number;
    state = state.copyWith(
      cells: newCells,
      mistakes: isCorrect ? state.mistakes : state.mistakes + 1,
    );
  }
}
```

### 1.3 타이머, 점수, 힌트 등 독립 Provider 분리 패턴

```dart
// 타이머 Provider (autoDispose로 화면 이탈 시 자동 해제)
@riverpod
class GameTimer extends _$GameTimer {
  Timer? _timer;

  @override
  int build() {
    // ref.onDispose로 Timer 정리
    ref.onDispose(() => _timer?.cancel());
    _startTimer();
    return 0;
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      state++;
    });
  }

  void pause() => _timer?.cancel();
  void resume() => _startTimer();
}

// 힌트 Provider (독립적)
@riverpod
class HintNotifier extends _$HintNotifier {
  @override
  int build() => 3; // 초기 힌트 3개

  void useHint() {
    if (state > 0) state--;
  }

  void addHint() => state++;
}

// 점수 Provider
@riverpod
class ScoreNotifier extends _$ScoreNotifier {
  @override
  int build() => 0;

  void addScore(int points) => state += points;
}
```

### 1.4 autoDispose 활용 (게임 화면 전환 시 메모리 해제)

- `@riverpod` 코드 생성 시 기본적으로 autoDispose 적용됨
- 화면을 떠나면 마지막 listener가 제거되어 자동으로 state가 dispose됨
- `ref.onDispose()`로 Timer, StreamSubscription 등의 리소스 정리
- `ref.keepAlive()`로 특정 Provider만 유지 가능 (예: 게임 중 일시정지)

```dart
@riverpod
class GameState extends _$GameState {
  @override
  BoardState build() {
    // 캐시 유지 시간 설정 (잠깐 화면을 벗어나도 유지)
    final link = ref.keepAlive();
    final timer = Timer(const Duration(minutes: 5), link.close);
    ref.onDispose(timer.cancel);

    return BoardState.initial();
  }
}
```

- 참고: [Riverpod Data Caching and Providers Lifecycle](https://codewithandrea.com/articles/flutter-riverpod-data-caching-providers-lifecycle/)
- 참고: [Riverpod autoDispose 공식 문서](https://riverpod.dev/docs/concepts2/auto_dispose)

### 1.5 주의사항

- `ref.watch()`는 위젯의 `build` 메서드에서만 사용
- `ref.read()`는 콜백(onTap 등) 안에서 사용
- Provider 안에서 navigation 로직 넣지 말 것
- `ref.select()`로 특정 필드만 구독하여 불필요한 리빌드 방지
- Riverpod 3.0은 compile-time safety, built-in offline persistence 지원

---

## 2. CustomPainter 그리드 렌더링

### 2.1 스도쿠 그리드 그리기 기본 패턴

```dart
class SudokuGridPainter extends CustomPainter {
  final List<List<int>> cells;
  final List<List<int>> solution;
  final Set<int> givenCells;
  final int selectedRow;
  final int selectedCol;
  final int boardSize;
  final int blockRows;
  final int blockCols;

  SudokuGridPainter({
    required this.cells,
    required this.solution,
    required this.givenCells,
    required this.selectedRow,
    required this.selectedCol,
    this.boardSize = 9,
    this.blockRows = 3,
    this.blockCols = 3,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cellSize = size.width / boardSize;

    // 1. 배경 및 선택된 셀 하이라이트
    _drawHighlights(canvas, cellSize);

    // 2. 격자선 그리기
    _drawGridLines(canvas, size, cellSize);

    // 3. 숫자 그리기
    _drawNumbers(canvas, cellSize);
  }

  void _drawGridLines(Canvas canvas, Size size, double cellSize) {
    final thinPaint = Paint()
      ..color = Colors.grey.shade300
      ..strokeWidth = 1.0;

    final thickPaint = Paint()
      ..color = Colors.black
      ..strokeWidth = 3.0;

    for (int i = 0; i <= boardSize; i++) {
      final isBlockBoundary = i % blockCols == 0;
      final paint = isBlockBoundary ? thickPaint : thinPaint;
      final offset = i * cellSize;

      // 수직선
      canvas.drawLine(Offset(offset, 0), Offset(offset, size.height), paint);
      // 수평선
      canvas.drawLine(Offset(0, offset), Offset(size.width, offset), paint);
    }
  }

  void _drawNumbers(Canvas canvas, double cellSize) {
    for (int row = 0; row < boardSize; row++) {
      for (int col = 0; col < boardSize; col++) {
        final value = cells[row][col];
        if (value == 0) continue;

        final isGiven = givenCells.contains(row * boardSize + col);
        final textPainter = TextPainter(
          text: TextSpan(
            text: value.toString(),
            style: TextStyle(
              color: isGiven ? Colors.black : Colors.blue,
              fontSize: cellSize * 0.55,
              fontWeight: isGiven ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();

        final x = col * cellSize + (cellSize - textPainter.width) / 2;
        final y = row * cellSize + (cellSize - textPainter.height) / 2;
        textPainter.paint(canvas, Offset(x, y));
      }
    }
  }

  void _drawHighlights(Canvas canvas, double cellSize) {
    if (selectedRow < 0 || selectedCol < 0) return;

    final highlightPaint = Paint()
      ..color = Colors.blue.withOpacity(0.15);

    // 선택된 행/열 하이라이트
    for (int i = 0; i < boardSize; i++) {
      canvas.drawRect(
        Rect.fromLTWH(i * cellSize, selectedRow * cellSize, cellSize, cellSize),
        highlightPaint,
      );
      canvas.drawRect(
        Rect.fromLTWH(selectedCol * cellSize, i * cellSize, cellSize, cellSize),
        highlightPaint,
      );
    }

    // 선택된 셀 강조
    final selectedPaint = Paint()
      ..color = Colors.blue.withOpacity(0.3);
    canvas.drawRect(
      Rect.fromLTWH(selectedCol * cellSize, selectedRow * cellSize, cellSize, cellSize),
      selectedPaint,
    );
  }

  @override
  bool shouldRepaint(SudokuGridPainter oldDelegate) {
    return cells != oldDelegate.cells ||
        selectedRow != oldDelegate.selectedRow ||
        selectedCol != oldDelegate.selectedCol;
  }
}
```

### 2.2 터치 이벤트 (GestureDetector + CustomPainter) 연동

```dart
class SudokuBoard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.maxWidth;
        return GestureDetector(
          onTapDown: (details) {
            final cellSize = size / 9;
            final col = (details.localPosition.dx / cellSize).floor();
            final row = (details.localPosition.dy / cellSize).floor();
            if (row >= 0 && row < 9 && col >= 0 && col < 9) {
              ref.read(boardNotifierProvider.notifier).selectCell(row, col);
            }
          },
          child: CustomPaint(
            size: Size(size, size),
            painter: SudokuGridPainter(/* ... */),
          ),
        );
      },
    );
  }
}
```

### 2.3 shouldRepaint 최적화 전략

- **규칙**: 실제로 그리기에 영향을 주는 데이터가 변경된 경우에만 `true` 반환
- `Paint`, `Path` 객체는 `paint()` 메서드 밖에서 미리 생성하여 재사용
- `shouldRepaint()`에서 false를 반환하면 Flutter가 이전 페인팅을 재사용

```dart
@override
bool shouldRepaint(SudokuGridPainter old) {
  // 필수 비교만 수행 — deep equality 비용에 주의
  return !listEquals(cells, old.cells) ||
      selectedRow != old.selectedRow ||
      selectedCol != old.selectedCol ||
      boardSize != old.boardSize;
}
```

### 2.4 큰 그리드(12x12, 16x16) 성능 최적화

- **RepaintBoundary**: `CustomPaint` 위젯을 `RepaintBoundary`로 감싸서 리페인트 범위 제한
- **레이어 분리**: 정적 격자선과 동적 숫자/하이라이트를 별도 `CustomPainter`로 분리
- 16x16 그리드는 256개 셀 — `TextPainter` 생성 비용 최적화 필요
- 변경된 셀만 다시 그리는 partial repaint는 CustomPainter에서 직접 지원하지 않으므로, 레이어 분리가 핵심

```dart
// 정적 격자선 (한 번만 그려짐)
RepaintBoundary(
  child: CustomPaint(
    painter: GridLinesPainter(boardSize: 16, blockRows: 4, blockCols: 4),
  ),
)

// 동적 숫자/하이라이트 (상태 변경 시 재페인트)
CustomPaint(
  painter: CellContentPainter(cells: cells, selected: selected),
)
```

### 2.5 Killer Cage 점선 테두리 Canvas 드로잉

```dart
// dashed_painter 패키지 활용
// pub.dev: https://pub.dev/packages/dashed_painter

void _drawCageBorder(Canvas canvas, List<Offset> cagePath, double cellSize) {
  final paint = Paint()
    ..color = Colors.black54
    ..strokeWidth = 1.5
    ..style = PaintingStyle.stroke;

  final path = Path();
  // cage 경계 path 생성
  for (int i = 0; i < cagePath.length; i++) {
    if (i == 0) {
      path.moveTo(cagePath[i].dx, cagePath[i].dy);
    } else {
      path.lineTo(cagePath[i].dx, cagePath[i].dy);
    }
  }
  path.close();

  // 점선으로 변환 (dash_painter 또는 path_drawing 패키지)
  const DashedPainter(span: 4, step: 8).paint(canvas, path, paint);
}

// cage 합계 표시
void _drawCageSum(Canvas canvas, int sum, double x, double y, double cellSize) {
  final textPainter = TextPainter(
    text: TextSpan(
      text: sum.toString(),
      style: TextStyle(
        fontSize: cellSize * 0.22,
        color: Colors.black87,
        fontWeight: FontWeight.w500,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  textPainter.paint(canvas, Offset(x + 2, y + 1));
}
```

- 참고: [dash_painter](https://github.com/fluttercandies/dash_painter)
- 참고: [dashed_painter 패키지](https://pub.dev/packages/dashed_painter)
- 참고: [Flutter CustomPainter 공식 문서](https://api.flutter.dev/flutter/rendering/CustomPainter-class.html)
- 참고: [Flutter Canvas 가이드](https://blog.codemagic.io/flutter-custom-painter/)

---

## 3. Dart Isolate 백그라운드 처리

### 3.1 Isolate.run() vs compute() 차이점

| 항목 | `Isolate.run()` | `compute()` |
|------|----------------|-------------|
| API | Dart SDK 기본 | Flutter foundation 라이브러리 |
| 인자 | 클로저 (closure) 전달 | 함수 + 단일 인자 |
| 반환 | Future<T> | Future<T> |
| 유연성 | 높음 (클로저 캡처) | 제한적 (top-level/static 함수만) |
| 성능 | 비슷 (내부적으로 동일) | 약간의 오버헤드 |
| 양방향 통신 | 불가 (단발성) | 불가 |
| 사용 시기 | 단순 CPU 작업 | Flutter 프로젝트에서 호환성 필요 시 |

### 3.2 퍼즐 생성을 Isolate로 처리하는 패턴

```dart
// 단순 사용 (Isolate.run)
Future<PuzzleData> generatePuzzle(PuzzleConfig config) async {
  return await Isolate.run(() {
    // CPU 집약적 퍼즐 생성
    final generator = SudokuGenerator(
      boardSize: config.boardSize,
      difficulty: config.difficulty,
      variant: config.variant,
    );
    return generator.generate();
  });
}

// UI에서 사용
class GameScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ElevatedButton(
      onPressed: () async {
        // 로딩 표시
        showLoadingDialog(context);

        final puzzle = await generatePuzzle(PuzzleConfig(
          boardSize: 9,
          difficulty: Difficulty.hard,
          variant: Variant.standard,
        ));

        // 게임 시작
        ref.read(boardNotifierProvider.notifier).loadPuzzle(puzzle);
        Navigator.pop(context); // 로딩 닫기
      },
      child: Text('새 게임'),
    );
  }
}
```

### 3.3 Isolate 간 데이터 전달 (양방향 통신 - 장시간 작업)

```dart
// 장시간 실행되는 Worker Isolate (진행률 보고 포함)
class PuzzleWorker {
  late final Isolate _isolate;
  late final ReceivePort _receivePort;
  late final SendPort _sendPort;

  Future<void> spawn() async {
    _receivePort = ReceivePort();
    _isolate = await Isolate.spawn(
      _workerEntryPoint,
      _receivePort.sendPort,
    );

    // Worker의 SendPort 수신
    _sendPort = await _receivePort.first as SendPort;
  }

  static void _workerEntryPoint(SendPort mainSendPort) {
    final workerReceivePort = ReceivePort();
    mainSendPort.send(workerReceivePort.sendPort);

    workerReceivePort.listen((message) {
      if (message is PuzzleConfig) {
        // 퍼즐 생성 (백트래킹)
        final result = _generateWithProgress(message, mainSendPort);
        mainSendPort.send(PuzzleResult(result));
      }
    });
  }

  static PuzzleData _generateWithProgress(PuzzleConfig config, SendPort port) {
    // 백트래킹 알고리즘
    final board = List.generate(config.boardSize,
      (_) => List.filled(config.boardSize, 0));

    // 풀 솔루션 생성
    _solveSudoku(board, config);

    // 난이도에 따라 셀 제거
    final puzzle = _removeNumbers(board, config.difficulty);

    // 진행률 보고
    port.send(ProgressUpdate(0.5)); // 50%

    // 유일 해 검증
    if (!_hasUniqueSolution(puzzle, config)) {
      return _generateWithProgress(config, port); // 재생성
    }

    port.send(ProgressUpdate(1.0)); // 100%
    return PuzzleData(puzzle: puzzle, solution: board);
  }

  Future<PuzzleData> generate(PuzzleConfig config) async {
    final responsePort = ReceivePort();
    _sendPort.send(config);

    await for (final message in responsePort) {
      if (message is ProgressUpdate) {
        // UI 업데이트
      } else if (message is PuzzleResult) {
        return message.data;
      }
    }
    throw Exception('Worker failed');
  }

  void dispose() {
    _isolate.kill();
    _receivePort.close();
  }
}
```

### 3.4 주의사항

- Isolate 간에는 **메모리를 공유하지 않음** — 모든 데이터는 복사되어 전달
- 변형 규칙(variant-rules) 등 로직은 Isolate 내부에 인라인해야 함 (현재 웹 앱과 동일한 제약)
- Flutter의 `compute()`는 내부적으로 `Isolate.run()`과 동일하게 동작
- 큰 데이터 전달 시 `TransferableTypedData`로 제로카피 전송 가능

- 참고: [Dart Isolates 공식 문서](https://dart.dev/language/isolates)
- 참고: [Flutter Concurrency and Isolates](https://docs.flutter.dev/perf/isolates)
- 참고: [Isolate.run vs compute 비교](https://www.geeksforgeeks.org/difference-between-isolates-and-compute-in-flutter/)

---

## 4. Hive CE 데이터 저장

### 4.1 Hive CE 소개

원래 Hive는 더 이상 유지보수되지 않으며, 커뮤니티가 **hive_ce** (Community Edition)로 이어받음. 기존 Hive에서 hive_ce로 **무중단 마이그레이션** 가능 (동일 Box 이름과 타입 사용 시).

### 4.2 TypeAdapter로 복잡한 객체 직렬화

```dart
// Board 상태 모델
@HiveType(typeId: 0)
class SavedGame extends HiveObject {
  @HiveField(0)
  late List<List<int>> cells;

  @HiveField(1)
  late List<List<int>> solution;

  @HiveField(2)
  late List<int> givenCellIndices;

  @HiveField(3)
  late int elapsedSeconds;

  @HiveField(4)
  late int mistakes;

  @HiveField(5)
  late String difficulty;

  @HiveField(6)
  late String variant;

  @HiveField(7)
  late int boardSize;

  @HiveField(8)
  late Map<int, List<int>> notes; // 셀 인덱스 → 메모 숫자들

  @HiveField(9)
  late DateTime savedAt;

  // Killer 전용 (nullable)
  @HiveField(10)
  List<CageData>? cages;
}

// Cage 데이터
@HiveType(typeId: 1)
class CageData extends HiveObject {
  @HiveField(0)
  late List<int> cellIndices;

  @HiveField(1)
  late int sum;
}
```

### 4.3 Box별 분리 전략

```dart
// Box 초기화
Future<void> initHive() async {
  await Hive.initFlutter();

  // TypeAdapter 등록 (Box 열기 전에!)
  Hive.registerAdapter(SavedGameAdapter());
  Hive.registerAdapter(CageDataAdapter());
  Hive.registerAdapter(GameHistoryAdapter());
  Hive.registerAdapter(AchievementAdapter());

  // Box별 분리
  await Hive.openBox<SavedGame>('currentGame');       // 현재 진행 중 게임
  await Hive.openBox('settings');                      // 설정 (key-value)
  await Hive.openLazyBox<GameHistory>('gameHistory');  // 게임 기록 (LazyBox)
  await Hive.openBox<Achievement>('achievements');     // 업적
  await Hive.openBox('stats');                         // 통계
  await Hive.openBox('userXP');                        // XP/레벨
}
```

| Box 이름 | 타입 | Box vs LazyBox | 이유 |
|----------|------|----------------|------|
| `currentGame` | `Box<SavedGame>` | Box | 빠른 접근 필요, 1개 항목 |
| `settings` | `Box` (dynamic) | Box | 작은 key-value, 즉시 읽기 |
| `gameHistory` | `LazyBox<GameHistory>` | LazyBox | 최대 200개, 메모리 절약 |
| `achievements` | `Box<Achievement>` | Box | 전체 목록 자주 조회 |
| `stats` | `Box` (dynamic) | Box | 작은 데이터 |
| `userXP` | `Box` (dynamic) | Box | 작은 데이터 |

### 4.4 LazyBox vs Box 선택 기준

- **Box**: 데이터가 적거나 앱 시작 시 전체 로드 필요한 경우. 메모리에 전체 키-값 유지.
- **LazyBox**: 데이터가 많거나(게임 히스토리 200개) 특정 키만 접근하는 경우. 키만 메모리에 유지, 값은 필요 시 디스크에서 읽음. 중간 사양 기기에서 시작 시간 최대 35% 개선.

### 4.5 데이터 마이그레이션 패턴

```dart
// 버전 기반 마이그레이션
Future<void> migrateData() async {
  final settingsBox = Hive.box('settings');
  final version = settingsBox.get('dataVersion', defaultValue: 1);

  if (version < 2) {
    // v1 → v2: stats 구조 변경
    final statsBox = Hive.box('stats');
    final oldStats = statsBox.get('gameStats');
    if (oldStats != null) {
      // 변환 로직
      statsBox.put('gameStats', convertedStats);
    }
    settingsBox.put('dataVersion', 2);
  }
}
```

### 4.6 암호화 Box 사용법

```dart
// 암호화 키 생성 및 저장 (flutter_secure_storage 사용)
final secureStorage = FlutterSecureStorage();
var encryptionKey = await secureStorage.read(key: 'hiveKey');

if (encryptionKey == null) {
  final key = Hive.generateSecureKey();
  await secureStorage.write(key: 'hiveKey', value: base64UrlEncode(key));
  encryptionKey = base64UrlEncode(key);
}

final key = base64Url.decode(encryptionKey);
final encryptedBox = await Hive.openBox(
  'secureData',
  encryptionCipher: HiveAesCipher(key),
);
```

- 참고: [Hive CE 마이그레이션](https://dinkomarinac.dev/best-local-database-for-flutter-apps-a-complete-guide)
- 참고: [Hive TypeAdapter 가이드](https://novatovski.medium.com/flutter-hive-complex-objects-in-database-typeadapter-and-how-to-save-objects-3e068717ff4b)
- 참고: [Hive 2025 동향](https://moldstud.com/articles/p-the-future-of-hive-in-flutter-development-trends-and-predictions-for-2025)

---

## 5. GoRouter 네비게이션

### 5.1 스택 기반 네비게이션 (게임 → 완료 → 메인)

```dart
final router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const MainScreen(),
      routes: [
        // 모드 선택
        GoRoute(
          path: 'mode-select',
          builder: (context, state) => const ModeSelectScreen(),
        ),
        // 게임 화면
        GoRoute(
          path: 'game',
          builder: (context, state) {
            final params = state.extra as GameParams;
            return GameScreen(params: params);
          },
          routes: [
            // 완료 화면 (게임의 하위 라우트)
            GoRoute(
              path: 'complete',
              builder: (context, state) {
                final result = state.extra as GameResult;
                return CompleteScreen(result: result);
              },
            ),
          ],
        ),
        // 프로필
        GoRoute(
          path: 'profile',
          builder: (context, state) => const ProfileScreen(),
        ),
        // 게임 기록
        GoRoute(
          path: 'history',
          builder: (context, state) => const HistoryScreen(),
        ),
      ],
    ),
  ],
);
```

### 5.2 파라미터 전달 (난이도, 변형, 보드 크기 등)

```dart
// 방법 1: URL 경로 파라미터
GoRoute(
  path: 'game/:difficulty/:variant/:size',
  builder: (context, state) {
    final difficulty = state.pathParameters['difficulty']!;
    final variant = state.pathParameters['variant']!;
    final size = int.parse(state.pathParameters['size']!);
    return GameScreen(difficulty: difficulty, variant: variant, boardSize: size);
  },
),

// 방법 2: extra 객체 전달 (비직렬화 데이터, 딥링크 불가)
context.push('/game', extra: GameParams(
  difficulty: Difficulty.hard,
  variant: Variant.killer,
  boardSize: 9,
));

// 방법 3: 쿼리 파라미터 (딥링크 지원)
GoRoute(
  path: 'game',
  builder: (context, state) {
    final difficulty = state.uri.queryParameters['difficulty'] ?? 'normal';
    final variant = state.uri.queryParameters['variant'] ?? 'standard';
    return GameScreen(difficulty: difficulty, variant: variant);
  },
),

// 사용: context.push('/game?difficulty=hard&variant=killer&size=9');
```

### 5.3 딥링크 지원 (공유 URL에서 퍼즐 로드)

```dart
GoRoute(
  path: 'puzzle',
  builder: (context, state) {
    final puzzleData = state.uri.queryParameters['data'];
    if (puzzleData != null) {
      // Base64 디코딩하여 퍼즐 로드
      final decoded = decodePuzzle(puzzleData);
      return GameScreen(importedPuzzle: decoded);
    }
    return const MainScreen(); // fallback
  },
),

// 딥링크 URL 예시: https://sudoku-league.app/puzzle?data=eyJib2FyZ...
```

**주의**: GoRouter의 기본 딥링크 동작은 `context.go()`와 동일하여 네비게이션 스택이 유실됨. 스택을 유지하려면 `app_links` 패키지와 조합하여 `context.push()` 방식으로 처리 필요.

### 5.4 ShellRoute로 하단 네비게이션 구성

```dart
// StatefulShellRoute로 각 탭의 네비게이션 스택 독립 유지
StatefulShellRoute.indexedStack(
  builder: (context, state, navigationShell) {
    return ScaffoldWithNavBar(navigationShell: navigationShell);
  },
  branches: [
    StatefulShellBranch(routes: [
      GoRoute(path: '/home', builder: (_, __) => const HomeTab()),
    ]),
    StatefulShellBranch(routes: [
      GoRoute(path: '/stats', builder: (_, __) => const StatsTab()),
    ]),
    StatefulShellBranch(routes: [
      GoRoute(path: '/profile', builder: (_, __) => const ProfileTab()),
    ]),
  ],
),
```

### 5.5 화면 전환 애니메이션 커스터마이징

```dart
GoRoute(
  path: 'game',
  pageBuilder: (context, state) {
    return CustomTransitionPage(
      key: state.pageKey,
      child: GameScreen(params: state.extra as GameParams),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1.0, 0.0),
            end: Offset.zero,
          ).animate(CurvedAnimation(
            parent: animation,
            curve: Curves.easeInOut,
          )),
          child: child,
        );
      },
    );
  },
),
```

- 참고: [go_router 공식 패키지](https://pub.dev/packages/go_router)
- 참고: [Flutter Bottom Navigation with GoRouter](https://codewithandrea.com/articles/flutter-bottom-navigation-bar-nested-routes-gorouter/)
- 참고: [GoRouter Deep Linking](https://ms3byoussef.medium.com/flutter-navigation-using-go-router-deep-linking-and-passing-data-between-screens-e4c9681f4100)

---

## 6. AdMob 통합 실제 사례

### 6.1 기본 설정

```yaml
# pubspec.yaml
dependencies:
  google_mobile_ads: ^5.2.0
```

```dart
// main.dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await MobileAds.instance.initialize();
  runApp(MyApp());
}
```

```xml
<!-- Android: android/app/src/main/AndroidManifest.xml -->
<meta-data
  android:name="com.google.android.gms.ads.APPLICATION_ID"
  android:value="ca-app-pub-XXXXXXXXXXXXXXXX~YYYYYYYYYY"/>
```

```xml
<!-- iOS: ios/Runner/Info.plist -->
<key>GADApplicationIdentifier</key>
<string>ca-app-pub-XXXXXXXXXXXXXXXX~YYYYYYYYYY</string>
```

### 6.2 배너 광고를 화면 하단에 고정하는 패턴

```dart
class BannerAdWidget extends StatefulWidget {
  @override
  State<BannerAdWidget> createState() => _BannerAdWidgetState();
}

class _BannerAdWidgetState extends State<BannerAdWidget> {
  BannerAd? _bannerAd;
  bool _isLoaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadAd();
  }

  void _loadAd() {
    final size = AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(
      MediaQuery.of(context).size.width.truncate(),
    );

    _bannerAd = BannerAd(
      adUnitId: 'ca-app-pub-3940256099942544/9214589741', // 테스트 ID
      size: size ?? AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) => setState(() => _isLoaded = true),
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          setState(() => _isLoaded = false);
        },
      ),
    )..load();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isLoaded || _bannerAd == null) return const SizedBox.shrink();
    return SizedBox(
      width: _bannerAd!.size.width.toDouble(),
      height: _bannerAd!.size.height.toDouble(),
      child: AdWidget(ad: _bannerAd!),
    );
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }
}
```

### 6.3 전면 광고 (Interstitial) - 게임 완료 시

```dart
class InterstitialAdManager {
  InterstitialAd? _interstitialAd;

  void loadAd() {
    InterstitialAd.load(
      adUnitId: 'ca-app-pub-3940256099942544/1033173712', // 테스트 ID
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _interstitialAd = ad,
        onAdFailedToLoad: (error) => _interstitialAd = null,
      ),
    );
  }

  void showAdOnGameComplete(VoidCallback onDismissed) {
    if (_interstitialAd != null) {
      _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) {
          ad.dispose();
          onDismissed();
          loadAd(); // 다음 광고 미리 로드
        },
        onAdFailedToShowFullScreenContent: (ad, error) {
          ad.dispose();
          onDismissed();
          loadAd();
        },
      );
      _interstitialAd!.show();
    } else {
      onDismissed(); // 광고 없으면 바로 진행
    }
  }
}
```

### 6.4 보상형 광고 (Rewarded) - 힌트 추가 획득

```dart
class RewardedAdManager {
  RewardedAd? _rewardedAd;

  void loadAd() {
    RewardedAd.load(
      adUnitId: 'ca-app-pub-3940256099942544/5224354917', // 테스트 ID
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) => _rewardedAd = ad,
        onAdFailedToLoad: (error) => _rewardedAd = null,
      ),
    );
  }

  bool get isLoaded => _rewardedAd != null;

  void showAdForHint(Function(int) onRewarded) {
    if (_rewardedAd == null) return;

    _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        loadAd(); // 다음 광고 준비
      },
    );

    _rewardedAd!.show(
      onUserEarnedReward: (ad, reward) {
        onRewarded(reward.amount.toInt()); // 힌트 1개 추가
      },
    );
  }
}

// UI에서 사용
TextButton(
  onPressed: rewardedAdManager.isLoaded
    ? () => rewardedAdManager.showAdForHint((amount) {
        ref.read(hintNotifierProvider.notifier).addHint();
      })
    : null,
  child: Text('광고 보고 힌트 받기'),
)
```

### 6.5 GDPR/CCPA 동의 관리 (UMP SDK)

```dart
// 앱 시작 시 동의 정보 업데이트
Future<void> initConsent() async {
  final params = ConsentRequestParameters();

  ConsentInformation.instance.requestConsentInfoUpdate(
    params,
    () async {
      // 동의 폼 표시 필요 시
      if (await ConsentInformation.instance.isConsentFormAvailable()) {
        _showConsentForm();
      }
    },
    (error) {
      // 에러 처리 — 광고를 제한적으로 표시
    },
  );
}

void _showConsentForm() {
  ConsentForm.loadAndShowConsentFormIfRequired((error) {
    if (error != null) {
      // 에러 로그
    }
    // 동의 결과에 따라 광고 로드
    if (ConsentInformation.instance.canRequestAds()) {
      _loadAds();
    }
  });
}
```

### 6.6 테스트 광고 ID

| 광고 형식 | Android 테스트 ID | iOS 테스트 ID |
|----------|------------------|--------------|
| Banner | `ca-app-pub-3940256099942544/9214589741` | `ca-app-pub-3940256099942544/2435281174` |
| Interstitial | `ca-app-pub-3940256099942544/1033173712` | `ca-app-pub-3940256099942544/4411468910` |
| Rewarded | `ca-app-pub-3940256099942544/5224354917` | `ca-app-pub-3940256099942544/1712485313` |

- 참고: [Google AdMob Flutter Codelab](https://codelabs.developers.google.com/codelabs/admob-ads-in-flutter)
- 참고: [google_mobile_ads 패키지](https://pub.dev/packages/google_mobile_ads)
- 참고: [UMP SDK Flutter 설정](https://developers.google.com/admob/flutter/privacy)
- 참고: [Rewarded Ads 공식 가이드](https://developers.google.com/admob/flutter/rewarded)

---

## 7. Flutter 게임 앱 아키텍처 사례

### 7.1 이벤트 기반 게임 아키텍처 (게임 루프 없음)

스도쿠 같은 퍼즐 게임은 "게임 루프" 없이 **이벤트 기반**으로 동작. Flutter 공식 Casual Games Toolkit에서도 이 패턴을 권장.

```
[사용자 탭] → [GestureDetector] → [Notifier.method()] → [state 변경]
    → [ref.watch()] → [위젯 리빌드] → [CustomPainter 리페인트]
```

핵심 원칙:
- **게임 로직은 Provider/Notifier에 집중** (테스트 용이)
- **UI는 Consumer 위젯으로 상태 구독** (반응형)
- **사이드 이펙트(사운드, 진동)는 ref.listen()으로 처리**

```dart
// 사이드 이펙트: 정답/오답 시 사운드 재생
ref.listen<BoardState>(boardNotifierProvider, (prev, next) {
  if (next.lastAction == CellAction.correct) {
    SoundManager.play(SoundEffect.correct);
  } else if (next.lastAction == CellAction.wrong) {
    SoundManager.play(SoundEffect.wrong);
    HapticFeedback.mediumImpact();
  }
});
```

### 7.2 오프라인 퍼스트 아키텍처 패턴

Flutter 공식 문서에서 제안하는 오프라인 퍼스트 패턴:

```
[UI Layer]  →  [Repository Layer]  →  [Local Data Source (Hive)]
                                   →  [Remote Data Source (Firebase)] (선택)
```

- Repository가 로컬/리모트 소스를 통합
- 로컬 데이터를 우선 반환하고, 네트워크가 있으면 동기화
- 퍼즐 게임은 기본적으로 완전 오프라인이므로 Local Data Source만으로 충분

- 참고: [Flutter Offline-first Support](https://docs.flutter.dev/app-architecture/design-patterns/offline-first)
- 참고: [Flutter Casual Games Toolkit](https://docs.flutter.dev/resources/games-toolkit)

### 7.3 업적/칭호 시스템 구현 패턴

```dart
// 업적 정의
enum AchievementType {
  firstWin,          // 첫 승리
  speedRunner,       // 5분 이내 클리어
  perfectGame,       // 실수 0
  streak7Days,       // 7일 연속
  master100,         // 마스터 난이도 100판
  allVariants,       // 모든 변형 클리어
}

@freezed
class Achievement with _$Achievement {
  const factory Achievement({
    required AchievementType type,
    required String name,
    required String description,
    required bool unlocked,
    DateTime? unlockedAt,
    int? progress,
    int? target,
  }) = _Achievement;
}

// 업적 체크 Provider
@riverpod
class AchievementChecker extends _$AchievementChecker {
  @override
  List<Achievement> build() {
    return _loadAchievements();
  }

  void checkAfterGame(GameResult result) {
    final newlyUnlocked = <Achievement>[];

    // 첫 승리
    if (!_isUnlocked(AchievementType.firstWin)) {
      _unlock(AchievementType.firstWin);
      newlyUnlocked.add(/*...*/);
    }

    // 퍼펙트 게임
    if (result.mistakes == 0 && !_isUnlocked(AchievementType.perfectGame)) {
      _unlock(AchievementType.perfectGame);
      newlyUnlocked.add(/*...*/);
    }

    // 새로 달성된 업적 알림
    for (final achievement in newlyUnlocked) {
      ref.read(achievementNotificationProvider.notifier)
        .show(achievement);
    }
  }
}
```

### 7.4 XP/레벨 시스템 구현 패턴

```dart
// XP 계산 로직
class XPCalculator {
  static const Map<String, int> baseXP = {
    'easy': 20,
    'normal': 40,
    'hard': 70,
    'expert': 100,
    'master': 150,
  };

  static const Map<String, double> multipliers = {
    'noMistakes': 1.5,      // 실수 0
    'noHints': 1.3,          // 힌트 미사용
    'speedBonus': 1.2,       // 빠른 클리어
    'dailyChallenge': 2.0,   // 일일 도전
  };

  static int calculate(GameResult result) {
    double xp = (baseXP[result.difficulty] ?? 40).toDouble();

    if (result.mistakes == 0) xp *= multipliers['noMistakes']!;
    if (result.hintsUsed == 0) xp *= multipliers['noHints']!;
    if (result.isSpeedClear) xp *= multipliers['speedBonus']!;

    return xp.round();
  }
}

// 레벨 계산 (이차 성장)
int getLevelFromXP(int totalXP) {
  // level = floor(sqrt(totalXP / 50))
  // 레벨 1: 0~49 XP, 레벨 2: 50~199 XP, 레벨 3: 200~449 XP...
  return (sqrt(totalXP / 50)).floor().clamp(1, 99);
}
```

- 참고: [Flutter 게임 업적/리더보드 가이드](https://docs.flutter.dev/cookbook/games/achievements-leaderboard)
- 참고: [games_services 패키지](https://pub.dev/packages/games_services)
- 참고: [Flutter 앱 아키텍처 가이드](https://docs.flutter.dev/app-architecture/guide)

---

## 8. 오픈소스 스도쿠 앱 분석

### 8.1 주요 프로젝트 목록

| 프로젝트 | GitHub URL | 특징 |
|----------|-----------|------|
| **sudoku-flutter** (einsitang) | [github.com/einsitang/sudoku-flutter](https://github.com/einsitang/sudoku-flutter) | AI/ML 스도쿠 감지 및 풀이, 카메라 기능, 적극 개발 중 |
| **FOSS Sudoku** (TheSunCat) | [github.com/TheSunCat/Sudoku](https://github.com/TheSunCat/Sudoku) | 완전 FOSS, 깔끔한 UI |
| **Flutter-Sudoku** (VarunS2002) | [github.com/VarunS2002/Flutter-Sudoku](https://github.com/VarunS2002/Flutter-Sudoku) | 풀 기능, Android/iOS/Web/Desktop 크로스플랫폼, PWA 지원 |
| **Sudoku** (KalilDev) | [github.com/kalildev/sudoku](https://github.com/kalildev/sudoku) | 아름다운 커스텀 UI, Material Design |
| **Sudoku** (thisissandipp) | [github.com/thisissandipp/sudoku](https://github.com/thisissandipp/sudoku) | Flutter + Genkit(Gemini AI) + Firebase |
| **sudoku** (asserty308) | [github.com/asserty308/sudoku](https://github.com/asserty308/sudoku) | 심플한 구현, 학습용 |

### 8.2 아키텍처 특징 분석

**Flutter-Sudoku (VarunS2002)** — 가장 풀 기능에 가까움:
- 크로스플랫폼 (Android, iOS, Web, Windows, Linux, macOS)
- 난이도 선택, 힌트, 메모, 실수 카운트
- Provider 기반 상태관리
- SharedPreferences로 게임 저장

**sudoku-flutter (einsitang)** — AI 통합:
- TensorFlow Lite로 스도쿠 이미지 인식
- 카메라로 퍼즐 스캔 후 자동 풀이
- 독자적인 퍼즐 생성 알고리즘

**Sudoku (thisissandipp)** — 최신 기술 스택:
- Genkit(Gemini AI)으로 힌트 생성
- Firebase 백엔드 통합
- Material Design 3

### 8.3 우리 프로젝트에 참고할 수 있는 패턴

1. **Flutter-Sudoku**: 크로스플랫폼 빌드 설정, PWA 매니페스트 구성
2. **einsitang/sudoku-flutter**: 카메라 기반 퍼즐 가져오기 (향후 기능)
3. **KalilDev/sudoku**: CustomPainter 기반 그리드 렌더링 참고
4. **공통 패턴**: 대부분 9x9 전용이므로 다중 보드 크기(4~16) 지원은 차별화 포인트

- 참고: [GitHub sudoku 토픽](https://github.com/topics/sudoku)
- 참고: [awesome-open-source-flutter-apps](https://github.com/fluttergems/awesome-open-source-flutter-apps)

---

## 9. 애니메이션 구현

### 9.1 Implicit vs Explicit Animation

| 구분 | Implicit Animation | Explicit Animation |
|------|-------------------|-------------------|
| 제어 방식 | 대상 값만 변경하면 자동 애니메이션 | AnimationController 수동 제어 |
| 복잡도 | 낮음 | 높음 |
| 대표 위젯 | AnimatedContainer, AnimatedScale, AnimatedOpacity | ScaleTransition, SlideTransition, FadeTransition |
| 사용 시기 | 단순 속성 변경 | 복잡한 타이밍, 시퀀스, 반복 |

### 9.2 셀 입력 바운스 효과 (AnimatedScale)

```dart
class BounceCell extends StatefulWidget {
  final Widget child;
  final bool trigger; // 새 입력 시 true

  @override
  State<BounceCell> createState() => _BounceCellState();
}

class _BounceCellState extends State<BounceCell>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scale = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.3), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.3, end: 1.0), weight: 50),
    ]).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void didUpdateWidget(BounceCell old) {
    super.didUpdateWidget(old);
    if (widget.trigger && !old.trigger) {
      _controller.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(scale: _scale, child: widget.child);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
```

### 9.3 셀 웨이브 완료 애니메이션 (Staggered Animation)

```dart
class CompletionWave extends StatefulWidget {
  final int boardSize;

  @override
  State<CompletionWave> createState() => _CompletionWaveState();
}

class _CompletionWaveState extends State<CompletionWave>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..forward();
  }

  @override
  Widget build(BuildContext context) {
    final totalCells = widget.boardSize * widget.boardSize;

    return GridView.builder(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: widget.boardSize,
      ),
      itemCount: totalCells,
      itemBuilder: (context, index) {
        final row = index ~/ widget.boardSize;
        final col = index % widget.boardSize;
        // 좌상단에서 우하단으로 시차 (stagger)
        final delay = (row + col) / (widget.boardSize * 2);

        final animation = CurvedAnimation(
          parent: _controller,
          curve: Interval(
            delay * 0.6,          // 시작 시점
            delay * 0.6 + 0.4,    // 종료 시점
            curve: Curves.easeOut,
          ),
        );

        return ScaleTransition(
          scale: Tween(begin: 0.0, end: 1.0).animate(animation),
          child: Container(
            color: Colors.green.withOpacity(0.3),
            child: Center(child: Text('${index + 1}')),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
```

### 9.4 컨페티 효과

```dart
// confetti 패키지 사용
// pub.dev: https://pub.dev/packages/confetti

class GameCompleteScreen extends StatefulWidget {
  @override
  State<GameCompleteScreen> createState() => _GameCompleteScreenState();
}

class _GameCompleteScreenState extends State<GameCompleteScreen> {
  late final ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
    _confettiController.play(); // 화면 진입 시 자동 실행
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // 게임 결과 UI...

        // 컨페티 오버레이
        Align(
          alignment: Alignment.topCenter,
          child: ConfettiWidget(
            confettiController: _confettiController,
            blastDirectionality: BlastDirectionality.explosive,
            numberOfParticles: 50,
            maxBlastForce: 40,
            minBlastForce: 10,
            emissionFrequency: 0.05,
            gravity: 0.2,
            colors: const [
              Colors.red, Colors.blue, Colors.green,
              Colors.yellow, Colors.purple, Colors.orange,
            ],
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }
}
```

### 9.5 Lottie 애니메이션 활용

```dart
// lottie 패키지 사용
// pub.dev: https://pub.dev/packages/lottie

// 로딩 화면
Lottie.asset(
  'assets/animations/loading_puzzle.json',
  width: 200,
  height: 200,
  fit: BoxFit.contain,
);

// 업적 달성 (한 번만 재생)
class AchievementAnimation extends StatefulWidget {
  @override
  State<AchievementAnimation> createState() => _AchievementAnimationState();
}

class _AchievementAnimationState extends State<AchievementAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Lottie.asset(
      'assets/animations/achievement_unlock.json',
      controller: _controller,
      onLoaded: (composition) {
        _controller
          ..duration = composition.duration
          ..forward(); // 한 번만 재생
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
```

**Lottie 장단점**:
- 장점: 디자이너가 After Effects로 만든 복잡한 애니메이션을 그대로 사용 가능, 파일 크기 작음
- 단점: 런타임에 JSON 파싱 필요, 매우 복잡한 애니메이션은 성능 이슈 가능
- 무료 애니메이션: [LottieFiles](https://lottiefiles.com/free-animations/flutter)

- 참고: [Flutter Implicit Animations](https://docs.flutter.dev/ui/animations/implicit-animations)
- 참고: [Flutter Staggered Animations](https://docs.flutter.dev/ui/animations/staggered-animations)
- 참고: [confetti 패키지](https://pub.dev/packages/confetti)
- 참고: [lottie 패키지](https://pub.dev/packages/lottie)

---

## 10. 인쇄(PDF) 기능

### 10.1 주요 PDF 패키지 비교

| 패키지 | 특징 | 라이선스 |
|--------|------|---------|
| **pdf** (DavBfr) | 순수 Dart, 커스텀 드로잉 자유도 높음 | Apache 2.0 |
| **printing** (DavBfr) | pdf 패키지 기반 미리보기/인쇄/공유 | Apache 2.0 |
| **syncfusion_flutter_pdf** | PdfGrid 테이블, 풍부한 API | Community 무료 |

### 10.2 스도쿠 그리드를 PDF로 렌더링

```dart
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

Future<Uint8List> generateSudokuPdf({
  required List<List<int>> puzzle,
  required int boardSize,
  required int blockRows,
  required int blockCols,
  String? title,
  bool showAnswer = false,
  List<List<int>>? solution,
}) async {
  final pdf = pw.Document();

  pdf.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      build: (pw.Context context) {
        return pw.Column(
          children: [
            if (title != null)
              pw.Text(title, style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 20),
            _buildSudokuGrid(puzzle, boardSize, blockRows, blockCols),
            if (showAnswer && solution != null) ...[
              pw.SizedBox(height: 30),
              pw.Text('모범답안', style: pw.TextStyle(fontSize: 14)),
              pw.SizedBox(height: 10),
              _buildSudokuGrid(solution, boardSize, blockRows, blockCols, isAnswer: true),
            ],
          ],
        );
      },
    ),
  );

  return pdf.save();
}

pw.Widget _buildSudokuGrid(
  List<List<int>> grid,
  int boardSize,
  int blockRows,
  int blockCols, {
  bool isAnswer = false,
}) {
  final cellSize = isAnswer ? 25.0 : 40.0;

  return pw.Table(
    border: pw.TableBorder.all(width: 0.5),
    children: List.generate(boardSize, (row) {
      return pw.TableRow(
        children: List.generate(boardSize, (col) {
          final value = grid[row][col];
          return pw.Container(
            width: cellSize,
            height: cellSize,
            alignment: pw.Alignment.center,
            decoration: pw.BoxDecoration(
              border: _getCellBorder(row, col, boardSize, blockRows, blockCols),
            ),
            child: value != 0
                ? pw.Text(
                    value.toString(),
                    style: pw.TextStyle(fontSize: cellSize * 0.5),
                  )
                : pw.SizedBox(),
          );
        }),
      );
    }),
  );
}

// 블록 경계선에 두꺼운 테두리 적용
pw.BoxDecoration _getCellBorder(
  int row, int col, int boardSize, int blockRows, int blockCols,
) {
  return pw.BoxDecoration(
    border: pw.Border(
      top: pw.BorderSide(width: row % blockRows == 0 ? 2.0 : 0.5),
      left: pw.BorderSide(width: col % blockCols == 0 ? 2.0 : 0.5),
      bottom: pw.BorderSide(width: row == boardSize - 1 ? 2.0 : 0.5),
      right: pw.BorderSide(width: col == boardSize - 1 ? 2.0 : 0.5),
    ),
  );
}
```

### 10.3 인쇄 레이아웃 (다중 퍼즐)

```dart
// 1페이지에 4퍼즐 배치
pw.Widget _buildFourPuzzlesLayout(List<List<List<int>>> puzzles) {
  return pw.GridView(
    crossAxisCount: 2,
    crossAxisSpacing: 20,
    mainAxisSpacing: 20,
    children: puzzles.map((puzzle) {
      return _buildSudokuGrid(puzzle, 9, 3, 3);
    }).toList(),
  );
}

// 1페이지에 2퍼즐 배치 (세로)
pw.Widget _buildTwoPuzzlesLayout(List<List<List<int>>> puzzles) {
  return pw.Column(
    mainAxisAlignment: pw.MainAxisAlignment.spaceEvenly,
    children: puzzles.map((puzzle) {
      return _buildSudokuGrid(puzzle, 9, 3, 3);
    }).toList(),
  );
}
```

### 10.4 PDF 공유/인쇄 (printing 패키지)

```dart
// 인쇄 미리보기 표시
void showPrintPreview(BuildContext context, List<List<int>> puzzle) {
  Navigator.push(context, MaterialPageRoute(
    builder: (context) => Scaffold(
      appBar: AppBar(title: const Text('인쇄 미리보기')),
      body: PdfPreview(
        build: (format) => generateSudokuPdf(
          puzzle: puzzle,
          boardSize: 9,
          blockRows: 3,
          blockCols: 3,
          title: '스도쿠 리그',
        ),
        canChangeOrientation: false,
        canChangePageFormat: false,
        allowPrinting: true,
        allowSharing: true,
      ),
    ),
  ));
}

// 직접 인쇄
Future<void> printSudoku(List<List<int>> puzzle) async {
  await Printing.layoutPdf(
    onLayout: (format) => generateSudokuPdf(
      puzzle: puzzle,
      boardSize: 9,
      blockRows: 3,
      blockCols: 3,
    ),
  );
}

// PDF 공유
Future<void> shareSudokuPdf(List<List<int>> puzzle) async {
  final pdfData = await generateSudokuPdf(
    puzzle: puzzle,
    boardSize: 9,
    blockRows: 3,
    blockCols: 3,
    title: '스도쿠 리그 퍼즐',
  );

  await Printing.sharePdf(bytes: pdfData, filename: 'sudoku_puzzle.pdf');
}
```

### 10.5 변형별 PDF 렌더링 주의사항

| 변형 | PDF 렌더링 필요 요소 |
|------|---------------------|
| Standard | 기본 격자선 + 숫자 |
| Diagonal | 대각선 배경 음영 or 선 |
| Even-Odd | 짝수/홀수 셀 배경색 구분 |
| Windoku | 추가 3x3 영역 배경 음영 |
| Killer | 점선 cage 테두리 + 합계 텍스트 |
| Anti-Knight/King | 규칙 텍스트 표시 (시각적 차이 적음) |

- 참고: [pdf 패키지](https://pub.dev/packages/pdf)
- 참고: [printing 패키지](https://pub.dev/packages/printing)
- 참고: [Syncfusion Flutter PDF](https://pub.dev/packages/syncfusion_flutter_pdf)
- 참고: [Flutter PDF 생성 가이드](https://blog.logrocket.com/how-create-pdfs-flutter/)

---

## 종합 기술 스택 요약

| 영역 | 추천 기술 | 패키지/도구 |
|------|----------|------------|
| 상태관리 | Riverpod 3.0 + freezed | `flutter_riverpod`, `riverpod_annotation`, `freezed` |
| 그리드 렌더링 | CustomPainter + GestureDetector | Flutter 내장 |
| 백그라운드 처리 | Isolate.run() / compute() | Dart SDK 내장 |
| 로컬 저장 | Hive CE | `hive_ce`, `hive_ce_flutter`, `hive_ce_generator` |
| 네비게이션 | GoRouter + StatefulShellRoute | `go_router` |
| 광고 | Google AdMob | `google_mobile_ads` |
| 애니메이션 | Implicit + Explicit + confetti | `confetti`, `lottie` |
| PDF | pdf + printing | `pdf`, `printing` |
| 점선 드로잉 | dashed_painter | `dashed_painter` |
| 코드 생성 | build_runner | `build_runner`, `riverpod_generator`, `freezed_annotation` |
| 사운드 | audioplayers 또는 just_audio | `audioplayers` |
| 공유 | share_plus | `share_plus` |
