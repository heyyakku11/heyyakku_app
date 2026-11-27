import 'dart:convert';

import 'package:isar_community/isar.dart';
import 'package:yakku/data/models/checks/check_response.dart';

part 'cached_feed_card.g.dart';

/// One Home card kept on the device.
///
/// The card itself is stored as the JSON the API sent ([payload]), so the
/// backend theme survives without mirroring every field. What belongs to the
/// signed-in user lives in its own columns: [consumedByUser] (the user has made
/// this card) and [isSaved], and [isSync] says whether the server has the
/// latest [isSaved].
@collection
class CachedFeedCard {
  Id id = Isar.autoIncrement;

  /// `bucket|checkId`: the same card can sit in more than one bucket.
  @Index(unique: true, replace: true)
  String uid = '';

  /// Which list this row belongs to: [liveBucket], [funBucket] (the preview row
  /// on Home) or [funAllBucket] (the "See all" list of one type).
  @Index()
  String bucket = '';

  String checkId = '';

  /// Position inside the bucket, in the order the server sent.
  int position = 0;

  /// The card exactly as the API returned it.
  String payload = '{}';

  /// The user has made this card, so Home no longer shows it.
  bool consumedByUser = false;

  bool isSaved = false;

  /// False while the latest [isSaved] still has to reach the server.
  bool isSync = true;

  DateTime updatedAt = DateTime.fromMillisecondsSinceEpoch(0);

  CachedFeedCard();

  static const liveBucket = 'live';

  static String funBucket(String typeId) => 'fun:$typeId';

  static String funAllBucket(String typeId) => 'funAll:$typeId';

  static String uidFor(String bucket, String checkId) => '$bucket|$checkId';

  /// Null when [check] was not parsed from API JSON (nothing to store).
  static CachedFeedCard? fromCheck(
    CheckResponse check, {
    required String bucket,
    required int position,
  }) {
    final raw = check.raw;
    if (raw == null) return null;
    return CachedFeedCard()
      ..uid = uidFor(bucket, check.id)
      ..bucket = bucket
      ..checkId = check.id
      ..position = position
      ..payload = jsonEncode(raw)
      ..consumedByUser = check.used
      ..isSaved = check.isSaved
      ..isSync = true
      ..updatedAt = DateTime.now();
  }

  CheckResponse toCheck() {
    final json = Map<String, dynamic>.from(jsonDecode(payload) as Map);
    return CheckResponse.fromJson(
      json,
    ).copyWith(used: consumedByUser, isSaved: isSaved);
  }
}
