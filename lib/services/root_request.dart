import 'dart:async';
import 'dart:io';

/// Attempts to acquire root via Magisk's `su` on app startup.
///
/// Runs in the background so a Magisk grant dialog never blocks the UI.
/// Devices without Magisk or with root denied simply return false.
Future<bool> requestMagiskRoot() async {
  for (final path in const <String>['su', '/system/bin/su', '/sbin/su']) {
    try {
      final result = await Process.run(path, <String>['-c', 'id'])
          .timeout(const Duration(seconds: 15));
      // `su` was found; Magisk has already handled allow/deny, so stop here
      // to avoid triggering multiple prompts through different paths.
      return result.exitCode == 0;
    } on ProcessException {
      continue;
    } on TimeoutException {
      // The grant dialog may still be open; do not spawn another `su`.
      return false;
    } catch (_) {
      continue;
    }
  }
  return false;
}
