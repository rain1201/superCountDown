import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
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
          'durationMicros': const Duration(days: 10).inMicroseconds,
        },
      ]),
    });

    await tester.pumpWidget(const CountdownApp());
    await tester.pumpAndSettle();

    expect(find.text('Persisted Event'), findsOneWidget);
    expect(find.text('重置'), findsOneWidget);
    expect(find.text('删除'), findsOneWidget);
  });

  testWidgets('adds an event with duration chosen from wheels', (tester) async {
    await tester.pumpWidget(const CountdownApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('添加倒计日'));
    await tester.pumpAndSettle();

    expect(find.text('开始时间'), findsOneWidget);
    expect(find.text('倒计时长'), findsOneWidget);
    expect(find.byType(CupertinoPicker), findsNWidgets(3));

    await tester.enterText(find.byType(TextField), 'My Event');
    final daysPicker = tester.widget<CupertinoPicker>(
      find.byType(CupertinoPicker).first,
    );
    (daysPicker.scrollController as FixedExtentScrollController)
        .jumpToItem(5);
    await tester.pumpAndSettle();

    await tester.tap(find.text('添加'));
    await tester.pumpAndSettle();

    expect(find.text('My Event'), findsOneWidget);
    expect(find.textContaining('时长 5 天'), findsOneWidget);
  });

  testWidgets('rejects zero duration', (tester) async {
    await tester.pumpWidget(const CountdownApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('添加倒计日'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Zero');
    final daysPicker = tester.widget<CupertinoPicker>(
      find.byType(CupertinoPicker).first,
    );
    (daysPicker.scrollController as FixedExtentScrollController)
        .jumpToItem(0);
    await tester.pumpAndSettle();

    await tester.tap(find.text('添加'));
    await tester.pumpAndSettle();

    expect(find.text('请输入大于 0 的倒计时长'), findsOneWidget);
  });

  testWidgets('settings page renders overlay controls and persists switch',
      (tester) async {
    await tester.pumpWidget(const CountdownApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('设置'));
    await tester.pumpAndSettle();

    expect(find.text('悬浮窗开关'), findsOneWidget);
    expect(find.text('出现时间'), findsOneWidget);
    expect(find.text('初始不透明度'), findsOneWidget);
    expect(find.text('最高不透明度'), findsOneWidget);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('overlay_settings');
    expect(raw, isNotNull);
    expect((jsonDecode(raw!) as Map<String, dynamic>)['enabled'], isFalse);

    await tester.scrollUntilVisible(find.text('样式'), 300);
    expect(find.text('位置'), findsOneWidget);
    expect(find.text('样式'), findsOneWidget);
    expect(find.text('水平对齐'), findsOneWidget);
    expect(find.text('垂直对齐'), findsOneWidget);
  });
}
