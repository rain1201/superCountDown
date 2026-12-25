import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/overlay_settings.dart';

/// Stores overlay settings alongside countdown events in SharedPreferences.
class SettingsStorage {
  SettingsStorage(this._prefs);

  static const String _key = 'overlay_settings';

  final SharedPreferences _prefs;

  static Future<SettingsStorage> open() async {
    return SettingsStorage(await SharedPreferences.getInstance());
  }

  OverlaySettings load() {
    final raw = _prefs.getString(_key);
    if (raw == null || raw.isEmpty) return const OverlaySettings();
    try {
      return OverlaySettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const OverlaySettings();
    }
  }

  Future<void> save(OverlaySettings settings) {
    return _prefs.setString(_key, jsonEncode(settings.toJson()));
  }
}
