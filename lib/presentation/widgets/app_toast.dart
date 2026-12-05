import 'dart:async';

import 'package:flutter/material.dart';
import 'package:yakku/core/constants/app_layout.dart';
import 'package:yakku/core/constants/app_spacing.dart';
import 'package:yakku/presentation/ui/components/app_toast_banner.dart';

/// Short-lived mint toast at the bottom of the screen (replaces snackbars).
///
/// Context-free: draws into the root navigator overlay, safe after `await`
/// or after the calling screen has been popped. Sits above the bottom
/// navigation bar.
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
    Duration duration = const Duration(milliseconds: 1500),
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

    final media = MediaQuery.of(context);
    // Clear the tab bar, and the keyboard when it is open.
    final bottom = media.viewInsets.bottom > 0
        ? media.viewInsets.bottom + 12
        : media.padding.bottom + AppLayout.bottomNavHeight + 12;

    return Positioned(
      bottom: bottom,
      left: AppSpacing.screenDense,
      right: AppSpacing.screenDense,
      child: FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.4),
            end: Offset.zero,
          ).animate(curved),
          child: Align(
            alignment: Alignment.bottomCenter,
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
