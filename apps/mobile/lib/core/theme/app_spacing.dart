/// Spacing scale used for padding and gaps. Screens use these names, never raw numbers.
abstract final class AppSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

/// Corner radii.
abstract final class AppRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double bubbleTail = 6;
  static const double pill = 28;
}

/// Fixed sizes that are not spacing: touch targets, icons, avatars, content widths.
abstract final class AppSizes {
  /// Minimum touch target (Material and accessibility guidance).
  static const double minTouchTarget = 48;
  static const double iconSm = 18;
  static const double iconMd = 22;
  static const double iconLg = 28;
  static const double avatarLg = 58;
  static const double statusDot = 8;
  static const double typingDot = 7;
  static const double dragHandleWidth = 36;
  static const double dragHandleHeight = 4;

  /// Space kept below a list so its last item clears a floating action
  /// button (FAB height plus its margin).
  static const double fabClearance = 88;

  /// Readable width for chat-style content on wide windows.
  static const double chatMaxWidth = 620;

  /// Space kept free beside a chat bubble so the two sides stay distinguishable.
  static const double bubbleSideGap = 48;

  /// Height of a photo preview inside a chat answer.
  static const double chatPhotoAspectRatio = 16 / 10;
}

/// Opacity of tinted surfaces built from a single accent colour.
abstract final class AppOpacity {
  /// Background of a tinted banner or chip.
  static const double tint = 0.08;

  /// Outline of a tinted banner or chip.
  static const double outline = 0.3;

  /// The scrim behind a drawer (same as Material's default drawer scrim).
  static const double scrim = 0.54;
}
