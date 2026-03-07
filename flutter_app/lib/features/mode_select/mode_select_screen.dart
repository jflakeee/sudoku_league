import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ModeSelectScreen extends StatefulWidget {
  final bool forPrint;

  const ModeSelectScreen({super.key, this.forPrint = false});

  @override
  State<ModeSelectScreen> createState() => _ModeSelectScreenState();
}

class _ModeSelectScreenState extends State<ModeSelectScreen> {
  String _mode = 'classic';
  int _boardSize = 9;
  String _variant = 'standard';

  static const _supportedSizes = [4, 6, 9, 12, 16];
  static const _variants = ['standard', 'diagonal', 'anti-knight', 'anti-king', 'even-odd', 'windoku', 'killer'];
  static const _variantLabels = {
    'standard': '기본',
    'diagonal': '대각선',
    'anti-knight': '안티나이트',
    'anti-king': '안티킹',
    'even-odd': '짝홀',
    'windoku': '윈도쿠',
    'killer': '킬러',
  };

  bool _isVariantAvailable(String variant) {
    if (variant == 'standard') return true;
    return _boardSize == 9;
  }

  void _showDifficultyModal() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => _DifficultyModal(
        onSelect: (difficulty) {
          Navigator.pop(ctx);
          if (widget.forPrint) {
            context.push('/print', extra: {
              'difficulty': difficulty,
              'boardSize': _boardSize,
              'variant': _variant,
            });
          } else {
            context.push('/game', extra: {
              'mode': _mode,
              'difficulty': difficulty,
              'boardSize': _boardSize,
              'variant': _variant,
            });
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.forPrint ? '인쇄' : '게임 모드'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!widget.forPrint) ...[
              Text('게임 모드', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _OptionCard(
                      label: '클래식',
                      desc: '무제한 시간',
                      selected: _mode == 'classic',
                      onTap: () => setState(() => _mode = 'classic'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _OptionCard(
                      label: '타임어택',
                      desc: '제한 시간 도전',
                      selected: _mode == 'timeAttack',
                      onTap: () => setState(() => _mode = 'timeAttack'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
            Text('보드 크기', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: _supportedSizes.map((size) {
                return ChoiceChip(
                  label: Text('${size}x$size'),
                  selected: _boardSize == size,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() {
                        _boardSize = size;
                        if (!_isVariantAvailable(_variant)) {
                          _variant = 'standard';
                        }
                      });
                    }
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            Text('변형 규칙', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _variants.map((v) {
                final available = _isVariantAvailable(v);
                return ChoiceChip(
                  label: Text(_variantLabels[v] ?? v),
                  selected: _variant == v,
                  onSelected: available
                      ? (selected) {
                          if (selected) setState(() => _variant = v);
                        }
                      : null,
                );
              }).toList(),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _showDifficultyModal,
                child: const Text('다음'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OptionCard extends StatelessWidget {
  final String label;
  final String desc;
  final bool selected;
  final VoidCallback onTap;

  const _OptionCard({
    required this.label,
    required this.desc,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(
            color: selected ? Theme.of(context).colorScheme.primary : Colors.grey.shade300,
            width: selected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
          color: selected ? Theme.of(context).colorScheme.primary.withOpacity(0.1) : null,
        ),
        child: Column(
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(desc, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _DifficultyModal extends StatelessWidget {
  final void Function(String difficulty) onSelect;

  const _DifficultyModal({required this.onSelect});

  static const _difficulties = [
    ('easy', '쉬움'),
    ('normal', '보통'),
    ('hard', '어려움'),
    ('expert', '전문가'),
    ('master', '마스터'),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('난이도 선택', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            ..._difficulties.map((d) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => onSelect(d.$1),
                  child: Text(d.$2),
                ),
              ),
            )),
          ],
        ),
      ),
    );
  }
}
