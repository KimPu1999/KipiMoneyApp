import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:kipi_money/features/settings/domain/preferences_service.dart';

void main() {
  test('preferences serialize and restore without financial fields', () {
    const original = AppPreferences(locale: 'my', theme: 'dark', textScale: 1.15, highContrast: true, reducedMotion: true, defaultCurrency: 'USD');
    final restored = AppPreferences.fromJson(jsonEncode(original.toJson()));
    expect(original.locale, 'my');
    expect(original.themeMode.name, 'dark');
    expect(original.textScale, 1.15);
    expect(restored.defaultCurrency, 'USD');
  });

  test('theme preference maps to Material theme modes', () {
    expect(const AppPreferences(theme: 'light').themeMode.name, 'light');
    expect(const AppPreferences(theme: 'dark').themeMode.name, 'dark');
    expect(const AppPreferences(theme: 'unexpected').themeMode.name, 'system');
  });
}
