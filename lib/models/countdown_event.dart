import 'package:flutter/foundation.dart';

/// A single countdown event.
///
/// [startedAt] records when the current countdown cycle began, so resetting
/// can restart an identical duration from the current time.
@immutable
class CountdownEvent {
  const CountdownEvent({
    required this.id,
    required this.title,
    required this.startedAt,
    required this.targetAt,
  });

  final String id;
  final String title;
  final DateTime startedAt;
  final DateTime targetAt;

  /// Length of one countdown cycle, preserved across resets.
  Duration get duration => targetAt.difference(startedAt);

  Duration remaining(DateTime now) {
    final diff = targetAt.difference(now);
    return diff.isNegative ? Duration.zero : diff;
  }

  bool isDone(DateTime now) => !targetAt.isAfter(now);

  /// Starts a new cycle of the same [duration] from [now].
  CountdownEvent reset(DateTime now) {
    return CountdownEvent(
      id: id,
      title: title,
      startedAt: now,
      targetAt: now.add(duration),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'startedAt': startedAt.microsecondsSinceEpoch,
        'targetAt': targetAt.microsecondsSinceEpoch,
      };

  factory CountdownEvent.fromJson(Map<String, dynamic> json) {
    return CountdownEvent(
      id: json['id'] as String,
      title: json['title'] as String,
      startedAt: DateTime.fromMicrosecondsSinceEpoch(json['startedAt'] as int),
      targetAt: DateTime.fromMicrosecondsSinceEpoch(json['targetAt'] as int),
    );
  }
}
