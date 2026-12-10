import 'package:isar_community/isar.dart';
import 'package:yakku/data/models/Poll.dart';
import 'package:yakku/data/models/poll_option.dart';
import 'package:yakku/domain/enums/poll_answer_type.dart';
import 'package:yakku/domain/enums/poll_options_type.dart';
import 'package:yakku/domain/enums/poll_status.dart';

part 'cached_card.g.dart';

/// One card of the "My cards" list, kept on the device.
///
/// Normal rows are copies of what the server returned. When the user deletes a
/// card the row is kept as a tombstone ([isDeleted] true, [isSync] false) until
/// the delete reaches the server; then it is purged.
@collection
class CachedCard {
  Id id = Isar.autoIncrement;

  /// `poll:<id>` or `check:<id>`, so a poll and a check can never collide.
  @Index(unique: true, replace: true)
  String uid = '';

  String cardId = '';

  bool isCheck = false;

  /// Position in the list the server returned (newest first).
  int position = 0;

  String shareCode = '';

  String question = '';

  bool isActive = false;

  bool isDraft = false;

  List<String> optionTexts = [];

  int totalVoteCount = 0;

  DateTime? expiresAt;

  DateTime? closedAt;

  int minVotes = 0;

  int voteProgress = 0;

  bool resultsUnlocked = false;

  String? checkTitle;

  String? checkColor;

  /// The user deleted this card; it must not show in the list any more.
  bool isDeleted = false;

  /// False while a delete still has to be sent to the server.
  bool isSync = true;

  DateTime updatedAt = DateTime.fromMillisecondsSinceEpoch(0);

  CachedCard();

  static String uidFor({required String cardId, required bool isCheck}) {
    return '${isCheck ? 'check' : 'poll'}:$cardId';
  }

  factory CachedCard.fromPollModel(PollModel poll, {required int position}) {
    return CachedCard()
      ..uid = uidFor(cardId: poll.id, isCheck: poll.isCheck)
      ..cardId = poll.id
      ..isCheck = poll.isCheck
      ..position = position
      ..shareCode = poll.shareCode
      ..question = poll.question
      ..isActive = poll.status.isActive
      ..isDraft = poll.status.isDraft
      ..optionTexts = [for (final option in poll.options) option.text ?? '']
      ..totalVoteCount = poll.totalVoteCount
      ..expiresAt = poll.expiresAt
      ..closedAt = poll.closedAt
      ..minVotes = poll.minVotes
      ..voteProgress = poll.voteProgress
      ..resultsUnlocked = poll.resultsUnlocked
      ..checkTitle = poll.checkTitle
      ..checkColor = poll.checkColor
      ..updatedAt = DateTime.now();
  }

  PollModel toPollModel() {
    return PollModel(
      id: cardId,
      shareCode: shareCode,
      question: question,
      answerType: PollAnswerType.singleChoice,
      allowCustomOption: false,
      status: isDraft
          ? PollStatus.draft
          : isActive
          ? PollStatus.active
          : PollStatus.inactive,
      options: List<PollOptionModel>.unmodifiable([
        for (var i = 0; i < optionTexts.length; i++)
          PollOptionModel(
            id: '$cardId-option-$i',
            type: PollOptionType.text,
            text: optionTexts[i],
            sortOrder: i + 1,
            isCustom: false,
          ),
      ]),
      totalVoteCount: totalVoteCount,
      expiresAt: expiresAt,
      closedAt: closedAt,
      minVotes: minVotes,
      voteProgress: voteProgress,
      resultsUnlocked: resultsUnlocked,
      checkTitle: checkTitle,
      checkColor: checkColor,
      isCheck: isCheck,
    );
  }
}
