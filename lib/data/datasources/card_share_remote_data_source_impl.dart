import 'package:dio/dio.dart';
import 'package:yakku/core/network/api_routes.dart';
import 'package:yakku/data/datasources/card_share_remote_data_source.dart';
import 'package:yakku/data/models/card_share/card_share_response.dart';
import 'package:yakku/data/models/card_share/card_share_route.dart';

class CardShareRemoteDataSourceImpl implements CardShareRemoteDataSource {
  CardShareRemoteDataSourceImpl(this.dio);

  final Dio dio;

  @override
  Future<CardShareResponse> track({
    required String shareCode,
    required CardShareRoute route,
  }) async {
    final response = await dio.post<Map<String, dynamic>>(
      ApiRoutes.trackCardShare,
      data: {
        'shareCode': shareCode.trim(),
        'shareRoute': route.apiValue,
      },
    );
    return parseCardShareResponse(response.data);
  }
}
