import 'package:yakku/data/models/poll/cast_vote_request.dart';
import 'package:yakku/data/models/poll/cast_vote_response.dart';
import 'package:yakku/data/models/poll/create_poll_option_request.dart';
import 'package:yakku/data/models/poll/create_poll_request.dart';
import 'package:yakku/data/models/poll/poll_response.dart';

abstract interface class PollRemoteDataSource {
  Future<PollResponse> getPollById(String pollId);

  Future<PollResponse> getPollByShareCode(String shareCode);

  Future<PollResponse> createPoll(CreatePollRequest request);

  Future<CastVoteResponse> castVote(CastVoteRequest request);

  /// Edits a draft poll. A null field is left as it is. [options] changes the
  /// texts only, so it must have as many entries as the poll has.
  Future<PollResponse> updatePoll(
    String pollId, {
    String? question,
    List<CreatePollOptionRequest>? options,
  });

  /// Sets the owner's own answer on their draft poll. [castVote] cannot be
  /// used for this: a draft takes no votes.
  Future<void> setMyPollAnswer(String pollId, String optionId);
}
