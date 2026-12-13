import 'package:freezed_annotation/freezed_annotation.dart';

part 'clock_time.freezed.dart';

/// A time of day without a date (a dose time). Plain Dart, no Flutter types.
@freezed
abstract class ClockTime with _$ClockTime {
  const factory ClockTime({required int hour, required int minute}) =
      _ClockTime;

  const ClockTime._();

  /// "08:30", the server's format.
  String get wire =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  /// Reads "8:30", "08:30:00" or "8:30 PM"; null for anything else.
  static ClockTime? tryParse(String? text) {
    final match = RegExp(
      r'^(\d{1,2}):(\d{2})(?::\d{2})?\s*([AaPp][Mm])?$',
    ).firstMatch((text ?? '').trim());
    if (match == null) return null;
    var hour = int.parse(match.group(1)!);
    final minute = int.parse(match.group(2)!);
    final half = match.group(3)?.toUpperCase();
    if (half == 'PM' && hour < 12) hour += 12;
    if (half == 'AM' && hour == 12) hour = 0;
    if (hour > 23 || minute > 59) return null;
    return ClockTime(hour: hour, minute: minute);
  }
}
