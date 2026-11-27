/// Spacing scale from the design system.
///
/// Gaps: 8 / 12 / 16 / 24. Screen gutter: 24 (20 on dense lists).
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;

  /// Standard screen horizontal gutter (24px).
  static const double screen = 24;

  /// Dense lists (home feed, long rows) — 20px.
  static const double screenDense = 20;
}
