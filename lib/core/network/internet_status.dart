/// Application-level internet availability.
///
/// Presentation and feature code should use this enum only — never raw
/// connectivity package results.
enum InternetStatus {
  /// The first check has not finished. This is not the same as [offline].
  unknown,

  online,
  offline,
}
