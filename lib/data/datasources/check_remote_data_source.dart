import 'package:yakku/data/models/checks/check_response.dart';
import 'package:yakku/data/models/checks/fun_card_type.dart';
import 'package:yakku/data/models/checks/make_check_request.dart';
import 'package:yakku/data/models/checks/user_check_response.dart';
import 'package:yakku/data/models/poll/poll_reason.dart';

abstract class CheckRemoteDataSource {
  /// Active checks for the current week (public).
  Future<List<CheckResponse>> getChecks();

  /// Every just-for-fun card type with a preview of its cards (at most 4 each) and the total per type (public).
  Future<List<FunCardType>> getFunCardTypes();

  /// All the cards of one type the caller has not made yet: the "see all" list (public).
  Future<List<CheckResponse>> getFunCardsOfType(String typeId);

  /// Saves a fun card to the caller's saved list (login required). Idempotent.
  Future<void> saveFunCard(String id);

  /// Removes a fun card from the caller's saved list (login required). Idempotent.
  Future<void> unsaveFunCard(String id);

  /// Makes a check, or a just-for-fun card when [MakeCheckRequest.fun], with the caller's own answer (login required).
  Future<UserCheckResponse> makeCheck(MakeCheckRequest request);

  /// The caller's made checks (login required).
  Future<List<UserCheckResponse>> getMyChecks();

  /// One made check the caller owns, with options and tallies when unlocked.
  /// The mine list is summary-only (empty options); use this for results.
  Future<UserCheckResponse> getMyCheckById(String id);

  /// Changes the caller's own answer on a made check that has not been shared
  /// yet. The server rejects it (409) once the check is shared.
  Future<UserCheckResponse> updateMyCheckAnswer(String id, String optionId);

  /// Closes one of the caller's made checks so it stops taking answers.
  /// Returns the card with `closedAt` set.
  Future<UserCheckResponse> closeMyCheck(String id);

  /// Opens one of the caller's closed made cards again. A card made from a fun card gets 24 more hours,
  /// and `closedAt` is cleared so it can be shared.
  Future<UserCheckResponse> reshareMyCheck(String id);

  /// Permanently deletes one of the caller's made checks.
  Future<void> deleteMyCheck(String id);

  /// The reasons voters gave for one option of the caller's made check.
  Future<PollReasonList> getCheckOptionReasons(String id, String optionId);

  /// The custom answers voters wrote in on the caller's made check, with reasons.
  Future<PollCustomAnswerList> getCheckCustomAnswers(String id);

  /// Reports a reason as abuse. It stays visible, flagged, until an admin decides.
  Future<ReasonReportResult> reportCheckReason(
    String id,
    String reasonId, {
    required String reason,
    bool block = false,
  });
}
