import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../models/countdown_event.dart';

/// Shows a dialog to create a [CountdownEvent]; returns the new event.
Future<CountdownEvent?> showAddEventDialog(BuildContext context) {
  return showDialog<CountdownEvent>(
    context: context,
    builder: (_) => const _AddEventDialog(),
  );
}

class _AddEventDialog extends StatefulWidget {
  const _AddEventDialog();

  @override
  State<_AddEventDialog> createState() => _AddEventDialogState();
}

class _AddEventDialogState extends State<_AddEventDialog> {
  final TextEditingController _titleController = TextEditingController();
  late final FixedExtentScrollController _daysController;
  late final FixedExtentScrollController _hoursController;
  late final FixedExtentScrollController _minutesController;
  late final DateTime _now;
  late DateTime _startDate;
  late TimeOfDay _startTime;
  int _days = 30;
  int _hours = 0;
  int _minutes = 0;
  String? _error;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _startDate = DateTime(_now.year, _now.month, _now.day);
    _startTime = TimeOfDay.fromDateTime(_now);
    _daysController = FixedExtentScrollController(initialItem: _days);
    _hoursController = FixedExtentScrollController(initialItem: _hours);
    _minutesController = FixedExtentScrollController(initialItem: _minutes);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _daysController.dispose();
    _hoursController.dispose();
    _minutesController.dispose();
    super.dispose();
  }

  DateTime get _start => DateTime(
        _startDate.year,
        _startDate.month,
        _startDate.day,
        _startTime.hour,
        _startTime.minute,
      );

  Duration get _duration => Duration(
        days: _days,
        hours: _hours,
        minutes: _minutes,
      );

  void _updateDuration(int days, int hours, int minutes) {
    // Rebuild on every change so the end-time preview stays in sync.
    setState(() {
      _days = days;
      _hours = hours;
      _minutes = minutes;
      _error = null;
    });
  }

  void _clearError() {
    setState(() => _error = null);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(_now.year + 10, _now.month, _now.day),
    );
    if (picked != null && mounted) {
      setState(() {
        _startDate = picked;
        _error = null;
      });
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _startTime,
    );
    if (picked != null && mounted) {
      setState(() {
        _startTime = picked;
        _error = null;
      });
    }
  }

  void _submit() {
    final title = _titleController.text.trim();
    final duration = _duration;
    final now = DateTime.now();
    if (title.isEmpty) {
      setState(() => _error = '请输入事件名称');
      return;
    }
    if (duration <= Duration.zero) {
      setState(() => _error = '请输入大于 0 的倒计时长');
      return;
    }
    Navigator.of(context).pop(
      CountdownEvent(
        id: '${now.microsecondsSinceEpoch}',
        title: title,
        startedAt: _start,
        duration: duration,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final target = _start.add(_duration);

    return AlertDialog(
      title: const Text('添加倒计日'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _titleController,
              autofocus: true,
              maxLength: 40,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                labelText: '事件名称',
                border: OutlineInputBorder(),
                counterText: '',
              ),
              onChanged: (_) => _clearError(),
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 16),
            Text('开始时间', style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_today_outlined, size: 18),
                    label: Text(
                      '${_startDate.year}-${_startDate.month.toString().padLeft(2, '0')}-${_startDate.day.toString().padLeft(2, '0')}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: _pickTime,
                  icon: const Icon(Icons.access_time_outlined, size: 18),
                  label: Text(
                    '${_startTime.hour.toString().padLeft(2, '0')}:${_startTime.minute.toString().padLeft(2, '0')}',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text('倒计时长', style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            SizedBox(
              height: 104,
              child: Row(
                children: [
                  _DurationWheel(
                    label: '天',
                    max: 3650,
                    controller: _daysController,
                    onChanged: (v) => _updateDuration(v, _hours, _minutes),
                    textStyle: theme.textTheme.titleMedium,
                  ),
                  _DurationWheel(
                    label: '小时',
                    max: 23,
                    controller: _hoursController,
                    onChanged: (v) => _updateDuration(_days, v, _minutes),
                    textStyle: theme.textTheme.titleMedium,
                  ),
                  _DurationWheel(
                    label: '分',
                    max: 59,
                    controller: _minutesController,
                    onChanged: (v) => _updateDuration(_days, _hours, v),
                    textStyle: theme.textTheme.titleMedium,
                  ),
                ],
              ),
            ),
            Text(
              '结束时间 ${_formatDateTime(target)}',
              style: theme.textTheme.bodySmall,
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('添加'),
        ),
      ],
    );
  }

  static String _formatDateTime(DateTime time) {
    final month = time.month.toString().padLeft(2, '0');
    final day = time.day.toString().padLeft(2, '0');
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '${time.year}-$month-$day $hour:$minute';
  }
}

class _DurationWheel extends StatelessWidget {
  const _DurationWheel({
    required this.label,
    required this.max,
    required this.controller,
    required this.onChanged,
    required this.textStyle,
  });

  final String label;
  final int max;
  final FixedExtentScrollController controller;
  final ValueChanged<int> onChanged;
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelSmall),
          Expanded(
            child: CupertinoPicker.builder(
              scrollController: controller,
              itemExtent: 32,
              squeeze: 1.15,
              useMagnifier: true,
              magnification: 1.05,
              onSelectedItemChanged: onChanged,
              childCount: max + 1,
              itemBuilder: (context, index) => Center(
                child: Text('$index', style: textStyle),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
