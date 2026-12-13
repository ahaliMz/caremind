import 'package:flutter/material.dart';

import 'clock_time.dart';

/// A dose time in the app's language and the phone's 12/24-hour setting.
String formatClockTime(BuildContext context, ClockTime time) =>
    MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay(hour: time.hour, minute: time.minute),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
