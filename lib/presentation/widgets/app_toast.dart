import 'dart:async';

import 'package:flutter/material.dart';
import 'package:yakku/core/constants/app_spacing.dart';
import 'package:yakku/presentation/ui/components/app_toast_banner.dart';

/// Short-lived mint toast at the top of the screen (replaces snackbars).
///
/// Context-free: draws into the root navigator overlay, safe after `await`
/// or after the calling screen has been popped. Also used for offline /
/// connection-restored status (replaces the old top offline banner).
abstract final class AppToast {
  static GlobalKey<NavigatorState>? _navigatorKey;
  static OverlayEntry? _entry;
  static Timer? _timer;

  /// Registers the root navigator whose overlay hosts the toast.
  static void attach(GlobalKey<NavigatorState> navigatorKey) {
    _navigatorKey = navigatorKey;
  }

  static void show(
    String message, {
    String? detail,
    Duration duration = const Duration(seconds: 3),
  }) {
    final overlay = _navigatorKey?.currentState?.overlay;
    if (overlay == null) return;

    dismiss();
    final entry = OverlayEntry(
      builder: (context) => _ToastView(
        message: message,
        detail: detail,
        onDismiss: dismiss,
      ),
    );
    _entry = entry;
    overlay.insert(entry);
    _timer = Timer(duration, dismiss);
  }

  static void dismiss() {
    _timer?.cancel();
    _timer = null;
    _entry?.remove();
    _entry = null;
  }
}

class _ToastView extends StatefulWidget {
  const _ToastView({
    required this.message,
    this.detail,
    required this.onDismiss,
  });

  final String message;
  final String? detail;
  final VoidCallback onDismiss;

  @override
  State<_ToastView> createState() => _ToastViewState();
}

class _ToastViewState extends State<_ToastView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
  )..forward();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curved = CurvedAnimation(parent: _controller, curve: Curves.easeOut);

    return Positioned(
      top: MediaQuery.paddingOf(context).top + 12,
      left: AppSpacing.screenDense,
      right: AppSpacing.screenDense,
      child: FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, -0.4),
            end: Offset.zero,
          ).animate(curved),
          child: Align(
            alignment: Alignment.topCenter,
            child: Material(
              color: Colors.transparent,
              child: AppToastBanner(
                message: widget.message,
                detail: widget.detail,
                onTap: widget.onDismiss,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
