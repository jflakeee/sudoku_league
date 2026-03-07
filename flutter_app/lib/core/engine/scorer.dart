/// Sudoku Score Calculator
///
/// Handles point calculation for individual cell inputs and game completion
/// bonuses, scaled by difficulty.
///
/// Scoring rules (derived from Sudoku.com analysis):
///   - Base cell score: 250 points
///   - Difficulty multipliers: easy=1, normal=1.5, hard=2, expert=2.5, master=3
///   - Notes penalty: using notes on a cell reduces its score by 25%
///   - Time decay: score decreases slightly for slower inputs
///   - Completion bonus: large bonus scaled by difficulty, reduced by mistakes
///     and time
///
/// Ported from `src/js/core/scorer.js`.
library;

import 'dart:math' as math;

import '../constants/game_constants.dart';

/// Get the score multiplier for a given [difficulty] level.
///
/// Returns 1.0 for unknown difficulty levels.
double getDifficultyMultiplier(String difficulty) {
  return kDifficultyMultipliers[difficulty] ?? 1.0;
}

/// Calculate the score earned for a single correct cell input.
///
/// Scoring formula:
///   score = BASE (250) * difficulty_multiplier
///           * notes_factor (0.75 if notes were used, 1.0 otherwise)
///           * time_factor  (decays for slow inputs, minimum 0.5)
///
/// The time factor uses a gentle exponential decay so that faster solvers
/// are rewarded without excessively punishing slower players.
///
/// [difficulty] is the current game difficulty level.
/// [hasNotes] indicates whether the player used notes/pencil marks on this cell.
/// [time] is the elapsed game time in seconds at the moment of input.
///
/// Returns the points earned (integer, rounded down).
int calculateCellScore(String difficulty, bool hasNotes, int time) {
  final multiplier = getDifficultyMultiplier(difficulty);

  // Notes penalty: 25% reduction when notes were consulted
  final notesFactor = hasNotes ? 0.75 : 1.0;

  // Time decay: gentle exponential decay, floor of 0.5
  // At t=0 factor is 1.0, at t=600 (~10 min) factor is ~0.55, minimum 0.5
  final timeFactor = math.max(0.5, math.exp(-0.001 * time));

  final score = kBaseCellScore * multiplier * notesFactor * timeFactor;

  return score.floor();
}

/// Calculate the bonus score awarded when the entire puzzle is completed.
///
/// Bonus formula:
///   bonus = BASE_COMPLETION (1000) * difficulty_multiplier
///           * mistake_factor (reduced by 20% per mistake)
///           * time_factor    (faster completion = larger bonus, minimum 0.3)
///
/// [difficulty] is the current game difficulty level.
/// [mistakes] is the total number of mistakes made during the game.
/// [time] is the total elapsed time in seconds.
///
/// Returns the bonus points (integer, rounded down).
int calculateCompletionBonus(String difficulty, int mistakes, int time) {
  final multiplier = getDifficultyMultiplier(difficulty);

  // Mistake penalty: 20% reduction per mistake, floor at 0
  final mistakeFactor = math.max(0.0, 1.0 - 0.2 * mistakes);

  // Time factor: decays over time, minimum 0.3
  // At t=0 factor is 1.0, at t=1800 (30 min) factor is ~0.41, minimum 0.3
  final timeFactor = math.max(0.3, math.exp(-0.0005 * time));

  final bonus = kBaseCompletionBonus * multiplier * mistakeFactor * timeFactor;

  return bonus.floor();
}

/// Calculate the bonus score for completing a time-attack game.
///
/// [difficulty] is the current game difficulty level.
/// [remainingSeconds] is the seconds remaining when the puzzle was completed.
/// [totalSeconds] is the total countdown duration in seconds.
/// [mistakes] is the total mistakes made during the game.
///
/// Returns the bonus points (integer, rounded to nearest).
int calculateTimeAttackBonus(
  String difficulty,
  int remainingSeconds,
  int totalSeconds,
  int mistakes,
) {
  final multiplier = getDifficultyMultiplier(difficulty);
  final timeRatio = remainingSeconds / totalSeconds;
  final timeBonus = 1.0 + timeRatio * 2.0;
  final mistakeFactor = math.max(0.0, 1.0 - 0.2 * mistakes);
  return (kBaseTimeAttackBonus * multiplier * timeBonus * mistakeFactor).round();
}
