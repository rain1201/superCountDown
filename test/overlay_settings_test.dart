import 'package:flutter_test/flutter_test.dart';
import 'package:super_countdown/models/overlay_settings.dart';

void main() {
  test('defaults are applied when fields are missing', () {
    final settings = OverlaySettings.fromJson(<String, dynamic>{});
    expect(settings.enabled, isTrue);
    expect(settings.thresholdDays, 30);
    expect(settings.initialOpacity, 0.4);
    expect(settings.maxOpacity, 1.0);
  });

  test('JSON round-trip preserves all fields', () {
    const settings = OverlaySettings(
      enabled: false,
      thresholdDays: 7,
      initialOpacity: 0.25,
      maxOpacity: 0.9,
    );
    final decoded = OverlaySettings.fromJson(settings.toJson());
    expect(decoded, settings);
    expect(decoded.copyWith(enabled: true).enabled, isTrue);
    expect(decoded.thresholdDays, 7);
    expect(decoded.initialOpacity, 0.25);
    expect(decoded.maxOpacity, 0.9);
  });
}
