import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';
import '../../../core/database/local_database.dart';

class AppPreferences {
  const AppPreferences({this.locale = 'en', this.theme = 'system', this.textScale = 1, this.highContrast = false, this.reducedMotion = false, this.defaultCurrency = 'MMK'});
  final String locale, theme, defaultCurrency;
  final double textScale;
  final bool highContrast, reducedMotion;
  ThemeMode get themeMode => switch (theme) { 'light' => ThemeMode.light, 'dark' => ThemeMode.dark, _ => ThemeMode.system };
  Locale get localeValue => Locale(locale);
  AppPreferences copyWith({String? locale, String? theme, double? textScale, bool? highContrast, bool? reducedMotion, String? defaultCurrency}) => AppPreferences(locale: locale ?? this.locale, theme: theme ?? this.theme, textScale: textScale ?? this.textScale, highContrast: highContrast ?? this.highContrast, reducedMotion: reducedMotion ?? this.reducedMotion, defaultCurrency: defaultCurrency ?? this.defaultCurrency);
  Map<String, Object> toJson() => {'locale': locale, 'theme': theme, 'textScale': textScale, 'highContrast': highContrast, 'reducedMotion': reducedMotion, 'defaultCurrency': defaultCurrency};
  factory AppPreferences.fromJson(String raw) { final map = jsonDecode(raw) as Map; final scale = ((map['textScale'] as num?)?.toDouble() ?? 1).clamp(.85, 1.4).toDouble(); return AppPreferences(locale: map['locale'] as String? ?? 'en', theme: map['theme'] as String? ?? 'system', textScale: scale, highContrast: map['highContrast'] as bool? ?? false, reducedMotion: map['reducedMotion'] as bool? ?? false, defaultCurrency: map['defaultCurrency'] as String? ?? 'MMK'); }
}

class PreferencesRepository {
  const PreferencesRepository(this.database);
  final LocalDatabase database;
  static const key = 'app_preferences_v1';
  Future<AppPreferences> load() async { final db = await database.database; final rows = await db.query('app_settings', where: 'key=?', whereArgs: [key], limit: 1); if (rows.isEmpty) return const AppPreferences(); try { return AppPreferences.fromJson(rows.first['value'] as String); } catch (_) { return const AppPreferences(); } }
  Future<void> save(AppPreferences preferences) async { final db = await database.database; await db.insert('app_settings', {'key': key, 'value': jsonEncode(preferences.toJson()), 'updated_at': DateTime.now().millisecondsSinceEpoch}, conflictAlgorithm: ConflictAlgorithm.replace); }
}

class AppPreferencesController extends StateNotifier<AppPreferences> {
  AppPreferencesController(this.repository) : super(const AppPreferences()) { _load(); }
  final PreferencesRepository repository;
  Future<void> _load() async { state = await repository.load(); }
  Future<void> update(AppPreferences next) async { state = next; await repository.save(next); }
  Future<void> reset() => update(const AppPreferences());
}

final preferencesControllerProvider = StateNotifierProvider<AppPreferencesController, AppPreferences>((ref) => AppPreferencesController(const PreferencesRepository(LocalDatabase.instance)));
