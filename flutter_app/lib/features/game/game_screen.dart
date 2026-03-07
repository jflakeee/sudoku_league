/// Game Screen
///
/// Full game screen integrating SudokuGrid, NumberpadWidget, ToolbarWidget,
/// GameHeader, PauseOverlay, and MarkingPalette with GameNotifier and
/// TimerNotifier via Riverpod.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/board.dart';
import '../../core/providers/game_notifier.dart';
import '../../core/providers/settings_notifier.dart';
import '../../core/providers/timer_notifier.dart';
import '../../core/services/xp_service.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/widgets/cell_animations.dart';
import '../../shared/widgets/confetti_overlay.dart';
import '../../shared/widgets/tablet_layout.dart';
import 'widgets/game_header.dart';
import 'widgets/hint_bottom_sheet.dart';
import 'widgets/marking_palette.dart';
import 'widgets/numberpad.dart';
import 'widgets/pause_overlay.dart';
import 'widgets/sudoku_grid.dart';
import 'widgets/toolbar.dart';

class GameScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic> params;

  const GameScreen({super.key, required this.params});

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> with WidgetsBindingObserver {
  bool _initialized = false;
  bool _initError = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Schedule initialization after first frame to avoid ref issues
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeGame();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    final notifier = ref.read(gameNotifierProvider.notifier);
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      // Auto-save and pause when app goes to background
      notifier.saveGame();
      notifier.pause();
    }
  }

  Future<void> _initializeGame() async {
    final notifier = ref.read(gameNotifierProvider.notifier);
    final params = widget.params;

    try {
      final loadSaved = params['loadSaved'] == true;
      if (loadSaved) {
        final loaded = notifier.loadSavedGame();
        if (!loaded) {
          // No saved game found, go back
          if (mounted) context.pop();
          return;
        }
        // Resume timer for loaded game
        notifier.resume();
      } else {
        // Start a new game with provided parameters
        final difficulty = params['difficulty'] as String? ?? 'normal';
        final boardSize = params['boardSize'] as int? ?? 9;
        final variant = params['variant'] as String? ?? 'standard';
        final mode = params['mode'] as String? ?? 'classic';

        await notifier.newGame(
          difficulty: difficulty,
          boardSize: boardSize,
          variant: variant,
          mode: mode,
        );
      }

      if (mounted) {
        setState(() {
          _initialized = true;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _initError = true;
        });
      }
    }
  }

  void _handleBack() {
    final notifier = ref.read(gameNotifierProvider.notifier);
    final gameState = ref.read(gameNotifierProvider);

    // Auto-save before leaving
    if (gameState.hasGame && !gameState.uiState.isComplete && !gameState.uiState.isGameOver) {
      notifier.pause();
      notifier.saveGame();
    }

    context.pop();
  }

  void _handlePauseTap() {
    final notifier = ref.read(gameNotifierProvider.notifier);
    final ui = ref.read(gameNotifierProvider).uiState;

    if (ui.isPaused) {
      notifier.resume();
    } else {
      notifier.pause();
    }
  }

  void _navigateToComplete(FullGameState gameState) {
    final board = gameState.board;
    final elapsed = ref.read(timerProvider).elapsedSeconds;

    // Calculate XP earned
    const xpService = XPService();
    final earnedXP = xpService.calculateGameXP(
      difficulty: board.difficulty,
      mode: board.mode,
      variant: board.variant,
      boardSize: board.boardSize,
      mistakes: board.mistakes,
      timeSeconds: elapsed,
    );

    context.pushReplacement('/complete', extra: {
      'score': board.score,
      'time': elapsed,
      'mistakes': board.mistakes,
      'difficulty': board.difficulty,
      'variant': board.variant,
      'boardSize': board.boardSize,
      'mode': board.mode,
      'earnedXP': earnedXP,
      'given': board.given,
    });
  }

  @override
  Widget build(BuildContext context) {
    final gameState = ref.watch(gameNotifierProvider);
    final timerState = ref.watch(timerProvider);
    final settings = ref.watch(settingsProvider);
    final colors = Theme.of(context).extension<AppColors>()!;

    final ui = gameState.uiState;
    final board = gameState.board;

    // Listen for game completion and navigate
    ref.listen<FullGameState>(gameNotifierProvider, (prev, next) {
      if (next.uiState.isComplete && !(prev?.uiState.isComplete ?? false)) {
        // Delay slightly so the completion animation can play
        Future.delayed(const Duration(milliseconds: 800), () {
          if (mounted) {
            _navigateToComplete(next);
          }
        });
      }

      // Listen for new hint explanation and show bottom sheet
      if (next.lastHintExplanation != null &&
          next.lastHintExplanation != prev?.lastHintExplanation) {
        final explanation = next.lastHintExplanation!;
        // Clear the explanation so it doesn't re-trigger
        ref.read(gameNotifierProvider.notifier).clearHintExplanation();
        // Show the educational bottom sheet
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            showHintBottomSheet(context, explanation);
          }
        });
      }
    });

    // Loading state
    if (!_initialized || ui.isGenerating) {
      return Scaffold(
        backgroundColor: colors.bgMain,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: colors.primary),
              const SizedBox(height: 16),
              Text(
                '퍼즐 생성 중...',
                style: TextStyle(
                  color: colors.textSecondary,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Error state
    if (_initError) {
      return Scaffold(
        backgroundColor: colors.bgMain,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.pop(),
          ),
        ),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, size: 64, color: colors.cellError),
              const SizedBox(height: 16),
              Text(
                '퍼즐 생성에 실패했습니다',
                style: TextStyle(color: colors.textPrimary, fontSize: 18),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () => context.pop(),
                child: const Text('돌아가기'),
              ),
            ],
          ),
        ),
      );
    }

    // Build number counts for numberpad
    final numberCounts = <int, int>{};
    for (int n = 1; n <= board.boardSize; n++) {
      numberCounts[n] = board.getNumberCount(n);
    }

    // Detect error for shake animation: conflicts present means wrong input
    final hasError = ui.conflicts.isNotEmpty;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _handleBack();
        }
      },
      child: Scaffold(
        backgroundColor: colors.bgMain,
        body: SafeArea(
          child: Stack(
            children: [
              // Main game layout (tablet-adaptive)
              TabletLayout(
                header: GameHeader(
                  elapsedSeconds: timerState.elapsedSeconds,
                  score: board.score,
                  mistakes: board.mistakes,
                  maxMistakes: settings.mistakeLimit ? maxMistakes : 0,
                  difficulty: board.difficulty,
                  variant: board.variant,
                  isPaused: ui.isPaused,
                  onPauseTap: _handlePauseTap,
                ),
                grid: CellShake(
                  shake: hasError,
                  child: SudokuGrid(
                    board: board,
                    gameState: ui,
                    isComplete: ui.isComplete,
                    onCellTap: ui.isPaused
                        ? null
                        : (row, col) {
                            ref.read(gameNotifierProvider.notifier).selectCell(row, col);
                          },
                  ),
                ),
                gridOverlays: [
                  // Score popup animation
                  if (ui.scoreAnimation != null)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: ScorePopup(
                        score: ui.scoreAnimation,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: colors.primary,
                        ),
                      ),
                    ),

                  // Pause overlay
                  if (ui.isPaused)
                    Positioned.fill(
                      child: PauseOverlay(
                        onResume: () {
                          ref.read(gameNotifierProvider.notifier).resume();
                        },
                      ),
                    ),

                  // Game over overlay
                  if (ui.isGameOver && !ui.isComplete)
                    Positioned.fill(
                      child: _GameOverOverlay(
                        colors: colors,
                        onNewGame: () => context.pushReplacement('/mode-select'),
                        onMainMenu: () => context.go('/'),
                      ),
                    ),
                ],
                controls: [
                  // Marking Palette (only shown in marking mode)
                  MarkingPalette(
                    isVisible: ui.isMarkingMode,
                    selectedColorIndex: gameState.activeMarkingColor,
                    onColorTap: (colorIndex) {
                      ref.read(gameNotifierProvider.notifier).setMarkingColor(colorIndex);
                    },
                  ),

                  // Toolbar (undo, erase, notes, marking, hint, auto-notes)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: ToolbarWidget(
                      canUndo: board.canUndo,
                      isNoteMode: ui.isNoteMode,
                      isMarkingMode: ui.isMarkingMode,
                      hintCount: board.hints,
                      onUndo: () => ref.read(gameNotifierProvider.notifier).undo(),
                      onErase: () => ref.read(gameNotifierProvider.notifier).erase(),
                      onToggleNote: () => ref.read(gameNotifierProvider.notifier).toggleNote(),
                      onToggleMarking: () => ref.read(gameNotifierProvider.notifier).toggleMarking(),
                      onHint: () => ref.read(gameNotifierProvider.notifier).hint(),
                      onAutoNotes: () => ref.read(gameNotifierProvider.notifier).autoNotes(),
                    ),
                  ),

                  // Number Pad
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: NumberpadWidget(
                      boardSize: board.boardSize,
                      numberCounts: numberCounts,
                      activeNumber: ui.highlightedNumber,
                      lockedNumber: ui.numberFirst ? ui.preSelectedNumber : null,
                      onNumberTap: (number) {
                        final notifier = ref.read(gameNotifierProvider.notifier);
                        if (ui.numberFirst && !ui.hasSelection) {
                          notifier.preSelectNumber(number);
                        } else {
                          notifier.inputNumber(number);
                        }
                      },
                    ),
                  ),
                ],
              ),

              // Confetti overlay for game completion
              if (ui.isComplete)
                Positioned.fill(
                  child: IgnorePointer(
                    child: ConfettiOverlay(trigger: ui.isComplete),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Game over overlay shown when maximum mistakes are reached.
class _GameOverOverlay extends StatelessWidget {
  final AppColors colors;
  final VoidCallback? onNewGame;
  final VoidCallback? onMainMenu;

  const _GameOverOverlay({
    required this.colors,
    this.onNewGame,
    this.onMainMenu,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: colors.bgMain.withOpacity(0.95),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.sentiment_dissatisfied_rounded,
              size: 72,
              color: colors.cellError.withOpacity(0.7),
            ),
            const SizedBox(height: 16),
            Text(
              '게임 오버',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '실수 한도에 도달했습니다',
              style: TextStyle(
                fontSize: 14,
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: onNewGame,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('새 게임'),
              style: FilledButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: colors.surface,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: onMainMenu,
              child: Text(
                '메인으로',
                style: TextStyle(color: colors.textSecondary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
