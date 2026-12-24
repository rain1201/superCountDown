import 'package:flutter_test/flutter_test.dart';
import 'package:super_countdown/models/countdown_event.dart';

void main() {
  final start = DateTime(2026, 1, 1, 8);
  final target = DateTime(2026, 1, 31, 8);

  CountdownEvent makeEvent() => CountdownEvent(
        id: '1',
        title: '考试',
        startedAt: start,
        targetAt: target,
      );

  test('remaining time is clamped at zero after target passes', () {
    final event = makeEvent();
    expect(event.remaining(DateTime(2026, 1, 10, 8)), const Duration(days: 21));
    expect(event.remaining(target), Duration.zero);
    expect(event.remaining(DateTime(2026, 2, 1)), Duration.zero);
    expect(event.isDone(DateTime(2026, 2, 1)), isTrue);
  });

  test('reset restarts the same duration from the current time', () {
    final now = DateTime(2026, 6, 1, 12);
    final reset = makeEvent().reset(now);

    expect(reset.id, '1');
    expect(reset.title, '考试');
    expect(reset.startedAt, now);
    expect(reset.targetAt, DateTime(2026, 7, 1, 12));
    expect(reset.duration, const Duration(days: 30));
    expect(reset.remaining(now), const Duration(days: 30));
  });

  test('JSON round-trip preserves all fields', () {
    final event = makeEvent();
    final decoded = CountdownEvent.fromJson(event.toJson());
    expect(decoded.id, event.id);
    expect(decoded.title, event.title);
    expect(decoded.startedAt, event.startedAt);
    expect(decoded.targetAt, event.targetAt);
  });
}
