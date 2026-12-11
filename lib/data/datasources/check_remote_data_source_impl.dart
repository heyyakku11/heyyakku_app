import 'package:dio/dio.dart';
import 'package:yakku/core/network/api_routes.dart';
import 'package:yakku/data/datasources/check_remote_data_source.dart';
import 'package:yakku/data/models/auth/api_response.dart';
import 'package:yakku/data/models/checks/check_response.dart';
import 'package:yakku/data/models/checks/fun_card_type.dart';
import 'package:yakku/data/models/saved/saved_card.dart';
import 'package:yakku/data/models/checks/make_check_request.dart';
import 'package:yakku/data/models/checks/user_check_response.dart';
import 'package:yakku/data/models/poll/poll_reason.dart';

class CheckRemoteDataSourceImpl implements CheckRemoteDataSource {
  CheckRemoteDataSourceImpl(this.dio);

  final Dio dio;

  /// Made cards known to be fun cards. Checks and fun cards are separate on the
  /// server, but the "my asks" list and notifications give only an id.
  final Set<String> _funCardIds = {};

  /// Sends a request about one made card to `/checks/mine/...`, or to the same
  /// path under `/fun-cards` when there is no check with that id. Also says
  /// whether it was a fun card.
  Future<(Response<Map<String, dynamic>>, bool)> _onMadeCard(
    String id,
    String checkPath,
    Future<Response<Map<String, dynamic>>> Function(String path) send,
  ) async {
    if (!_funCardIds.contains(id)) {
      try {
        return (await send(checkPath), false);
      } on DioException catch (error) {
        if (error.response?.statusCode != 404) rethrow;
      }
    }
    final response = await send(
      checkPath.replaceFirst('/checks/', '/fun-cards/'),
    );
    _funCardIds.add(id);
    return (response, true);
  }

  @override
  Future<List<CheckResponse>> getChecks() async {
    final response = await dio.get<Map<String, dynamic>>(ApiRoutes.checks);
    return _unwrapList(
      response.data,
      emptyMessage: 'Empty checks response',
      failureMessage: 'Failed to load checks',
      itemFromJson: CheckResponse.fromJson,
    );
  }

  @override
  Future<List<FunCardType>> getFunCardTypes() async {
    final response = await dio.get<Map<String, dynamic>>(
      ApiRoutes.funCardTypes,
    );
    return _unwrapList(
      response.data,
      emptyMessage: 'Empty card types response',
      failureMessage: 'Failed to load cards',
      itemFromJson: FunCardType.fromJson,
    );
  }

  @override
  Future<List<CheckResponse>> getFunCardsOfType(String typeId) async {
    final response = await dio.get<Map<String, dynamic>>(
      ApiRoutes.funCardsOfType(typeId),
    );
    return _unwrapList(
      response.data,
      emptyMessage: 'Empty cards response',
      failureMessage: 'Failed to load cards',
      itemFromJson: CheckResponse.fromJson,
    );
  }

  @override
  Future<void> saveFunCard(String id) async {
    await dio.put<Map<String, dynamic>>(
      ApiRoutes.savedCard(SavedCardType.funCard.apiValue, id),
    );
  }

  @override
  Future<void> unsaveFunCard(String id) async {
    await dio.delete<Map<String, dynamic>>(
      ApiRoutes.savedCard(SavedCardType.funCard.apiValue, id),
    );
  }

  @override
  Future<UserCheckResponse> makeCheck(MakeCheckRequest request) async {
    final response = await dio.post<Map<String, dynamic>>(
      request.fun ? ApiRoutes.makeFunCard : ApiRoutes.makeCheck,
      data: request.toJson(),
    );
    final body = response.data;
    if (body == null) throw StateError('Empty make check response');

    final apiResponse = ApiResponse<UserCheckResponse>.fromJson(
      body,
      (json) => UserCheckResponse.fromJson(json as Map<String, dynamic>),
    );
    final data = apiResponse.data;
    if (!apiResponse.success || data == null) {
      throw StateError(apiResponse.message ?? 'Could not make this check');
    }
    if (!request.fun) return data;
    _funCardIds.add(data.id);
    return UserCheckResponse.fromJson(
      body['data'] as Map<String, dynamic>,
      isFunCard: true,
    );
  }

  @override
  Future<List<UserCheckResponse>> getMyChecks() async {
    final checks = _getAllMine(ApiRoutes.myChecks, isFunCard: false);
    // Fun cards are extra: the checks still show without them.
    final funCards = _getAllMine(
      ApiRoutes.myFunCards,
      isFunCard: true,
    ).catchError((_) => <UserCheckResponse>[]);

    final items = [...await checks, ...await funCards];
    final oldest = DateTime.fromMillisecondsSinceEpoch(0);
    items.sort(
      (a, b) => (b.createdAt ?? oldest).compareTo(a.createdAt ?? oldest),
    );
    return List<UserCheckResponse>.unmodifiable(items);
  }

  /// Every page of one "mine" list.
  Future<List<UserCheckResponse>> _getAllMine(
    String route, {
    required bool isFunCard,
  }) async {
    final items = <UserCheckResponse>[];
    String? cursor;
    final seenCursors = <String>{};

    while (true) {
      final response = await dio.get<Map<String, dynamic>>(
        route,
        queryParameters: cursor == null || cursor.isEmpty
            ? null
            : <String, dynamic>{'cursor': cursor},
      );
      final body = response.data;
      if (body == null) {
        throw StateError('Empty my checks response');
      }

      final apiResponse = ApiResponse<List<UserCheckResponse>>.fromJson(body, (
        json,
      ) {
        if (json is! List) return const <UserCheckResponse>[];
        return json
            .whereType<Map>()
            .map(
              (item) => UserCheckResponse.fromJson(
                Map<String, dynamic>.from(item),
                isFunCard: isFunCard,
              ),
            )
            .toList(growable: false);
      });

      if (!apiResponse.success || apiResponse.data == null) {
        throw StateError(apiResponse.message ?? 'Failed to load your checks');
      }

      items.addAll(apiResponse.data!);
      if (isFunCard) {
        _funCardIds.addAll(apiResponse.data!.map((card) => card.id));
      }
      final page = cursorFromMeta(apiResponse.meta);
      final next = page.nextCursor;
      if (!page.hasMore ||
          next == null ||
          next.isEmpty ||
          !seenCursors.add(next)) {
        break;
      }
      cursor = next;
    }

    return items;
  }

  @override
  Future<UserCheckResponse> getMyCheckById(String id) async {
    final (response, fun) = await _onMadeCard(
      id,
      ApiRoutes.myCheck(id),
      (path) => dio.get<Map<String, dynamic>>(path),
    );
    return _unwrapCheck(response.data, 'Could not load this check', fun);
  }

  @override
  Future<UserCheckResponse> updateMyCheckAnswer(
    String id,
    String optionId,
  ) async {
    final (response, fun) = await _onMadeCard(
      id,
      ApiRoutes.myCheckAnswer(id),
      (path) => dio.put<Map<String, dynamic>>(
        path,
        data: {'checkOptionId': optionId},
      ),
    );
    return _unwrapCheck(response.data, 'Could not change your answer', fun);
  }

  @override
  Future<UserCheckResponse> reshareMyCheck(String id) async {
    final (response, fun) = await _onMadeCard(
      id,
      ApiRoutes.reshareMyCheck(id),
      (path) => dio.post<Map<String, dynamic>>(path),
    );
    return _unwrapCheck(response.data, 'Could not reshare this card', fun);
  }

  @override
  Future<UserCheckResponse> closeMyCheck(String id) async {
    final (response, fun) = await _onMadeCard(
      id,
      ApiRoutes.closeMyCheck(id),
      (path) => dio.post<Map<String, dynamic>>(path),
    );
    return _unwrapCheck(response.data, 'Could not close this check', fun);
  }

  @override
  Future<PollReasonList> getCheckOptionReasons(
    String id,
    String optionId,
  ) async {
    final (response, _) = await _onMadeCard(
      id,
      ApiRoutes.checkOptionReasons(id, optionId),
      (path) => dio.get<Map<String, dynamic>>(path),
    );
    return parseReasons(response.data);
  }

  @override
  Future<PollCustomAnswerList> getCheckCustomAnswers(String id) async {
    final (response, _) = await _onMadeCard(
      id,
      ApiRoutes.checkCustomAnswers(id),
      (path) => dio.get<Map<String, dynamic>>(path),
    );
    return parseCustomAnswers(response.data);
  }

  @override
  Future<ReasonReportResult> reportCheckReason(
    String id,
    String reasonId, {
    required String reason,
    bool block = false,
  }) async {
    final (response, _) = await _onMadeCard(
      id,
      ApiRoutes.reportCheckReason(id, reasonId),
      (path) => dio.post<Map<String, dynamic>>(
        path,
        data: {'reason': reason.trim(), if (block) 'block': true},
      ),
    );
    return parseReportResult(response.data);
  }

  @override
  Future<void> deleteMyCheck(String id) async {
    final (response, _) = await _onMadeCard(
      id,
      ApiRoutes.deleteMyCheck(id),
      (path) => dio.delete<Map<String, dynamic>>(path),
    );
    _expectSuccess(response.data, 'Could not delete this check');
  }
}

UserCheckResponse _unwrapCheck(
  Map<String, dynamic>? body,
  String failure,
  bool isFunCard,
) {
  if (body == null) throw StateError(failure);
  final apiResponse = ApiResponse<UserCheckResponse>.fromJson(
    body,
    (json) => UserCheckResponse.fromJson(
      json as Map<String, dynamic>,
      isFunCard: isFunCard,
    ),
  );
  final data = apiResponse.data;
  if (!apiResponse.success || data == null) {
    throw StateError(apiResponse.message ?? failure);
  }
  return data;
}

void _expectSuccess(Map<String, dynamic>? body, String failureMessage) {
  if (body == null) throw StateError(failureMessage);
  final apiResponse = ApiResponse<Object?>.fromJson(body, null);
  if (!apiResponse.success) {
    throw StateError(apiResponse.message ?? failureMessage);
  }
}

List<T> _unwrapList<T>(
  Map<String, dynamic>? body, {
  required String emptyMessage,
  required String failureMessage,
  required T Function(Map<String, dynamic> json) itemFromJson,
}) {
  if (body == null) {
    throw StateError(emptyMessage);
  }

  final apiResponse = ApiResponse<List<T>>.fromJson(body, (json) {
    if (json is! List) return <T>[];
    return json
        .whereType<Map>()
        .map((item) => itemFromJson(Map<String, dynamic>.from(item)))
        .toList(growable: false);
  });

  final data = apiResponse.data;
  if (!apiResponse.success || data == null) {
    throw StateError(apiResponse.message ?? failureMessage);
  }
  return data;
}
