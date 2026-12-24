import 'package:flutter/material.dart';

class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.schemaVersion = 1,
    this.seedInitialized = false,
  });

  final ThemeMode themeMode;
  final int schemaVersion;
  final bool seedInitialized;

  AppSettings copyWith({
    ThemeMode? themeMode,
    int? schemaVersion,
    bool? seedInitialized,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      schemaVersion: schemaVersion ?? this.schemaVersion,
      seedInitialized: seedInitialized ?? this.seedInitialized,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'themeMode': themeMode.name,
        'schemaVersion': schemaVersion,
        'seedInitialized': seedInitialized,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final modeName = json['themeMode'] as String?;
    final mode = ThemeMode.values.firstWhere(
      (e) => e.name == modeName,
      orElse: () => ThemeMode.system,
    );
    return AppSettings(
      themeMode: mode,
      schemaVersion: json['schemaVersion'] as int? ?? 1,
      seedInitialized: json['seedInitialized'] as bool? ?? false,
    );
  }
}
