import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:yakku/core/network/api_routes.dart';
import 'package:yakku/core/storage/preference_storage_service.dart';
import 'package:yakku/data/models/ask_back/ask_back_models.dart';
import 'package:yakku/data/models/checks/user_check_response.dart';
import 'package:yakku/data/models/poll/poll_reason.dart';
import 'package:yakku/data/models/poll/poll_response.dart';
import 'package:yakku/data/models/user/user_poll_detail_response.dart';

/// The last server response behind the results and option detail screens, kept
/// on the device so they open at once. The screens always fetch fresh data
/// afterwards, so this is only what shows while that request is running.
///
/// As a Dio interceptor it saves every successful response it cares about.
class ResultsCache extends Interceptor {
  ResultsCache({PreferenceStorageService? prefs})
    : _prefs = prefs ?? PreferenceStorageService();

  static const _storageKey = 'results_cache';

  /// Oldest entries are dropped past this.
  static const _maxEntries = 60;

  /// A card's detail, one option's reasons, or its custom answers.
  static final _cardPath = RegExp(
    r'^/api/v1/(polls|checks/mine|fun-cards/mine)/[^/]+'
    r'(/options/[^/]+/reasons|/custom-answers)?$',
  );

  final PreferenceStorageService _prefs;
  Future<Map<String, dynamic>>? _entries;

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    final request = response.requestOptions;
    final body = response.data;
    if (request.method == 'GET' &&
        response.statusCode == 200 &&
        body is Map &&
        body['success'] == true) {
      if (_cardPath.hasMatch(request.path)) {
        unawaited(_save(request.path, body));
      } else if (request.path == ApiRoutes.askBackCardAccess) {
        final query = request.queryParameters;
        unawaited(
          _save(
            _accessKey('${query['contentType']}', '${query['contentId']}'),
            body,
          ),
        );
      }
    }
    handler.next(response);
  }

  Future<PollResponse?> poll(String id) => _parse(
    ApiRoutes.pollById(id),
    (body) => UserPollDetailResponse.fromJson(_data(body)).toPollResponse(),
  );

  /// A made check, or a made fun card.
  Future<UserCheckResponse?> check(String id) async {
    final path = ApiRoutes.myCheck(id);
    return await _parse(
          path,
          (body) => UserCheckResponse.fromJson(_data(body)),
        ) ??
        await _parse(
          _funCard(path),
          (body) => UserCheckResponse.fromJson(_data(body), isFunCard: true),
        );
  }

  Future<PollReasonList?> pollReasons(String id, String optionId) =>
      _parse(ApiRoutes.pollOptionReasons(id, optionId), parseReasons);

  Future<PollReasonList?> checkReasons(String id, String optionId) async {
    final path = ApiRoutes.checkOptionReasons(id, optionId);
    return await _parse(path, parseReasons) ??
        await _parse(_funCard(path), parseReasons);
  }

  Future<PollCustomAnswerList?> pollCustomAnswers(String id) =>
      _parse(ApiRoutes.pollCustomAnswers(id), parseCustomAnswers);

  Future<PollCustomAnswerList?> checkCustomAnswers(String id) async {
    final path = ApiRoutes.checkCustomAnswers(id);
    return await _parse(path, parseCustomAnswers) ??
        await _parse(_funCard(path), parseCustomAnswers);
  }

  Future<AskBackAccess?> cardAccess(String contentType, String contentId) =>
      _parse(
        _accessKey(contentType, contentId),
        (body) => AskBackAccess.fromJson(_data(body)),
      );

  /// On sign-out: the next account must not see these.
  Future<void> clear() async {
    _entries = Future.value(<String, dynamic>{});
    try {
      await _prefs.delete(_storageKey);
    } catch (_) {
      // Nothing to clear if storage is unavailable.
    }
  }

  static String _funCard(String checkPath) =>
      checkPath.replaceFirst('/checks/', '/fun-cards/');

  static String _accessKey(String contentType, String contentId) =>
      '${ApiRoutes.askBackCardAccess}?$contentType:$contentId';

  static Map<String, dynamic> _data(Map<String, dynamic> body) =>
      Map<String, dynamic>.from(body['data'] as Map);

  /// Null when nothing is saved under [key] or it can no longer be read.
  Future<T?> _parse<T>(
    String key,
    T Function(Map<String, dynamic> body) parse,
  ) async {
    try {
      final body = (await _load())[key];
      if (body is! Map) return null;
      return parse(Map<String, dynamic>.from(body));
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>> _load() => _entries ??= _read();

  Future<Map<String, dynamic>> _read() async {
    try {
      final raw = await _prefs.read(_storageKey);
      if (raw != null) {
        return Map<String, dynamic>.from(jsonDecode(raw) as Map);
      }
    } catch (_) {
      // An unreadable cache starts over.
    }
    return <String, dynamic>{};
  }

  Future<void> _save(String key, Map body) async {
    try {
      final entries = await _load();
      // Re-inserting moves the key to the end, so the first is the oldest.
      entries.remove(key);
      entries[key] = body;
      while (entries.length > _maxEntries) {
        entries.remove(entries.keys.first);
      }
      await _prefs.update(_storageKey, jsonEncode(entries));
    } catch (_) {
      // A failed save only means the next open waits for the network.
    }
  }
}
