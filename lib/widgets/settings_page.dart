import 'dart:async';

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
    unawaited(startOverlayPreview());
  }

  @override
  void dispose() {
    unawaited(stopOverlayPreview());
    super.dispose();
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
    final storage = _storage;

    return Scaffold(
      appBar: AppBar(title: const Text('设置')),
      body: storage == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              children: [
                Card(
                  margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      '正在用示例文字预览悬浮窗，调整下方选项可实时查看效果；'
                      '预览不透明度取初始与最高的中间值。',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ),
                const _SectionTitle('显示'),
                SwitchListTile(
                  title: const Text('悬浮窗开关'),
                  subtitle: const Text('在其它应用上层显示倒计时'),
                  value: _settings.enabled,
                  onChanged: (value) =>
                      _update(_settings.copyWith(enabled: value)),
                ),
                const Divider(),
                const _SectionTitle('出现时间'),
                _LabeledSlider(
                  title: '剩余 ${_settings.thresholdDays} 天以内开始显示',
                  subtitle: '0 表示始终显示',
                  value: _settings.thresholdDays.toDouble(),
                  label: '${_settings.thresholdDays} 天',
                  max: 180,
                  divisions: 180,
                  onChanged: (v) =>
                      _update(_settings.copyWith(thresholdDays: v.round())),
                ),
                const Divider(),
                const _SectionTitle('不透明度'),
                _LabeledSlider(
                  title: '初始不透明度',
                  subtitle: '达到出现阈值时',
                  value: _settings.initialOpacity,
                  label: '${(_settings.initialOpacity * 100).round()}%',
                  min: 0.05,
                  max: 1.0,
                  divisions: 19,
                  onChanged: (v) =>
                      _update(_settings.copyWith(initialOpacity: v)),
                ),
                _LabeledSlider(
                  title: '最高不透明度',
                  subtitle: '剩余 0 天时，中间线性变化',
                  value: _settings.maxOpacity,
                  label: '${(_settings.maxOpacity * 100).round()}%',
                  min: 0.05,
                  max: 1.0,
                  divisions: 19,
                  onChanged: (v) =>
                      _update(_settings.copyWith(maxOpacity: v)),
                ),
                const Divider(),
                const _SectionTitle('位置'),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _AlignmentSelector(
                    label: '水平对齐',
                    options: const ['左', '中', '右'],
                    selected: _settings.horizontalAlignment,
                    onChanged: (v) =>
                        _update(_settings.copyWith(horizontalAlignment: v)),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _AlignmentSelector(
                    label: '垂直对齐',
                    options: const ['上', '中', '下'],
                    selected: _settings.verticalAlignment,
                    onChanged: (v) =>
                        _update(_settings.copyWith(verticalAlignment: v)),
                  ),
                ),
                _LabeledSlider(
                  title: '水平偏移',
                  value: _settings.offsetXDp.toDouble(),
                  label: '${_settings.offsetXDp} dp',
                  max: 200,
                  divisions: 40,
                  onChanged: (v) =>
                      _update(_settings.copyWith(offsetXDp: v.round())),
                ),
                _LabeledSlider(
                  title: '垂直偏移',
                  value: _settings.offsetYDp.toDouble(),
                  label: '${_settings.offsetYDp} dp',
                  max: 300,
                  divisions: 60,
                  onChanged: (v) =>
                      _update(_settings.copyWith(offsetYDp: v.round())),
                ),
                const Divider(),
                const _SectionTitle('样式'),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _ColorStyleSelector(
                    selected: _settings.backgroundStyle,
                    onChanged: (v) =>
                        _update(_settings.copyWith(backgroundStyle: v)),
                  ),
                ),
                _LabeledSlider(
                  title: '文字大小',
                  value: _settings.textSizeSp.toDouble(),
                  label: '${_settings.textSizeSp} sp',
                  min: 10,
                  max: 28,
                  divisions: 18,
                  onChanged: (v) =>
                      _update(_settings.copyWith(textSizeSp: v.round())),
                ),
                _LabeledSlider(
                  title: '内边距',
                  value: _settings.paddingDp.toDouble(),
                  label: '${_settings.paddingDp} dp',
                  min: 4,
                  max: 24,
                  divisions: 20,
                  onChanged: (v) =>
                      _update(_settings.copyWith(paddingDp: v.round())),
                ),
                _LabeledSlider(
                  title: '圆角',
                  value: _settings.cornerRadiusDp.toDouble(),
                  label: '${_settings.cornerRadiusDp} dp',
                  max: 24,
                  divisions: 24,
                  onChanged: (v) =>
                      _update(_settings.copyWith(cornerRadiusDp: v.round())),
                ),
                SwitchListTile(
                  title: const Text('粗体文字'),
                  value: _settings.boldText,
                  onChanged: (v) => _update(_settings.copyWith(boldText: v)),
                ),
                const SizedBox(height: 16),
              ],
            ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(title, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}

class _LabeledSlider extends StatelessWidget {
  const _LabeledSlider({
    required this.title,
    required this.value,
    required this.label,
    required this.onChanged,
    this.subtitle,
    this.min = 0,
    this.max = 100,
    this.divisions,
  });

  final String title;
  final String? subtitle;
  final double value;
  final String label;
  final double min;
  final double max;
  final int? divisions;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          dense: true,
          title: Text(title),
          subtitle: subtitle == null ? null : Text(subtitle!),
          trailing: Text(label, style: Theme.of(context).textTheme.labelLarge),
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: divisions,
          label: label,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _AlignmentSelector extends StatelessWidget {
  const _AlignmentSelector({
    required this.label,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  final String label;
  final List<String> options;
  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 4),
        Row(
          children: [
            for (var i = 0; i < options.length; i++) ...[
              Expanded(
                child: ChoiceChip(
                  label: Center(child: Text(options[i])),
                  selected: selected == i,
                  onSelected: (_) => onChanged(i),
                ),
              ),
              if (i < options.length - 1) const SizedBox(width: 8),
            ],
          ],
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _ColorStyleSelector extends StatelessWidget {
  const _ColorStyleSelector({
    required this.selected,
    required this.onChanged,
  });

  final int selected;
  final ValueChanged<int> onChanged;

  static const _labels = ['黑 / 白', '白 / 黑', '深蓝 / 白', '深绿 / 白'];
  static const _colors = [
    Color(0xFF000000),
    Color(0xFFFFFFFF),
    Color(0xFF143C78),
    Color(0xFF146446),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('配色（背景 / 文字）',
            style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (var i = 0; i < _labels.length; i++)
              ChoiceChip(
                avatar: CircleAvatar(
                  backgroundColor: _colors[i],
                  radius: 8,
                ),
                label: Text(_labels[i]),
                selected: selected == i,
                onSelected: (_) => onChanged(i),
              ),
          ],
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
