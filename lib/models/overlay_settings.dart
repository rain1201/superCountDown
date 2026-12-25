import 'package:flutter/foundation.dart';

/// Configuration for the persistent floating overlay.
@immutable
class OverlaySettings {
  const OverlaySettings({
    this.enabled = true,
    this.thresholdDays = 30,
    this.initialOpacity = 0.4,
    this.maxOpacity = 1.0,
  });

  final bool enabled;
  final int thresholdDays;
  final double initialOpacity;
  final double maxOpacity;

  OverlaySettings copyWith({
    bool? enabled,
    int? thresholdDays,
    double? initialOpacity,
    double? maxOpacity,
  }) {
    return OverlaySettings(
      enabled: enabled ?? this.enabled,
      thresholdDays: thresholdDays ?? this.thresholdDays,
      initialOpacity: initialOpacity ?? this.initialOpacity,
      maxOpacity: maxOpacity ?? this.maxOpacity,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'enabled': enabled,
        'thresholdDays': thresholdDays,
        'initialOpacity': initialOpacity,
        'maxOpacity': maxOpacity,
      };

  factory OverlaySettings.fromJson(Map<String, dynamic> json) {
    return OverlaySettings(
      enabled: json['enabled'] as bool? ?? true,
      thresholdDays: (json['thresholdDays'] as num?)?.toInt() ?? 30,
      initialOpacity: (json['initialOpacity'] as num?)?.toDouble() ?? 0.4,
      maxOpacity: (json['maxOpacity'] as num?)?.toDouble() ?? 1.0,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is OverlaySettings &&
        other.enabled == enabled &&
        other.thresholdDays == thresholdDays &&
        other.initialOpacity == initialOpacity &&
        other.maxOpacity == maxOpacity;
  }

  @override
  int get hashCode => Object.hash(enabled, thresholdDays, initialOpacity, maxOpacity);
}
