import 'package:flutter_test/flutter_test.dart';
import 'package:super_countdown/models/countdown_event.dart';

void main() {
  final start = DateTime(2026, 1, 1, 8);
  const duration = Duration(days: 30);

  CountdownEvent makeEvent() => CountdownEvent(
        id: '1',
        title: '考试',
        startedAt: start,
        duration: duration,
      );

  test('target and remaining time are derived from start and duration', () {
    final event = makeEvent();
    expect(event.targetAt, DateTime(2026, 1, 31, 8));
    expect(event.remaining(DateTime(2026, 1, 10, 8)), const Duration(days: 21));
    expect(event.remaining(event.targetAt), Duration.zero);
    expect(event.remaining(DateTime(2026, 2, 1)), Duration.zero);
    expect(event.isDone(DateTime(2026, 2, 1)), isTrue);
  });

  test('reset sets start to now and keeps the same duration', () {
    final now = DateTime(2026, 6, 1, 12);
    final reset = makeEvent().reset(now);

    expect(reset.id, '1');
    expect(reset.title, '考试');
    expect(reset.startedAt, now);
    expect(reset.duration, duration);
    expect(reset.targetAt, DateTime(2026, 7, 1, 12));
    expect(reset.remaining(now), duration);
  });

  test('JSON round-trip preserves all fields', () {
    final event = makeEvent();
    final decoded = CountdownEvent.fromJson(event.toJson());
    expect(decoded.id, event.id);
    expect(decoded.title, event.title);
    expect(decoded.startedAt, event.startedAt);
    expect(decoded.duration, event.duration);
  });

  test('reads legacy targetAt-based events', () {
    final legacy = <String, dynamic>{
      'id': 'old',
      'title': '旧事件',
      'startedAt': start.microsecondsSinceEpoch,
      'targetAt': DateTime(2026, 1, 11, 8).microsecondsSinceEpoch,
    };
    final event = CountdownEvent.fromJson(legacy);
    expect(event.duration, const Duration(days: 10));
    expect(event.targetAt, DateTime(2026, 1, 11, 8));
  });
}
