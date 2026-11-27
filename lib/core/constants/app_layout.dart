/// Frame and tap-target metrics from the design system.
abstract final class AppLayout {
  /// Android design frame.
  static const double frameWidth = 390;
  static const double frameHeight = 844;

  /// Minimum interactive target.
  static const double minTapTarget = 44;

  /// Main CTA height (matches [AppButtonMetrics.height]).
  static const double buttonHeight = 56;

  /// Bottom navigation bar content height (4 tabs, no center +).
  static const double bottomNavHeight = 88;
}
