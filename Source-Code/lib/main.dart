import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/storage_service.dart';
import 'data/tevora_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final store = TevoraStore(SharedPrefsStorageService(prefs));
  await store.init();
  runApp(TevoraApp(store: store));
}
