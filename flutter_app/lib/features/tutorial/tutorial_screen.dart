/// Tutorial Screen
///
/// StatefulWidget implementing a 4x4 interactive sudoku tutorial.
/// 5 steps: row rule, column rule, block rule, combined practice, completion.
/// Each step has a targetCell, hint, and number input validation.

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

// ---------------------------------------------------------------------------
// Tutorial step data
// ---------------------------------------------------------------------------

class _TutorialStep {
  final String title;
  final String description;
  final List<List<int>>? board;
  final List<List<int>>? solution;
  final ({int row, int col})? targetCell;
  final int? targetValue;
  final String? hint;
  final bool isComplete;

  const _TutorialStep({
    required this.title,
    required this.description,
    this.board,
    this.solution,
    this.targetCell,
    this.targetValue,
    this.hint,
    this.isComplete = false,
  });
}

const _steps = <_TutorialStep>[
  _TutorialStep(
    title: '행 규칙',
    description: '각 행에는 1~4가 한 번씩만 들어갑니다.\n빈 칸에 빠진 숫자를 찾아보세요.',
    board: [
      [1, 0, 3, 4],
      [3, 4, 1, 2],
      [2, 3, 4, 1],
      [4, 1, 2, 3],
    ],
    solution: [
      [1, 2, 3, 4],
      [3, 4, 1, 2],
      [2, 3, 4, 1],
      [4, 1, 2, 3],
    ],
    targetCell: (row: 0, col: 1),
    targetValue: 2,
    hint: '첫 번째 행에 1, 3, 4가 있습니다. 빠진 숫자는?',
  ),
  _TutorialStep(
    title: '열 규칙',
    description: '각 열에도 1~4가 한 번씩만 들어갑니다.',
    board: [
      [1, 2, 3, 4],
      [3, 4, 0, 2],
      [2, 3, 4, 1],
      [4, 1, 2, 3],
    ],
    solution: [
      [1, 2, 3, 4],
      [3, 4, 1, 2],
      [2, 3, 4, 1],
      [4, 1, 2, 3],
    ],
    targetCell: (row: 1, col: 2),
    targetValue: 1,
    hint: '세 번째 열을 보세요: 3, ?, 4, 2. 빠진 숫자는?',
  ),
  _TutorialStep(
    title: '블록 규칙',
    description: '각 2x2 블록에도 1~4가 한 번씩만 들어갑니다.',
    board: [
      [1, 2, 3, 4],
      [3, 4, 1, 2],
      [2, 3, 4, 0],
      [4, 1, 2, 3],
    ],
    solution: [
      [1, 2, 3, 4],
      [3, 4, 1, 2],
      [2, 3, 4, 1],
      [4, 1, 2, 3],
    ],
    targetCell: (row: 2, col: 3),
    targetValue: 1,
    hint: '오른쪽 아래 블록: 4, ?, 2, 3. 빠진 숫자는?',
  ),
  _TutorialStep(
    title: '종합 연습',
    description: '행, 열, 블록을 모두 살펴보고 빈 칸을 채워보세요.',
    board: [
      [0, 2, 3, 4],
      [3, 4, 1, 2],
      [2, 3, 4, 1],
      [4, 1, 2, 3],
    ],
    solution: [
      [1, 2, 3, 4],
      [3, 4, 1, 2],
      [2, 3, 4, 1],
      [4, 1, 2, 3],
    ],
    targetCell: (row: 0, col: 0),
    targetValue: 1,
    hint: '행, 열, 블록 규칙을 모두 적용해보세요!',
  ),
  _TutorialStep(
    title: '튜토리얼 완료!',
    description: '스도쿠의 기본 규칙을 모두 배웠습니다.\n이제 게임을 시작해보세요!',
    isComplete: true,
  ),
];

// ---------------------------------------------------------------------------
// Tutorial screen
// ---------------------------------------------------------------------------

class TutorialScreen extends StatefulWidget {
  const TutorialScreen({super.key});

  @override
  State<TutorialScreen> createState() => _TutorialScreenState();
}

class _TutorialScreenState extends State<TutorialScreen>
    with SingleTickerProviderStateMixin {
  int _currentStep = 0;
  bool _answered = false;
  bool _shaking = false;

  _TutorialStep get _step => _steps[_currentStep];

  void _handleInput(int num) {
    if (_answered || _step.isComplete) return;

    if (num == _step.targetValue) {
      setState(() => _answered = true);
      Future.delayed(const Duration(milliseconds: 700), () {
        if (!mounted) return;
        setState(() {
          _currentStep++;
          _answered = false;
        });
      });
    } else {
      setState(() => _shaking = true);
      Future.delayed(const Duration(milliseconds: 400), () {
        if (!mounted) return;
        setState(() => _shaking = false);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('플레이 방법'),
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: const Text('건너뛰기'),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Progress indicator
            _ProgressBar(
                current: _currentStep, total: _steps.length),
            const SizedBox(height: 8),

            // Content
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: _step.isComplete
                    ? _CompletionView(key: const ValueKey('complete'))
                    : _StepView(
                        key: ValueKey(_currentStep),
                        step: _step,
                        answered: _answered,
                        shaking: _shaking,
                        onInput: _handleInput,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Progress bar
// ---------------------------------------------------------------------------

class _ProgressBar extends StatelessWidget {
  final int current;
  final int total;

  const _ProgressBar({required this.current, required this.total});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('단계 ${current + 1} / $total',
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w500)),
              Text('${((current / total) * 100).round()}%',
                  style: const TextStyle(fontSize: 13)),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: current / total,
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Step view (board + hint + numberpad)
// ---------------------------------------------------------------------------

class _StepView extends StatelessWidget {
  final _TutorialStep step;
  final bool answered;
  final bool shaking;
  final ValueChanged<int> onInput;

  const _StepView({
    super.key,
    required this.step,
    required this.answered,
    required this.shaking,
    required this.onInput,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          // Title & description
          Text(step.title,
              style: const TextStyle(
                  fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(step.description,
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 14,
                  color: Theme.of(context).textTheme.bodySmall?.color)),
          const SizedBox(height: 24),

          // 4x4 grid
          if (step.board != null) _buildGrid(context),
          const SizedBox(height: 16),

          // Hint box
          if (step.hint != null) _buildHint(context),
          const SizedBox(height: 20),

          // Number pad
          _buildNumberPad(context),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildGrid(BuildContext context) {
    const boardSize = 4;
    final screenWidth = MediaQuery.of(context).size.width;
    final cellSize = ((screenWidth - 80) / boardSize).clamp(48.0, 72.0);
    final gridSize = cellSize * boardSize;

    return Center(
      child: Container(
        width: gridSize + 4,
        height: gridSize + 4,
        decoration: BoxDecoration(
          border: Border.all(
            color: Theme.of(context).colorScheme.outline,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(4),
        ),
        child: GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: boardSize,
          ),
          itemCount: boardSize * boardSize,
          itemBuilder: (context, index) {
            final r = index ~/ boardSize;
            final c = index % boardSize;
            return _buildCell(context, r, c, cellSize);
          },
        ),
      ),
    );
  }

  Widget _buildCell(BuildContext context, int r, int c, double cellSize) {
    final val = step.board![r][c];
    final isTarget =
        step.targetCell != null &&
        step.targetCell!.row == r &&
        step.targetCell!.col == c;
    final isGiven = val > 0;

    // Determine display value
    String displayText = '';
    if (isGiven) {
      displayText = '$val';
    } else if (isTarget && answered) {
      displayText = '${step.targetValue}';
    }

    // Cell color
    Color bgColor;
    if (isTarget && answered) {
      bgColor = Colors.green.withAlpha(40);
    } else if (isTarget) {
      bgColor = Theme.of(context).colorScheme.primaryContainer;
    } else {
      bgColor = Colors.transparent;
    }

    // Block borders (2x2)
    final borderSide = BorderSide(
        color: Theme.of(context).colorScheme.outline.withAlpha(60));
    final boldBorder = BorderSide(
        color: Theme.of(context).colorScheme.outline, width: 2);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: bgColor,
        border: Border(
          top: r == 2 ? boldBorder : borderSide,
          left: c == 2 ? boldBorder : borderSide,
          right: c == 3 ? BorderSide.none : borderSide,
          bottom: r == 3 ? BorderSide.none : borderSide,
        ),
      ),
      child: Center(
        child: AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 200),
          style: TextStyle(
            fontSize: cellSize * 0.4,
            fontWeight: isGiven ? FontWeight.bold : FontWeight.w500,
            color: isTarget && answered
                ? Colors.green
                : isGiven
                    ? Theme.of(context).textTheme.bodyLarge?.color
                    : Theme.of(context).colorScheme.primary,
          ),
          child: isTarget && shaking
              ? TweenAnimationBuilder<double>(
                  tween: Tween(begin: -4, end: 4),
                  duration: const Duration(milliseconds: 80),
                  builder: (_, val, child) =>
                      Transform.translate(offset: Offset(val, 0), child: child),
                  child: Text(displayText),
                )
              : Text(displayText),
        ),
      ),
    );
  }

  Widget _buildHint(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.lightbulb_outline, size: 20,
              color: Theme.of(context).colorScheme.onSecondaryContainer),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              step.hint!,
              style: TextStyle(
                fontSize: 13,
                color: Theme.of(context).colorScheme.onSecondaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNumberPad(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(4, (i) {
        final num = i + 1;
        final isAnswer = num == step.targetValue;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: SizedBox(
            width: 56,
            height: 56,
            child: ElevatedButton(
              onPressed: answered ? null : () => onInput(num),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.zero,
                backgroundColor: isAnswer
                    ? Theme.of(context).colorScheme.primaryContainer
                    : null,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: Text('$num',
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.bold)),
            ),
          ),
        );
      }),
    );
  }
}

// ---------------------------------------------------------------------------
// Completion view
// ---------------------------------------------------------------------------

class _CompletionView extends StatelessWidget {
  const _CompletionView({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.celebration,
                  size: 40, color: Theme.of(context).colorScheme.primary),
            ),
            const SizedBox(height: 24),
            const Text('튜토리얼 완료!',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Text(
              '스도쿠의 기본 규칙을 모두 배웠습니다.\n이제 게임을 시작해보세요!',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 15,
                  color: Theme.of(context).textTheme.bodySmall?.color),
            ),
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: () => context.go('/mode-select'),
              icon: const Icon(Icons.play_arrow),
              label: const Text('새 게임 시작'),
              style: FilledButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => context.pop(),
              child: const Text('돌아가기'),
            ),
          ],
        ),
      ),
    );
  }
}
