import 'package:flutter/material.dart';

import '../../domain/medicine.dart';

/// A dose time in the app's language and the phone's 12/24-hour setting.
String formatClockTime(BuildContext context, ClockTime time) =>
    MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay(hour: time.hour, minute: time.minute),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
