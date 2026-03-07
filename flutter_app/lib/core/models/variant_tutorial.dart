/// Variant Tutorial Data Model (P2-03)
///
/// Defines interactive tutorial steps for each Sudoku variant.
/// Each variant has 3-5 steps explaining its unique rules.

class VariantTutorialStep {
  final String title;
  final String description;
  final List<List<int>> board;
  final List<List<int>> solution;
  final ({int row, int col})? targetCell;
  final int? targetValue;
  final String? hint;
  final List<({int row, int col})> highlightCells;

  const VariantTutorialStep({
    required this.title,
    required this.description,
    required this.board,
    required this.solution,
    this.targetCell,
    this.targetValue,
    this.hint,
    this.highlightCells = const [],
  });
}

class VariantTutorial {
  final String variantKey;
  final String variantName;
  final String introduction;
  final List<VariantTutorialStep> steps;

  const VariantTutorial({
    required this.variantKey,
    required this.variantName,
    required this.introduction,
    required this.steps,
  });
}

/// All variant tutorials.
const variantTutorials = <String, VariantTutorial>{
  'diagonal': VariantTutorial(
    variantKey: 'diagonal',
    variantName: '대각선 스도쿠',
    introduction: '기본 규칙에 추가로, 두 대각선에서도 1~9가 한 번씩만 들어갑니다.',
    steps: [
      VariantTutorialStep(
        title: '대각선 규칙',
        description: '왼쪽 위에서 오른쪽 아래로 이어지는 대각선에\n1~4가 한 번씩 들어갑니다.',
        board: [
          [1, 0, 3, 4],
          [3, 4, 1, 2],
          [4, 1, 2, 3],
          [2, 3, 4, 0],
        ],
        solution: [
          [1, 2, 3, 4],
          [3, 4, 1, 2],
          [4, 1, 2, 3],
          [2, 3, 4, 1],
        ],
        targetCell: (row: 0, col: 1),
        targetValue: 2,
        hint: '대각선에 1, 4, 2가 있습니다. 빠진 숫자는?',
        highlightCells: [
          (row: 0, col: 0),
          (row: 1, col: 1),
          (row: 2, col: 2),
          (row: 3, col: 3),
        ],
      ),
      VariantTutorialStep(
        title: '반대 대각선',
        description: '오른쪽 위에서 왼쪽 아래로 이어지는\n대각선에도 같은 규칙이 적용됩니다.',
        board: [
          [1, 2, 3, 4],
          [3, 4, 1, 2],
          [4, 0, 2, 3],
          [2, 3, 4, 1],
        ],
        solution: [
          [1, 2, 3, 4],
          [3, 4, 1, 2],
          [4, 1, 2, 3],
          [2, 3, 4, 1],
        ],
        targetCell: (row: 2, col: 1),
        targetValue: 1,
        hint: '반대 대각선에 4, 4, 3이 있고, 이 칸의 열에 2, 4, 3이 있습니다.',
        highlightCells: [
          (row: 0, col: 3),
          (row: 1, col: 2),
          (row: 2, col: 1),
          (row: 3, col: 0),
        ],
      ),
      VariantTutorialStep(
        title: '종합 연습',
        description: '행, 열, 블록, 대각선 규칙을 모두 활용하여\n빈 칸을 채워보세요.',
        board: [
          [0, 2, 3, 4],
          [3, 4, 1, 2],
          [4, 1, 2, 3],
          [2, 3, 4, 1],
        ],
        solution: [
          [1, 2, 3, 4],
          [3, 4, 1, 2],
          [4, 1, 2, 3],
          [2, 3, 4, 1],
        ],
        targetCell: (row: 0, col: 0),
        targetValue: 1,
        hint: '이 칸은 행, 열, 블록, 대각선 모두에서 유일한 숫자를 찾을 수 있습니다.',
      ),
    ],
  ),
  'anti-knight': VariantTutorial(
    variantKey: 'anti-knight',
    variantName: '안티나이트 스도쿠',
    introduction: '기본 규칙에 추가로, 체스의 나이트(L자) 이동 위치에\n같은 숫자가 올 수 없습니다.',
    steps: [
      VariantTutorialStep(
        title: '나이트 이동',
        description: '체스 나이트처럼 L자 형태로 이동한 위치에\n같은 숫자가 올 수 없습니다.\n(2칸+1칸 또는 1칸+2칸)',
        board: [
          [1, 2, 3, 4],
          [3, 4, 0, 2],
          [4, 1, 2, 3],
          [2, 3, 4, 1],
        ],
        solution: [
          [1, 2, 3, 4],
          [3, 4, 1, 2],
          [4, 1, 2, 3],
          [2, 3, 4, 1],
        ],
        targetCell: (row: 1, col: 2),
        targetValue: 1,
        hint: '나이트 이동 위치의 숫자도 확인하세요.',
        highlightCells: [
          (row: 0, col: 0),
          (row: 2, col: 0),
          (row: 3, col: 1),
          (row: 3, col: 3),
        ],
      ),
      VariantTutorialStep(
        title: '나이트 제약 활용',
        description: '나이트 이동 위치에 있는 숫자를\n후보에서 제거할 수 있습니다.',
        board: [
          [0, 2, 3, 4],
          [3, 4, 1, 2],
          [4, 1, 2, 3],
          [2, 3, 4, 1],
        ],
        solution: [
          [1, 2, 3, 4],
          [3, 4, 1, 2],
          [4, 1, 2, 3],
          [2, 3, 4, 1],
        ],
        targetCell: (row: 0, col: 0),
        targetValue: 1,
        hint: '행에 2,3,4가 있으므로 답은 1입니다.',
      ),
    ],
  ),
  'anti-king': VariantTutorial(
    variantKey: 'anti-king',
    variantName: '안티킹 스도쿠',
    introduction: '기본 규칙에 추가로, 대각선으로 인접한 칸에\n같은 숫자가 올 수 없습니다.',
    steps: [
      VariantTutorialStep(
        title: '킹 이동',
        description: '체스 킹처럼 대각선으로 인접한 칸에\n같은 숫자가 올 수 없습니다.',
        board: [
          [1, 2, 3, 4],
          [3, 0, 1, 2],
          [4, 1, 2, 3],
          [2, 3, 4, 1],
        ],
        solution: [
          [1, 2, 3, 4],
          [3, 4, 1, 2],
          [4, 1, 2, 3],
          [2, 3, 4, 1],
        ],
        targetCell: (row: 1, col: 1),
        targetValue: 4,
        hint: '대각선 인접 칸의 숫자(1,3,2,1)도 고려하세요.',
        highlightCells: [
          (row: 0, col: 0),
          (row: 0, col: 2),
          (row: 2, col: 0),
          (row: 2, col: 2),
        ],
      ),
    ],
  ),
  'even-odd': VariantTutorial(
    variantKey: 'even-odd',
    variantName: '짝홀 스도쿠',
    introduction: '특정 칸에 짝수 또는 홀수만 들어갈 수 있는 표시가 있습니다.',
    steps: [
      VariantTutorialStep(
        title: '짝홀 표시',
        description: '원(○)이 표시된 칸에는 짝수만,\n마름모(◇)가 표시된 칸에는 홀수만\n들어갈 수 있습니다.',
        board: [
          [1, 0, 3, 4],
          [3, 4, 1, 2],
          [4, 1, 2, 3],
          [2, 3, 4, 1],
        ],
        solution: [
          [1, 2, 3, 4],
          [3, 4, 1, 2],
          [4, 1, 2, 3],
          [2, 3, 4, 1],
        ],
        targetCell: (row: 0, col: 1),
        targetValue: 2,
        hint: '이 칸은 짝수 표시(○)가 있어 2 또는 4만 가능합니다.',
      ),
      VariantTutorialStep(
        title: '짝홀 제약 활용',
        description: '짝홀 표시를 활용하면\n후보를 더 빨리 줄일 수 있습니다.',
        board: [
          [0, 2, 3, 4],
          [3, 4, 1, 2],
          [4, 1, 2, 3],
          [2, 3, 4, 1],
        ],
        solution: [
          [1, 2, 3, 4],
          [3, 4, 1, 2],
          [4, 1, 2, 3],
          [2, 3, 4, 1],
        ],
        targetCell: (row: 0, col: 0),
        targetValue: 1,
        hint: '이 칸은 홀수 표시(◇)가 있으므로 1 또는 3만 가능합니다.',
      ),
    ],
  ),
  'windoku': VariantTutorial(
    variantKey: 'windoku',
    variantName: '윈도쿠',
    introduction: '9x9 격자 안에 4개의 추가 영역(윈도우)이 있으며,\n각 윈도우에도 1~9가 한 번씩 들어갑니다.',
    steps: [
      VariantTutorialStep(
        title: '윈도우 영역',
        description: '색이 칠해진 4개의 3x3 영역이\n추가 제약 조건입니다.\n각 윈도우에 1~4가 한 번씩 들어갑니다.',
        board: [
          [1, 2, 3, 4],
          [3, 0, 1, 2],
          [4, 1, 2, 3],
          [2, 3, 4, 1],
        ],
        solution: [
          [1, 2, 3, 4],
          [3, 4, 1, 2],
          [4, 1, 2, 3],
          [2, 3, 4, 1],
        ],
        targetCell: (row: 1, col: 1),
        targetValue: 4,
        hint: '윈도우 영역의 숫자도 확인하세요.',
      ),
    ],
  ),
  'killer': VariantTutorial(
    variantKey: 'killer',
    variantName: '킬러 스도쿠',
    introduction: '점선으로 묶인 케이지(그룹) 안의 숫자를 더하면\n왼쪽 위에 적힌 합계가 됩니다.\n같은 케이지 안에 같은 숫자는 올 수 없습니다.',
    steps: [
      VariantTutorialStep(
        title: '케이지 합계',
        description: '점선 케이지의 왼쪽 위에 적힌 숫자가\n케이지 안 숫자들의 합계입니다.',
        board: [
          [1, 2, 0, 4],
          [3, 4, 1, 2],
          [4, 1, 2, 3],
          [2, 3, 4, 1],
        ],
        solution: [
          [1, 2, 3, 4],
          [3, 4, 1, 2],
          [4, 1, 2, 3],
          [2, 3, 4, 1],
        ],
        targetCell: (row: 0, col: 2),
        targetValue: 3,
        hint: '이 케이지의 합이 7이고 다른 칸에 4가 있으면, 이 칸은 3입니다.',
      ),
      VariantTutorialStep(
        title: '케이지 내 중복 불가',
        description: '같은 케이지 안에는\n같은 숫자가 올 수 없습니다.\n이 규칙으로 후보를 줄일 수 있습니다.',
        board: [
          [1, 2, 3, 4],
          [3, 4, 1, 0],
          [4, 1, 2, 3],
          [2, 3, 4, 1],
        ],
        solution: [
          [1, 2, 3, 4],
          [3, 4, 1, 2],
          [4, 1, 2, 3],
          [2, 3, 4, 1],
        ],
        targetCell: (row: 1, col: 3),
        targetValue: 2,
        hint: '행에 3,4,1이 있으므로 답은 2입니다.',
      ),
    ],
  ),
};
