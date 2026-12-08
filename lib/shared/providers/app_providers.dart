import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/database/local_database.dart';
final databaseProvider = Provider((ref) => LocalDatabase.instance);
final preferencesProvider = FutureProvider((ref) => SharedPreferences.getInstance());
final themeModeProvider = StateProvider((ref) => ThemeMode.system);
final localeProvider = StateProvider((ref) => const Locale('en'));
