import 'package:flutter/material.dart';

import '../models/overlay_settings.dart';
import '../services/root_overlay.dart';
import '../services/settings_storage.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  SettingsStorage? _storage;
  OverlaySettings _settings = const OverlaySettings();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final storage = await SettingsStorage.open();
      if (!mounted) return;
      setState(() {
        _storage = storage;
        _settings = storage.load();
      });
    } catch (_) {
      // Keep defaults if preferences are temporarily unavailable.
    }
  }

  Future<void> _update(OverlaySettings next) async {
    setState(() => _settings = next);
    final storage = _storage;
    if (storage == null) return;
    await storage.save(next);
    await ensureRootOverlay();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final storage = _storage;

    return Scaffold(
      appBar: AppBar(title: const Text('设置')),
      body: storage == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                SwitchListTile(
                  title: const Text('悬浮窗开关'),
                  subtitle: const Text('在其它应用上层显示倒计时'),
                  value: _settings.enabled,
                  onChanged: (value) =>
                      _update(_settings.copyWith(enabled: value)),
                ),
                const Divider(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Text('出现时间', style: theme.textTheme.titleMedium),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    '剩余 ${_settings.thresholdDays} 天以内开始显示（0 表示始终显示）',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
                Slider(
                  value: _settings.thresholdDays.toDouble(),
                  max: 180,
                  divisions: 180,
                  label: '${_settings.thresholdDays} 天',
                  onChanged: (value) =>
                      _update(_settings.copyWith(thresholdDays: value.round())),
                ),
                const Divider(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Text('初始不透明度', style: theme.textTheme.titleMedium),
                ),
                Slider(
                  value: _settings.initialOpacity,
                  min: 0.05,
                  max: 1.0,
                  divisions: 19,
                  label: '${(_settings.initialOpacity * 100).round()}%',
                  onChanged: (value) =>
                      _update(_settings.copyWith(initialOpacity: value)),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Text('最高不透明度', style: theme.textTheme.titleMedium),
                ),
                Slider(
                  value: _settings.maxOpacity,
                  min: 0.05,
                  max: 1.0,
                  divisions: 19,
                  label: '${(_settings.maxOpacity * 100).round()}%',
                  onChanged: (value) =>
                      _update(_settings.copyWith(maxOpacity: value)),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: Text(
                    '不透明度随剩余天数线性变化：达到出现阈值时为初始不透明度，'
                    '剩余 0 天时达到最高不透明度。',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            ),
    );
  }
}
