import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:yakku/core/network/api_exception.dart';
import 'package:yakku/core/network/dio_error_mapper.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/data/models/poll/poll_response.dart';
import 'package:yakku/presentation/app_scope.dart';
import 'package:yakku/presentation/screens/share/open_card_share.dart';
import 'package:yakku/presentation/widgets/app_toast.dart';
import 'package:yakku/presentation/widgets/guess_flow_widgets.dart';

/// What one pass through write → claim → share has done so far. The screens
/// stay stacked, so the user can go back and this keeps them on the same poll.
class PollFlow {
  /// The poll on the server; null until "Ask now" succeeds.
  PollResponse? poll;

  String _question = '';
  List<String> _options = const [];

  /// The index of the owner's own pick on [poll].
  int? myAnswer;

  /// Set once the card is shared. It is live then and can't be edited.
  bool shared = false;

  /// True when [poll] was made from exactly this text.
  bool matches(String question, List<String> options) =>
      poll != null && question == _question && listEquals(options, _options);
}

/// Step two of creating a poll: the user picks their own answer first
/// ("you guess first"), then "Ask now" creates the poll and opens the share
/// screen on top of this one.
///
/// Coming back here keeps the pick. If the card text was changed in between,
/// the old pick no longer counts and the user has to pick again.
///
/// Closes itself once the card has been shared.
class CreatePollClaimScreen extends StatefulWidget {
  const CreatePollClaimScreen({
    super.key,
    required this.question,
    required this.options,
    required this.flow,
  });

  final String question;

  /// The filled-in options, in order; the picked index refers to this list.
  final List<String> options;

  final PollFlow flow;

  @override
  State<CreatePollClaimScreen> createState() => _CreatePollClaimScreenState();
}

class _CreatePollClaimScreenState extends State<CreatePollClaimScreen>
    with SingleTickerProviderStateMixin {
  /// Drives the sticker's shake when a disabled "Ask now" is tapped.
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 240),
  );

  late int? _selected = widget.flow.matches(widget.question, widget.options)
      ? widget.flow.myAnswer
      : null;
  bool _submitting = false;

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  void _select(int index) {
    if (_submitting) return;
    HapticFeedback.selectionClick();
    setState(() => _selected = index);
  }

  /// "Ask now" before picking an answer: shake the sticker.
  void _nudge() {
    if (_selected != null || _submitting) return;
    HapticFeedback.mediumImpact();
    _shake.forward(from: 0);
  }

  Future<void> _askNow() async {
    final picked = _selected;
    if (picked == null || _submitting) return;

    setState(() => _submitting = true);
    final scope = AppScope.of(context);
    final flow = widget.flow;
    final unchanged = flow.matches(widget.question, widget.options);
    try {
      if (!unchanged) {
        final old = flow.poll;
        final poll = await scope.pollApi.createTextPoll(
          question: widget.question,
          options: widget.options,
          selectedOptionIndex: picked,
        );
        flow
          ..poll = poll
          .._question = widget.question
          .._options = [...widget.options]
          ..myAnswer = picked;
        // The card text changed: the new poll replaces the one made earlier.
        if (old != null) {
          try {
            await scope.myCards.delete(id: old.id, isCheck: false);
          } catch (_) {
            // It stays under "Others" in My cards, where it can be deleted.
          }
        }
      } else if (picked != flow.myAnswer) {
        final options = [...flow.poll!.options]
          ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
        await scope.pollApi.setMyAnswer(flow.poll!.id, options[picked].id);
        flow.myAnswer = picked;
      }
    } catch (error) {
      if (!mounted) return;
      setState(() => _submitting = false);
      AppToast.show(_errorMessage(error));
      return;
    }
    if (!mounted) return;
    setState(() => _submitting = false);

    final route = ModalRoute.of(context);
    final navigator = Navigator.of(context);
    await Navigator.of(context, rootNavigator: true).push(
      pollShareRoute(
        flow.poll!,
        // Confetti only for a card that was just made.
        celebrate: !unchanged,
        onShared: () => flow.shared = true,
      ),
    );
    // Shared cards can't be edited, so don't stop here on the way back.
    if (flow.shared && mounted && (route?.isCurrent ?? false)) {
      navigator.pop();
    }
  }

  String _errorMessage(Object error) {
    final api = DioErrorMapper.map(
      error,
      fallback: widget.flow.poll == null
          ? 'Could not create your poll. Please try again.'
          : 'Could not save your answer. Please try again.',
    );
    return switch (api.kind) {
      ApiErrorKind.connection ||
      ApiErrorKind.timeout => 'No connection. Check your network and retry.',
      _ => api.message,
    };
  }

  void _close() => Navigator.of(context).pop();

  @override
  Widget build(BuildContext context) {
    final picked = _selected != null;
    return PopScope(
      // Going back mid-request would orphan the create call.
      canPop: !_submitting,
      child: Scaffold(
        backgroundColor: YakkuPalette.pinkTintSoft,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 8, 22, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconButton(
                  onPressed: _submitting ? null : _close,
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
                const GuessTag(label: 'YOUR QUESTION'),
                const SizedBox(height: 12),
                Text(
                  widget.question,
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
                        for (var i = 0; i < widget.options.length; i++) ...[
                          GuessAnswerRow(
                            letter: String.fromCharCode(65 + i),
                            text: widget.options[i],
                            selected: _selected == i,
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
                  enabled: picked && !_submitting,
                  loading: _submitting,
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
