import 'package:flutter_test/flutter_test.dart';
import 'package:super_countdown/models/overlay_settings.dart';

void main() {
  test('defaults are applied when fields are missing', () {
    final settings = OverlaySettings.fromJson(<String, dynamic>{});
    expect(settings.enabled, isTrue);
    expect(settings.thresholdDays, 30);
    expect(settings.initialOpacity, 0.4);
    expect(settings.maxOpacity, 1.0);
    expect(settings.horizontalAlignment, 2);
    expect(settings.verticalAlignment, 0);
    expect(settings.offsetXDp, 12);
    expect(settings.offsetYDp, 60);
    expect(settings.textSizeSp, 15);
    expect(settings.paddingDp, 10);
    expect(settings.cornerRadiusDp, 0);
    expect(settings.backgroundStyle, 0);
    expect(settings.boldText, isFalse);
  });

  test('JSON round-trip preserves all fields', () {
    const settings = OverlaySettings(
      enabled: false,
      thresholdDays: 7,
      initialOpacity: 0.25,
      maxOpacity: 0.9,
      horizontalAlignment: 0,
      verticalAlignment: 2,
      offsetXDp: 24,
      offsetYDp: 100,
      textSizeSp: 20,
      paddingDp: 14,
      cornerRadiusDp: 8,
      backgroundStyle: 2,
      boldText: true,
    );
    final decoded = OverlaySettings.fromJson(settings.toJson());
    expect(decoded, settings);
    expect(decoded.copyWith(enabled: true).enabled, isTrue);
    expect(decoded.horizontalAlignment, 0);
    expect(decoded.cornerRadiusDp, 8);
    expect(decoded.boldText, isTrue);
  });
}
