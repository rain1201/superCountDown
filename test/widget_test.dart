import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:super_countdown/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('renders the empty countdown list', (tester) async {
    await tester.pumpWidget(const CountdownApp());
    await tester.pumpAndSettle();

    expect(find.text('倒计日'), findsOneWidget);
    expect(find.text('还没有倒计日'), findsOneWidget);
  });

  testWidgets('loads persisted events on startup', (tester) async {
    final now = DateTime.now();
    SharedPreferences.setMockInitialValues(<String, Object>{
      'countdown_events': jsonEncode(<Map<String, dynamic>>[
        <String, dynamic>{
          'id': '1',
          'title': 'Persisted Event',
          'startedAt': now.microsecondsSinceEpoch,
          'targetAt': now.add(const Duration(days: 10)).microsecondsSinceEpoch,
        },
      ]),
    });

    await tester.pumpWidget(const CountdownApp());
    await tester.pumpAndSettle();

    expect(find.text('Persisted Event'), findsOneWidget);
    expect(find.text('重置'), findsOneWidget);
    expect(find.text('删除'), findsOneWidget);
  });
}
