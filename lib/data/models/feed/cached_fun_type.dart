import 'package:isar_community/isar.dart';

part 'cached_fun_type.g.dart';

/// A just-for-fun card type on Home (its name and how many cards it has). The
/// cards themselves are [CachedFeedCard] rows in the `fun:<typeId>` bucket.
@collection
class CachedFunType {
  Id id = Isar.autoIncrement;

  /// The server's type id; a card without a stored type has none, so it is
  /// kept under an empty string.
  @Index(unique: true, replace: true)
  String typeId = '';

  String name = '';

  int totalCount = 0;

  int position = 0;

  CachedFunType();
}
