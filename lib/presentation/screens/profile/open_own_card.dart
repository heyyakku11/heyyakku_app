import 'package:flutter/material.dart';
import 'package:yakku/core/network/dio_error_mapper.dart';
import 'package:yakku/data/models/Poll.dart';
import 'package:yakku/presentation/app_scope.dart';
import 'package:yakku/presentation/screens/card_results_screen.dart';
import 'package:yakku/presentation/screens/share/open_card_share.dart';
import 'package:yakku/presentation/widgets/app_toast.dart';

/// Opens the results screen of a card the user made. A check needs its full
/// detail (options + tallies); the mine list is summary-only.
/// Returns true when the card was changed there and lists should reload.
Future<bool> openOwnCardResults(BuildContext context, PollModel poll) async {
  if (poll.isCheck) {
    try {
      final check = await AppScope.of(context).checkApi.getMyCheckById(poll.id);
      if (!context.mounted) return false;
      final changed = await Navigator.of(context).push<bool>(
        MaterialPageRoute<bool>(
          builder: (_) => CardResultsScreen.check(check: check),
        ),
      );
      return changed == true;
    } catch (error) {
      if (!context.mounted) return false;
      AppToast.show(
        DioErrorMapper.map(
          error,
          fallback: 'Could not open this check',
        ).message,
      );
    }
    return false;
  }

  final changed = await Navigator.of(context).push<bool>(
    MaterialPageRoute<bool>(
      builder: (_) => CardResultsScreen.byPollId(pollId: poll.id),
    ),
  );
  return changed == true;
}

/// Opens the share screen for a card the user made.
///
/// The "asks" list is summary-only for checks (no options), so the full card is
/// loaded first; otherwise the share preview would have no blurred option
/// pills and no card colour.
Future<void> openOwnCardShare(BuildContext context, PollModel poll) async {
  try {
    final scope = AppScope.of(context);
    final Route<void> route;
    if (poll.isCheck) {
      route = checkShareRoute(await scope.checkApi.getMyCheckById(poll.id));
    } else if (poll.options.isNotEmpty) {
      route = cardShareRoute(
        shareCode: poll.shareCode,
        title: '',
        question: poll.question,
        options: [for (final option in poll.options) option.text ?? ''],
        minVotes: poll.minVotes,
      );
    } else {
      route = pollShareRoute(await scope.pollApi.getPollById(poll.id));
    }
    if (!context.mounted) return;
    await Navigator.of(context).push<void>(route);
  } catch (error) {
    if (!context.mounted) return;
    AppToast.show(
      DioErrorMapper.map(
        error,
        fallback: 'Could not open the share screen',
      ).message,
    );
  }
}
