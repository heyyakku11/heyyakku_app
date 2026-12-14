import 'dart:async';

import 'package:flutter/material.dart';
import 'package:yakku/core/constants/app_spacing.dart';
import 'package:yakku/core/network/dio_error_mapper.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/data/models/ask_back/ask_back_models.dart';
import 'package:yakku/presentation/app_scope.dart';
import 'package:yakku/presentation/screens/ask_back/ask_back_chat_controller.dart';
import 'package:yakku/presentation/screens/ask_back/ask_back_chat_widgets.dart';
import 'package:yakku/presentation/screens/ask_back/block_report_sheets.dart';
import 'package:yakku/presentation/screens/ask_back/plan_purchase_unlock.dart';
import 'package:yakku/presentation/screens/ask_back/top_up_success_screen.dart';
import 'package:yakku/presentation/widgets/app_toast.dart';
import 'package:yakku/presentation/widgets/ask_back_unlock_sheet.dart';
import 'package:yakku/presentation/widgets/chat_keep_talking_sheet.dart';
import 'package:yakku/presentation/widgets/skeleton.dart';
import 'package:yakku/presentation/widgets/yakku_plans_sheet.dart';

/// One private Ask Back conversation. The picked option sits in the header and
/// the voter's reason at the top of the thread as context (read from the vote,
/// never repeated as a message). The other person is only "Anonymous friend".
///
/// The chat follows a turn rule: the asker sends first, the other person
/// replies once, then the asker again. The server decides whose turn it is and
/// how many messages are left; this screen only shows it. The flag in the
/// header blocks and reports the other person, which ends the chat.
class AskBackChatScreen extends StatefulWidget {
  const AskBackChatScreen({super.key, required this.conversationId});

  final String conversationId;

  @override
  State<AskBackChatScreen> createState() => _AskBackChatScreenState();
}

class _AskBackChatScreenState extends State<AskBackChatScreen>
    with WidgetsBindingObserver {
  static const String _friend = 'Anonymous friend';

  final TextEditingController _text = TextEditingController();
  final ScrollController _scroll = ScrollController();
  AskBackChatController? _chat;

  /// Card access for ticket unlock vs plans upsell on the free-ask bar.
  AskBackAccess? _cardAccess;
  String? _accessContentKey;

  bool get _cardUnlocked =>
      _cardAccess != null && _cardAccess!.unlocked && !_cardAccess!.paused;

  /// Opens the "Keep talking" sheet: packs for this one chat, and Lite / Love
  /// when a plan would add asks. A paid pack reloads the chat so the new
  /// budget shows and leaves the plan alone. A paid plan also spends one
  /// ticket on this card (see [_afterPlanPurchase]).
  Future<void> _topUp(
    AskBackChatController chat,
    AskBackConversation conversation,
  ) async {
    final purchase = await showChatKeepTalking(
      context,
      conversationId: conversation.id,
      contentType: conversation.context.contentType,
      contentId: conversation.context.contentId,
      topUps: conversation.topUpPlans,
      canTopUp: conversation.canTopUp,
      canUpgrade: conversation.canUpgrade,
    );
    if (purchase == null || !mounted) return;
    if (purchase.kind == ChatPurchaseKind.plan) {
      await _afterPlanPurchase(chat, conversation);
      return;
    }
    // Put the new asks on the chat first, so it is ready when the user taps
    // "Back to the chat".
    await chat.refreshConversation();
    if (!mounted) return;
    await showTopUpSuccess(
      context,
      asks: purchase.plan.askBackMessageLimit ?? 0,
    );
  }

  /// After Lite or Love is bought from this chat: spend one plan ticket on
  /// this card right away (Lite: one of its 3), so the user does not have to
  /// tap "Unlock this card". The plan purchase already gave the chat a fresh
  /// budget on the server. If the unlock fails, the ticket is still there and
  /// the normal "Unlock this card" bar takes over.
  Future<void> _afterPlanPurchase(
    AskBackChatController chat,
    AskBackConversation conversation,
  ) async {
    await _refreshCardAccess(conversation, force: true);
    if (!mounted) return;
    final result = await unlockCardAfterPlanPurchase(
      remote: AppScope.of(context).askBack,
      access: _cardAccess,
      voteId: conversation.voteId,
    );
    if (!mounted) return;
    final unlocked = result.access;
    if (unlocked != null) {
      setState(() => _cardAccess = unlocked);
      final left = unlocked.ticketsLeft;
      AppToast.show(
        left == null
            ? 'Card unlocked. Keep asking.'
            : left == 1
            ? 'Card unlocked. 1 unlock left.'
            : 'Card unlocked. $left unlocks left.',
      );
    } else if (result.failed) {
      AppToast.show('Your plan is active. Unlock this card to continue.');
    }
    await chat.refreshConversation();
  }

  bool get _canSpendTicket =>
      _cardAccess != null &&
      _cardAccess!.canUnlock &&
      !_cardAccess!.unlocked;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scroll.addListener(() {
      // The list is reversed, so the "top" (older messages) is the max extent.
      if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 240) {
        _chat?.loadOlder();
      }
    });
  }

  Future<void> _refreshCardAccess(
    AskBackConversation conversation, {
    bool force = false,
  }) async {
    final type = conversation.context.contentType;
    final id = conversation.context.contentId;
    if (type.isEmpty || id == null || id.isEmpty) return;
    final key = '$type:$id';
    if (!force && key == _accessContentKey && _cardAccess != null) return;
    _accessContentKey = key;
    try {
      final access = await AppScope.of(context).askBack.getCardAccess(type, id);
      if (!mounted) return;
      setState(() => _cardAccess = access);
    } catch (_) {
      if (!mounted) return;
      setState(() => _cardAccess = null);
    }
  }

  /// One ticket unlocks the card once; backend ignores a second spend.
  Future<void> _unlockCardWithTicket(AskBackConversation conversation) async {
    final access = _cardAccess;
    final voteId = conversation.voteId;
    if (access == null || !_canSpendTicket || voteId == null || voteId.isEmpty) {
      return;
    }
    final unlocked = await showAskBackUnlockSheet(
      context,
      access: access,
      unlock: () => AppScope.of(context).askBack.unlock(voteId),
    );
    if (unlocked == true && mounted) {
      await _refreshCardAccess(conversation, force: true);
      await _chat?.refreshConversation();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_chat != null) return;
    final scope = AppScope.of(context);
    _chat = AskBackChatController(
      conversationId: widget.conversationId,
      remote: scope.askBack,
      realtime: scope.askBackRealtime,
      inbox: scope.askBackInbox,
    )..init();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Messages count as read only while the app is in front.
    _chat?.setForeground(state == AppLifecycleState.resumed);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _chat?.dispose();
    _text.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send() {
    final chat = _chat;
    if (chat == null) return;
    final text = _text.text;
    final freeFlow = chat.conversation?.freeFlow ?? false;
    // Turn-based: unfocus so the composer cannot look "still active" for a
    // frame after the turn flips to waiting. Free-flow (Love) keeps focus.
    if (!freeFlow) {
      FocusScope.of(context).unfocus();
    }
    if (!chat.send(text)) return;
    _text.clear();
    if (_scroll.hasClients) {
      _scroll.animateTo(
        0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } catch (error) {
      AppToast.show(
        DioErrorMapper.map(error, fallback: 'Something went wrong').message,
      );
    }
  }

  Future<void> _report() async {
    final chat = _chat;
    if (chat == null) return;
    final action = await showBlockReportFlow(
      context,
      report: (reason) => chat.report(reason: reason),
      block: (reason) => chat.block(reason: reason),
    );
    switch (action) {
      case BlockReportAction.report:
        AppToast.show('Report sent. Thanks for telling us.');
      case BlockReportAction.block:
        AppToast.show('Blocked. Thanks for telling us.');
      case null:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final chat = _chat;
    if (chat == null) return const Scaffold(body: SizedBox.shrink());

    return ListenableBuilder(
      listenable: chat,
      builder: (context, _) {
        final conversation = chat.conversation;
        final blocked = conversation?.status == AskBackStatus.blocked;
        final iBlocked = blocked && (conversation?.canUnblock ?? false);
        final option = conversation?.context.selectedOption;
        return Scaffold(
          backgroundColor: YakkuPalette.cream,
          appBar: AskBackChatAppBar(
            title: blocked
                ? (iBlocked ? '$_friend · block' : '$_friend · blocked')
                : _friend,
            subtitle: option == null || option.isEmpty
                ? null
                : 'Picked "$option"',
            typing: chat.otherTyping,
            onReport: conversation == null || blocked ? null : _report,
          ),
          body: SafeArea(child: _body(chat, conversation)),
        );
      },
    );
  }

  Widget _body(AskBackChatController chat, AskBackConversation? conversation) {
    if (conversation != null) {
      // Fire once per content key; ignore when already cached.
      unawaited(_refreshCardAccess(conversation));
    }
    if (chat.isLoading && conversation == null) {
      return const _AskBackChatSkeleton();
    }
    if (conversation == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.screen),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                chat.error ?? 'Could not open this conversation',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: chat.load,
                child: const Text('Try again'),
              ),
            ],
          ),
        ),
      );
    }

    final messages = chat.messages;
    final tail = _tail(chat, conversation, messages);
    final extra = tail == null ? 0 : 1;
    return Column(
      children: [
        ValueListenableBuilder<bool>(
          valueListenable: chat.connected,
          builder: (context, connected, _) => connected
              ? const SizedBox.shrink()
              : const ChatBanner(text: 'Reconnecting… messages will catch up.'),
        ),
        // Yakku Love chats run continuously, so there is no turn rule.
        if (!conversation.freeFlow) const TurnRuleBanner(),
        Expanded(
          // The thread starts at the top of the screen and grows downward.
          // The list is reversed so a long one stays on the newest message,
          // and shrink-wrapped so a short one sits at the top, not the bottom.
          child: Align(
            alignment: Alignment.topCenter,
            child: ListView.builder(
              controller: _scroll,
              reverse: true,
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              // Newest first: the tag under the last message, the messages,
              // then the reason at the very top of the thread. The only tags
              // here are "They replied · your turn" and "You can ask again
              // once they reply."
              itemCount: messages.length + extra + 1,
              itemBuilder: (context, index) {
                if (tail != null && index == 0) return tail;
                final position = index - extra;
                if (position == messages.length) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (chat.isLoadingOlder)
                        const Padding(
                          padding: EdgeInsets.all(8),
                          child: Center(
                            child: SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                        ),
                      ReasonBlock(
                        reason: conversation.context.reason,
                        isMine: !conversation.isAsker,
                      ),
                    ],
                  );
                }
                final message = messages[messages.length - 1 - position];
                return ChatBubble(
                  message: message,
                  seen:
                      message.id != null &&
                      message.id == chat.lastSeenMessageId,
                  onRetry: () => chat.retry(message),
                );
              },
            ),
          ),
        ),
        _composer(chat, conversation),
      ],
    );
  }

  /// The only tags in the thread, under the newest message: the green "They
  /// replied · your turn" when it is my turn after a reply, or the pink "You
  /// can ask again once they reply." while I wait. Anything else (ended,
  /// paused, blocked) is said by the bar at the bottom.
  Widget? _tail(
    AskBackChatController chat,
    AskBackConversation conversation,
    List<ChatMessage> messages,
  ) {
    // Yakku Love free-flow has no turns, so neither pill applies.
    if (messages.isEmpty || conversation.freeFlow) return null;
    Widget spaced(Widget child) => Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 6),
      child: child,
    );

    final last = messages.last;
    if (chat.canSend && chat.turn == AskBackTurn.me && !last.isMine) {
      return spaced(const YourTurnPill());
    }
    final waiting =
        !chat.canSend &&
        chat.turn == AskBackTurn.them &&
        conversation.status == AskBackStatus.active &&
        !conversation.other.isDeleted &&
        !chat.isPaused;
    if (waiting && last.isMine) return spaced(const WaitingForReplyPill());
    return null;
  }

  Widget _composer(
    AskBackChatController chat,
    AskBackConversation conversation,
  ) {
    if (chat.canSend) {
      return ChatComposer(
        controller: _text,
        maxLength: AskBackChatController.maxLength,
        // Asker-only budget; voters just reply on their turn.
        messagesLeft: conversation.isAsker ? chat.messagesLeft : null,
        hintText: chat.messages.isEmpty
            ? 'Ask them something...'
            : 'Ask another...',
        onSend: _send,
        onChanged: (value) {
          chat.onTextChanged(value);
          setState(() {});
        },
      );
    }

    if (conversation.other.isDeleted) {
      return const ChatStatusBar(text: 'This person is no longer on Yakku.');
    }
    if (conversation.status == AskBackStatus.blocked) {
      return ChatStatusBar(
        text: conversation.canUnblock ? 'You blocked them' : 'They blocked you',
      );
    }
    if (chat.isPaused) {
      return const ChatStatusBar(text: 'Chat paused');
    }
    // Ask-back message limit reached: show the unlock CTA instead of the input.
    final limitHit =
        conversation.isAsker &&
        (chat.turn == AskBackTurn.done ||
            (chat.messagesLeft != null &&
                chat.messagesLeft! <= 0 &&
                !chat.canSend));
    if (limitHit) {
      return FreeAskUsedBar(
        waitingReplies: conversation.waitingReplies,
        cardUnlocked: _cardUnlocked,
        canSpendTicket: _canSpendTicket,
        ticketsLeft: _cardAccess?.ticketsLeft,
        onTopUp: conversation.canTopUp && conversation.topUpPlans.isNotEmpty
            ? () => _topUp(chat, conversation)
            : null,
        topUpPlans: [
          for (final option in conversation.topUpPlans) option.toPlan(),
        ],
        onUnlock: () async {
          if (_canSpendTicket) {
            await _unlockCardWithTicket(conversation);
            return;
          }
          final bought = await showYakkuPlans(
            context,
            contentType: conversation.context.contentType,
            contentId: conversation.context.contentId,
            includeThisCard: _cardUnlocked ? false : null,
            scenario: YakkuPlansScenario.askBack,
          );
          if (bought && mounted) {
            await _afterPlanPurchase(chat, conversation);
          }
        },
      );
    }
    if (conversation.status == AskBackStatus.closed) {
      return ChatStatusBar(
        text: 'Chat ended',
        actionLabel: conversation.canReopen ? 'Reopen' : null,
        onAction: conversation.canReopen
            ? () => _run(chat.reopenConversation)
            : null,
      );
    }
    if (chat.turn == AskBackTurn.done) {
      return const ChatStatusBar(text: 'Chat ended');
    }
    // Free-flow (Love) never uses the waiting bar; keep a quiet locked look
    // only if canSend briefly disagrees with freeFlow (should be rare).
    if (conversation.freeFlow) {
      return const SizedBox.shrink();
    }
    return const ChatStatusBar(text: 'Waiting for their reply');
  }
}

/// Placeholder layout while the conversation and first page of messages load:
/// rule chip, reason block, a few bubbles, and the composer bar.
class _AskBackChatSkeleton extends StatelessWidget {
  const _AskBackChatSkeleton();

  @override
  Widget build(BuildContext context) {
    return const SkeletonPulse(
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16, 10, 16, 4),
            child: Center(
              child: SkeletonBox(width: 280, height: 32, radius: 20),
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SkeletonBox(width: 88, height: 10, radius: 5),
                        SizedBox(height: 8),
                        SkeletonBox(width: 220, height: 56, radius: 20),
                      ],
                    ),
                  ),
                  SizedBox(height: 18),
                  Align(
                    alignment: Alignment.centerRight,
                    child: SkeletonBox(width: 200, height: 48, radius: 20),
                  ),
                  SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: SkeletonBox(width: 168, height: 48, radius: 20),
                  ),
                  SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerRight,
                    child: SkeletonBox(width: 148, height: 40, radius: 20),
                  ),
                ],
              ),
            ),
          ),
          _ComposerSkeleton(),
        ],
      ),
    );
  }
}

class _ComposerSkeleton extends StatelessWidget {
  const _ComposerSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      decoration: const BoxDecoration(
        color: YakkuPalette.white,
        border: Border(top: BorderSide(color: YakkuPalette.roseBorder)),
      ),
      child: const Row(
        children: [
          Expanded(child: SkeletonBox(height: 48, radius: 26)),
          SizedBox(width: 10),
          SkeletonBox.circle(size: 48),
        ],
      ),
    );
  }
}
