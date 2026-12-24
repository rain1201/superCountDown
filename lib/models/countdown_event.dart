import 'package:flutter/foundation.dart';

/// A single countdown event defined by a start time and a fixed duration.
///
/// [startedAt] records when the current countdown cycle began, so resetting
/// simply moves it to the current time while keeping [duration] unchanged.
@immutable
class CountdownEvent {
  const CountdownEvent({
    required this.id,
    required this.title,
    required this.startedAt,
    required this.duration,
  });

  final String id;
  final String title;
  final DateTime startedAt;
  final Duration duration;

  DateTime get targetAt => startedAt.add(duration);

  Duration remaining(DateTime now) {
    final diff = targetAt.difference(now);
    return diff.isNegative ? Duration.zero : diff;
  }

  bool isDone(DateTime now) => !targetAt.isAfter(now);

  /// Restarts the same [duration] from [now].
  CountdownEvent reset(DateTime now) {
    return CountdownEvent(
      id: id,
      title: title,
      startedAt: now,
      duration: duration,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'startedAt': startedAt.microsecondsSinceEpoch,
        'durationMicros': duration.inMicroseconds,
      };

  factory CountdownEvent.fromJson(Map<String, dynamic> json) {
    final startedAt =
        DateTime.fromMicrosecondsSinceEpoch(json['startedAt'] as int);
    final durationMicros = json['durationMicros'];
    // Fall back to legacy targetAt-based events from earlier versions.
    final duration = durationMicros != null
        ? Duration(microseconds: durationMicros as int)
        : DateTime.fromMicrosecondsSinceEpoch(json['targetAt'] as int)
            .difference(startedAt);
    return CountdownEvent(
      id: json['id'] as String,
      title: json['title'] as String,
      startedAt: startedAt,
      duration: duration,
    );
  }
}
