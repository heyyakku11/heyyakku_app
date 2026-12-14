import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:yakku/presentation/widgets/app_toast.dart';
import 'package:go_router/go_router.dart';
import 'package:yakku/core/router/app_routes.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/data/models/ask_back/ask_back_models.dart';
import 'package:yakku/data/models/checks/user_check_response.dart';
import 'package:yakku/data/models/poll/poll_reason.dart';
import 'package:yakku/data/models/poll/poll_response.dart';
import 'package:yakku/presentation/app_scope.dart';
import 'package:yakku/core/network/dio_error_mapper.dart';
import 'package:yakku/data/datasources/user_remote_data_source.dart';
import 'package:yakku/presentation/screens/option_results_detail_screen.dart';
import 'package:yakku/presentation/screens/share/open_card_share.dart';
import 'package:yakku/presentation/screens/share_result_screen.dart';
import 'package:yakku/presentation/widgets/app_alert.dart';
import 'package:yakku/presentation/widgets/card_actions_sheet.dart';
import 'package:yakku/presentation/widgets/card_top_bar.dart';
import 'package:yakku/presentation/widgets/edit_check_answer_sheet.dart';
import 'package:yakku/presentation/widgets/edit_poll_sheet.dart';
import 'package:yakku/presentation/screens/ask_back/block_report_sheets.dart';
import 'package:yakku/presentation/ui/components/app_plan_chip.dart';
import 'package:yakku/presentation/ui/stickers/app_sticker.dart';
import 'package:yakku/presentation/ui/text/app_text_styles.dart';
import 'package:yakku/presentation/widgets/results_closed_view.dart';
import 'package:yakku/presentation/widgets/results_locked_view.dart';
import 'package:yakku/presentation/widgets/skeleton.dart';
import 'package:yakku/core/theme/app_fonts.dart';

/// Results screen: a pick versus the crowd, then every option ranked by votes.
///
/// Three entry points share one design:
/// * the default constructor, shown right after the user answers a poll;
/// * [CardResultsScreen.byPollId], the owner's view of a poll they created;
/// * [CardResultsScreen.check], the owner's view of a check they made.
class CardResultsScreen extends StatefulWidget {
  const CardResultsScreen({
    super.key,
    required PollResponse this.poll,
    required String this.selectedOptionId,
  }) : pollId = null,
       check = null,
       celebrateReady = false;

  /// Loads the poll by id and shows its current results.
  ///
  /// [celebrateReady] is set only from the "Your result is ready" push
  /// (`cardResultsReady`): confetti + ready panel before opening tallies.
  const CardResultsScreen.byPollId({
    super.key,
    required String this.pollId,
    this.celebrateReady = false,
  }) : poll = null,
       selectedOptionId = null,
       check = null;

  const CardResultsScreen.check({
    super.key,
    required UserCheckResponse this.check,
    this.celebrateReady = false,
  }) : poll = null,
       pollId = null,
       selectedOptionId = null;

  final PollResponse? poll;
  final String? selectedOptionId;
  final String? pollId;
  final UserCheckResponse? check;

  /// Push-only entry from `cardResultsReady`.
  final bool celebrateReady;

  /// Only the post-answer flow adds the user's own vote and offers the
  /// audience sheet.
  bool get _justVoted => poll != null;

  @override
  State<CardResultsScreen> createState() => _CardResultsScreenState();
}

class _CardResultsScreenState extends State<CardResultsScreen> {
  static const _ink = YakkuPalette.textPrimary;
  static const _muted = YakkuPalette.textSecondary;

  /// Set when the poll was closed or deleted, so the caller can refresh.
  bool _changed = false;
  PollResponse? _loadedPoll;
  bool _loading = false;
  String? _error;

  /// The made check after a close or reshare, so expiry and `closedAt` follow the server.
  UserCheckResponse? _latestCheck;

  /// True while a close, reshare or delete request is in flight.
  bool _acting = false;

  /// Cleared when the user taps "View results" on the ready-push celebration.
  late bool _celebrateReady = widget.celebrateReady;

  UserCheckResponse? get _currentCheck => _latestCheck ?? widget.check;

  @override
  void initState() {
    super.initState();
    if (widget.pollId != null) {
      _loading = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _openPoll());
    }
    // GET /checks/mine is summary-only (empty options). Load full detail so
    // unlocked results have tallies instead of an empty screen. A check passed
    // in with its options may be old, so the owner's is refreshed too.
    final check = widget.check;
    if (check != null && (check.options.isEmpty || check.isOwner)) {
      _loading = check.options.isEmpty;
      WidgetsBinding.instance.addPostFrameCallback((_) => _openCheck());
    }
    if (_canSeeReasons) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _markCardNotificationsRead();
        _loadAccess();
      });
    }
  }

  /// The owner's plan on this card. Null until loaded, and when the call fails.
  AskBackAccess? _access;

  Future<void> _loadAccess() async {
    if (!mounted || !_canSeeReasons) return;
    final check = widget.check;
    final contentId = check?.id ?? widget.pollId;
    if (contentId == null) return;
    final scope = AppScope.of(context);
    if (_access == null) {
      final saved = await scope.resultsCache?.cardAccess(
        _contentType,
        contentId,
      );
      if (!mounted) return;
      if (saved != null) setState(() => _access = saved);
    }
    try {
      final access = await scope.askBack.getCardAccess(_contentType, contentId);
      if (!mounted) return;
      setState(() => _access = access);
    } catch (_) {
      // The results still render; the plan chip simply stays hidden.
    }
  }

  /// Reasons are anonymous but owner-only: the owner of a poll (opened by id)
  /// or of a made check. A voter who just answered cannot read them.
  bool get _canSeeReasons =>
      widget.pollId != null || (widget.check?.isOwner ?? false);

  /// `poll`, `check` or `funcard`, as the API names this card.
  String get _contentType => widget.check?.contentType ?? 'poll';

  /// The owner is looking at the results, so the "new answer" notifications for
  /// this card count as read: they leave the Activity badge and are not repeated
  /// in the 30-minute digest push. Best effort; a failure changes nothing here.
  Future<void> _markCardNotificationsRead() async {
    if (!mounted) return;
    final check = widget.check;
    final contentId = check?.id ?? widget.pollId;
    if (contentId == null) return;
    try {
      await AppScope.of(
        context,
      ).notifications.markContentRead(_contentType, contentId);
    } catch (_) {
      // They stay unread and are marked read the next time the card is opened.
    }
  }

  Future<PollCustomAnswerList> _loadCustomAnswers() {
    final scope = AppScope.of(context);
    final check = widget.check;
    if (check != null) return scope.checkApi.getCustomAnswers(check.id);
    return scope.userRemote.getPollCustomAnswers(widget.pollId!);
  }

  Future<PollReasonList> _loadReasons(String optionId) {
    final scope = AppScope.of(context);
    final check = widget.check;
    if (check != null) {
      return scope.checkApi.getOptionReasons(check.id, optionId);
    }
    return scope.userRemote.getPollOptionReasons(widget.pollId!, optionId);
  }

  Future<PollReasonList?> _savedReasons(String optionId) async {
    final cache = AppScope.of(context).resultsCache;
    final check = widget.check;
    if (check != null) return cache?.checkReasons(check.id, optionId);
    return cache?.pollReasons(widget.pollId!, optionId);
  }

  Future<PollCustomAnswerList?> _savedCustomAnswers() async {
    final cache = AppScope.of(context).resultsCache;
    final check = widget.check;
    if (check != null) return cache?.checkCustomAnswers(check.id);
    return cache?.pollCustomAnswers(widget.pollId!);
  }

  /// Reloads the tallies and the plan behind the screen, after coming back
  /// from an option, where the card may have been unlocked.
  Future<void> _refresh() async {
    if (!mounted) return;
    await Future.wait([
      _loadAccess(),
      widget.check != null ? _refreshCheck() : _refreshPoll(),
    ]);
  }

  /// Offers to report the reason, or to block whoever wrote it too. The reason
  /// stays visible, marked as reported, until an admin decides. Null when the
  /// owner backed out or it failed.
  Future<ReasonReportResult?> _reportReason(String reasonId) async {
    final scope = AppScope.of(context);
    final check = widget.check;
    ReasonReportResult? result;
    Future<void> send(String reason, {bool block = false}) async {
      result = check != null
          ? await scope.checkApi.reportReason(
              check.id,
              reasonId,
              reason: reason,
              block: block,
            )
          : await scope.userRemote.reportPollReason(
              widget.pollId!,
              reasonId,
              reason: reason,
              block: block,
            );
    }

    final action = await showBlockReportFlow(
      context,
      reportDescription: "Tell us what's wrong. Our team checks checks it.",
      blockDescription: 'Ends the chat and reports them. They aren\'t told',
      report: send,
      block: (reason) => send(reason, block: true),
    );
    switch (action) {
      case BlockReportAction.report:
        AppToast.show('Report sent. Thanks for telling us.');
      case BlockReportAction.block:
        AppToast.show('Blocked. Thanks for telling us.');
      case null:
        break;
    }
    return result;
  }

  /// Shows the saved poll at once and refreshes it behind the screen. The
  /// "results are ready" push waits for fresh data: the saved copy predates it.
  Future<void> _openPoll() async {
    if (!mounted) return;
    final saved = widget.celebrateReady
        ? null
        : await AppScope.of(context).resultsCache?.poll(widget.pollId!);
    if (!mounted) return;
    if (saved == null) return _loadPoll();
    setState(() {
      _loadedPoll = saved;
      _loading = false;
    });
    await _refreshPoll();
  }

  /// Like [_openPoll], for a made check or fun card.
  Future<void> _openCheck() async {
    if (!mounted) return;
    final check = widget.check!;
    // Opened with full detail: it is already on screen.
    if (check.options.isNotEmpty) return _refreshCheck();
    final saved = widget.celebrateReady
        ? null
        : await AppScope.of(context).resultsCache?.check(check.id);
    if (!mounted) return;
    if (saved == null) return _loadCheck();
    setState(() {
      _latestCheck = saved;
      _loading = false;
    });
    await _refreshCheck();
  }

  Future<void> _loadPoll() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final poll = await AppScope.of(
        context,
      ).pollApi.getPollById(widget.pollId!);
      if (!mounted) return;
      setState(() {
        _loadedPoll = poll;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = "Couldn't load the results.";
        _loading = false;
      });
    }
  }

  Future<void> _loadCheck() async {
    final id = widget.check?.id;
    if (id == null || !mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final check = await AppScope.of(context).checkApi.getMyCheckById(id);
      if (!mounted) return;
      setState(() {
        _latestCheck = check;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = "Couldn't load the results.";
        _loading = false;
      });
    }
  }

  /// Reloads the made check without the loading skeleton. A failure keeps what
  /// is on screen.
  Future<void> _refreshCheck() async {
    final id = widget.check?.id;
    if (id == null || !mounted) return;
    try {
      final check = await AppScope.of(context).checkApi.getMyCheckById(id);
      if (!mounted) return;
      setState(() => _latestCheck = check);
    } catch (_) {
      // The server still rejects an edit that is no longer allowed.
    }
  }

  Future<void> _editAnswer(UserCheckResponse check) async {
    final updated = await showEditCheckAnswerSheet(context, check);
    if (!mounted) return;
    if (updated != null) {
      setState(() => _latestCheck = updated);
    } else {
      // Closed without saving, possibly because the check was shared meanwhile.
      await _refreshCheck();
    }
  }

  Future<void> _editPoll(PollResponse poll) async {
    await showEditPollSheet(context, poll);
    await _refreshPoll();
  }

  /// Like [_refreshCheck], for a poll opened by id.
  Future<void> _refreshPoll() async {
    final id = widget.pollId;
    if (id == null || !mounted) return;
    try {
      final poll = await AppScope.of(context).pollApi.getPollById(id);
      if (!mounted) return;
      // The lists show the question, so they reload after an edit.
      if (poll.question != _loadedPoll?.question) _changed = true;
      setState(() => _loadedPoll = poll);
    } catch (_) {
      // The server still rejects an edit that is no longer allowed.
    }
  }

  void _onBack() {
    if (widget._justVoted || !Navigator.of(context).canPop()) {
      context.go(AppRoutes.main);
    } else {
      Navigator.of(context).pop(_changed);
    }
  }

  /// The owner's "..." menu: close a live card, reshare a closed one, or delete it.
  ///
  /// Reshare is what makes a closed card shareable again: the server moves the expiry forward and clears `closedAt`.
  Future<void> _openMenu() async {
    final check = _currentCheck;
    final poll = _loadedPoll;
    if (check == null && poll == null) return;

    final data = _data();
    final live = data?.isLive ?? false;
    final votes = data?.voters ?? 0;
    final left = data?.timeLeftLabel();
    final ended = data?.closedAgoLabel();
    final subtitle = live
        ? '$votes answer${votes == 1 ? '' : 's'}${left == null ? '' : ' · closes in $left'}'
        : '$votes answer${votes == 1 ? '' : 's'} · ${ended ?? 'closed'}';

    final action = await showCardActionsSheet(
      context,
      question: check != null
          ? (check.question.trim().isNotEmpty ? check.question : check.title)
          : poll!.question,
      subtitle: subtitle,
      isLive: live,
    );
    if (action == null || !mounted) return;

    switch (action) {
      case CardAction.closeNow:
        await _confirmAndRun(
          title: 'Close this card?',
          message: 'People will no longer be able to answer it.',
          confirmLabel: 'Close',
          failure: 'Could not close the card',
          run: (users) async {
            if (check != null) {
              final updated = await AppScope.of(
                context,
              ).checkApi.closeMyCheck(check.id);
              if (!mounted) return;
              setState(() => _latestCheck = updated);
            } else {
              final closed = await users.closePoll(poll!.id);
              if (!mounted) return;
              setState(() => _loadedPoll = closed);
            }
            _changed = true;
          },
        );
      case CardAction.reshare:
        await _reshare(check: check, poll: poll);
      case CardAction.delete:
        await _delete(check: check, poll: poll);
    }
  }

  /// Asks first, then deletes the card and leaves the screen.
  Future<void> _delete({
    required UserCheckResponse? check,
    required PollResponse? poll,
  }) {
    return _confirmAndRun(
      title: 'Delete this card?',
      message: 'This card will be removed.',
      confirmLabel: 'Delete',
      failure: 'Could not delete the card',
      run: (users) async {
        // Hidden on the device at once; the server delete is retried in the background.
        await AppScope.of(
          context,
        ).myCards.delete(id: check?.id ?? poll!.id, isCheck: check != null);
        if (!mounted) return;
        _changed = true;
        Navigator.of(context).pop(true);
      },
    );
  }

  /// Opens a closed card again. Sharing stays blocked until this succeeds and `closedAt` is cleared.
  Future<void> _reshare({
    required UserCheckResponse? check,
    required PollResponse? poll,
  }) async {
    if (_acting) return;
    _acting = true;
    try {
      if (check != null) {
        final updated = await AppScope.of(
          context,
        ).checkApi.reshareMyCheck(check.id);
        if (!mounted) return;
        setState(() => _latestCheck = updated);
      } else {
        final updated = await AppScope.of(
          context,
        ).userRemote.resharePoll(poll!.id);
        if (!mounted) return;
        setState(() => _loadedPoll = updated);
      }
      _changed = true;
      if (!mounted) return;
      AppToast.show(
        _data()?.expiresAt == null
            ? 'Card is open again'
            : 'Card re-activated for 24 hours',
      );
    } catch (error) {
      if (!mounted) return;
      AppToast.show(
        DioErrorMapper.map(error, fallback: 'You cannot reshare card').message,
      );
    } finally {
      _acting = false;
    }
  }

  Future<void> _confirmAndRun({
    required String title,
    required String message,
    required String confirmLabel,
    required String failure,
    required Future<void> Function(UserRemoteDataSource users) run,
  }) async {
    final confirmed = await showAppConfirmDialog(
      context,
      title: title,
      message: message,
      confirmLabel: confirmLabel,
      cancelLabel: 'Cancel',
    );
    if (confirmed != true || !mounted || _acting) return;
    _acting = true;
    try {
      await run(AppScope.of(context).userRemote);
    } catch (error) {
      if (!mounted) return;
      AppToast.show(DioErrorMapper.map(error, fallback: failure).message);
    } finally {
      _acting = false;
    }
  }

  /// Normalises whichever source this screen was opened with.
  _ResultsData? _data() {
    final check = _currentCheck;
    if (check != null) return _fromCheck(check);
    final poll = widget.poll ?? _loadedPoll;
    if (poll == null) return null;
    return _fromPoll(poll, selectedId: widget.selectedOptionId);
  }

  _ResultsData _fromPoll(PollResponse poll, {String? selectedId}) {
    final options = [...poll.options]
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    // A just-cast vote isn't in the fetched poll yet, so add it here.
    final bonus = selectedId == null ? 0 : 1;
    final total = poll.totalVoteCount + bonus;
    return _ResultsData(
      question: poll.question,
      tallies: _rank([
        for (final option in options)
          _Tally(
            id: option.id,
            label: option.text ?? '',
            votes: option.voteCount + (option.id == selectedId ? 1 : 0),
            whyCount: option.whyCount,
            total: total,
            mine: option.id == (selectedId ?? poll.yourOptionId),
          ),
      ]),
      customPick: poll.yourOptionId == null ? poll.yourOptionText : null,
      voters: total,
      customCount: poll.customAnswerCount,
      expiresAt: poll.expiresAt,
      closedAt: poll.closedAt,
      closed: _pollClosed(poll),
      tag: _cardTypeTag(themeHeading: poll.checkTheme?.heading),
      showStatus: true,
    );
  }

  /// Pill label above the question: Mirror Check, Vibe Check, Emotional, etc.
  static String? _cardTypeTag({String? checkTitle, String? themeHeading}) {
    for (final raw in [checkTitle, themeHeading]) {
      final value = raw?.trim() ?? '';
      if (value.isNotEmpty) return value;
    }
    return null;
  }

  /// Closed by the owner (`closedAt` or a closed status) or because [PollResponse.expiresAt] has passed.
  /// A future expiry does not keep a closed card looking live.
  bool _pollClosed(PollResponse poll) {
    if (poll.closedAt != null) return true;
    switch (poll.status.toLowerCase()) {
      case 'closed':
      case 'expired':
      case '2':
      case '3':
        return true;
    }
    final end = poll.expiresAt;
    return end != null && !end.isAfter(DateTime.now().toUtc());
  }

  _ResultsData _fromCheck(UserCheckResponse check) {
    final total = check.totalVotes ?? 0;
    return _ResultsData(
      question: check.question.trim().isNotEmpty ? check.question : check.title,
      tallies: _rank([
        for (final option in check.options)
          _Tally(
            id: option.id,
            label: option.text,
            votes: option.votes ?? 0,
            whyCount: option.whyCount ?? 0,
            total: total,
            mine: option.id == check.myVoteOptionId,
          ),
      ]),
      customPick: check.myVoteOptionId == null ? check.myCustomAnswer : null,
      voters: total,
      customCount: check.customAnswerVotes ?? 0,
      expiresAt: check.expiresAt,
      closedAt: check.closedAt,
      closed:
          check.isClosed ||
          check.closedAt != null ||
          (check.expiresAt != null &&
              !check.expiresAt!.isAfter(DateTime.now().toUtc())),
      tag: _cardTypeTag(checkTitle: check.title),
      showStatus: true,
    );
  }

  /// Most votes first; ties keep the original order (the sort is stable).
  List<_Tally> _rank(List<_Tally> tallies) =>
      [...tallies]..sort((a, b) => b.votes.compareTo(a.votes));

  @override
  Widget build(BuildContext context) {
    final data = _data();

    return PopScope(
      // Owner view hands back whether the poll changed; route every back
      // gesture through _onBack so that result is always returned.
      canPop: widget.pollId == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onBack();
      },
      child: Scaffold(
        backgroundColor: YakkuPalette.cream,
        body: SafeArea(
          child: Column(
            children: [
              CardTopBar(
                onBack: _onBack,
                // The closed-without-results view has its own buttons.
                onMenu:
                    !_closedWithoutResults &&
                        (_loadedPoll != null ||
                            (widget.check?.isOwner ?? false))
                    ? _openMenu
                    : null,
                // Under the vote limit a made check is titled by its type (for example Trust Check).
                title: _lockedCheckTitle ?? 'Results',
              ),
              Expanded(child: _body(data)),
            ],
          ),
        ),
      ),
    );
  }

  /// The check's type name while its results are still locked; null otherwise.
  String? get _lockedCheckTitle {
    final check = widget.check;
    if (check == null || check.resultsUnlocked) return null;
    return check.title.trim().isEmpty ? null : check.title;
  }

  /// The card ended under its vote limit, so there will be no results.
  bool get _closedWithoutResults {
    if (_loading) return false;
    final unlocked =
        _currentCheck?.resultsUnlocked ??
        (widget.poll ?? _loadedPoll)?.resultsUnlocked;
    return unlocked == false && _data()?.isLive == false;
  }

  Widget _closedBody() {
    final check = _currentCheck;
    final poll = widget.poll ?? _loadedPoll;
    final owner = _canSeeReasons;
    return ResultsClosedView(
      question: _data()!.question,
      answered: check?.voteProgress ?? poll!.voteProgress,
      minVotes: check?.minVotes ?? poll!.minVotes,
      onAskAgain: owner ? () => _reshare(check: check, poll: poll) : null,
      onDelete: owner ? () => _delete(check: check, poll: poll) : null,
    );
  }

  /// Under the vote limit the server sends no results, only progress.
  /// Ready-push celebration also lands here even when results are unlocked.
  Widget? _lockedBody() {
    final check = _currentCheck;
    if (check != null) {
      final celebrating = _celebrateReady && check.resultsUnlocked;
      if (check.resultsUnlocked && !celebrating) return null;
      final live = _data()?.isLive ?? false;
      return ResultsLockedView(
        question: check.question.trim().isNotEmpty
            ? check.question
            : check.title,
        options: check.options.map((o) => o.text).toList(growable: false),
        progress: check.voteProgress,
        minVotes: check.minVotes,
        tag: check.title,
        backgroundColor: check.backgroundColor,
        closesAt: live ? check.expiresAt : null,
        closedAt: live ? null : _closedStamp(check.closedAt, check.expiresAt),
        closed: !live,
        resultsReady: celebrating,
        showConfetti: celebrating,
        totalVotes: check.totalVotes ?? 0,
        onViewResults: celebrating
            ? () => setState(() => _celebrateReady = false)
            : null,
        onShareAgain: celebrating || !live
            ? null
            : () async {
                await _openCardShare(checkShareRoute(check));
                // Sharing locks the answer, so the edit button must go.
                await _refreshCheck();
              },
        onEdit: !celebrating && live && check.canEditAnswer
            ? () => _editAnswer(check)
            : null,
      );
    }

    final poll = widget.poll ?? _loadedPoll;
    if (poll == null) return null;
    final celebrating = _celebrateReady && poll.resultsUnlocked;
    if (poll.resultsUnlocked && !celebrating) return null;
    final live = _data()?.isLive ?? false;
    final theme = poll.checkTheme;
    final heading = theme?.heading.trim() ?? '';
    return ResultsLockedView(
      question: poll.question,
      options: poll.options.map((o) => o.text ?? '').toList(growable: false),
      progress: poll.voteProgress,
      minVotes: poll.minVotes,
      tag: heading.isNotEmpty ? heading : 'Your question',
      cardColor: theme?.backgroundColor,
      tagColor: theme?.headingColor,
      questionColor: theme?.questionColor,
      accentColor: theme?.accentColor,
      closesAt: live ? poll.expiresAt : null,
      closedAt: live ? null : _closedStamp(poll.closedAt, poll.expiresAt),
      closed: !live,
      resultsReady: celebrating,
      showConfetti: celebrating,
      totalVotes: poll.totalVoteCount,
      onViewResults: celebrating
          ? () => setState(() => _celebrateReady = false)
          : null,
      onShareAgain: celebrating || !live
          ? null
          : () async {
              await _openCardShare(pollShareRoute(poll));
              // Sharing locks the card, so the edit button must go.
              await _refreshPoll();
            },
      // Only the owner's own view (opened by id) of a poll not shared yet.
      onEdit:
          !celebrating &&
              live &&
              widget.pollId != null &&
              poll.status.toLowerCase() == 'draft'
          ? () => _editPoll(poll)
          : null,
      editLabel: 'Edit card',
    );
  }

  /// When the card stopped taking answers: the owner's close time, or the expiry if that is what ended it.
  DateTime? _closedStamp(DateTime? closedAt, DateTime? expiresAt) {
    if (closedAt != null) return closedAt;
    final end = expiresAt;
    if (end != null && !end.isAfter(DateTime.now().toUtc())) return end;
    return null;
  }

  Future<void> _openSharePoster(
    _ResultsData data,
    List<_Tally> tallies,
    _Tally? mine,
  ) {
    final leader = tallies.first;
    final pick = mine ?? leader;
    final verdict = mine == null
        ? null
        : mine.id == leader.id
        ? 'Bang on.'
        : 'Plot twist.';
    final check = _currentCheck;
    final poll = widget.poll ?? _loadedPoll;
    final shareCode = check?.shareCode ?? poll?.shareCode ?? '';
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ShareResultScreen(
          shareCode: shareCode,
          question: data.question,
          myLabel: pick.label,
          crowdLabel: leader.label,
          crowdPercent: leader.percent,
          verdict: verdict,
          pickLabel: mine != null && mine.id != _Tally.customId
              ? mine.label
              : null,
          tag: data.tag ?? 'Poll',
          options: [for (final t in tallies) t.label],
          minVotes: check?.minVotes ?? poll?.minVotes ?? 3,
        ),
      ),
    );
  }

  Route<void> _shareRoute() {
    final check = _currentCheck;
    if (check != null) return checkShareRoute(check);
    return pollShareRoute((widget.poll ?? _loadedPoll)!);
  }

  /// The card share screen. A closed card is not shareable until Re-Active
  /// clears `closedAt`.
  Future<void> _openCardShare(Route<void> route) {
    if (_data()?.isLive != true) {
      AppToast.show('You cannot reshare card');
      return Future.value();
    }
    return Navigator.of(context).push(route);
  }

  Widget _body(_ResultsData? data) {
    if (_loading) return const _CardResultsSkeleton();
    if (_closedWithoutResults) return _closedBody();
    final locked = _lockedBody();
    if (locked != null) return locked;
    if (data == null || data.tallies.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _error ?? 'No results yet.',
              style: const TextStyle(color: _muted, fontSize: 14),
            ),
            if (_error != null && widget.pollId != null)
              TextButton(onPressed: _loadPoll, child: const Text('Try again')),
            if (_error != null && widget.check != null)
              TextButton(onPressed: _loadCheck, child: const Text('Try again')),
          ],
        ),
      );
    }

    // The crowd's answers: every option, plus the written-in answers as one
    // "Something else" entry, so it can be the majority too.
    final custom = data.customCount > 0
        ? _Tally(
            id: _Tally.customId,
            label: 'Something else',
            votes: data.customCount,
            whyCount: 0,
            total: data.voters,
            mine: false,
          )
        : null;
    final tallies = data.tallies;
    final standings = [...tallies, ?custom]
      ..sort((a, b) => b.votes.compareTo(a.votes));
    // The viewer's (or asker's) own pick: a listed option, else their written-in answer.
    final customPick = data.customPick?.trim();
    final mine =
        tallies.where((t) => t.mine).firstOrNull ??
        (customPick == null || customPick.isEmpty
            ? null
            : _Tally(
                id: _Tally.customId,
                label: customPick,
                // Written-in answers share one percentage: the "Something else" group.
                votes: data.customCount,
                whyCount: 0,
                total: data.voters,
                mine: true,
              ));
    final access = _access;
    final status = access == null ? null : planStatusChip(access);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (data.tag != null) ...[
            DecoratedBox(
              decoration: BoxDecoration(
                color: YakkuPalette.pinkWash,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                child: Text(
                  data.tag!.toUpperCase(),
                  style: const TextStyle(
                    color: YakkuPalette.Raspberry,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
          Text(
            data.question,
            style: AppTextStyles.brand(
              fontSize: 30,
            ).copyWith(fontWeight: FontWeight.w700),
          ),
          if (status != null) ...[
            const SizedBox(height: 14),
            AppPlanStatusChip(kind: status.kind, label: status.label),
          ],
          const SizedBox(height: 18),
          _VersusCard(
            mine: mine,
            leader: standings.first,
            runnerUp: standings.length > 1 ? standings[1] : null,
            voters: data.voters,
            live: data.isLive,
            expiresAt: data.expiresAt,
            closedLabel: data.closedAgoLabel(),
            canShareMore: _canSeeReasons && data.isLive,
            onShareMore: () => _openCardShare(_shareRoute()),
            onShareResult: () => _openSharePoster(data, standings, mine),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                data.isLive ? 'How they\'re answering' : 'How they answered',
                style: const TextStyle(
                  color: _ink,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Tap an answer',
                    style: TextStyle(
                      color: _muted,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < tallies.length; i++) ...[
            _ResultRow(
              tally: tallies[i],
              top: i == 0 && tallies[i].votes > 0,
              loadReasons: _canSeeReasons ? _loadReasons : null,
              savedReasons: _savedReasons,
              onClosed: _refresh,
              onReport: _reportReason,
              contentType: _contentType,
              contentId: widget.check?.id ?? widget.pollId,
            ),
            const SizedBox(height: 10),
          ],
          _OwnOptionsRow(
            count: data.customCount,
            total: data.voters,
            loadAnswers: _canSeeReasons ? _loadCustomAnswers : null,
            savedAnswers: _savedCustomAnswers,
            onClosed: _refresh,
            onReport: _reportReason,
            contentType: _contentType,
            contentId: widget.check?.id ?? widget.pollId,
          ),
          if (!data.isLive) ...[
            const SizedBox(height: 8),
            const Text(
              'Closed after 24h. No new answers. One reason per answer stays free.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _muted,
                fontSize: 13,
                height: 1.4,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// What the screen renders, independent of where the data came from.
class _ResultsData {
  const _ResultsData({
    required this.question,
    required this.tallies,
    required this.voters,
    required this.customCount,
    required this.showStatus,
    this.expiresAt,
    this.closedAt,
    this.customPick,
    this.tag,
    this.closed = false,
  });

  final String question;
  final List<_Tally> tallies;

  /// The viewer's own custom answer, when they wrote one instead of picking an option.
  final String? customPick;
  final int voters;
  final int customCount;
  final bool showStatus;
  final DateTime? expiresAt;

  /// When the owner closed the card. Null while it is open, and null when it only expired.
  final DateTime? closedAt;

  /// The check's type name (Mirror Check...), shown above the question.
  final String? tag;

  /// The owner closed it (or it expired), whatever its end time says.
  final bool closed;

  bool get isLive {
    if (closed || closedAt != null) return false;
    final at = expiresAt;
    return at == null || at.isAfter(DateTime.now().toUtc());
  }

  /// "closed 3h ago" or "closed just now". Null while the card is still live.
  /// Uses [closedAt], never a still-future expiry.
  String? closedAgoLabel() {
    if (isLive) return null;
    final at = closedAt;
    final end = expiresAt;
    final when =
        at ??
        (end != null && !end.isAfter(DateTime.now().toUtc()) ? end : null);
    if (when == null) return 'closed';
    final age = DateTime.now().difference(when);
    if (age.isNegative || age.inMinutes < 1) return 'closed just now';
    if (age.inHours < 1) return 'closed ${age.inMinutes}m ago';
    if (age.inHours < 24) return 'closed ${age.inHours}h ago';
    final hours = age.inHours % 24;
    return hours == 0
        ? 'closed ${age.inDays}d ago'
        : 'closed ${age.inDays}d ${hours}h ago';
  }

  /// Time until the card closes; null when it is closed or has no end time.
  Duration? get timeLeft {
    final at = expiresAt;
    if (!isLive || at == null) return null;
    return at.difference(DateTime.now().toUtc());
  }

  /// "2d 5h", "3h 40m", "12m" or "45s"; null when not live.
  String? timeLeftLabel() {
    final left = timeLeft;
    if (left == null) return null;
    return formatTimeLeft(left);
  }

  /// "Live · 2d 5h left", "Live · 3h left", "Live · 12m left", or "Closed".
  String statusLabel() {
    if (!isLive) return 'Closed';
    final at = expiresAt;
    if (at == null) return 'Live';
    final left = at.difference(DateTime.now().toUtc());
    if (left.inMinutes < 1) return 'Live · ending now';
    if (left.inHours < 1) return 'Live · ${left.inMinutes}m left';
    if (left.inHours < 24) return 'Live · ${left.inHours}h left';
    final hours = left.inHours % 24;
    return hours == 0
        ? 'Live · ${left.inDays}d left'
        : 'Live · ${left.inDays}d ${hours}h left';
  }
}

/// Time remaining down to the last second: "2d 5h", "3h 40m", "12m", "45s".
/// Minutes are kept below a day (never rounded down to whole hours), and the
/// final minute counts in seconds.
String formatTimeLeft(Duration left) {
  final seconds = left.inSeconds;
  if (seconds <= 0) return '0s';
  if (seconds < 60) return '${seconds}s';
  final days = left.inDays;
  final hours = left.inHours % 24;
  final minutes = left.inMinutes % 60;
  if (days > 0) return hours == 0 ? '${days}d' : '${days}d ${hours}h';
  if (left.inHours > 0) {
    return minutes == 0 ? '${left.inHours}h' : '${left.inHours}h ${minutes}m';
  }
  return '${left.inMinutes}m';
}

class _Tally {
  const _Tally({
    required this.id,
    required this.label,
    required this.votes,
    required this.whyCount,
    required this.total,
    required this.mine,
  });

  /// Id of the "something else" tally: all the written-in answers together.
  static const customId = '__custom__';

  final String id;
  final String label;
  final int votes;
  final int whyCount;
  final int total;
  final bool mine;

  double get fraction => total == 0 ? 0 : votes / total;
  int get percent => (fraction * 100).round();
}

abstract final class _CardResultsColors {
  static const ink = YakkuPalette.textPrimary;
}

/// Dark card: the viewer's pick vs. their circle. While live the right panel is
/// the clock; once voting is over it shows the circle's answer, and a sticker
/// on the card's edge says "Plot twist." or "Bang on.".
class _VersusCard extends StatelessWidget {
  const _VersusCard({
    required this.mine,
    required this.leader,
    required this.runnerUp,
    required this.voters,
    required this.live,
    required this.expiresAt,
    required this.closedLabel,
    required this.canShareMore,
    required this.onShareMore,
    required this.onShareResult,
  });

  /// The viewer's own pick, when known. Without it the card compares the top
  /// two answers instead.
  final _Tally? mine;
  final _Tally leader;
  final _Tally? runnerUp;
  final int voters;
  final bool live;

  /// When the live card closes; the clock panel counts down to it on its own.
  final DateTime? expiresAt;

  /// "closed 3h ago" once the card has ended. The clock's countdown is only for a live card.
  final String? closedLabel;

  /// Only the owner can ask for more votes.
  final bool canShareMore;
  final VoidCallback onShareMore;
  final VoidCallback onShareResult;

  static const _yellow = YakkuPalette.Gold;
  static const _yellowEdge = YakkuPalette.Gold;
  static const _night = Color(0xFF1F191C);

  @override
  Widget build(BuildContext context) {
    final pick = mine;
    final left = pick ?? leader;
    final right = pick != null ? leader : runnerUp;
    final bangOn = pick != null && pick.id == leader.id;
    final showSticker = !live && pick != null;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          margin: EdgeInsets.only(top: showSticker ? 24 : 0),
          decoration: BoxDecoration(
            color: _night,
            borderRadius: BorderRadius.circular(28),
          ),
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _SidePanel(
                            color: YakkuPalette.cardPink,
                            tag: pick != null ? 'You' : 'Top answer',
                            label: left.label,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: live
                              ? _ClockPanel(expiresAt: expiresAt)
                              : _SidePanel(
                                  color: YakkuPalette.white,
                                  tag: pick != null
                                      ? 'Your circle'
                                      : 'Runner-up',
                                  percent: right == null
                                      ? null
                                      : '${right.percent}%',
                                  label: right?.label ?? '-',
                                  light: true,
                                ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 38,
                    height: 38,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _night,
                      shape: BoxShape.circle,
                      border: Border.all(color: YakkuPalette.white, width: 2),
                    ),
                    child: const Text(
                      'vs',
                      style: TextStyle(
                        color: YakkuPalette.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.fromLTRB(6, 0, 2, 2),
                child: live ? _liveFooter() : _endedFooter(),
              ),
            ],
          ),
        ),
        if (showSticker)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Center(
              child: bangOn
                  ? const AppVerdictSticker.bangOn()
                  : const AppVerdictSticker.plotTwist(),
            ),
          ),
      ],
    );
  }

  Widget _liveFooter() {
    final shareMore = canShareMore;
    return Row(
      children: [
        Expanded(
          child: shareMore
              ? const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Not satisfied?',
                      style: TextStyle(
                        color: YakkuPalette.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'Get more answers',
                      style: TextStyle(
                        color: YakkuPalette.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                )
              : Text(
                  voters == 1
                      ? '1 friend answered'
                      : '$voters friends answered',
                  style: const TextStyle(
                    color: YakkuPalette.white70,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
        ),
        const SizedBox(width: 8),
        _ShareButton(
          label: shareMore ? 'Share more' : 'Share this',
          onTap: shareMore ? onShareMore : onShareResult,
          shake: shareMore,
        ),
      ],
    );
  }

  Widget _endedFooter() {
    final ended = closedLabel ?? 'ended';
    return Row(
      children: [
        Expanded(
          child: Text(
            voters == 1
                ? '1 friend answered· $ended'
                : '$voters friends answered · $ended',
            style: const TextStyle(
              color: YakkuPalette.white70,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(width: 8),
        _ShareButton(label: 'Share result', onTap: onShareResult),
      ],
    );
  }
}

/// Yellow pill with a darker lower edge, like a pressable key.
///
/// When [shake] is true (the live "Share more" CTA), the pill keeps a soft
/// attention shake so it reads as the next action on the versus card.
class _ShareButton extends StatefulWidget {
  const _ShareButton({
    required this.label,
    required this.onTap,
    this.shake = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool shake;

  @override
  State<_ShareButton> createState() => _ShareButtonState();
}

class _ShareButtonState extends State<_ShareButton>
    with SingleTickerProviderStateMixin {
  static const _restTilt = -0.05;

  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    // One shake burst, then idle until the 2s cycle repeats.
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    if (widget.shake) _controller.repeat();
  }

  @override
  void didUpdateWidget(covariant _ShareButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.shake == oldWidget.shake) return;
    if (widget.shake) {
      _controller.repeat();
    } else {
      _controller
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pill = GestureDetector(
      onTap: widget.onTap,
      child: Container(
        padding: const EdgeInsets.only(bottom: 4),
        decoration: BoxDecoration(
          color: _VersusCard._yellowEdge,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
          decoration: BoxDecoration(
            color: _VersusCard._yellow,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: _VersusCard._night, width: 1.5),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.ios_share_rounded,
                size: 16,
                color: _VersusCard._night,
              ),
              const SizedBox(width: 8),
              Text(
                widget.label,
                style: const TextStyle(
                  color: _VersusCard._night,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (!widget.shake) {
      return Transform.rotate(angle: _restTilt, child: pill);
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        // Shake in the first ~0.55s of each 2s cycle, then rest until the next.
        const burst = 0.55 / 2.0;
        final t = _controller.value;
        final active = t < burst;
        final local = active ? (t / burst) : 0.0;
        final decay = active ? (1 - Curves.easeOut.transform(local)) : 0.0;
        final wave = math.sin(local * math.pi * 6) * decay;
        return Transform.rotate(angle: _restTilt + wave * 0.12, child: child);
      },
      child: pill,
    );
  }
}

/// White right-hand panel while the card is live: LIVE chip, time left, bar.
///
/// It counts down by itself (every 15 seconds, every second in the last
/// minute), so the time shown is always current.
class _ClockPanel extends StatefulWidget {
  const _ClockPanel({required this.expiresAt});

  final DateTime? expiresAt;

  @override
  State<_ClockPanel> createState() => _ClockPanelState();
}

class _ClockPanelState extends State<_ClockPanel> {
  /// The bar is full when a day or more is left.
  static const _window = Duration(hours: 24);

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _schedule();
  }

  @override
  void didUpdateWidget(_ClockPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.expiresAt != widget.expiresAt) _schedule();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Duration? get _left {
    final at = widget.expiresAt;
    if (at == null) return null;
    return at.difference(DateTime.now().toUtc());
  }

  void _schedule() {
    _timer?.cancel();
    final left = _left;
    if (left == null || left.isNegative) return;
    final next = left.inSeconds < 60
        ? const Duration(seconds: 1)
        : const Duration(seconds: 15);
    _timer = Timer(next, () {
      if (!mounted) return;
      setState(() {});
      _schedule();
    });
  }

  @override
  Widget build(BuildContext context) {
    final left = _left;
    final label = left == null ? 'No end time' : formatTimeLeft(left);
    final fraction = left == null
        ? 1.0
        : (left.inSeconds / _window.inSeconds).clamp(0.0, 1.0);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: YakkuPalette.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Your circle',
              style: TextStyle(
                color: YakkuPalette.textSecondary,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            const _LiveChip(),
            const SizedBox(height: 2),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const _ShakingClockIcon(),
                const SizedBox(width: 6),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      style: const TextStyle(
                        color: YakkuPalette.Raspberry,
                        fontSize: 34,
                        height: 1,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -1,
                      ),
                    ),
                  ),
                ),
                if (left != null) ...const [
                  SizedBox(width: 6),
                  Text(
                    'left',
                    style: TextStyle(
                      color: _CardResultsColors.ink,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: fraction,
                minHeight: 7,
                backgroundColor: YakkuPalette.pinkWash,
                valueColor: const AlwaysStoppedAnimation(
                  YakkuPalette.Raspberry,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The clock panel's timer icon: shakes in place, rests for 2 seconds, and
/// repeats.
class _ShakingClockIcon extends StatefulWidget {
  const _ShakingClockIcon();

  @override
  State<_ShakingClockIcon> createState() => _ShakingClockIconState();
}

class _ShakingClockIconState extends State<_ShakingClockIcon>
    with SingleTickerProviderStateMixin {
  static const _burst = Duration(milliseconds: 500);
  static const _gap = Duration(seconds: 2);
  static const _tilt = 0.3;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _burst + _gap,
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final burstShare = _burst.inMilliseconds / (_burst + _gap).inMilliseconds;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value / burstShare;
        // Three quick swings either way that die down to rest.
        final wave = t < 1 ? math.sin(t * math.pi * 6) * (1 - t) : 0.0;
        return Transform.rotate(angle: wave * _tilt, child: child);
      },
      child: const Icon(
        Icons.timer_outlined,
        size: 22,
        color: YakkuPalette.Raspberry,
      ),
    );
  }
}

class _LiveChip extends StatelessWidget {
  const _LiveChip();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFFE3F6EA),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.circle, size: 8, color: Color(0xFF2FB463)),
            SizedBox(width: 6),
            Text(
              'LIVE',
              style: TextStyle(
                color: Color(0xFF1E6B3E),
                fontSize: 12,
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

/// One answer panel: a small tag (and optional percentage) on top, the answer
/// big at the bottom.
class _SidePanel extends StatelessWidget {
  const _SidePanel({
    required this.color,
    required this.tag,
    required this.label,
    this.percent,
    this.light = false,
  });

  final Color color;
  final String tag;
  final String label;
  final String? percent;

  /// A white panel: grey tag and a raspberry percentage.
  final bool light;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    tag,
                    style: TextStyle(
                      color: light
                          ? YakkuPalette.textSecondary
                          : _CardResultsColors.ink,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      fontFamily: AppFonts.bricolage,
                    ),
                  ),
                ),
                if (percent != null)
                  Text(
                    percent!,
                    style: const TextStyle(
                      color: YakkuPalette.Raspberry,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 26),
            Text(
              label,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: _CardResultsColors.ink,
                fontSize: 21,
                height: 1.1,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.5,
                fontFamily: AppFonts.bricolage,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One "How they voted" row: a tinted bar filled to the vote share, the label
/// (with an optional "You" chip), the percentage and a count pill.
class _ResultBarRow extends StatelessWidget {
  const _ResultBarRow({
    required this.label,
    required this.fraction,
    required this.percent,
    required this.count,
    required this.fill,
    required this.pillColor,
    required this.pillInk,
    required this.pillIcon,
    this.mine = false,
    this.top = false,
    this.onTap,
  });

  final String label;
  final double fraction;
  final int percent;
  final int count;
  final bool mine;
  final Color fill;
  final Color pillColor;
  final Color pillInk;

  /// Count-pill leading icon (Material [Icon] or Font Awesome [FaIcon]).
  final Widget pillIcon;
  final bool top;

  /// Makes the whole row tappable (opens the option's reasons screen).
  /// Null leaves the row inert.
  final VoidCallback? onTap;

  static const _radius = 18.0;

  @override
  Widget build(BuildContext context) {
    // Keep border outside the clip so the stroke stays fully visible on every
    // corner; clipping the same box as the border was eating the outline.
    final borderWidth = top ? 2.0 : 1.2;
    final borderColor = top ? YakkuPalette.Raspberry : YakkuPalette.roseBorder;
    final innerRadius = (_radius - borderWidth).clamp(0.0, _radius);

    final content = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Text.rich(
                TextSpan(
                  text: label,
                  children: [
                    if (mine) ...[
                      const TextSpan(text: '  '),
                      WidgetSpan(
                        alignment: PlaceholderAlignment.middle,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: YakkuPalette.primaryBright,
                            ),
                          ),
                          child: const Text(
                            'You',
                            style: TextStyle(
                              color: YakkuPalette.primaryBright,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: _CardResultsColors.ink,
                  fontSize: 15,
                  height: 1.2,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              '$percent%',
              style: const TextStyle(
                color: _CardResultsColors.ink,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(width: 10),
            _CountPill(
              count: count,
              icon: pillIcon,
              background: pillColor,
              ink: pillInk,
            ),
          ],
        ),
      ),
    );

    final row = DecoratedBox(
      decoration: BoxDecoration(
        color: YakkuPalette.white,
        borderRadius: BorderRadius.circular(_radius),
        border: Border.all(color: borderColor, width: borderWidth),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(innerRadius),
        child: Stack(
          children: [
            Positioned.fill(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth * fraction.clamp(0.0, 1.0);
                  return Align(
                    alignment: Alignment.centerLeft,
                    child: SizedBox(
                      width: width,
                      height: constraints.maxHeight,
                      child: ColoredBox(color: fill),
                    ),
                  );
                },
              ),
            ),
            content,
          ],
        ),
      ),
    );
    if (onTap == null) return row;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: row,
    );
  }
}

class _CountPill extends StatelessWidget {
  const _CountPill({
    required this.count,
    required this.icon,
    required this.background,
    required this.ink,
  });

  final int count;
  final Widget icon;
  final Color background;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 56),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          icon,
          const SizedBox(width: 6),
          Text(
            '$count',
            style: TextStyle(
              color: ink,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

/// Standard option row (pink bar, vote-count pill). For the owner, tapping the
/// row opens a screen with every reason voters gave for this option.
class _ResultRow extends StatefulWidget {
  const _ResultRow({
    required this.tally,
    this.top = false,
    this.loadReasons,
    required this.savedReasons,
    required this.onClosed,
    required this.onReport,
    this.contentType,
    this.contentId,
  });

  final _Tally tally;

  /// The leading answer gets a raspberry border and a bolder bar.
  final bool top;

  /// Null when the viewer cannot read reasons (not the owner).
  final Future<PollReasonList> Function(String optionId)? loadReasons;
  final Future<PollReasonList?> Function(String optionId) savedReasons;

  /// The option screen was closed.
  final VoidCallback onClosed;
  final Future<ReasonReportResult?> Function(String reasonId) onReport;
  final String? contentType;
  final String? contentId;

  @override
  State<_ResultRow> createState() => _ResultRowState();
}

class _ResultRowState extends State<_ResultRow> {
  /// A report only flags a reason until an admin decides, so the count the
  /// screen loaded with stays right while this screen is open.
  int get _count => widget.tally.whyCount;

  /// Only the owner can read reasons, and only when there are some.
  bool get _canOpen => widget.loadReasons != null && _count > 0;

  Future<void> _open() async {
    final tally = widget.tally;
    final onClosed = widget.onClosed;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => OptionReasonsScreen(
          label: tally.label,
          percent: tally.percent,
          fraction: tally.fraction,
          votes: tally.votes,
          count: _count,
          loadReasons: () => widget.loadReasons!(tally.id),
          savedReasons: () => widget.savedReasons(tally.id),
          onReport: widget.onReport,
          contentType: widget.contentType,
          contentId: widget.contentId,
        ),
      ),
    );
    onClosed();
  }

  @override
  Widget build(BuildContext context) {
    final tally = widget.tally;
    return _ResultBarRow(
      label: tally.label,
      fraction: tally.fraction,
      percent: tally.percent,
      count: _count,
      mine: tally.mine,
      // Top opinion needs a stronger wash so the fill reads clearly behind
      // the label; blush alone looked almost empty on cream.
      fill: widget.top
          ? YakkuPalette.Raspberry.withValues(alpha: 0.22)
          : YakkuPalette.blushFill,
      pillColor: YakkuPalette.pillPink,
      pillInk: YakkuPalette.primary,
      // Circular outline bubble (tail bottom-left), same as elsewhere in the app.
      pillIcon: const FaIcon(
        FontAwesomeIcons.comment,
        size: 14,
        color: YakkuPalette.primary,
      ),
      top: widget.top,
      onTap: _canOpen ? _open : null,
    );
  }
}

/// Friends' write-in answers, shown with the lavender bar and pencil pill. For
/// the owner, tapping the row opens a screen with each answer and its reason.
class _OwnOptionsRow extends StatelessWidget {
  const _OwnOptionsRow({
    required this.count,
    required this.total,
    this.loadAnswers,
    required this.savedAnswers,
    required this.onClosed,
    required this.onReport,
    this.contentType,
    this.contentId,
  });

  final int count;
  final int total;

  /// Null when the viewer cannot read the answers (not the owner).
  final Future<PollCustomAnswerList> Function()? loadAnswers;
  final Future<PollCustomAnswerList?> Function() savedAnswers;

  /// The answers screen was closed.
  final VoidCallback onClosed;
  final Future<ReasonReportResult?> Function(String reasonId) onReport;
  final String? contentType;
  final String? contentId;

  bool get _canOpen => loadAnswers != null && count > 0;

  double get _fraction => total <= 0 ? 0.0 : (count / total).clamp(0.0, 1.0);

  Future<void> _open(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CustomAnswersScreen(
          percent: (_fraction * 100).round(),
          fraction: _fraction,
          count: count,
          loadAnswers: loadAnswers!,
          savedAnswers: savedAnswers,
          onReport: onReport,
          contentType: contentType,
          contentId: contentId,
        ),
      ),
    );
    onClosed();
  }

  @override
  Widget build(BuildContext context) {
    return _ResultBarRow(
      label: 'Their own options',
      fraction: _fraction,
      percent: (_fraction * 100).round(),
      count: count,
      fill: YakkuPalette.accentPurple,
      pillColor: YakkuPalette.accentPurple,
      pillInk: YakkuPalette.purpleInk,
      pillIcon: const FaIcon(
        FontAwesomeIcons.penToSquare,
        size: 18,
        color: YakkuPalette.purpleInk,
      ),
      onTap: _canOpen ? () => _open(context) : null,
    );
  }
}

/// Sparse placeholders while poll/check results load (locked or unlocked).
class _CardResultsSkeleton extends StatelessWidget {
  const _CardResultsSkeleton();

  @override
  Widget build(BuildContext context) {
    return const SkeletonPulse(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 16, 20, 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SkeletonBox(height: 260, radius: 28),
            SizedBox(height: 28),
            SkeletonBox(height: 96, radius: 22),
            Spacer(),
            SkeletonBox(height: 56, radius: 28),
          ],
        ),
      ),
    );
  }
}
