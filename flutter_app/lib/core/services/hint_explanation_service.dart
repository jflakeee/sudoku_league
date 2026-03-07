/// Hint Explanation Service
///
/// Generates detailed educational explanations for hint results,
/// explaining WHY a cell has a particular value using the detected strategy.

import '../engine/board_config.dart' as engine;
import '../models/board.dart';
import '../models/cell.dart';
import '../models/hint_explanation.dart';
import 'hint_service.dart';

/// Service that generates educational explanations for hints.
class HintExplanationService {
  const HintExplanationService();

  /// Generate a detailed educational explanation for a hint result.
  ///
  /// [result] - The hint result from HintService.
  /// [board] - The current game board state.
  HintExplanation generateExplanation(HintResult result, Board board) {
    final explanation = _buildExplanation(result, board);
    final relatedCells = _buildRelatedCells(result, board);

    return HintExplanation(
      strategy: result.strategy,
      strategyName: _strategyNamesEn[result.strategy]!,
      strategyNameKo: _strategyNamesKo[result.strategy]!,
      explanation: explanation,
      relatedCells: relatedCells,
      targetCell: CellPosition(result.row, result.col),
      targetValue: result.value,
      relatedNumber: result.value,
    );
  }

  /// Build a detailed explanation string for the given strategy.
  String _buildExplanation(HintResult result, Board board) {
    final r = result.row;
    final c = result.col;
    final v = result.value;
    final cells = board.cells;
    final boardSize = board.boardSize;

    switch (result.strategy) {
      case HintStrategy.lastInRow:
        final filledNums = <int>[];
        for (int col = 0; col < boardSize; col++) {
          if (cells[r][col] != 0) filledNums.add(cells[r][col]);
        }
        filledNums.sort();
        return '${r + 1}행을 확인해보세요. '
            '이미 ${filledNums.join(", ")}이(가) 채워져 있어 '
            '빈 칸은 이 자리뿐입니다. '
            '1~$boardSize 중 빠진 숫자는 $v이므로 정답은 $v입니다.';

      case HintStrategy.lastInCol:
        final filledNums = <int>[];
        for (int row = 0; row < boardSize; row++) {
          if (cells[row][c] != 0) filledNums.add(cells[row][c]);
        }
        filledNums.sort();
        return '${c + 1}열을 확인해보세요. '
            '이미 ${filledNums.join(", ")}이(가) 채워져 있어 '
            '빈 칸은 이 자리뿐입니다. '
            '1~$boardSize 중 빠진 숫자는 $v이므로 정답은 $v입니다.';

      case HintStrategy.lastInBlock:
        final bs = engine.BoardConfig.getBlockSize(boardSize);
        final startR = (r ~/ bs.rows) * bs.rows;
        final startC = (c ~/ bs.cols) * bs.cols;
        final filledNums = <int>[];
        for (int br = startR; br < startR + bs.rows; br++) {
          for (int bc = startC; bc < startC + bs.cols; bc++) {
            if (cells[br][bc] != 0) filledNums.add(cells[br][bc]);
          }
        }
        filledNums.sort();
        return '이 블록을 확인해보세요. '
            '이미 ${filledNums.join(", ")}이(가) 채워져 있어 '
            '빈 칸은 이 자리뿐입니다. '
            '1~$boardSize 중 빠진 숫자는 $v이므로 정답은 $v입니다.';

      case HintStrategy.lastInVariantGroup:
        return '${board.variant} 변형 그룹에서 빈 칸이 하나만 남았습니다. '
            '그룹 내 다른 칸들이 모두 채워져 있어 '
            '남은 숫자 $v이(가) 이 자리에 들어갑니다.';

      case HintStrategy.hiddenSingle:
        return '숫자 $v이(가) 들어갈 수 있는 위치를 찾아보세요. '
            '이 행/열/블록에서 다른 빈 칸들은 이미 다른 숫자의 제약을 받고 있어 '
            '$v이(가) 들어갈 수 있는 곳은 이 자리뿐입니다. '
            '이것을 "히든 싱글" 기법이라고 합니다.';

      case HintStrategy.nakedSingle:
        // Collect all numbers that eliminate candidates
        final usedInRow = <int>{};
        final usedInCol = <int>{};
        for (int col = 0; col < boardSize; col++) {
          if (cells[r][col] != 0) usedInRow.add(cells[r][col]);
        }
        for (int row = 0; row < boardSize; row++) {
          if (cells[row][c] != 0) usedInCol.add(cells[row][c]);
        }
        final bs = engine.BoardConfig.getBlockSize(boardSize);
        final sR = (r ~/ bs.rows) * bs.rows;
        final sC = (c ~/ bs.cols) * bs.cols;
        final usedInBlock = <int>{};
        for (int br = sR; br < sR + bs.rows; br++) {
          for (int bc = sC; bc < sC + bs.cols; bc++) {
            if (cells[br][bc] != 0) usedInBlock.add(cells[br][bc]);
          }
        }
        final allUsed = {...usedInRow, ...usedInCol, ...usedInBlock};
        final eliminated = allUsed.toList()..sort();
        return '이 칸의 행, 열, 블록에 있는 숫자들을 제외해보세요. '
            '${eliminated.join(", ")}이(가) 이미 사용되어 '
            '남은 후보는 $v 하나뿐입니다. '
            '이것을 "네이키드 싱글" 기법이라고 합니다.';

      case HintStrategy.nakedPair:
        return '같은 영역 내 두 칸에 동일한 2개의 후보 숫자만 가능한 경우, '
            '그 두 숫자는 해당 두 칸에만 배치됩니다. '
            '따라서 같은 영역의 다른 칸에서 이 숫자들을 제거할 수 있어 '
            '이 자리의 정답이 $v로 확정됩니다. '
            '이것을 "네이키드 페어" 기법이라고 합니다.';

      case HintStrategy.pointingPair:
        return '블록 내에서 특정 숫자의 후보가 모두 같은 행 또는 열에 있으면, '
            '해당 행/열의 블록 밖 칸에서는 그 숫자를 제거할 수 있습니다. '
            '이 논리로 이 자리의 정답이 $v로 확정됩니다. '
            '이것을 "포인팅 페어" 기법이라고 합니다.';

      case HintStrategy.direct:
        return '고급 기법으로도 이 칸을 특정하기 어렵지만, '
            '정답은 $v입니다. 주변 숫자의 배치를 다시 살펴보세요.';
    }
  }

  /// Build the list of related cells to highlight for this hint.
  List<CellPosition> _buildRelatedCells(HintResult result, Board board) {
    return HintExplanation.fromHintResult(
      result: result,
      board: board.cells,
      boardSize: board.boardSize,
    ).relatedCells;
  }

  // ---------------------------------------------------------------------------
  // Strategy name maps
  // ---------------------------------------------------------------------------

  static const Map<HintStrategy, String> _strategyNamesEn = {
    HintStrategy.lastInRow: 'Last In Row',
    HintStrategy.lastInCol: 'Last In Column',
    HintStrategy.lastInBlock: 'Last In Block',
    HintStrategy.lastInVariantGroup: 'Last In Group',
    HintStrategy.hiddenSingle: 'Hidden Single',
    HintStrategy.nakedSingle: 'Naked Single',
    HintStrategy.nakedPair: 'Naked Pair',
    HintStrategy.pointingPair: 'Pointing Pair',
    HintStrategy.direct: 'Direct Reveal',
  };

  static const Map<HintStrategy, String> _strategyNamesKo = {
    HintStrategy.lastInRow: '마지막 빈칸 (행)',
    HintStrategy.lastInCol: '마지막 빈칸 (열)',
    HintStrategy.lastInBlock: '마지막 빈칸 (블록)',
    HintStrategy.lastInVariantGroup: '마지막 빈칸 (그룹)',
    HintStrategy.hiddenSingle: '히든 싱글',
    HintStrategy.nakedSingle: '네이키드 싱글',
    HintStrategy.nakedPair: '네이키드 페어',
    HintStrategy.pointingPair: '포인팅 페어',
    HintStrategy.direct: '정답 공개',
  };
}
