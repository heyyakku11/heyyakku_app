import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/data/models/ask_back/ask_back_models.dart';
import 'package:yakku/data/models/poll/poll_reason.dart';
import 'package:yakku/presentation/app_scope.dart';
import 'package:yakku/presentation/widgets/ask_back_button.dart';
import 'package:yakku/presentation/widgets/ask_back_unlock_sheet.dart';
import 'package:yakku/presentation/widgets/yakku_plans_sheet.dart';

/// Every anonymous reason voters gave for one option of a card (owner view).
///
/// Opened by tapping an option row on the results screen, only when that
/// option has at least one reason.
class OptionReasonsScreen extends StatefulWidget {
  const OptionReasonsScreen({
    super.key,
    required this.label,
    required this.percent,
    required this.fraction,
    required this.votes,
    required this.count,
    required this.loadReasons,
    this.savedReasons,
    required this.onReport,
    this.contentType,
    this.contentId,
  });

  final String label;
  final int percent;
  final double fraction;

  /// Everyone who picked this option, with or without a reason.
  final int votes;

  /// Reasons the results screen knew about when it opened this screen.
  final int count;
  final Future<PollReasonList> Function() loadReasons;

  /// The copy kept on the device, shown while [loadReasons] runs.
  final Future<PollReasonList?> Function()? savedReasons;

  /// Asks why and reports a reason. Returns the report, or null when the owner
  /// backed out or it failed.
  final Future<ReasonReportResult?> Function(String reasonId) onReport;

  /// Card context for permanent `this_card` purchases in the plans sheet.
  final String? contentType;
  final String? contentId;

  @override
  State<OptionReasonsScreen> createState() => _OptionReasonsScreenState();
}

class _OptionReasonsScreenState extends State<OptionReasonsScreen> {
  bool _loading = true;
  bool _failed = false;
  List<PollReason> _reasons = const [];
  AskBackAccess? _access;

  /// Reasons an admin blocked after a report; their text is never sent.
  int _blocked = 0;

  bool get _cardUnlocked =>
      _access != null && _access!.unlocked && !_access!.paused;

  bool get _canSpendTicket =>
      _access != null && _access!.canUnlock && !_access!.unlocked;

  /// A paid plan with a ticket to spend unlocks with it, like the pill above.
  bool get _unlocksWithTicket => _canSpendTicket && !_access!.isFreePlan;

  /// Something is on screen, so a reload happens behind it.
  bool _hasData = false;

  /// Counts loads, so a slower earlier one never overwrites a newer one.
  int _loadCount = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _open());
  }

  /// Shows the saved copy at once, then fetches fresh data.
  Future<void> _open() async {
    if (!mounted) return;
    final saved = widget.savedReasons;
    if (saved != null) {
      final cache = AppScope.of(context).resultsCache;
      final list = await saved();
      final type = widget.contentType;
      final id = widget.contentId;
      final access = type == null || id == null
          ? null
          : await cache?.cardAccess(type, id);
      if (!mounted) return;
      if (list != null) {
        setState(() {
          _reasons = list.items;
          _blocked = list.blockedCount;
          _access = access;
          _hasData = true;
          _loading = false;
        });
      }
    }
    await _load();
  }

  Future<void> _load() async {
    // Also called when a chat closes, by which time this screen may be gone.
    if (!mounted) return;
    final load = ++_loadCount;
    setState(() {
      _loading = !_hasData;
      _failed = false;
    });
    try {
      final list = await widget.loadReasons();
      AskBackAccess? access = _access;
      final type = widget.contentType;
      final id = widget.contentId;
      if (type != null &&
          type.isNotEmpty &&
          id != null &&
          id.isNotEmpty &&
          mounted) {
        try {
          access = await AppScope.of(context).askBack.getCardAccess(type, id);
        } catch (_) {
          // Reasons still render; CTA falls back to Unlock now.
        }
      }
      if (!mounted || load != _loadCount) return;
      setState(() {
        _reasons = list.items;
        _blocked = list.blockedCount;
        _access = access;
        _hasData = true;
        _loading = false;
      });
    } catch (_) {
      if (!mounted || load != _loadCount) return;
      // A failed refresh keeps what is on screen.
      setState(() {
        _loading = false;
        _failed = !_hasData;
      });
    }
  }

  /// The button over the hidden reasons: the ticket sheet on a paid plan, else
  /// the plans sheet. After an unlock or a purchase the reasons are loaded
  /// again, now readable.
  Future<void> _unlock() async {
    if (_unlocksWithTicket) return _unlockWithTicket();
    final bought = await showYakkuPlans(
      context,
      contentType: widget.contentType,
      contentId: widget.contentId,
      includeThisCard: _cardUnlocked ? false : null,
      scenario: YakkuPlansScenario.reasons,
      lockedCount: _reasons.where((reason) => reason.isHidden).length,
    );
    if (bought && mounted) await _load();
  }

  /// Spends one plan ticket on this card via the first askable reason's vote.
  Future<void> _unlockWithTicket() async {
    final access = _access;
    if (access == null || !_canSpendTicket) return;
    final voteId = _reasons
        .where((r) => r.canAskBack)
        .map((r) => r.id)
        .followedBy(_reasons.map((r) => r.id))
        .firstOrNull;
    if (voteId == null) return;
    final unlocked = await showAskBackUnlockSheet(
      context,
      access: access,
      unlock: () => AppScope.of(context).askBack.unlock(voteId),
    );
    if (unlocked == true && mounted) await _load();
  }

  Future<void> _report(PollReason reason) async {
    final result = await widget.onReport(reason.id);
    if (result == null || !mounted) return;
    // The reason stays on screen, marked as reported, until an admin decides.
    setState(() {
      _reasons = [
        for (final item in _reasons)
          item.id == reason.id
              ? item.copyWith(reportState: result.state)
              : item,
      ];
    });
  }

  @override
  Widget build(BuildContext context) {
    // Voters who picked this option and wrote nothing. A blocked reason has
    // no text left, so it would look like one of them; it is counted apart.
    final withoutReason = widget.votes - widget.count - _blocked;
    // On the free plan only the option's top reason is readable. The list
    // decides: a hidden reason has no text, so it stays blurred until a fresh
    // list brings it.
    final hidden = _reasons.where((reason) => reason.isHidden).length;
    final visible = _reasons.length - hidden;
    return _DetailScaffold(
      palette: _DetailPalette.reasons,
      headline: '\u201C${widget.label}\u201D',
      percent: widget.percent,
      fraction: widget.fraction,
      panelIcon: const FaIcon(
        FontAwesomeIcons.comment,
        size: 18,
        color: YakkuPalette.white,
      ),
      panelTitle: 'Anonymous reasons',
      panelCount: widget.count,
      loading: _loading,
      failed: _failed,
      onRetry: _load,
      failedMessage: "Couldn't load the reasons.",
      emptyMessage: 'No reasons to show.',
      isEmpty: _reasons.isEmpty,
      withoutReason: withoutReason > 0
          ? (withoutReason == 1
                ? '1 friend picked this without a reason'
                : '$withoutReason friends picked this without a reason')
          : null,
      removed: _blocked,
      panelSubtitle: hidden > 0 ? '$visible free \u00B7 $hidden hidden' : null,
      children: [
        if (_canSpendTicket)
          _TicketUnlockPill(
            key: const ValueKey('ticket-unlock-reasons'),
            access: _access!,
            palette: _DetailPalette.reasons,
            onUnlock: _unlockWithTicket,
          ),
        for (final reason in _reasons)
          if (!reason.isHidden)
            _ReasonCard(
              reason: reason,
              onReport: () => _report(reason),
              onPurchaseFulfilled: _load,
              contentType: widget.contentType,
              contentId: widget.contentId,
              cardAccess: _access,
            ),
        if (hidden > 0)
          _HiddenReasons(
            key: const ValueKey('hidden-reasons'),
            count: hidden,
            palette: _DetailPalette.reasons,
            showPlansLabel: _cardUnlocked,
            onUnlock: _unlock,
          ),
      ],
    );
  }
}

/// Every answer voters wrote in as their own option ("Something else"), each
/// with the reason they gave, if any (owner view).
class CustomAnswersScreen extends StatefulWidget {
  const CustomAnswersScreen({
    super.key,
    required this.percent,
    required this.fraction,
    required this.count,
    required this.loadAnswers,
    this.savedAnswers,
    required this.onReport,
    this.contentType,
    this.contentId,
  });

  final int percent;
  final double fraction;
  final int count;
  final Future<PollCustomAnswerList> Function() loadAnswers;

  /// The copy kept on the device, shown while [loadAnswers] runs.
  final Future<PollCustomAnswerList?> Function()? savedAnswers;

  /// Asks why and reports an answer's reason. Returns the report, or null when
  /// the owner backed out or it failed.
  final Future<ReasonReportResult?> Function(String reasonId) onReport;

  final String? contentType;
  final String? contentId;

  @override
  State<CustomAnswersScreen> createState() => _CustomAnswersScreenState();
}

class _CustomAnswersScreenState extends State<CustomAnswersScreen> {
  bool _loading = true;
  bool _failed = false;
  List<PollCustomAnswer> _answers = const [];
  AskBackAccess? _access;

  /// Reasons an admin blocked after a report; their text is never sent.
  int _blocked = 0;

  bool get _cardUnlocked =>
      _access != null && _access!.unlocked && !_access!.paused;

  bool get _canSpendTicket =>
      _access != null && _access!.canUnlock && !_access!.unlocked;

  /// A paid plan with a ticket to spend unlocks with it, like the pill above.
  bool get _unlocksWithTicket => _canSpendTicket && !_access!.isFreePlan;

  /// Something is on screen, so a reload happens behind it.
  bool _hasData = false;

  /// Counts loads, so a slower earlier one never overwrites a newer one.
  int _loadCount = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _open());
  }

  /// Shows the saved copy at once, then fetches fresh data.
  Future<void> _open() async {
    if (!mounted) return;
    final saved = widget.savedAnswers;
    if (saved != null) {
      final cache = AppScope.of(context).resultsCache;
      final list = await saved();
      final type = widget.contentType;
      final id = widget.contentId;
      final access = type == null || id == null
          ? null
          : await cache?.cardAccess(type, id);
      if (!mounted) return;
      if (list != null) {
        setState(() {
          _answers = list.items;
          _blocked = list.blockedCount;
          _access = access;
          _hasData = true;
          _loading = false;
        });
      }
    }
    await _load();
  }

  Future<void> _load() async {
    // Also called when a chat closes, by which time this screen may be gone.
    if (!mounted) return;
    final load = ++_loadCount;
    setState(() {
      _loading = !_hasData;
      _failed = false;
    });
    try {
      final list = await widget.loadAnswers();
      AskBackAccess? access = _access;
      final type = widget.contentType;
      final id = widget.contentId;
      if (type != null &&
          type.isNotEmpty &&
          id != null &&
          id.isNotEmpty &&
          mounted) {
        try {
          access = await AppScope.of(context).askBack.getCardAccess(type, id);
        } catch (_) {
          // Answers still render; CTA falls back to Unlock now.
        }
      }
      if (!mounted || load != _loadCount) return;
      setState(() {
        _answers = list.items;
        _blocked = list.blockedCount;
        _access = access;
        _hasData = true;
        _loading = false;
      });
    } catch (_) {
      if (!mounted || load != _loadCount) return;
      // A failed refresh keeps what is on screen.
      setState(() {
        _loading = false;
        _failed = !_hasData;
      });
    }
  }

  /// The button over the hidden answers: the ticket sheet on a paid plan, else
  /// the plans sheet. After an unlock or a purchase the answers are loaded
  /// again, now readable.
  Future<void> _unlock() async {
    if (_unlocksWithTicket) return _unlockWithTicket();
    final bought = await showYakkuPlans(
      context,
      contentType: widget.contentType,
      contentId: widget.contentId,
      includeThisCard: _cardUnlocked ? false : null,
      scenario: YakkuPlansScenario.answers,
      lockedCount: _answers.where((answer) => answer.isHidden).length,
    );
    if (bought && mounted) await _load();
  }

  Future<void> _unlockWithTicket() async {
    final access = _access;
    if (access == null || !_canSpendTicket) return;
    final voteId = _answers
        .where((a) => a.canAskBack)
        .map((a) => a.id)
        .followedBy(_answers.map((a) => a.id))
        .firstOrNull;
    if (voteId == null) return;
    final unlocked = await showAskBackUnlockSheet(
      context,
      access: access,
      unlock: () => AppScope.of(context).askBack.unlock(voteId),
    );
    if (unlocked == true && mounted) await _load();
  }

  Future<void> _report(PollCustomAnswer answer) async {
    final result = await widget.onReport(answer.id);
    if (result == null || !mounted) return;
    // The reason stays on screen, marked as reported, until an admin decides.
    setState(() {
      _answers = [
        for (final item in _answers)
          item.id == answer.id
              ? item.copyWith(reportState: result.state)
              : item,
      ];
    });
  }

  /// Made-up answers to blur. They say nothing about what people wrote.
  static const _standIns = <_StandIn>[
    _StandIn(title: 'Hard to say', body: 'I like you, I just do not know you.'),
    _StandIn(title: 'Somewhere in between', body: 'It depends on the day.'),
    _StandIn(title: 'Not sure yet', body: 'Ask me again in a while.'),
  ];

  @override
  Widget build(BuildContext context) {
    // On the free plan only one answer is readable.
    final hidden = _answers.where((answer) => answer.isHidden).length;
    final visible = _answers.length - hidden;
    return _DetailScaffold(
      palette: _DetailPalette.custom,
      headline: 'Something else.',
      percent: widget.percent,
      fraction: widget.fraction,
      panelIcon: const FaIcon(
        FontAwesomeIcons.penToSquare,
        size: 18,
        color: YakkuPalette.white,
      ),
      panelTitle: 'Options others added',
      panelCount: widget.count,
      loading: _loading,
      failed: _failed,
      onRetry: _load,
      failedMessage: "Couldn't load the answers.",
      emptyMessage: 'No answers to show.',
      isEmpty: _answers.isEmpty,
      removed: _blocked,
      panelSubtitle: hidden > 0 ? '$visible free \u00B7 $hidden hidden' : null,
      children: [
        if (_canSpendTicket)
          _TicketUnlockPill(
            key: const ValueKey('ticket-unlock-answers'),
            access: _access!,
            palette: _DetailPalette.custom,
            onUnlock: _unlockWithTicket,
          ),
        for (final answer in _answers)
          if (!answer.isHidden)
            _CustomAnswerCard(
              answer: answer,
              onReport: () => _report(answer),
              onPurchaseFulfilled: _load,
              contentType: widget.contentType,
              contentId: widget.contentId,
              cardAccess: _access,
            ),
        if (hidden > 0)
          _HiddenReasons(
            key: const ValueKey('hidden-answers'),
            count: hidden,
            palette: _DetailPalette.custom,
            noun: 'answer',
            standIns: _standIns,
            showPlansLabel: _cardUnlocked,
            onUnlock: _unlock,
          ),
      ],
    );
  }
}

/// The colours of one detail screen: a reasons screen is raspberry, a
/// "Something else" screen is purple.
class _DetailPalette {
  const _DetailPalette({
    required this.header,
    required this.headerEdge,
    required this.panel,
    required this.panelBorder,
    required this.accent,
    required this.chip,
  });

  final Color header;

  /// The darker lower edge of the header, like a pressable key.
  final Color headerEdge;
  final Color panel;
  final Color panelBorder;

  /// Icon tile, count, labels and the highlighted card border.
  final Color accent;

  /// Fill of the Ask back pill.
  final Color chip;

  static const reasons = _DetailPalette(
    header: Color(0xFFD02E62),
    headerEdge: Color(0xFFA5204C),
    panel: Color(0xFFFFE6EC),
    panelBorder: Color(0xFFFBD3DF),
    accent: YakkuPalette.primary,
    chip: YakkuPalette.pillPink,
  );

  static const custom = _DetailPalette(
    header: Color(0xFF5B3FC4),
    headerEdge: Color(0xFF45309C),
    panel: Color(0xFFEFE9FF),
    panelBorder: Color(0xFFDDD2FB),
    accent: Color(0xFF5B3FC4),
    chip: Color(0xFFECE3FF),
  );
}

/// Shared layout: back arrow, a coloured "NN% said" header, then a tinted panel
/// that holds the list.
class _DetailScaffold extends StatelessWidget {
  const _DetailScaffold({
    required this.palette,
    required this.headline,
    required this.percent,
    required this.fraction,
    required this.panelIcon,
    required this.panelTitle,
    required this.panelCount,
    required this.loading,
    required this.failed,
    required this.onRetry,
    required this.failedMessage,
    required this.emptyMessage,
    required this.isEmpty,
    required this.children,
    this.withoutReason,
    this.removed = 0,
    this.panelSubtitle,
  });

  final _DetailPalette palette;
  final String headline;
  final int percent;
  final double fraction;

  /// Leading icon in the panel header (Material [Icon] or Font Awesome [FaIcon]).
  final Widget panelIcon;
  final String panelTitle;
  final int panelCount;
  final bool loading;
  final bool failed;
  final VoidCallback onRetry;
  final String failedMessage;
  final String emptyMessage;
  final bool isEmpty;
  final List<Widget> children;

  /// "2 friends picked this without a reason"; null hides the pill.
  final String? withoutReason;

  /// Reasons removed for breaking the rules; 0 hides the line.
  final int removed;

  /// Replaces the default subtitle, for example "1 free · 8 hidden".
  final String? panelSubtitle;

  /// "Both open" for two, otherwise "All 6 open".
  String get _subtitle {
    if (panelSubtitle != null) return panelSubtitle!;
    if (panelCount <= 1) return 'Open';
    if (panelCount == 2) return 'Both open';
    return 'All $panelCount open';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: YakkuPalette.cream,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 52,
              child: Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: YakkuPalette.textPrimary,
                    size: 18,
                  ),
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Header(
                      palette: palette,
                      headline: headline,
                      percent: percent,
                      fraction: fraction,
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
                      decoration: BoxDecoration(
                        color: palette.panel,
                        borderRadius: BorderRadius.circular(26),
                        border: Border.all(color: palette.panelBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _PanelHeader(
                            palette: palette,
                            icon: panelIcon,
                            title: panelTitle,
                            subtitle: _subtitle,
                            count: panelCount,
                          ),
                          const SizedBox(height: 12),
                          ..._body(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _body() {
    if (loading) {
      return const [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 28),
          child: Center(
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
          ),
        ),
      ];
    }
    if (failed) {
      return [
        Center(
          child: Column(
            children: [
              Text(
                failedMessage,
                style: const TextStyle(
                  color: YakkuPalette.textSecondary,
                  fontSize: 13,
                ),
              ),
              TextButton(onPressed: onRetry, child: const Text('Try again')),
            ],
          ),
        ),
      ];
    }
    return [
      if (isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Center(
            child: Text(
              emptyMessage,
              style: const TextStyle(
                color: YakkuPalette.textSecondary,
                fontSize: 13,
              ),
            ),
          ),
        )
      else
        for (final child in children) ...[child, const SizedBox(height: 10)],
      if (withoutReason != null)
        _DashedBox(
          color: palette.accent.withValues(alpha: 0.35),
          radius: 14,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                const Icon(
                  Icons.chat_bubble_outline_rounded,
                  size: 14,
                  color: YakkuPalette.textSecondary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    withoutReason!,
                    style: const TextStyle(
                      color: YakkuPalette.textSecondary,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      if (removed > 0)
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 10, 4, 2),
          child: Text(
            removed == 1
                ? '1 reason removed for breaking the rules'
                : '$removed reasons removed for breaking the rules',
            style: const TextStyle(
              color: YakkuPalette.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
    ];
  }
}

/// "31% said" with the option's text underneath and a share bar, on a card
/// with a darker lower edge.
class _Header extends StatelessWidget {
  const _Header({
    required this.palette,
    required this.headline,
    required this.percent,
    required this.fraction,
  });

  final _DetailPalette palette;
  final String headline;
  final int percent;
  final double fraction;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(bottom: 5),
      decoration: BoxDecoration(
        color: palette.headerEdge,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
        decoration: BoxDecoration(
          color: palette.header,
          borderRadius: BorderRadius.circular(26),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text.rich(
              TextSpan(
                text: '$percent%',
                children: const [
                  TextSpan(
                    text: ' said',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              style: const TextStyle(
                color: YakkuPalette.white,
                fontSize: 40,
                height: 1,
                fontWeight: FontWeight.w900,
                letterSpacing: -1,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              headline,
              style: const TextStyle(
                color: YakkuPalette.white,
                fontSize: 22,
                height: 1.15,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child: LinearProgressIndicator(
                value: fraction.clamp(0.0, 1.0),
                minHeight: 7,
                backgroundColor: YakkuPalette.white.withValues(alpha: 0.25),
                color: YakkuPalette.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PanelHeader extends StatelessWidget {
  const _PanelHeader({
    required this.palette,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.count,
  });

  final _DetailPalette palette;
  final Widget icon;
  final String title;
  final String subtitle;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: palette.accent,
            borderRadius: BorderRadius.circular(13),
          ),
          child: icon,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: YakkuPalette.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(
                  color: YakkuPalette.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(right: 4),
          child: Text(
            '$count',
            style: TextStyle(
              color: palette.accent,
              fontSize: 26,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ],
    );
  }
}

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// e.g. "28 Oct 2026 \u00B7 3:42 PM", in the viewer's local time.
String? _when(DateTime? value) {
  if (value == null) return null;
  final local = value.toLocal();
  final hour12 = local.hour % 12 == 0 ? 12 : local.hour % 12;
  final minute = local.minute.toString().padLeft(2, '0');
  final period = local.hour >= 12 ? 'PM' : 'AM';
  return '${local.day} ${_months[local.month - 1]} ${local.year} '
      '\u00B7 $hour12:$minute $period';
}

/// The small flag at a card's lower right. Tapping it asks to report the reason.
class _FlagButton extends StatelessWidget {
  const _FlagButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      tooltip: 'Report',
      visualDensity: VisualDensity.compact,
      constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
      padding: EdgeInsets.zero,
      icon: const Icon(
        Icons.flag_outlined,
        size: 18,
        color: YakkuPalette.textSecondary,
      ),
    );
  }
}

/// Grey "Reported · under review" pill that replaces the flag once a reason is
/// reported and until an admin decides.
class _ReportedPill extends StatelessWidget {
  const _ReportedPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: const ShapeDecoration(
        color: Color(0xFFF1ECEE),
        shape: StadiumBorder(),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.flag_outlined,
            size: 14,
            color: YakkuPalette.textSecondary,
          ),
          SizedBox(width: 6),
          Text(
            'Reported \u00B7 under review',
            style: TextStyle(
              color: YakkuPalette.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

/// Lower row of a card with a reason: Ask back for a registered voter,
/// "Someone you may know did not sign up" for a guest. At the end, the report
/// flag, or "Reported · under review" once it is reported. A reason an admin
/// dismissed shows neither: it cannot be reported again.
class _ReasonFooter extends StatelessWidget {
  const _ReasonFooter({
    required this.voteId,
    required this.canAskBack,
    required this.state,
    required this.palette,
    required this.onReport,
    this.askBackLocked = false,
    this.cardAccess,
    this.contentType,
    this.contentId,
    this.onPurchaseFulfilled,
  });

  final String voteId;
  final bool canAskBack;
  final bool askBackLocked;
  final ReasonReportState state;
  final _DetailPalette palette;
  final VoidCallback onReport;
  final AskBackAccess? cardAccess;
  final String? contentType;
  final String? contentId;
  final Future<void> Function()? onPurchaseFulfilled;

  /// The user's one free ask back can be spent here: an unlocked-for-free top
  /// reason (the server leaves `askBackLocked` false only for that) while the
  /// free ask is unspent and the card is not already unlocked.
  bool get _freeAsk {
    final access = cardAccess;
    if (access == null) return false;
    final cardUnlocked = access.unlocked && !access.paused;
    return canAskBack &&
        !askBackLocked &&
        access.freeAskAvailable &&
        !cardUnlocked;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (canAskBack)
          // The reason's id is the vote's id.
          AskBackButton(
            voteId: voteId,
            background: palette.chip,
            foreground: palette.accent,
            compact: true,
            locked: askBackLocked,
            freeAsk: _freeAsk,
            cardAccess: cardAccess,
            contentType: contentType,
            contentId: contentId,
            onPurchaseFulfilled: onPurchaseFulfilled,
            // Reloads access and reasons once the free ask is spent.
            onStarted: _freeAsk ? onPurchaseFulfilled : null,
          )
        else
          const Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'Someone you may know did not sign up',
                style: TextStyle(
                  color: YakkuPalette.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        if (state == ReasonReportState.pending) ...[
          const SizedBox(width: 8),
          const _ReportedPill(),
          const SizedBox(width: 8),
        ],
        if (canAskBack) const Spacer(),
        if (state == ReasonReportState.none) _FlagButton(onTap: onReport),
      ],
    );
  }
}

/// One anonymous reason: the quote, then Ask back (or why there is none) and a flag.
class _ReasonCard extends StatelessWidget {
  const _ReasonCard({
    required this.reason,
    required this.onReport,
    this.contentType,
    this.contentId,
    this.cardAccess,
    this.onPurchaseFulfilled,
  });

  final PollReason reason;
  final VoidCallback onReport;
  final String? contentType;
  final String? contentId;
  final AskBackAccess? cardAccess;
  final Future<void> Function()? onPurchaseFulfilled;

  @override
  Widget build(BuildContext context) {
    final when = _when(reason.createdAt);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 6, 6),
      decoration: BoxDecoration(
        color: YakkuPalette.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Text(
              reason.text,
              style: const TextStyle(
                color: YakkuPalette.textPrimary,
                fontSize: 15,
                height: 1.35,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          if (when != null) ...[
            const SizedBox(height: 4),
            Text(
              when,
              style: const TextStyle(
                color: YakkuPalette.textSecondary,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
          const SizedBox(height: 8),
          _ReasonFooter(
            voteId: reason.id,
            canAskBack: reason.canAskBack,
            askBackLocked: reason.askBackLocked,
            state: reason.reportState,
            palette: _DetailPalette.reasons,
            onReport: onReport,
            cardAccess: cardAccess,
            contentType: contentType,
            contentId: contentId,
            onPurchaseFulfilled: onPurchaseFulfilled,
          ),
        ],
      ),
    );
  }
}

/// Stadium pill: spend a plan ticket to open Ask Back on every reason.
class _TicketUnlockPill extends StatelessWidget {
  const _TicketUnlockPill({
    super.key,
    required this.access,
    required this.palette,
    required this.onUnlock,
  });

  final AskBackAccess access;
  final _DetailPalette palette;
  final VoidCallback onUnlock;

  String get _label {
    final tickets = access.ticketsLeft;
    if (tickets == null) return 'Unlock this card';
    if (tickets == 1) return '1 ticket left \u00B7 Unlock this card';
    return '$tickets tickets left \u00B7 Unlock this card';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Align(
        alignment: Alignment.center,
        child: Material(
          color: palette.accent,
          shape: const StadiumBorder(),
          elevation: 2,
          child: InkWell(
            key: const ValueKey('ticket-unlock-pill'),
            customBorder: const StadiumBorder(),
            onTap: onUnlock,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.lock_open_rounded,
                    size: 16,
                    color: YakkuPalette.white,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      _label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: YakkuPalette.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The reasons the owner cannot read yet: blurred stand-in cards (the real
/// text is never sent) with a pill on top that says how many and opens the
/// plans sheet.
class _HiddenReasons extends StatelessWidget {
  const _HiddenReasons({
    super.key,
    required this.count,
    required this.palette,
    required this.onUnlock,
    this.noun = 'reason',
    this.standIns = _reasonStandIns,
    this.showPlansLabel = false,
  });

  final int count;
  final _DetailPalette palette;
  final VoidCallback onUnlock;

  /// What is hidden, for the button: "3 more reasons" or "3 more answers".
  final String noun;

  /// Made-up lines to blur. They say nothing about the real ones.
  final List<_StandIn> standIns;

  /// Card already unlocked: CTA upgrades plans instead of unlocking again.
  final bool showPlansLabel;

  static const _reasonStandIns = <_StandIn>[
    _StandIn(body: 'Always fun. Never really opens up though.'),
    _StandIn(body: "You're easy to be around, but I can't tell what you want."),
    _StandIn(body: 'I like you, I just do not know you yet.'),
  ];

  @override
  Widget build(BuildContext context) {
    final cards = count.clamp(1, standIns.length);
    return Stack(
      alignment: Alignment.center,
      children: [
        ExcludeSemantics(
          child: IgnorePointer(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: ImageFiltered(
                imageFilter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                child: Column(
                  children: [
                    for (var i = 0; i < cards; i++) ...[
                      if (i > 0) const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
                        decoration: BoxDecoration(
                          color: YakkuPalette.white,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (standIns[i].title != null) ...[
                              Text(
                                standIns[i].title!,
                                style: const TextStyle(
                                  color: YakkuPalette.textPrimary,
                                  fontSize: 20,
                                  height: 1.2,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 8),
                            ],
                            Text(
                              standIns[i].body,
                              style: const TextStyle(
                                color: YakkuPalette.textPrimary,
                                fontSize: 15,
                                height: 1.35,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
        Material(
          color: palette.accent,
          shape: const StadiumBorder(),
          elevation: 3,
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: onUnlock,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.lock_outline_rounded,
                    size: 16,
                    color: YakkuPalette.white,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      showPlansLabel
                          ? 'Show Yakku plans'
                          : count == 1
                          ? '1 more $noun \u00B7 Unlock now'
                          : '$count more ${noun}s \u00B7 Unlock now',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: YakkuPalette.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A made-up card to blur in place of a hidden one.
class _StandIn {
  const _StandIn({this.title, required this.body});

  final String? title;
  final String body;
}

/// One written-in answer: the answer as a title, then either the reason given
/// (with Ask back, or why there is none) or "No reason added". A card with a
/// reason has the accent border.
class _CustomAnswerCard extends StatelessWidget {
  const _CustomAnswerCard({
    required this.answer,
    required this.onReport,
    this.contentType,
    this.contentId,
    this.cardAccess,
    this.onPurchaseFulfilled,
  });

  final PollCustomAnswer answer;
  final VoidCallback onReport;
  final String? contentType;
  final String? contentId;
  final AskBackAccess? cardAccess;
  final Future<void> Function()? onPurchaseFulfilled;

  @override
  Widget build(BuildContext context) {
    const palette = _DetailPalette.custom;
    final when = _when(answer.createdAt);
    final reason = answer.reason;
    final hasReason = reason != null;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 6, 6),
      decoration: BoxDecoration(
        color: YakkuPalette.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: hasReason ? palette.accent : palette.panelBorder,
          width: hasReason ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Text(
              answer.answer,
              style: const TextStyle(
                color: YakkuPalette.textPrimary,
                fontSize: 20,
                height: 1.2,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.4,
              ),
            ),
          ),
          const SizedBox(height: 10),
          const _DottedLine(),
          const SizedBox(height: 10),
          if (hasReason) ...[
            Text(
              'THEIR REASON',
              style: TextStyle(
                color: palette.accent,
                fontSize: 11,
                letterSpacing: 0.8,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Text(
                reason,
                style: const TextStyle(
                  color: YakkuPalette.textPrimary,
                  fontSize: 14,
                  height: 1.35,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (when != null) ...[
              const SizedBox(height: 4),
              Text(
                when,
                style: const TextStyle(
                  color: YakkuPalette.textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
            const SizedBox(height: 8),
            _ReasonFooter(
              voteId: answer.id,
              canAskBack: answer.canAskBack,
              askBackLocked: answer.askBackLocked,
              state: answer.reportState,
              palette: palette,
              onReport: onReport,
              cardAccess: cardAccess,
              contentType: contentType,
              contentId: contentId,
              onPurchaseFulfilled: onPurchaseFulfilled,
            ),
          ] else ...[
            const Text(
              'No reason added',
              style: TextStyle(
                color: YakkuPalette.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (when != null) ...[
              const SizedBox(height: 4),
              Text(
                when,
                style: const TextStyle(
                  color: YakkuPalette.textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

/// A thin dotted divider.
class _DottedLine extends StatelessWidget {
  const _DottedLine();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 1,
      width: double.infinity,
      child: CustomPaint(
        painter: _DashPainter(
          color: YakkuPalette.textSecondary.withValues(alpha: 0.3),
        ),
      ),
    );
  }
}

class _DashPainter extends CustomPainter {
  const _DashPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 4) {
      canvas.drawLine(Offset(x, 0.5), Offset(x + 2, 0.5), paint);
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => old.color != color;
}

/// A rounded box with a dashed outline.
class _DashedBox extends StatelessWidget {
  const _DashedBox({
    required this.color,
    required this.radius,
    required this.child,
  });

  final Color color;
  final double radius;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      foregroundPainter: _DashedBorderPainter(color: color, radius: radius),
      child: child,
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          Radius.circular(radius),
        ).deflate(0.6),
      );
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        canvas.drawPath(metric.extractPath(distance, distance + 5), paint);
        distance += 9;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter old) =>
      old.color != color || old.radius != radius;
}
