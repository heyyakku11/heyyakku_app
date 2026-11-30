import 'package:yakku/data/datasources/ask_back_remote_data_source.dart';
import 'package:yakku/data/models/ask_back/ask_back_models.dart';

/// What happened when a plan bought from a chat tried to unlock its card.
class PlanPurchaseUnlock {
  const PlanPurchaseUnlock._({this.access, this.failed = false});

  /// Nothing to do: the card is already open, there is no ticket to spend, or
  /// the chat has no vote to unlock by.
  const PlanPurchaseUnlock.notNeeded() : this._();

  /// A plan ticket was spent; [access] is the card access afterwards.
  const PlanPurchaseUnlock.unlocked(AskBackAccess access)
    : this._(access: access);

  /// The unlock call failed. The ticket is still there, so the chat falls back
  /// to the normal "Unlock this card" bar.
  const PlanPurchaseUnlock.failed() : this._(failed: true);

  final AskBackAccess? access;
  final bool failed;

  bool get unlocked => access != null;
}

/// After Lite or Love is bought from a chat, spends one plan ticket on this
/// chat's card (Lite: one of its 3) so the user does not have to tap "Unlock
/// this card". [access] is the card access read after the purchase.
///
/// Only a card that is still locked with a ticket available is touched; an
/// unlocked card costs nothing and is left alone.
Future<PlanPurchaseUnlock> unlockCardAfterPlanPurchase({
  required AskBackRemoteDataSource remote,
  required AskBackAccess? access,
  required String? voteId,
}) async {
  if (access == null ||
      access.unlocked ||
      !access.canUnlock ||
      voteId == null ||
      voteId.isEmpty) {
    return const PlanPurchaseUnlock.notNeeded();
  }
  try {
    return PlanPurchaseUnlock.unlocked(await remote.unlock(voteId));
  } catch (_) {
    return const PlanPurchaseUnlock.failed();
  }
}
