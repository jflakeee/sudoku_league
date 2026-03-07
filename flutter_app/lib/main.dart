import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce/hive.dart';
import 'package:path_provider/path_provider.dart';

import 'app.dart';
import 'core/engine/variant_rules.dart';
import 'core/engine/variants/standard_variant.dart';
import 'core/engine/variants/diagonal_variant.dart';
import 'core/engine/variants/anti_knight_variant.dart';
import 'core/engine/variants/anti_king_variant.dart';
import 'core/engine/variants/even_odd_variant.dart';
import 'core/engine/variants/windoku_variant.dart';
import 'core/engine/variants/killer_variant.dart';
import 'core/engine/variants/thermo_variant.dart';
import 'core/engine/variants/arrow_variant.dart';
import 'core/engine/variants/sandwich_variant.dart';
import 'core/engine/variants/fog_of_war_variant.dart';
import 'core/services/ad_service.dart';

void _registerAllVariants() {
  VariantRegistry.register(StandardVariant());
  VariantRegistry.register(DiagonalVariant());
  VariantRegistry.register(AntiKnightVariant());
  VariantRegistry.register(AntiKingVariant());
  VariantRegistry.register(EvenOddVariant());
  VariantRegistry.register(WindokuVariant());
  VariantRegistry.register(KillerVariant());
  VariantRegistry.register(ThermoVariant());
  VariantRegistry.register(ArrowVariant());
  VariantRegistry.register(SandwichVariant());
  VariantRegistry.register(FogOfWarVariant());
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize Hive with app documents directory
  final dir = await getApplicationDocumentsDirectory();
  Hive.init(dir.path);

  // Register all variant rules
  _registerAllVariants();

  // Initialize AdMob
  final adService = AdService();
  await adService.initialize();

  runApp(
    const ProviderScope(
      child: SudokuLeagueApp(),
    ),
  );
}
