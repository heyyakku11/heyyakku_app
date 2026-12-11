import 'package:yakku/data/datasources/poll_remote_data_source.dart';
import 'package:yakku/data/models/poll/cast_vote_request.dart';
import 'package:yakku/data/models/poll/cast_vote_response.dart';
import 'package:yakku/data/models/poll/create_poll_option_request.dart';
import 'package:yakku/data/models/poll/create_poll_request.dart';
import 'package:yakku/data/models/poll/poll_response.dart';

class PollApiRepository {
  PollApiRepository(this._remote);

  final PollRemoteDataSource _remote;

  Future<PollResponse> getPollById(String pollId) {
    return _remote.getPollById(pollId);
  }

  Future<PollResponse> getPollByShareCode(String shareCode) {
    return _remote.getPollByShareCode(shareCode);
  }

  Future<PollResponse> createTextPoll({
    required String question,
    required List<String> options,
    required int selectedOptionIndex,
  }) async {
    if (selectedOptionIndex < 0 || selectedOptionIndex >= options.length) {
      throw ArgumentError.value(
        selectedOptionIndex,
        'selectedOptionIndex',
        'Must point at an option',
      );
    }

    final poll = await _remote.createPoll(
      CreatePollRequest(
        question: question,
        contentType: 'question',
        options: [
          for (var i = 0; i < options.length; i++)
            CreatePollOptionRequest(text: options[i], displayOrder: i + 1),
        ],
        expiresAt: DateTime.now().toUtc().add(const Duration(hours: 24)),
      ),
    );

    final sortedOptions = [...poll.options]
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    if (selectedOptionIndex < sortedOptions.length) {
      // A new poll is a draft, so the owner's pick is not a vote.
      await _remote.setMyPollAnswer(
        poll.id,
        sortedOptions[selectedOptionIndex].id,
      );
    }

    return poll;
  }

  /// Edits a draft poll's question and options. See
  /// [PollRemoteDataSource.updatePoll].
  Future<PollResponse> updatePoll(
    String pollId, {
    String? question,
    List<String>? options,
  }) {
    return _remote.updatePoll(
      pollId,
      question: question,
      options: options == null
          ? null
          : [
              for (var i = 0; i < options.length; i++)
                CreatePollOptionRequest(text: options[i], displayOrder: i + 1),
            ],
    );
  }

  Future<void> setMyAnswer(String pollId, String optionId) =>
      _remote.setMyPollAnswer(pollId, optionId);

  /// Casts the caller's vote: either [optionId] or a [customAnswer]
  /// ('Something else'), with an optional [reason].
  Future<CastVoteResponse> castVote({
    required String shareCode,
    String? optionId,
    String? customAnswer,
    String? reason,
  }) {
    return _remote.castVote(
      CastVoteRequest(
        shareCode: shareCode,
        optionId: optionId,
        customAnswer: customAnswer,
        reason: reason,
      ),
    );
  }
}
