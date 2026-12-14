import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:yakku/core/network/api_exception.dart';
import 'package:yakku/core/network/dio_error_mapper.dart';
import 'package:yakku/core/share/share_payload.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/data/models/checks/make_check_request.dart';
import 'package:yakku/data/models/home/ask_friends_check.dart';
import 'package:yakku/data/models/poll/poll_response.dart';
import 'package:yakku/presentation/app_scope.dart';
import 'package:yakku/presentation/auth/open_sign_up.dart';
import 'package:yakku/presentation/screens/home/widgets/feed_shared.dart';
import 'package:yakku/presentation/screens/share/card_share_screen.dart';
import 'package:yakku/presentation/widgets/app_toast.dart';
import 'package:yakku/presentation/widgets/check_share_card.dart';
import 'package:yakku/presentation/widgets/guess_flow_widgets.dart';

/// A check, in two steps: (1) the user picks their own answer first ("you
/// guess first"), then (2) "Ask now" makes the check and opens the share
/// screen so friends can answer it too.
///
/// This screen stays under the share screen, so the user can go back and change
/// their answer until the card is shared. Once shared it closes too.
class CardDetailScreen extends StatefulWidget {
  const CardDetailScreen({super.key, required this.check});

  final AskFriendsCheck check;

  @override
  State<CardDetailScreen> createState() => _CardDetailScreenState();
}

class _CardDetailScreenState extends State<CardDetailScreen>
    with SingleTickerProviderStateMixin {
  /// Drives the sticker's shake when a disabled "Ask now" is tapped.
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 240),
  );

  int? _selectedIndex;
  bool _sending = false;

  /// The card "Ask now" made; null until then. Exactly one of `userCheckId` and
  /// `poll` is set. `answer` is the index of the owner's saved pick.
  ({
    String? userCheckId,
    PollResponse? poll,
    String shareCode,
    int minVotes,
    int answer,
  })?
  _made;

  /// Set once the card is shared. It is live then and can't be edited.
  bool _shared = false;

  AskFriendsCheck get check => widget.check;

  /// Real poll answers only: "They add their own" is UI chrome, not an option.
  List<AskFriendsOption> get _answerOptions => [
    for (final option in check.options)
      if (!option.outlined && option.label.trim().isNotEmpty) option,
  ];

  String get _question => check.question.trim().isNotEmpty
      ? check.question.trim()
      : check.title.trim();

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  void _select(int index) {
    if (_sending) return;
    HapticFeedback.selectionClick();
    setState(() => _selectedIndex = index);
  }

  /// "Ask now" before picking an answer: shake the sticker.
  void _nudge() {
    if (_selectedIndex != null || _sending) return;
    HapticFeedback.mediumImpact();
    _shake.forward(from: 0);
  }

  Future<void> _askNow() async {
    final selected = _selectedIndex;
    if (selected == null || _sending) return;

    final answers = _answerOptions;
    if (selected < 0 || selected >= answers.length) return;

    final scope = AppScope.of(context);
    if (!scope.authController.isLoggedIn) {
      openSignUp(context);
      return;
    }

    final options = [for (final option in answers) option.label.trim()];

    setState(() => _sending = true);
    final first = _made == null;
    try {
      if (first) {
        await _create(scope, answers[selected], selected, options);
      } else if (selected != _made!.answer) {
        await _changeAnswer(scope, answers[selected], selected);
      }
    } catch (error) {
      if (!mounted) return;
      setState(() => _sending = false);
      AppToast.show(_errorMessage(error));
      return;
    }
    if (!mounted) return;
    setState(() => _sending = false);

    final route = ModalRoute.of(context);
    final navigator = Navigator.of(context);
    await navigator.push<void>(
      // Confetti only for a card that was just made.
      MaterialPageRoute<void>(
        builder: (_) => _shareScreen(options, celebrate: first),
      ),
    );
    // Shared cards can't be edited, so don't stop here on the way back.
    if (_shared && mounted && (route?.isCurrent ?? false)) navigator.pop();
  }

  /// Makes the check (or a poll, for a question that is not a stored check)
  /// with the user's own answer.
  Future<void> _create(
    AppScope scope,
    AskFriendsOption answer,
    int selected,
    List<String> options,
  ) async {
    final checkId = check.checkId;
    final optionId = answer.id;

    if (checkId != null && optionId != null) {
      final made = await scope.checkApi.makeCheck(
        MakeCheckRequest(
          checkId: checkId,
          checkOptionId: optionId,
          fun: check.isFun,
        ),
      );
      _made = (
        userCheckId: made.id,
        poll: null,
        shareCode: made.shareCode,
        minVotes: made.minVotes,
        answer: selected,
      );
      // The card leaves the Home feed at once, even before the next refresh.
      await scope.home.markConsumed(checkId);
    } else {
      final poll = await scope.pollApi.createTextPoll(
        question: _question,
        options: options,
        selectedOptionIndex: selected,
      );
      _made = (
        userCheckId: null,
        poll: poll,
        shareCode: poll.shareCode,
        minVotes: poll.minVotes,
        answer: selected,
      );
      await scope.home.noteMade(null);
    }
  }

  /// Saves a different pick on the card already made.
  Future<void> _changeAnswer(
    AppScope scope,
    AskFriendsOption answer,
    int selected,
  ) async {
    final made = _made!;
    final poll = made.poll;
    if (poll == null) {
      await scope.checkApi.updateMyCheckAnswer(made.userCheckId!, answer.id!);
    } else {
      final options = [...poll.options]
        ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
      await scope.pollApi.setMyAnswer(poll.id, options[selected].id);
    }
    _made = (
      userCheckId: made.userCheckId,
      poll: poll,
      shareCode: made.shareCode,
      minVotes: made.minVotes,
      answer: selected,
    );
  }

  Widget _shareScreen(List<String> options, {required bool celebrate}) {
    final made = _made!;
    final question = _question;
    return CardShareScreen(
      celebrate: celebrate,
      minVotes: made.minVotes,
      onShared: () => _shared = true,
      buildPayload: () => SharePayload.create(
        shareCode: made.shareCode,
        question: question,
        options: options,
      ),
      preview: CheckShareCard.fromAskFriendsCheck(check),
      story: CheckStoryCard.fromAskFriendsCheck(check),
    );
  }

  String _errorMessage(Object error) {
    final api = DioErrorMapper.map(
      error,
      fallback: 'Could not send this check. Please try again.',
    );
    return switch (api.kind) {
      ApiErrorKind.connection ||
      ApiErrorKind.timeout => 'No connection. Check your network and retry.',
      _ => api.message,
    };
  }

  @override
  Widget build(BuildContext context) {
    final picked = _selectedIndex != null;
    final answers = _answerOptions;
    final sameAsQuestion =
        check.title.trim().toLowerCase() == _question.toLowerCase();

    return PopScope(
      // Going back mid-request would orphan the create call.
      canPop: !_sending,
      child: Scaffold(
        // The screen takes the card's own colour, so the check feels like the
        // same card the user tapped on the feed.
        backgroundColor: check.backgroundColor,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 8, 22, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconButton(
                  onPressed: _sending
                      ? null
                      : () => Navigator.of(context).pop(),
                  tooltip: 'Close',
                  padding: EdgeInsets.zero,
                  alignment: Alignment.centerLeft,
                  icon: const Icon(
                    Icons.close_rounded,
                    color: YakkuPalette.Ink,
                  ),
                ),
                GuessStepper(step2: picked),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: GuessTag(
                          label: sameAsQuestion || check.title.trim().isEmpty
                              ? 'YOUR QUESTION'
                              : check.title.trim().toUpperCase(),
                        ),
                      ),
                    ),
                    // Only a just-for-fun card can be edited, and only until
                    // "Ask now" has made it.
                    if (check.isFun &&
                        check.checkId != null &&
                        _made == null) ...[
                      const SizedBox(width: 8),
                      _EditButton(
                        onPressed: _sending
                            ? null
                            : () => replaceWithAskFriendsCreateForm(
                                context,
                                check,
                              ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  _question,
                  style: const TextStyle(
                    color: YakkuPalette.Ink,
                    fontSize: 32,
                    height: 1.05,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -1.2,
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GuessSticker(
                      text: picked ? 'Your guess' : 'You guess first!',
                      shake: _shake,
                    ),
                    const SizedBox(width: 6),
                    const Padding(
                      padding: EdgeInsets.only(top: 6),
                      child: GuessArrow(),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        for (var i = 0; i < answers.length; i++) ...[
                          GuessAnswerRow(
                            letter: String.fromCharCode(65 + i),
                            text: answers[i].label.trim(),
                            selected: _selectedIndex == i,
                            onTap: () => _select(i),
                          ),
                          const SizedBox(height: 14),
                        ],
                        const GuessLockedSlot(),
                      ],
                    ),
                  ),
                ),
                const GuessPrivacyNote(),
                const SizedBox(height: 12),
                GuessAskButton(
                  enabled: picked && !_sending,
                  loading: _sending,
                  onPressed: _askNow,
                  onDisabledTap: _nudge,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// White "Edit" pill beside the card's tag.
class _EditButton extends StatelessWidget {
  const _EditButton({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: YakkuPalette.Ink,
        backgroundColor: YakkuPalette.white,
        side: const BorderSide(color: YakkuPalette.Ink, width: 1.3),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        minimumSize: const Size(0, 36),
      ),
      icon: const Icon(Icons.edit_outlined, size: 16),
      label: const Text(
        'Edit',
        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
      ),
    );
  }
}
