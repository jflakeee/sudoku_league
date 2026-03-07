/// Print Screen
///
/// ConsumerWidget that generates sudoku puzzle PDFs using the `pdf` package
/// and prints/previews them via the `printing` package.
/// Supports 5 layout options (1/2/4/6/9 puzzles per page) and answer key toggle.

import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../core/constants/game_constants.dart';

// ---------------------------------------------------------------------------
// Layout options
// ---------------------------------------------------------------------------

enum PrintLayout {
  single(1, '1개'),
  two(2, '2개'),
  four(4, '4개'),
  six(6, '6개'),
  nine(9, '9개');

  final int count;
  final String label;
  const PrintLayout(this.count, this.label);
}

class PrintScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic> params;

  const PrintScreen({super.key, required this.params});

  @override
  ConsumerState<PrintScreen> createState() => _PrintScreenState();
}

class _PrintScreenState extends ConsumerState<PrintScreen> {
  PrintLayout _layout = PrintLayout.single;
  bool _showAnswerKey = false;

  List<Map<String, dynamic>> get _entries {
    final entries = widget.params['entries'];
    if (entries is List) {
      return entries.map((e) {
        if (e is Map<String, dynamic>) return e;
        return <String, dynamic>{};
      }).toList();
    }
    return [];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('인쇄'),
        actions: [
          IconButton(
            icon: const Icon(Icons.print),
            tooltip: '인쇄',
            onPressed: _entries.isEmpty ? null : _handlePrint,
          ),
        ],
      ),
      body: _entries.isEmpty
          ? const Center(
              child: Text('인쇄할 퍼즐이 없습니다.',
                  style: TextStyle(fontSize: 16, color: Colors.grey)))
          : Column(
              children: [
                // Settings bar
                _SettingsBar(
                  layout: _layout,
                  showAnswerKey: _showAnswerKey,
                  onLayoutChanged: (l) => setState(() => _layout = l),
                  onAnswerKeyChanged: (v) =>
                      setState(() => _showAnswerKey = v),
                ),

                // Preview
                Expanded(
                  child: PdfPreview(
                    build: (_) => _generatePdf(),
                    useActions: false,
                    canChangeOrientation: false,
                    canChangePageFormat: false,
                    canDebug: false,
                  ),
                ),
              ],
            ),
    );
  }

  void _handlePrint() async {
    final pdfBytes = await _generatePdf();
    await Printing.layoutPdf(onLayout: (_) => pdfBytes);
  }

  Future<Uint8List> _generatePdf() async {
    final pdf = pw.Document();
    final entries = _entries;

    if (entries.isEmpty) {
      pdf.addPage(pw.Page(
        build: (context) => pw.Center(
          child: pw.Text('No puzzles to print'),
        ),
      ));
      return pdf.save();
    }

    // Build puzzle pages
    final puzzlesPerPage = _layout.count;

    for (int i = 0; i < entries.length; i += puzzlesPerPage) {
      final batch = entries.sublist(
          i, min(i + puzzlesPerPage, entries.length));

      pdf.addPage(pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        build: (context) {
          return _buildPuzzlePage(batch, puzzlesPerPage);
        },
      ));

      // Answer key page
      if (_showAnswerKey) {
        pdf.addPage(pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(24),
          build: (context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('Answer Key',
                    style: pw.TextStyle(
                        fontSize: 16, fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 12),
                _buildPuzzlePage(batch, puzzlesPerPage, showSolution: true),
              ],
            );
          },
        ));
      }
    }

    return pdf.save();
  }

  pw.Widget _buildPuzzlePage(
    List<Map<String, dynamic>> batch,
    int perPage, {
    bool showSolution = false,
  }) {
    // Calculate grid layout
    int cols, rows;
    switch (perPage) {
      case 1:
        cols = 1;
        rows = 1;
        break;
      case 2:
        cols = 1;
        rows = 2;
        break;
      case 4:
        cols = 2;
        rows = 2;
        break;
      case 6:
        cols = 2;
        rows = 3;
        break;
      case 9:
        cols = 3;
        rows = 3;
        break;
      default:
        cols = 1;
        rows = 1;
    }

    final cellSizeBase = perPage == 1 ? 40.0 : perPage <= 4 ? 28.0 : 20.0;

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: List.generate(rows, (r) {
        return pw.Expanded(
          child: pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: List.generate(cols, (c) {
              final idx = r * cols + c;
              if (idx >= batch.length) return pw.Expanded(child: pw.SizedBox());
              return pw.Expanded(
                child: pw.Padding(
                  padding: const pw.EdgeInsets.all(4),
                  child: _buildSinglePuzzle(
                      batch[idx], cellSizeBase, showSolution),
                ),
              );
            }),
          ),
        );
      }),
    );
  }

  pw.Widget _buildSinglePuzzle(
    Map<String, dynamic> entry,
    double cellSize,
    bool showSolution,
  ) {
    final boardSize = (entry['boardSize'] as int?) ?? 9;
    final difficulty = entry['difficulty'] as String? ?? 'easy';
    final variant = entry['variant'] as String? ?? 'standard';
    final diffLabel = kDifficultyLabels[difficulty] ?? difficulty;
    final variantLabel = kVariantLabels[variant] ?? variant;

    List<List<int>>? board;
    if (showSolution) {
      board = _parseBoard(entry['solution']);
    }
    board ??= _parseBoard(entry['puzzle']);
    final given = _parseGiven(entry['given'], boardSize);

    final blockRows = _blockRows(boardSize);
    final blockCols = _blockCols(boardSize);

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.center,
      children: [
        pw.Text('$diffLabel${variant != 'standard' ? ' - $variantLabel' : ''}',
            style: pw.TextStyle(
                fontSize: cellSize * 0.35, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 4),
        if (board != null)
          pw.Table(
            border: pw.TableBorder.all(
              color: PdfColors.black,
              width: 0.5,
            ),
            children: List.generate(boardSize, (r) {
              return pw.TableRow(
                children: List.generate(boardSize, (c) {
                  final val = board![r][c];
                  final isGiven = given?[r][c] ?? (val > 0);

                  // Bold border logic
                  double topW = r % blockRows == 0 ? 2.0 : 0;
                  double leftW = c % blockCols == 0 ? 2.0 : 0;
                  double bottomW = r == boardSize - 1 ? 2.0 : 0;
                  double rightW = c == boardSize - 1 ? 2.0 : 0;

                  return pw.Container(
                    width: cellSize,
                    height: cellSize,
                    decoration: pw.BoxDecoration(
                      border: pw.Border(
                        top: pw.BorderSide(width: topW),
                        left: pw.BorderSide(width: leftW),
                        bottom: pw.BorderSide(width: bottomW),
                        right: pw.BorderSide(width: rightW),
                      ),
                    ),
                    alignment: pw.Alignment.center,
                    child: val > 0
                        ? pw.Text(
                            '$val',
                            style: pw.TextStyle(
                              fontSize: cellSize * 0.5,
                              fontWeight: isGiven && !showSolution
                                  ? pw.FontWeight.bold
                                  : pw.FontWeight.normal,
                              color: showSolution && !isGiven
                                  ? PdfColors.blue700
                                  : PdfColors.black,
                            ),
                          )
                        : pw.SizedBox(),
                  );
                }),
              );
            }),
          )
        else
          pw.Text('No puzzle data', style: const pw.TextStyle(fontSize: 10)),
      ],
    );
  }

  List<List<int>>? _parseBoard(dynamic data) {
    if (data == null) return null;
    if (data is List) {
      return data.map<List<int>>((row) {
        if (row is List) return row.cast<int>();
        return <int>[];
      }).toList();
    }
    return null;
  }

  List<List<bool>>? _parseGiven(dynamic data, int size) {
    if (data == null) return null;
    if (data is List) {
      return data.map<List<bool>>((row) {
        if (row is List) return row.cast<bool>();
        return List.filled(size, false);
      }).toList();
    }
    return null;
  }

  int _blockRows(int boardSize) {
    switch (boardSize) {
      case 4:
        return 2;
      case 6:
        return 2;
      case 9:
        return 3;
      case 12:
        return 3;
      case 16:
        return 4;
      default:
        return 3;
    }
  }

  int _blockCols(int boardSize) {
    switch (boardSize) {
      case 4:
        return 2;
      case 6:
        return 3;
      case 9:
        return 3;
      case 12:
        return 4;
      case 16:
        return 4;
      default:
        return 3;
    }
  }
}

// ---------------------------------------------------------------------------
// Settings bar
// ---------------------------------------------------------------------------

class _SettingsBar extends StatelessWidget {
  final PrintLayout layout;
  final bool showAnswerKey;
  final ValueChanged<PrintLayout> onLayoutChanged;
  final ValueChanged<bool> onAnswerKeyChanged;

  const _SettingsBar({
    required this.layout,
    required this.showAnswerKey,
    required this.onLayoutChanged,
    required this.onAnswerKeyChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).dividerColor,
          ),
        ),
      ),
      child: Row(
        children: [
          // Layout selector
          const Text('레이아웃: ', style: TextStyle(fontSize: 13)),
          const SizedBox(width: 4),
          DropdownButton<PrintLayout>(
            value: layout,
            isDense: true,
            underline: const SizedBox(),
            items: PrintLayout.values.map((l) {
              return DropdownMenuItem(
                value: l,
                child: Text('${l.label}/페이지', style: const TextStyle(fontSize: 13)),
              );
            }).toList(),
            onChanged: (v) {
              if (v != null) onLayoutChanged(v);
            },
          ),
          const Spacer(),
          // Answer key toggle
          const Text('모범답안', style: TextStyle(fontSize: 13)),
          Switch(
            value: showAnswerKey,
            onChanged: onAnswerKeyChanged,
          ),
        ],
      ),
    );
  }
}
