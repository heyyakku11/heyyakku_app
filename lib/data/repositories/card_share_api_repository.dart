import 'package:yakku/data/datasources/card_share_remote_data_source.dart';
import 'package:yakku/data/models/card_share/card_share_response.dart';
import 'package:yakku/data/models/card_share/card_share_route.dart';

class CardShareApiRepository {
  CardShareApiRepository(this._remote);

  final CardShareRemoteDataSource _remote;

  Future<CardShareResponse> track({
    required String shareCode,
    required CardShareRoute route,
  }) =>
      _remote.track(shareCode: shareCode, route: route);
}
