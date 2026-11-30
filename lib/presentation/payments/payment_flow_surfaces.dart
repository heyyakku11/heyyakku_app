import 'package:flutter/material.dart';
import 'package:yakku/core/payments/payment_confirm_result.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/presentation/ui/text/app_text_styles.dart';
import 'package:yakku/presentation/widgets/app_alert.dart';

/// Kind of terminal / intermediate payment surface after Checkout / verify.
enum PaymentOutcomeKind { success, failure, pending }

/// Non-dismissible progress overlay used while opening Checkout or confirming.
///
/// Uses an [OverlayEntry] so dismiss never pops the wrong Navigator route when
/// work finishes before a dialog route would have been pushed.
///
/// Returns a dismiss callback that is safe to call more than once.
VoidCallback showPaymentProgressDialog(
  BuildContext context, {
  required String message,
}) {
  var dismissed = false;
  final overlay = Overlay.of(context, rootOverlay: true);
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) {
      return Stack(
        children: [
          const ModalBarrier(dismissible: false, color: Color(0x66000000)),
          Center(
            child: Semantics(
              liveRegion: true,
              label: message,
              child: Material(
                color: YakkuPalette.cream,
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 22,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(
                        width: 28,
                        height: 28,
                        child: CircularProgressIndicator(strokeWidth: 2.6),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        message,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: YakkuPalette.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
  overlay.insert(entry);

  void dismiss() {
    if (dismissed) return;
    dismissed = true;
    entry.remove();
  }

  return dismiss;
}

/// Maps a confirm result to the outcome kind shown to the user.
PaymentOutcomeKind? outcomeKindForConfirm(PaymentConfirmResult result) {
  return switch (result) {
    PaymentConfirmFulfilled() => PaymentOutcomeKind.success,
    PaymentConfirmPending() => PaymentOutcomeKind.pending,
    PaymentConfirmFailed() => PaymentOutcomeKind.failure,
  };
}

/// Modal outcome after backend confirmation (or failure / still processing).
///
/// Returns `true` when the user chose [retryLabel].
Future<bool> showPaymentOutcomeDialog(
  BuildContext context, {
  required PaymentOutcomeKind kind,
  required String title,
  required String message,
  String primaryLabel = 'OK',
  String? retryLabel,
}) async {
  final result = await showDialog<bool>(
    context: context,
    useRootNavigator: true,
    barrierDismissible: kind != PaymentOutcomeKind.success,
    builder: (dialogContext) {
      final (icon, tint) = switch (kind) {
        PaymentOutcomeKind.success => (
          Icons.check_circle_rounded,
          YakkuPalette.forestGreen,
        ),
        PaymentOutcomeKind.pending => (
          Icons.hourglass_top_rounded,
          YakkuPalette.textSecondary,
        ),
        PaymentOutcomeKind.failure => (
          Icons.error_outline_rounded,
          YakkuPalette.primary,
        ),
      };

      return YakkuAlertDialog(
        title: title,
        titleLeading: Icon(icon, color: tint, size: 28),
        message: message,
        actions: [
          if (retryLabel != null)
            YakkuAlertAction(
              label: retryLabel,
              color: YakkuPalette.textSecondary,
              onPressed: () => Navigator.of(dialogContext).pop(true),
            ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            style: FilledButton.styleFrom(
              backgroundColor: YakkuPalette.primary,
              foregroundColor: YakkuPalette.white,
              shape: const StadiumBorder(),
            ),
            child: Text(
              primaryLabel,
              style: AppTextStyles.brand(
                fontSize: 16,
                color: YakkuPalette.white,
              ),
            ),
          ),
        ],
      );
    },
  );
  return result ?? false;
}

/// Wording for a first-time successful payment, when the default
/// "Payment successful" does not fit (for example "3 asks added").
class PaymentSuccessCopy {
  const PaymentSuccessCopy({
    required this.title,
    required this.message,
    this.buttonLabel = 'OK',
  }) : silent = false;

  /// No dialog at all: the caller shows its own success screen once the
  /// payment is confirmed.
  const PaymentSuccessCopy.silent()
    : title = '',
      message = '',
      buttonLabel = 'OK',
      silent = true;

  final String title;
  final String message;
  final String buttonLabel;

  /// Skip the success dialog (see [PaymentSuccessCopy.silent]).
  final bool silent;
}

/// Shows the right outcome dialog for a [PaymentConfirmResult].
///
/// Pending offers a retry action by default. Returns whether retry was chosen.
/// [success] replaces the wording of a new successful payment only.
Future<bool> presentPaymentConfirmOutcome(
  BuildContext context,
  PaymentConfirmResult result, {
  bool offerPendingRetry = true,
  PaymentSuccessCopy? success,
}) {
  if (result is PaymentConfirmFulfilled && (success?.silent ?? false)) {
    return Future.value(false);
  }
  final kind = outcomeKindForConfirm(result)!;
  final custom =
      result is PaymentConfirmFulfilled && !result.alreadyFulfilled
      ? success
      : null;
  final (title, message, retry) = switch (result) {
    PaymentConfirmFulfilled(:final alreadyFulfilled) => (
      custom?.title ??
          (alreadyFulfilled ? 'Already unlocked' : 'Payment successful'),
      custom?.message ??
          (alreadyFulfilled
              ? 'You already have this purchase. Your access is up to date.'
              : 'Your purchase is confirmed. Enjoy Yakku.'),
      null,
    ),
    PaymentConfirmPending(:final message) => (
      'Payment processing',
      message,
      offerPendingRetry ? 'Check again' : null,
    ),
    PaymentConfirmFailed(:final message) => (
      'Payment not confirmed',
      message,
      null,
    ),
  };

  return showPaymentOutcomeDialog(
    context,
    kind: kind,
    title: title,
    message: message,
    primaryLabel: kind == PaymentOutcomeKind.pending
        ? 'Close'
        : (custom?.buttonLabel ?? 'OK'),
    retryLabel: retry,
  );
}
