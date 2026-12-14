import 'package:flutter/material.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/data/models/personality/personality_card.dart';
import 'package:yakku/presentation/widgets/personality_share_card.dart';
import 'package:yakku/presentation/widgets/results_locked_view.dart';

/// Owner locked-progress view for the personality card. It is the shared
/// [ResultsLockedView] template (preview, vote counter, locked until enough
/// votes, one bottom action) with the personality card as the preview.
///
/// Used from the share-link own path and from personality notifications.
class PersonalityOwnLockedView extends StatelessWidget {
  const PersonalityOwnLockedView({
    super.key,
    required this.status,
    required this.totalVotes,
    required this.requiredVotes,
    required this.traitNames,
    required this.busy,
    this.onMakeGuess,
    this.onShareAgain,
    this.onViewResults,

    /// Confetti only from the ready push (`personalityReady`), not share links.
    this.showConfetti = false,

    /// Small tag above the card, e.g. "This is your card". Null hides it.
    this.ownerLabel,
  });

  final PersonalityCardStatus status;
  final int totalVotes;
  final int requiredVotes;
  final List<String> traitNames;
  final bool busy;
  final VoidCallback? onMakeGuess;
  final VoidCallback? onShareAgain;
  final VoidCallback? onViewResults;
  final bool showConfetti;
  final String? ownerLabel;

  @override
  Widget build(BuildContext context) {
    final draft = status == PersonalityCardStatus.draft;
    final needed = requiredVotes.clamp(1, 99);

    return ResultsLockedView(
      question: '',
      options: const [],
      preview: Center(
        child: PersonalityShareCard(traits: traitNames, width: 300),
      ),
      progress: totalVotes,
      minVotes: needed,
      accentColor: YakkuPalette.Raspberry,
      ownerLabel: ownerLabel,
      resultsReady: status == PersonalityCardStatus.completed,
      showConfetti: showConfetti,
      totalVotes: totalVotes,
      busy: busy,
      readySubtitle: 'See how your friends describe you.',
      headline: draft ? 'Make your guess before friends answer' : null,
      showProgress: !draft,
      lockedHint: draft
          ? 'Pick 3 traits first, then share. You cannot answer your own card.'
          : 'Results show at $needed answers. Friends stay anonymous — '
                'including you.',
      actionLabel: draft ? 'Make your guess' : null,
      actionIcon: Icons.auto_awesome_rounded,
      onAction: onMakeGuess,
      onShareAgain: onShareAgain,
      onViewResults: onViewResults,
    );
  }
}
