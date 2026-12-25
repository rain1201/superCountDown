import 'package:flutter/foundation.dart';

/// Configuration for the persistent floating overlay.
@immutable
class OverlaySettings {
  const OverlaySettings({
    this.enabled = true,
    this.thresholdDays = 30,
    this.initialOpacity = 0.4,
    this.maxOpacity = 1.0,
    this.horizontalAlignment = 2,
    this.verticalAlignment = 0,
    this.offsetXDp = 12,
    this.offsetYDp = 60,
    this.textSizeSp = 15,
    this.paddingDp = 10,
    this.cornerRadiusDp = 0,
    this.backgroundStyle = 0,
    this.boldText = false,
  });

  final bool enabled;
  final int thresholdDays;
  final double initialOpacity;
  final double maxOpacity;

  /// 0 = left, 1 = center, 2 = right.
  final int horizontalAlignment;

  /// 0 = top, 1 = center, 2 = bottom.
  final int verticalAlignment;
  final int offsetXDp;
  final int offsetYDp;
  final int textSizeSp;
  final int paddingDp;
  final int cornerRadiusDp;

  /// 0 = black/white, 1 = white/black, 2 = navy/white, 3 = green/white.
  final int backgroundStyle;
  final bool boldText;

  OverlaySettings copyWith({
    bool? enabled,
    int? thresholdDays,
    double? initialOpacity,
    double? maxOpacity,
    int? horizontalAlignment,
    int? verticalAlignment,
    int? offsetXDp,
    int? offsetYDp,
    int? textSizeSp,
    int? paddingDp,
    int? cornerRadiusDp,
    int? backgroundStyle,
    bool? boldText,
  }) {
    return OverlaySettings(
      enabled: enabled ?? this.enabled,
      thresholdDays: thresholdDays ?? this.thresholdDays,
      initialOpacity: initialOpacity ?? this.initialOpacity,
      maxOpacity: maxOpacity ?? this.maxOpacity,
      horizontalAlignment: horizontalAlignment ?? this.horizontalAlignment,
      verticalAlignment: verticalAlignment ?? this.verticalAlignment,
      offsetXDp: offsetXDp ?? this.offsetXDp,
      offsetYDp: offsetYDp ?? this.offsetYDp,
      textSizeSp: textSizeSp ?? this.textSizeSp,
      paddingDp: paddingDp ?? this.paddingDp,
      cornerRadiusDp: cornerRadiusDp ?? this.cornerRadiusDp,
      backgroundStyle: backgroundStyle ?? this.backgroundStyle,
      boldText: boldText ?? this.boldText,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'enabled': enabled,
        'thresholdDays': thresholdDays,
        'initialOpacity': initialOpacity,
        'maxOpacity': maxOpacity,
        'horizontalAlignment': horizontalAlignment,
        'verticalAlignment': verticalAlignment,
        'offsetXDp': offsetXDp,
        'offsetYDp': offsetYDp,
        'textSizeSp': textSizeSp,
        'paddingDp': paddingDp,
        'cornerRadiusDp': cornerRadiusDp,
        'backgroundStyle': backgroundStyle,
        'boldText': boldText,
      };

  factory OverlaySettings.fromJson(Map<String, dynamic> json) {
    return OverlaySettings(
      enabled: json['enabled'] as bool? ?? true,
      thresholdDays: (json['thresholdDays'] as num?)?.toInt() ?? 30,
      initialOpacity: (json['initialOpacity'] as num?)?.toDouble() ?? 0.4,
      maxOpacity: (json['maxOpacity'] as num?)?.toDouble() ?? 1.0,
      horizontalAlignment: (json['horizontalAlignment'] as num?)?.toInt() ?? 2,
      verticalAlignment: (json['verticalAlignment'] as num?)?.toInt() ?? 0,
      offsetXDp: (json['offsetXDp'] as num?)?.toInt() ?? 12,
      offsetYDp: (json['offsetYDp'] as num?)?.toInt() ?? 60,
      textSizeSp: (json['textSizeSp'] as num?)?.toInt() ?? 15,
      paddingDp: (json['paddingDp'] as num?)?.toInt() ?? 10,
      cornerRadiusDp: (json['cornerRadiusDp'] as num?)?.toInt() ?? 0,
      backgroundStyle: (json['backgroundStyle'] as num?)?.toInt() ?? 0,
      boldText: json['boldText'] as bool? ?? false,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is OverlaySettings &&
        other.enabled == enabled &&
        other.thresholdDays == thresholdDays &&
        other.initialOpacity == initialOpacity &&
        other.maxOpacity == maxOpacity &&
        other.horizontalAlignment == horizontalAlignment &&
        other.verticalAlignment == verticalAlignment &&
        other.offsetXDp == offsetXDp &&
        other.offsetYDp == offsetYDp &&
        other.textSizeSp == textSizeSp &&
        other.paddingDp == paddingDp &&
        other.cornerRadiusDp == cornerRadiusDp &&
        other.backgroundStyle == backgroundStyle &&
        other.boldText == boldText;
  }

  @override
  int get hashCode => Object.hash(
        enabled,
        thresholdDays,
        initialOpacity,
        maxOpacity,
        horizontalAlignment,
        verticalAlignment,
        offsetXDp,
        offsetYDp,
        textSizeSp,
        paddingDp,
        cornerRadiusDp,
        backgroundStyle,
        boldText,
      );
}
