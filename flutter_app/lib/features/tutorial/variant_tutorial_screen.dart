/// Variant Tutorial Screen (P2-03)
///
/// Interactive tutorial for a specific Sudoku variant.
/// Shows the variant's unique rules through step-by-step practice.

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/variant_tutorial.dart';

class VariantTutorialScreen extends StatefulWidget {
  final String variantKey;

  const VariantTutorialScreen({super.key, required this.variantKey});

  @override
  State<VariantTutorialScreen> createState() => _VariantTutorialScreenState();
}

class _VariantTutorialScreenState extends State<VariantTutorialScreen> {
  int _currentStep = 0;
  bool _showHint = false;
  bool _stepComplete = false;
  String? _errorMessage;

  VariantTutorial? get _tutorial => variantTutorials[widget.variantKey];

  VariantTutorialStep? get _step {
    final t = _tutorial;
    if (t == null || _currentStep >= t.steps.length) return null;
    return t.steps[_currentStep];
  }

  @override
  Widget build(BuildContext context) {
    final tutorial = _tutorial;
    if (tutorial == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('튜토리얼')),
        body: const Center(child: Text('튜토리얼을 찾을 수 없습니다.')),
      );
    }

    final theme = Theme.of(context);
    final step = _step;
    final isIntro = _currentStep == 0 && !_stepComplete;

    return Scaffold(
      appBar: AppBar(
        title: Text(tutorial.variantName),
        actions: [
          if (step != null)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Text(
                  '${_currentStep + 1}/${tutorial.steps.length}',
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // Progress bar
          LinearProgressIndicator(
            value: tutorial.steps.isEmpty
                ? 0
                : (_currentStep + (_stepComplete ? 1 : 0)) /
                    tutorial.steps.length,
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Step title and description
                  if (step != null) ...[
                    Card(
                      color: theme.colorScheme.primaryContainer,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              step.title,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: theme.colorScheme.onPrimaryContainer,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              step.description,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onPrimaryContainer,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Mini 4x4 grid
                    _buildGrid(step, theme),

                    const SizedBox(height: 16),

                    // Number input
                    if (step.targetCell != null && !_stepComplete)
                      _buildNumberPad(step, theme),

                    // Error message
                    if (_errorMessage != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          _errorMessage!,
                          style: TextStyle(color: theme.colorScheme.error),
                          textAlign: TextAlign.center,
                        ),
                      ),

                    // Hint button and text
                    if (step.hint != null && !_stepComplete) ...[
                      const SizedBox(height: 12),
                      if (!_showHint)
                        TextButton.icon(
                          onPressed: () => setState(() => _showHint = true),
                          icon: const Icon(Icons.lightbulb_outline, size: 18),
                          label: const Text('힌트 보기'),
                        )
                      else
                        Card(
                          color: Colors.amber.shade50,
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                const Icon(Icons.lightbulb,
                                    color: Colors.amber, size: 20),
                                const SizedBox(width: 8),
                                Expanded(child: Text(step.hint!)),
                              ],
                            ),
                          ),
                        ),
                    ],

                    // Step complete message
                    if (_stepComplete) ...[
                      const SizedBox(height: 16),
                      Card(
                        color: Colors.green.shade50,
                        child: const Padding(
                          padding: EdgeInsets.all(12),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.check_circle,
                                  color: Colors.green, size: 24),
                              SizedBox(width: 8),
                              Text('정답입니다!',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ),

          // Bottom buttons
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  if (_currentStep > 0)
                    OutlinedButton(
                      onPressed: () => setState(() {
                        _currentStep--;
                        _resetStep();
                      }),
                      child: const Text('이전'),
                    ),
                  const Spacer(),
                  if (_stepComplete)
                    FilledButton(
                      onPressed: _nextStep,
                      child: Text(
                        _currentStep < tutorial.steps.length - 1
                            ? '다음'
                            : '완료',
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGrid(VariantTutorialStep step, ThemeData theme) {
    final board = step.board;
    final boardSize = board.length;

    return Center(
      child: SizedBox(
        width: 240,
        height: 240,
        child: GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: boardSize,
          ),
          itemCount: boardSize * boardSize,
          itemBuilder: (context, index) {
            final row = index ~/ boardSize;
            final col = index % boardSize;
            final value = board[row][col];
            final isTarget = step.targetCell?.row == row &&
                step.targetCell?.col == col;
            final isHighlight = step.highlightCells.any(
                (c) => c.row == row && c.col == col);

            return Container(
              decoration: BoxDecoration(
                color: isTarget && _stepComplete
                    ? Colors.green.shade100
                    : isTarget
                        ? theme.colorScheme.primaryContainer
                        : isHighlight
                            ? Colors.amber.shade50
                            : null,
                border: Border(
                  top: BorderSide(
                    width: row % 2 == 0 ? 2 : 0.5,
                    color: Colors.black,
                  ),
                  left: BorderSide(
                    width: col % 2 == 0 ? 2 : 0.5,
                    color: Colors.black,
                  ),
                  bottom: BorderSide(
                    width: row == boardSize - 1 ? 2 : 0,
                    color: Colors.black,
                  ),
                  right: BorderSide(
                    width: col == boardSize - 1 ? 2 : 0,
                    color: Colors.black,
                  ),
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                value > 0 ? '$value' : '',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: value > 0 ? FontWeight.bold : FontWeight.normal,
                  color: isTarget && _stepComplete
                      ? Colors.green.shade700
                      : null,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildNumberPad(VariantTutorialStep step, ThemeData theme) {
    final boardSize = step.board.length;

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      children: List.generate(boardSize, (i) {
        final num = i + 1;
        return SizedBox(
          width: 48,
          height: 48,
          child: OutlinedButton(
            onPressed: () => _onNumberInput(num),
            child: Text(
              '$num',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
        );
      }),
    );
  }

  void _onNumberInput(int num) {
    final step = _step;
    if (step == null || _stepComplete) return;

    if (num == step.targetValue) {
      setState(() {
        _stepComplete = true;
        _errorMessage = null;
        // Update the board to show the answer
        step.board[step.targetCell!.row][step.targetCell!.col] = num;
      });
    } else {
      setState(() {
        _errorMessage = '다시 시도해보세요. 힌트를 확인해보세요!';
      });
    }
  }

  void _nextStep() {
    final tutorial = _tutorial;
    if (tutorial == null) return;

    if (_currentStep < tutorial.steps.length - 1) {
      setState(() {
        _currentStep++;
        _resetStep();
      });
    } else {
      // Tutorial complete
      context.pop();
    }
  }

  void _resetStep() {
    _stepComplete = false;
    _showHint = false;
    _errorMessage = null;
  }
}
