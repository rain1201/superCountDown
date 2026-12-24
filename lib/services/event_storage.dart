import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/countdown_event.dart';

/// Loads and saves countdown events as a single compact JSON string.
class EventStorage {
  EventStorage(this._prefs);

  static const String _key = 'countdown_events';

  final SharedPreferences _prefs;

  static Future<EventStorage> open() async {
    return EventStorage(await SharedPreferences.getInstance());
  }

  List<CountdownEvent> load() {
    final raw = _prefs.getString(_key);
    if (raw == null || raw.isEmpty) return <CountdownEvent>[];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(CountdownEvent.fromJson)
          .toList(growable: true);
    } catch (_) {
      return <CountdownEvent>[];
    }
  }

  Future<void> save(List<CountdownEvent> events) {
    final raw = jsonEncode(events.map((e) => e.toJson()).toList());
    return _prefs.setString(_key, raw);
  }
}
