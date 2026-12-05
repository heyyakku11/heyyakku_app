import 'package:yakku/data/models/card_share/card_share_response.dart';
import 'package:yakku/data/models/card_share/card_share_route.dart';

abstract class CardShareRemoteDataSource {
  /// Increments the owner's counter for [route] on the card identified by
  /// [shareCode]. Throws on 4xx/5xx (caller should usually swallow).
  Future<CardShareResponse> track({
    required String shareCode,
    required CardShareRoute route,
  });
}
