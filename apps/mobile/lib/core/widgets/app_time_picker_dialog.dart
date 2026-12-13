import 'package:flutter/material.dart';

/// The platform time picker as route content (CLAUDE.md 9C-B): opened with
/// `context.push<TimeOfDay>(AppPaths.timePicker(...))`, it returns the chosen
/// time, or null when cancelled.
class AppTimePickerDialog extends StatelessWidget {
  const AppTimePickerDialog({super.key, required this.initial});

  final TimeOfDay initial;

  /// Reads `?at=HH:mm`; 09:00 when it is missing or invalid.
  static TimeOfDay parse(String? at) {
    final match = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(at ?? '');
    final hour = int.tryParse(match?.group(1) ?? '');
    final minute = int.tryParse(match?.group(2) ?? '');
    if (hour == null || minute == null || hour > 23 || minute > 59) {
      return const TimeOfDay(hour: 9, minute: 0);
    }
    return TimeOfDay(hour: hour, minute: minute);
  }

  @override
  Widget build(BuildContext context) => TimePickerDialog(initialTime: initial);
}
