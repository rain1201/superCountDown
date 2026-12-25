import 'dart:io';

import 'package:flutter/services.dart';

/// Uses root to grant overlay/notification permissions, then starts the
/// persistent click-through overlay service.
Future<void> startRootOverlay() async {
  try {
    const pkg = 'com.example.super_countdown';
    final grant = [
      'pm grant $pkg android.permission.SYSTEM_ALERT_WINDOW',
      'pm grant $pkg android.permission.POST_NOTIFICATIONS',
      'appops set $pkg SYSTEM_ALERT_WINDOW allow',
      'cmd deviceidle whitelist +$pkg',
      'am set-standby-bucket $pkg active',
    ].join('; ');
    await Process.run('su', <String>['-c', grant])
        .timeout(const Duration(seconds: 10));

    await const MethodChannel('com.example.super_countdown/overlay')
        .invokeMethod<void>('start');
  } catch (_) {
    // Root or permissions unavailable: overlay is optional.
  }
}

/// Ensures the overlay service is running, or refreshes it if already active.
Future<void> ensureRootOverlay() async {
  try {
    await const MethodChannel('com.example.super_countdown/overlay')
        .invokeMethod<void>('start');
  } catch (_) {
    // Overlay not available.
  }
}

/// Shows sample overlay text while the settings page is open.
Future<void> startOverlayPreview() async {
  try {
    await const MethodChannel('com.example.super_countdown/overlay')
        .invokeMethod<void>('previewStart');
  } catch (_) {
    // Overlay not available.
  }
}

/// Restores the real countdown overlay when leaving the settings page.
Future<void> stopOverlayPreview() async {
  try {
    await const MethodChannel('com.example.super_countdown/overlay')
        .invokeMethod<void>('previewStop');
  } catch (_) {
    // Overlay not available.
  }
}

/// Asks the running overlay service to refresh its content immediately.
Future<void> refreshRootOverlay() async {
  try {
    await const MethodChannel('com.example.super_countdown/overlay')
        .invokeMethod<void>('refresh');
  } catch (_) {
    // Overlay not running.
  }
}
