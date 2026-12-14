import 'package:flutter/material.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/core/utils/hex_color.dart';
import 'package:yakku/presentation/widgets/confetti_burst.dart';
import 'package:yakku/presentation/widgets/locked_card_preview.dart';

/// Shown instead of results while a card is under its vote limit: the locked
/// card preview, vote progress, and when it closes. A live card can be shared
/// again from the bottom button. Picks stay hidden as skeleton bars.
class ResultsLockedView extends StatelessWidget {
  const ResultsLockedView({
    super.key,
    required this.question,
    required this.options,
    required this.progress,
    required this.minVotes,
    this.onShareAgain,
    this.onEdit,
    this.editLabel = 'Change my answer',
    this.tag,
    this.backgroundColor,
    this.cardColor,
    this.tagColor,
    this.questionColor,
    this.accentColor,
    this.ownerLabel,
    this.resultsReady = false,

    /// Confetti only from the ready push (`cardResultsReady`), not share links.
    this.showConfetti = false,
    this.totalVotes = 0,
    this.onViewResults,
    this.closesAt,
    this.closedAt,
    this.closed = false,
    this.preview,
    this.readySubtitle,
    this.lockedHint,
    this.headline,
    this.showProgress = true,
    this.busy = false,
    this.actionLabel,
    this.actionIcon,
    this.onAction,
  });

  /// A card type's own preview (for example the personality card). When null
  /// the default skeleton [LockedCardPreview] is built from [question].
  final Widget? preview;

  /// Replaces the line under "Your results are ready!".
  final String? readySubtitle;

  /// Replaces the "Results show at N answers" explanation under the counter.
  final String? lockedHint;

  /// Replaces the "x of N answers" line, for a state that has no counter yet.
  final String? headline;

  /// False hides the segmented vote bar (a card that is not collecting yet).
  final bool showProgress;

  /// Disables the bottom button and shows a spinner on it.
  final bool busy;

  /// A custom bottom action (label, icon, handler) for a state that is neither
  /// "View results" nor "Share again". Used while it is not [resultsReady].
  final String? actionLabel;
  final IconData? actionIcon;
  final VoidCallback? onAction;

  final String question;

  /// Option labels of the card. Only how many there are is used: their text stays hidden.
  final List<String> options;

  /// Votes received so far, not counting the owner's own answer.
  final int progress;
  final int minVotes;

  /// Opens the share screen. Null when the card is closed: sharing waits until it is reshared.
  final VoidCallback? onShareAgain;

  /// Shows an edit button, labelled [editLabel], above the bottom button. Only
  /// set for a card that has not been shared yet.
  final VoidCallback? onEdit;
  final String editLabel;

  /// Small caption at the top right of the card, e.g. "TRUST CHECK".
  final String? tag;

  /// Hex colour of the card, when it has one.
  final String? backgroundColor;

  /// The card colour as a [Color], for callers that already parsed a theme. Wins over [backgroundColor].
  final Color? cardColor;

  /// Colours from the card's own theme for the category tag and question.
  final Color? tagColor;
  final Color? questionColor;
  final Color? accentColor;

  /// A tag above the card, e.g. "This is your card", for when the owner opens it from a link.
  final String? ownerLabel;

  /// True once the results can be opened. The vote-progress panel becomes a "results are ready" panel
  /// and the bottom button opens the results ([onViewResults]) instead of sharing again.
  final bool resultsReady;

  /// Party-popper overlay. Only set from the ready push path.
  final bool showConfetti;

  /// How many friends answered; shown in the ready panel.
  final int totalVotes;
  final VoidCallback? onViewResults;

  /// When the card closes; null when it has no end (the "Closes in" label is then left out).
  final DateTime? closesAt;

  /// When the owner closed the card by hand. A closed card shows "Closed 3h ago", never "Closes in".
  final DateTime? closedAt;

  /// True when the card is closed even if [closedAt] was not sent. Never shows the upcoming expiry then.
  final bool closed;

  static const _ink = YakkuPalette.textPrimary;
  static const _muted = YakkuPalette.textSecondary;
  static const _mint = YakkuPalette.mint;

  static String _span(Duration d) {
    if (d.inDays >= 1) return '${d.inDays}d';
    if (d.inHours >= 1) return '${d.inHours}h';
    return '${d.inMinutes.clamp(1, 59)}m';
  }

  /// The status line: "Closed 3h ago" for a card that was closed (by the owner, or because its time ran out),
  /// "Closes in 2h" while it is still open with an end time, and nothing for a card without an end.
  ({String text, bool closed})? _statusLabel() {
    final now = DateTime.now();
    if (closed || closedAt != null) {
      final when =
          closedAt ??
          (closesAt != null && !closesAt!.isAfter(now) ? closesAt : null);
      if (when == null) return (text: 'Closed', closed: true);
      final age = now.difference(when);
      if (age.isNegative || age.inMinutes < 1) {
        return (text: 'Closed just now', closed: true);
      }
      return (text: 'Closed ${_span(age)} ago', closed: true);
    }
    final end = closesAt;
    if (end == null) return null;
    final left = end.difference(now);
    if (left.isNegative) {
      return (text: 'Closed ${_span(left.abs())} ago', closed: true);
    }
    return (text: 'Closes in ${_span(left)}', closed: false);
  }

  @override
  Widget build(BuildContext context) {
    final cardColor =
        this.cardColor ?? parseHexColor(backgroundColor ?? '', fallback: _mint);
    final filled = progress.clamp(0, minVotes);
    final status = _statusLabel();

    final accent = accentColor ?? YakkuPalette.primary;

    final body = Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (ownerLabel != null && ownerLabel!.trim().isNotEmpty) ...[
                  Align(
                    child: _OwnerTag(
                      label: ownerLabel!.trim(),
                      color: accentColor ?? YakkuPalette.primary,
                    ),
                  ),
                  const SizedBox(height: 18),
                ],
                preview ??
                    LockedCardPreview(
                      question: question,
                      category: tag,
                      backgroundColor: cardColor,
                      categoryColor: tagColor,
                      questionColor: questionColor,
                      barCount: options.isEmpty
                          ? 3
                          : options.length.clamp(1, 4),
                    ),
                const SizedBox(height: 28),
                if (resultsReady)
                  _ReadyPanel(
                    votes: totalVotes,
                    accent: accent,
                    subtitle: readySubtitle,
                  )
                else
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: YakkuPalette.white,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: YakkuPalette.roseBorder),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                headline ?? '$filled of $minVotes answers',
                                style: const TextStyle(
                                  color: _ink,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              if (status != null)
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      status.closed
                                          ? Icons.lock_clock_rounded
                                          : Icons.schedule_rounded,
                                      size: 14,
                                      color: status.closed
                                          ? _muted
                                          : YakkuPalette.Error,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      status.text,
                                      style: TextStyle(
                                        color: status.closed
                                            ? _muted
                                            : YakkuPalette.Error,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                          if (showProgress) ...[
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                for (var i = 0; i < minVotes; i++) ...[
                                  if (i > 0) const SizedBox(width: 6),
                                  Expanded(
                                    child: Container(
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: i < filled
                                            ? YakkuPalette.primary
                                            : YakkuPalette.blushFill,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                          const SizedBox(height: 14),
                          Text(
                            lockedHint ??
                                'Results show at $minVotes answers. That keeps every friend anonymous.',
                            style: const TextStyle(
                              color: _muted,
                              fontSize: 12.5,
                              height: 1.4,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (onEdit != null)
          TextButton.icon(
            onPressed: busy ? null : onEdit,
            style: TextButton.styleFrom(foregroundColor: YakkuPalette.primary),
            icon: const Icon(Icons.edit_rounded, size: 18),
            label: Text(
              editLabel,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
            ),
          ),
        if (resultsReady && onViewResults != null)
          _BottomButton(
            label: 'View results',
            icon: Icons.bar_chart_rounded,
            color: accent,
            busy: busy,
            onPressed: onViewResults,
          )
        else if (!resultsReady && actionLabel != null)
          _BottomButton(
            label: actionLabel!,
            icon: actionIcon ?? Icons.arrow_forward_rounded,
            color: YakkuPalette.primary,
            busy: busy,
            onPressed: onAction,
          )
        else if (onShareAgain != null)
          _BottomButton(
            label: 'Share again',
            icon: Icons.ios_share_rounded,
            color: YakkuPalette.primary,
            busy: busy,
            onPressed: onShareAgain,
          )
        else
          const SizedBox(height: 12),
      ],
    );

    if (!resultsReady || !showConfetti) return body;
    // Party popper over the whole view, from the bottom corners.
    return Stack(
      children: [
        body,
        Positioned.fill(
          child: ConfettiBurst(
            colors: [
              accent,
              YakkuPalette.Gold,
              YakkuPalette.Blush,
              YakkuPalette.skyBlue,
              YakkuPalette.mintBright,
              YakkuPalette.violetTint,
            ],
          ),
        ),
      ],
    );
  }
}

/// The full-width pill button at the bottom of the locked view.
class _BottomButton extends StatelessWidget {
  const _BottomButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.busy,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final Color color;
  final bool busy;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 22),
      child: SizedBox(
        width: double.infinity,
        height: 56,
        child: FilledButton.icon(
          onPressed: busy ? null : onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: color,
            disabledBackgroundColor: color.withValues(alpha: 0.45),
            foregroundColor: YakkuPalette.white,
            shape: const StadiumBorder(),
          ),
          icon: busy
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: YakkuPalette.white,
                  ),
                )
              : Icon(icon, size: 18),
          label: Text(
            busy ? 'Opening…' : label,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
        ),
      ),
    );
  }
}

/// Replaces the vote progress when the results are ready: a bouncing party popper, the headline and how many
/// friends answered.
class _ReadyPanel extends StatelessWidget {
  const _ReadyPanel({required this.votes, required this.accent, this.subtitle});

  final int votes;
  final Color accent;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final who = votes == 1 ? '1 friend answered' : '$votes friends answered';
    return DecoratedBox(
      decoration: BoxDecoration(
        color: YakkuPalette.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: accent.withValues(alpha: 0.3)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 900),
              curve: Curves.elasticOut,
              builder: (context, value, child) => Transform.scale(
                scale: value.clamp(0.0, 1.4),
                child: Transform.rotate(
                  angle: (1 - value) * -0.6,
                  child: child,
                ),
              ),
              child: Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Text('🎉', style: TextStyle(fontSize: 28)),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Your results are ready!',
                    style: TextStyle(
                      color: YakkuPalette.textPrimary,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle ??
                        (votes > 0
                            ? '$who. See what your circle really thinks.'
                            : 'See what your circle really thinks.'),
                    style: const TextStyle(
                      color: YakkuPalette.textSecondary,
                      fontSize: 12.5,
                      height: 1.35,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pill above the card that says whose card it is.
class _OwnerTag extends StatelessWidget {
  const _OwnerTag({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.person_rounded, size: 16, color: color),
            const SizedBox(width: 6),
            Text(
              label.toUpperCase(),
              style: TextStyle(
                color: color,
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
