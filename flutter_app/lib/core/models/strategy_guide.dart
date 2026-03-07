/// Strategy Guide / Encyclopedia (P4-08)
///
/// Educational content explaining Sudoku solving techniques
/// with examples, difficulty ratings, and visual diagrams.

class StrategyStep {
  final String descriptionKo;
  final String descriptionEn;
  final List<List<int>>? exampleBoard;
  final List<List<int>>? highlightCells; // [row, col] pairs

  const StrategyStep({
    required this.descriptionKo,
    required this.descriptionEn,
    this.exampleBoard,
    this.highlightCells,
  });

  Map<String, dynamic> toJson() => {
        'descriptionKo': descriptionKo,
        'descriptionEn': descriptionEn,
        if (exampleBoard != null) 'exampleBoard': exampleBoard,
        if (highlightCells != null) 'highlightCells': highlightCells,
      };

  factory StrategyStep.fromJson(Map<String, dynamic> json) {
    return StrategyStep(
      descriptionKo: json['descriptionKo'] as String,
      descriptionEn: json['descriptionEn'] as String,
      exampleBoard: (json['exampleBoard'] as List<dynamic>?)
          ?.map((row) => (row as List<dynamic>).cast<int>())
          .toList(),
      highlightCells: (json['highlightCells'] as List<dynamic>?)
          ?.map((cell) => (cell as List<dynamic>).cast<int>())
          .toList(),
    );
  }
}

class StrategyGuide {
  final String id;
  final String nameKo;
  final String nameEn;
  final String categoryKo;
  final String categoryEn;
  final int difficultyLevel; // 1=beginner, 2=intermediate, 3=advanced, 4=expert
  final String summaryKo;
  final String summaryEn;
  final List<StrategyStep> steps;
  final List<String> relatedStrategies;

  const StrategyGuide({
    required this.id,
    required this.nameKo,
    required this.nameEn,
    required this.categoryKo,
    required this.categoryEn,
    required this.difficultyLevel,
    required this.summaryKo,
    required this.summaryEn,
    this.steps = const [],
    this.relatedStrategies = const [],
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'nameKo': nameKo,
        'nameEn': nameEn,
        'categoryKo': categoryKo,
        'categoryEn': categoryEn,
        'difficultyLevel': difficultyLevel,
        'summaryKo': summaryKo,
        'summaryEn': summaryEn,
        'steps': steps.map((s) => s.toJson()).toList(),
        'relatedStrategies': relatedStrategies,
      };

  factory StrategyGuide.fromJson(Map<String, dynamic> json) {
    return StrategyGuide(
      id: json['id'] as String,
      nameKo: json['nameKo'] as String,
      nameEn: json['nameEn'] as String,
      categoryKo: json['categoryKo'] as String,
      categoryEn: json['categoryEn'] as String,
      difficultyLevel: json['difficultyLevel'] as int,
      summaryKo: json['summaryKo'] as String,
      summaryEn: json['summaryEn'] as String,
      steps: (json['steps'] as List<dynamic>?)
              ?.map((s) => StrategyStep.fromJson(s as Map<String, dynamic>))
              .toList() ??
          const [],
      relatedStrategies:
          (json['relatedStrategies'] as List<dynamic>?)?.cast<String>() ??
              const [],
    );
  }

  /// All built-in strategy guides.
  static const List<StrategyGuide> allStrategies = [
    StrategyGuide(
      id: 'last_in_unit',
      nameKo: '유닛의 마지막 빈 칸',
      nameEn: 'Last Empty Cell in Unit',
      categoryKo: '기초',
      categoryEn: 'Basic',
      difficultyLevel: 1,
      summaryKo: '행, 열, 또는 블록에 빈 칸이 하나만 남았을 때, 나머지 숫자를 바로 채울 수 있습니다.',
      summaryEn: 'When only one empty cell remains in a row, column, or block, you can fill in the missing number.',
      relatedStrategies: ['hidden_single'],
    ),
    StrategyGuide(
      id: 'naked_single',
      nameKo: '네이키드 싱글',
      nameEn: 'Naked Single',
      categoryKo: '기초',
      categoryEn: 'Basic',
      difficultyLevel: 1,
      summaryKo: '한 칸에 들어갈 수 있는 후보 숫자가 하나뿐인 경우입니다.',
      summaryEn: 'A cell has only one possible candidate number.',
      relatedStrategies: ['hidden_single'],
    ),
    StrategyGuide(
      id: 'hidden_single',
      nameKo: '히든 싱글',
      nameEn: 'Hidden Single',
      categoryKo: '기초',
      categoryEn: 'Basic',
      difficultyLevel: 1,
      summaryKo: '특정 숫자가 유닛(행/열/블록) 내에서 한 칸에만 들어갈 수 있는 경우입니다.',
      summaryEn: 'A number can only go in one cell within a unit.',
      relatedStrategies: ['naked_single', 'last_in_unit'],
    ),
    StrategyGuide(
      id: 'naked_pair',
      nameKo: '네이키드 페어',
      nameEn: 'Naked Pair',
      categoryKo: '중급',
      categoryEn: 'Intermediate',
      difficultyLevel: 2,
      summaryKo: '같은 유닛 내 두 칸이 동일한 2개 후보만 가지면, 다른 칸에서 그 숫자들을 제거할 수 있습니다.',
      summaryEn: 'Two cells in a unit with the same two candidates eliminate those numbers from other cells.',
      relatedStrategies: ['naked_triple', 'hidden_pair'],
    ),
    StrategyGuide(
      id: 'naked_triple',
      nameKo: '네이키드 트리플',
      nameEn: 'Naked Triple',
      categoryKo: '중급',
      categoryEn: 'Intermediate',
      difficultyLevel: 2,
      summaryKo: '같은 유닛 내 세 칸이 3개 이하의 동일 후보를 공유하면, 다른 칸에서 그 숫자들을 제거할 수 있습니다.',
      summaryEn: 'Three cells sharing up to three candidates eliminate those numbers from other cells.',
      relatedStrategies: ['naked_pair'],
    ),
    StrategyGuide(
      id: 'hidden_pair',
      nameKo: '히든 페어',
      nameEn: 'Hidden Pair',
      categoryKo: '중급',
      categoryEn: 'Intermediate',
      difficultyLevel: 2,
      summaryKo: '유닛 내에서 두 숫자가 같은 두 칸에만 나타나면, 그 칸의 다른 후보를 제거할 수 있습니다.',
      summaryEn: 'Two numbers appear only in the same two cells within a unit.',
      relatedStrategies: ['naked_pair'],
    ),
    StrategyGuide(
      id: 'pointing_pair',
      nameKo: '포인팅 페어',
      nameEn: 'Pointing Pair',
      categoryKo: '중급',
      categoryEn: 'Intermediate',
      difficultyLevel: 2,
      summaryKo: '블록 내에서 특정 숫자가 한 행/열에만 위치하면, 그 행/열의 블록 바깥 칸에서 제거할 수 있습니다.',
      summaryEn: 'A number in a block restricted to one row/column can be eliminated from that row/column outside the block.',
      relatedStrategies: ['box_line_reduction'],
    ),
    StrategyGuide(
      id: 'box_line_reduction',
      nameKo: '박스/라인 축소',
      nameEn: 'Box/Line Reduction',
      categoryKo: '중급',
      categoryEn: 'Intermediate',
      difficultyLevel: 2,
      summaryKo: '행/열 내에서 특정 숫자가 한 블록에만 위치하면, 그 블록의 다른 칸에서 제거할 수 있습니다.',
      summaryEn: 'A number in a row/column restricted to one block can be eliminated from that block.',
      relatedStrategies: ['pointing_pair'],
    ),
    StrategyGuide(
      id: 'x_wing',
      nameKo: 'X-Wing',
      nameEn: 'X-Wing',
      categoryKo: '고급',
      categoryEn: 'Advanced',
      difficultyLevel: 3,
      summaryKo: '두 행에서 특정 숫자가 같은 두 열에만 위치하면, 그 열의 다른 행에서 제거할 수 있습니다.',
      summaryEn: 'A number appearing in exactly two columns in two rows allows elimination in those columns.',
      relatedStrategies: ['swordfish'],
    ),
    StrategyGuide(
      id: 'swordfish',
      nameKo: 'Swordfish',
      nameEn: 'Swordfish',
      categoryKo: '고급',
      categoryEn: 'Advanced',
      difficultyLevel: 3,
      summaryKo: 'X-Wing의 확장으로, 세 행과 세 열에 걸쳐 후보를 제거합니다.',
      summaryEn: 'Extension of X-Wing pattern across three rows and three columns.',
      relatedStrategies: ['x_wing'],
    ),
    StrategyGuide(
      id: 'xy_wing',
      nameKo: 'XY-Wing',
      nameEn: 'XY-Wing',
      categoryKo: '고급',
      categoryEn: 'Advanced',
      difficultyLevel: 3,
      summaryKo: '피벗 셀과 두 날개 셀의 후보 관계를 이용해 공통으로 보이는 칸의 후보를 제거합니다.',
      summaryEn: 'A pivot cell and two wing cells eliminate candidates from cells that see both wings.',
      relatedStrategies: ['xyz_wing'],
    ),
    StrategyGuide(
      id: 'coloring',
      nameKo: '컬러링',
      nameEn: 'Simple Coloring',
      categoryKo: '전문가',
      categoryEn: 'Expert',
      difficultyLevel: 4,
      summaryKo: '특정 숫자의 강한 링크 체인을 두 색으로 칠해 모순을 찾아 후보를 제거합니다.',
      summaryEn: 'Color strong links in chains to find contradictions and eliminate candidates.',
      relatedStrategies: ['x_wing'],
    ),
  ];
}
