/// Destination app for [POST /api/v1/card-shares/track]. Numbers are part of
/// the API contract and must not be renumbered.
enum CardShareRoute {
  instagram(0),
  whatsapp(1),
  snapchat(2),
  facebook(3),
  copyLink(4);

  const CardShareRoute(this.apiValue);

  /// Wire value sent as `shareRoute`.
  final int apiValue;
}
