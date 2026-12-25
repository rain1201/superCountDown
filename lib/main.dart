import 'dart:async';

import 'package:flutter/material.dart';

import 'models/countdown_event.dart';
import 'services/event_storage.dart';
import 'services/root_overlay.dart';
import 'services/root_request.dart';
import 'services/widget_bridge.dart';
import 'widgets/add_event_dialog.dart';
import 'widgets/settings_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CountdownApp());
  // Request Magisk root, then keep a click-through countdown overlay on top.
  unawaited(_initRootOverlay());
  unawaited(refreshWidgets());
}

Future<void> _initRootOverlay() async {
  // Let Flutter plugins finish initializing before starting a foreground service.
  await Future<void>.delayed(const Duration(seconds: 2));
  if (await requestMagiskRoot()) {
    await startRootOverlay();
  }
}

class CountdownApp extends StatelessWidget {
  const CountdownApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '倒计日',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const CountdownHomePage(),
    );
  }
}

class CountdownHomePage extends StatefulWidget {
  const CountdownHomePage({super.key});

  @override
  State<CountdownHomePage> createState() => _CountdownHomePageState();
}

class _CountdownHomePageState extends State<CountdownHomePage>
    with WidgetsBindingObserver {
  final List<CountdownEvent> _events = <CountdownEvent>[];
  late final Future<void> _ready;
  EventStorage? _storage;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ready = _load();
    // Only minute-level precision is displayed, so a 30s tick is ample.
    _ticker = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  Future<void> _load() async {
    for (var attempt = 0; attempt < 3; attempt++) {
      try {
        final storage = await EventStorage.open();
        if (!mounted) return;
        final loaded = storage.load();
        setState(() {
          _storage = storage;
          _events
            ..clear()
            ..addAll(loaded);
        });
        unawaited(refreshWidgets());
        return;
      } catch (_) {
        await Future<void>.delayed(const Duration(milliseconds: 500));
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) setState(() {});
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _save() async {
    await _storage?.save(_events);
    await refreshRootOverlay();
    await refreshWidgets();
  }

  Future<void> _addEvent() async {
    await _ready;
    if (!mounted) return;
    final event = await showAddEventDialog(context);
    if (event == null || !mounted) return;
    setState(() => _events.insert(0, event));
    await _save();
  }

  Future<void> _reset(CountdownEvent event, DateTime now) async {
    final index = _events.indexWhere((e) => e.id == event.id);
    if (index < 0) return;
    setState(() => _events[index] = event.reset(now));
    await _save();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('已重新开始倒计时'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _delete(CountdownEvent event) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除事件'),
        content: Text('确定删除「${event.title}」吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _events.removeWhere((e) => e.id == event.id));
    await _save();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('倒计日'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: '设置',
            onPressed: () {
              Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => const SettingsPage(),
                ),
              );
            },
          ),
        ],
      ),
      body: _events.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.event_outlined, size: 56, color: colors.outline),
                  const SizedBox(height: 12),
                  Text('还没有倒计日', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    '点击右下角 + 添加事件',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 88),
              itemCount: _events.length,
              itemBuilder: (context, index) {
                final event = _events[index];
                final remaining = event.remaining(now);
                final done = remaining <= Duration.zero;
                final headlineColor = done ? colors.outline : colors.primary;

                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                event.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _headline(remaining),
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(color: headlineColor),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '开始 ${_formatDate(event.startedAt)} · 时长 ${_formatDuration(event.duration)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        Text(
                          '目标 ${_formatDate(event.targetAt)} · ${_detail(remaining)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton.icon(
                              onPressed: () => _reset(event, DateTime.now()),
                              icon: const Icon(Icons.restart_alt, size: 18),
                              label: const Text('重置'),
                            ),
                            TextButton.icon(
                              onPressed: () => _delete(event),
                              icon: const Icon(Icons.delete_outline, size: 18),
                              label: const Text('删除'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addEvent,
        tooltip: '添加倒计日',
        child: const Icon(Icons.add),
      ),
    );
  }

  static String _headline(Duration remaining) {
    if (remaining <= Duration.zero) return '已到期';
    final days = remaining.inDays;
    if (days > 0) return '$days 天';
    final hours = remaining.inHours;
    if (hours > 0) return '$hours 小时';
    return '${remaining.inMinutes} 分钟';
  }

  static String _detail(Duration remaining) {
    if (remaining <= Duration.zero) return '已到达目标时间';
    final days = remaining.inDays;
    final hours = remaining.inHours % 24;
    final minutes = remaining.inMinutes % 60;
    if (days > 0) return '余 $hours 小时 $minutes 分';
    return '余 $minutes 分';
  }

  static String _formatDuration(Duration duration) {
    final days = duration.inDays;
    final hours = duration.inHours % 24;
    final minutes = duration.inMinutes % 60;
    final parts = <String>[];
    if (days > 0) parts.add('$days 天');
    if (hours > 0) parts.add('$hours 小时');
    if (minutes > 0) parts.add('$minutes 分');
    return parts.isEmpty ? '0 分' : parts.join(' ');
  }

  static String _formatDate(DateTime time) {
    final month = time.month.toString().padLeft(2, '0');
    final day = time.day.toString().padLeft(2, '0');
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '${time.year}-$month-$day $hour:$minute';
  }
}
