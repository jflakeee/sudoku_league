import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku_league/core/models/settings.dart';

void main() {
  group('Settings - Phase 2 fields', () {
    test('defaults have Phase 2 fields disabled', () {
      const settings = Settings();
      expect(settings.colorBlindMode, false);
      expect(settings.largeText, false);
      expect(settings.dailyNotification, false);
      expect(settings.streakNotification, false);
    });

    test('copyWith updates Phase 2 fields', () {
      const settings = Settings();
      final updated = settings.copyWith(
        colorBlindMode: true,
        largeText: true,
        dailyNotification: true,
        streakNotification: true,
      );
      expect(updated.colorBlindMode, true);
      expect(updated.largeText, true);
      expect(updated.dailyNotification, true);
      expect(updated.streakNotification, true);
    });

    test('toJson includes Phase 2 fields', () {
      const settings = Settings(
        colorBlindMode: true,
        largeText: true,
        dailyNotification: true,
        streakNotification: false,
      );
      final json = settings.toJson();
      expect(json['colorBlindMode'], true);
      expect(json['largeText'], true);
      expect(json['dailyNotification'], true);
      expect(json['streakNotification'], false);
    });

    test('fromJson restores Phase 2 fields', () {
      final json = {
        'colorBlindMode': true,
        'largeText': true,
        'dailyNotification': false,
        'streakNotification': true,
      };
      final settings = Settings.fromJson(json);
      expect(settings.colorBlindMode, true);
      expect(settings.largeText, true);
      expect(settings.dailyNotification, false);
      expect(settings.streakNotification, true);
    });

    test('fromJson handles missing Phase 2 fields gracefully', () {
      final json = <String, dynamic>{};
      final settings = Settings.fromJson(json);
      expect(settings.colorBlindMode, false);
      expect(settings.largeText, false);
      expect(settings.dailyNotification, false);
      expect(settings.streakNotification, false);
    });

    test('copyWith preserves existing Phase 2 fields when not specified', () {
      const settings = Settings(
        colorBlindMode: true,
        largeText: true,
      );
      final updated = settings.copyWith(sound: false);
      expect(updated.colorBlindMode, true);
      expect(updated.largeText, true);
      expect(updated.sound, false);
    });
  });
}
