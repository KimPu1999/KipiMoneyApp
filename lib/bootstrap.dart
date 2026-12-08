import 'dart:async';
import 'package:flutter/widgets.dart';
import 'core/database/local_database.dart';
Future<void> bootstrap(FutureOr<Widget> Function() builder) async { WidgetsFlutterBinding.ensureInitialized(); await LocalDatabase.instance.database; runApp(await builder()); }
