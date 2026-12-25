import 'package:flutter/services.dart';

/// Refreshes all home-screen widgets with the latest events/settings.
Future<void> refreshWidgets() async {
  try {
    await const MethodChannel('com.example.super_countdown/widget')
        .invokeMethod<void>('refresh');
  } catch (_) {
    // Widget bridge unavailable.
  }
}
