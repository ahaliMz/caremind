/// Window size classes (CLAUDE.md 9A-D), from the width available to a widget.
enum WindowSize {
  compact,
  medium,
  expanded;

  static const double mediumMinWidth = 600;
  static const double expandedMinWidth = 840;

  static WindowSize of(double width) {
    if (width >= expandedMinWidth) return WindowSize.expanded;
    if (width >= mediumMinWidth) return WindowSize.medium;
    return WindowSize.compact;
  }
}

/// Small layout switches inside the compact size class.
abstract final class AppLayout {
  /// Below this width two text fields stack instead of sitting side by side.
  static const double pairedFieldsMinWidth = 360;

  /// Readable width of a form (sign-in, settings) on wide windows.
  static const double formMaxWidth = 480;

  /// Readable width of a list or dashboard on wide windows.
  static const double contentMaxWidth = 680;

  /// Below this content width a grid of tiles becomes one column (two
  /// columns on a 360 dp phone, one on a 320 dp phone).
  static const double twoColumnMinWidth = 300;
}
