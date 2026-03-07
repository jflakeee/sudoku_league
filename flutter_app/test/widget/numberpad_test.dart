import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku_league/core/theme/app_colors.dart';
import 'package:sudoku_league/core/theme/theme_constants.dart';
import 'package:sudoku_league/features/game/widgets/numberpad.dart';

/// Wraps a widget with MaterialApp and theme containing AppColors.
Widget buildTestApp(Widget child) {
  return MaterialApp(
    theme: ThemeData(
      extensions: const [defaultLight],
    ),
    home: Scaffold(
      body: Center(child: child),
    ),
  );
}

void main() {
  group('NumberpadWidget', () {
    testWidgets('renders 9 number buttons for boardSize=9', (tester) async {
      await tester.pumpWidget(buildTestApp(
        const NumberpadWidget(boardSize: 9),
      ));

      for (int i = 1; i <= 9; i++) {
        expect(find.text('$i'), findsOneWidget);
      }
    });

    testWidgets('renders 4 number buttons for boardSize=4', (tester) async {
      await tester.pumpWidget(buildTestApp(
        const NumberpadWidget(boardSize: 4),
      ));

      for (int i = 1; i <= 4; i++) {
        expect(find.text('$i'), findsOneWidget);
      }
      // Should not have 5-9
      expect(find.text('5'), findsNothing);
    });

    testWidgets('calls onNumberTap with correct number', (tester) async {
      int? tappedNumber;

      await tester.pumpWidget(buildTestApp(
        NumberpadWidget(
          boardSize: 9,
          onNumberTap: (n) => tappedNumber = n,
        ),
      ));

      await tester.tap(find.text('7'));
      await tester.pump();

      expect(tappedNumber, equals(7));
    });

    testWidgets('does not call onNumberTap for completed numbers',
        (tester) async {
      int? tappedNumber;

      await tester.pumpWidget(buildTestApp(
        NumberpadWidget(
          boardSize: 9,
          numberCounts: const {5: 9}, // digit 5 fully placed
          onNumberTap: (n) => tappedNumber = n,
        ),
      ));

      // Tap the completed number 5
      await tester.tap(find.text('5'));
      await tester.pump();

      // Should NOT trigger callback for completed number
      expect(tappedNumber, isNull);
    });

    testWidgets('has semantics label for accessibility', (tester) async {
      await tester.pumpWidget(buildTestApp(
        const NumberpadWidget(boardSize: 9),
      ));

      // The Wrap is wrapped in a Semantics widget with label
      expect(
        find.bySemanticsLabel(RegExp(r'숫자패드')),
        findsOneWidget,
      );
    });
  });
}
