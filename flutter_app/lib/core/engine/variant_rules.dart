/// Variant Rules Registry
///
/// Provides a centralized registry for Sudoku variant rules.
/// Each variant defines extra constraints (additional cell groups)
/// beyond standard row/col/block rules.
///
/// To add a new variant, create a class extending [VariantRule]
/// and register it via [VariantRegistry.register].
/// The core engine uses [VariantRegistry.getExtraCells] to query
/// variant-specific behavior without hard-coded branching.

import 'package:sudoku_league/core/models/cell.dart';

/// Abstract base class for all Sudoku variant rules.
///
/// Each variant must provide:
/// - A unique [key] identifier (e.g. 'standard', 'diagonal')
/// - A display [label] and [description]
/// - A list of [supportedSizes] for which this variant is playable
/// - A [getExtraCells] method returning additional constrained cells
abstract class VariantRule {
  /// Unique variant identifier (e.g. 'standard', 'diagonal').
  String get key;

  /// Display name (Korean).
  String get label;

  /// Rule description (Korean).
  String get description;

  /// Board sizes for which this variant is available.
  List<int> get supportedSizes;

  /// Whether this variant requires extra data (e.g. evenOddMap, cages).
  bool get hasExtraData => false;

  /// Returns additional constrained cells for the cell at ([row], [col])
  /// on a board of [boardSize].
  ///
  /// The returned list should NOT include the cell itself.
  /// [extraData] is variant-specific data (e.g. cages for killer).
  List<CellPosition> getExtraCells(
    int row,
    int col,
    int boardSize, {
    dynamic extraData,
  });

  /// Returns a visual style key for the cell at ([row], [col]),
  /// or null if no special styling is needed.
  ///
  /// Used by the UI layer to apply variant-specific visual indicators
  /// (e.g. diagonal background, windoku window shading).
  String? getVisualStyle(int row, int col, int boardSize) => null;

  /// Whether this variant is available for the given [boardSize].
  bool isAvailableForSize(int boardSize) => supportedSizes.contains(boardSize);
}

/// Central registry for all Sudoku variant rules.
///
/// Variants are registered at app startup and queried by the engine
/// during validation, hint calculation, and puzzle generation.
class VariantRegistry {
  static final Map<String, VariantRule> _variants = {};

  /// Register a variant rule. Overwrites any existing rule with the same key.
  static void register(VariantRule variant) {
    _variants[variant.key] = variant;
  }

  /// Get a registered variant rule by [key], or null if not found.
  static VariantRule? get(String key) => _variants[key];

  /// Get extra constrained cells for a variant at ([row], [col]).
  ///
  /// Returns an empty list for unknown variants or 'standard'.
  static List<CellPosition> getExtraCells(
    String variant,
    int row,
    int col,
    int boardSize, {
    dynamic extraData,
  }) {
    final rule = _variants[variant];
    if (rule == null) return [];
    return rule.getExtraCells(row, col, boardSize, extraData: extraData);
  }

  /// Get the visual style key for a cell in the given variant.
  ///
  /// Returns null for unknown variants or cells without special styling.
  static String? getVisualStyle(
    String variant,
    int row,
    int col,
    int boardSize,
  ) {
    final rule = _variants[variant];
    if (rule == null) return null;
    return rule.getVisualStyle(row, col, boardSize);
  }

  /// Get all variant keys available for the given [boardSize].
  static List<String> getAvailableVariants(int boardSize) {
    return _variants.entries
        .where((e) => e.value.isAvailableForSize(boardSize))
        .map((e) => e.key)
        .toList();
  }

  /// Get all registered variant rules.
  static List<VariantRule> getAll() => _variants.values.toList();

  /// Clear all registered variants (useful for testing).
  static void clear() => _variants.clear();
}
