import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:yakku/core/auth/otp_error_codes.dart';
import 'package:yakku/core/network/api_exception.dart';
import 'package:yakku/core/network/dio_error_mapper.dart';
import 'package:yakku/core/router/app_routes.dart';
import 'package:yakku/core/theme/app_fonts.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/presentation/app_scope.dart';
import 'package:yakku/presentation/ui/ui.dart';

/// "Enter the code": six boxes for the OTP sent to the phone number.
///
/// Sending and verifying run on the background worker through
/// [LoginAuthService]; this screen only starts the work and shows its result.
/// On a successful verify the auth state changes and the router leaves.
class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key, required this.phoneDigits});

  /// The 10 national digits; the country code is always +91.
  final String phoneDigits;

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  static const _length = 6;

  /// How long the user waits before requesting another code: 1 minute.
  static const _resendSeconds = 60;
  static const _boxSize = Size(48, 56);
  static const _boxGap = 10.0;
  static const _pagePadding = EdgeInsets.fromLTRB(16, 8, 22, 16);

  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  Timer? _timer;
  int _resendIn = _resendSeconds;
  bool _verifying = false;
  bool _sending = true;
  String? _error;
  bool _started = false;

  String get _phone => '+91${widget.phoneDigits}';

  String get _prettyPhone =>
      '+91 ${widget.phoneDigits.substring(0, 5)} ${widget.phoneDigits.substring(5)}';

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() {}));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    // The sign-up screen already queued the first send; just observe it.
    final pending = AppScope.of(context).loginAuth.pendingSend;
    _startTimer();
    if (pending == null) {
      _sending = false;
    } else {
      unawaited(_observeSend(pending));
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _observeSend(Future<Object?> send) async {
    try {
      await send;
      if (!mounted) return;
      setState(() => _sending = false);
    } catch (error) {
      if (!mounted) return;
      _timer?.cancel();
      setState(() {
        _sending = false;
        _resendIn = 0;
        _error = _messageFor(error);
      });
    }
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _resendIn = _resendSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _resendIn <= 1) {
        timer.cancel();
        if (mounted) setState(() => _resendIn = 0);
        return;
      }
      setState(() => _resendIn -= 1);
    });
  }

  void _resend() {
    if (_sending || _verifying || _resendIn > 0) return;
    final auth = AppScope.of(context).loginAuth;
    auth.sendOtpInBackground(phone: _phone);
    final pending = auth.pendingSend;
    setState(() {
      _error = null;
      _sending = true;
      _controller.clear();
    });
    _startTimer();
    if (pending != null) unawaited(_observeSend(pending));
  }

  Future<void> _verify() async {
    final otp = _controller.text.trim();
    if (_verifying || otp.length != _length) return;
    final scope = AppScope.of(context);
    setState(() {
      _verifying = true;
      _error = null;
    });
    try {
      final device = await scope.deviceRegistration.loginDevice();
      await scope.loginAuth.verifyOtpInBackground(
        phone: _phone,
        otp: otp,
        device: device,
      );
      // Logged in: the router replaces this screen on its own.
    } catch (error) {
      if (!mounted) return;
      // Clear the boxes so the user can retype straight away; the error stays
      // visible until they type again.
      _controller.clear();
      setState(() => _error = _messageFor(error));
      _focusNode.requestFocus();
    } finally {
      if (mounted) setState(() => _verifying = false);
    }
  }

  String _messageFor(Object error) {
    final api = DioErrorMapper.map(
      error,
      fallback: 'Something went wrong. Please try again.',
    );
    switch (OtpErrorCodes.normalize(api.code)) {
      case OtpErrorCodes.invalid:
        return 'Wrong code. Check it and try again.';
      case OtpErrorCodes.notFound:
        return 'This code has expired. Request a new one.';
      case OtpErrorCodes.retryLimitExceeded:
        return 'Too many wrong attempts. Request a new code.';
    }
    if (api.kind == ApiErrorKind.rateLimited) {
      return 'Too many attempts. Please wait a moment.';
    }
    return api.message;
  }

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.signUp);
    }
  }

  String get _resendLabel {
    final m = _resendIn ~/ 60;
    final s = (_resendIn % 60).toString().padLeft(2, '0');
    return 'Resend in $m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final canContinue = _controller.text.length == _length && !_verifying;
    return Scaffold(
      backgroundColor: YakkuPalette.cream,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: _pagePadding,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - _pagePadding.vertical)
                      .clamp(0.0, double.infinity),
                ),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      IconButton(
                        onPressed: _verifying ? null : _back,
                        tooltip: 'Back',
                        icon: const FaIcon(
                          FontAwesomeIcons.chevronLeft,
                          size: 16,
                          color: YakkuPalette.Ink,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 6),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 6),
                            const AppText.h1('Enter the code'),
                            const SizedBox(height: 12),
                            _buildSentTo(),
                          ],
                        ),
                      ),
                      const SizedBox(height: 30),
                      Center(child: _buildBoxes(constraints.maxWidth)),
                      const SizedBox(height: 14),
                      Center(child: _buildStatus()),
                      const Spacer(),
                      const SizedBox(height: 24),
                      Padding(
                        padding: const EdgeInsets.only(left: 6),
                        child: _buildContinue(canContinue),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSentTo() {
    return Text.rich(
      TextSpan(
        text: 'Sent to $_prettyPhone · ',
        style: AppTextStyles.label.copyWith(
          color: YakkuPalette.textSecondary,
          fontWeight: FontWeight.w400,
        ),
        children: [
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: GestureDetector(
              onTap: _verifying ? null : _back,
              child: const AppText.link('Edit'),
            ),
          ),
        ],
      ),
    );
  }

  /// [pageWidth] is the width inside the SafeArea, measured in [build]. It is
  /// passed in rather than read with a LayoutBuilder here because this sits
  /// inside an IntrinsicHeight, which can't measure a LayoutBuilder.
  Widget _buildBoxes(double pageWidth) {
    final text = _controller.text;
    final hasError = _error != null;
    final availableWidth = pageWidth - _pagePadding.horizontal;
    return Builder(
      builder: (context) {
        const gap = _boxGap;
        final fullWidth = _boxSize.width * _length + gap * (_length - 1);
        // Not enough room for all six boxes on one line: use two lines, with
        // 4 boxes on the first and the remaining 2 on the second.
        final twoLines = availableWidth < fullWidth;

        Widget box(int i, Size size) => _OtpBox(
          size: size,
          digit: i < text.length ? text[i] : null,
          active: _focusNode.hasFocus && i == text.length,
          hasError: hasError,
        );

        final double width;
        final double height;
        final Widget boxes;
        if (!twoLines) {
          width = fullWidth;
          height = _boxSize.height;
          boxes = Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [for (var i = 0; i < _length; i++) box(i, _boxSize)],
          );
        } else {
          const firstLine = 4;
          // Shrink the boxes only if even four don't fit.
          final boxWidth =
              ((availableWidth - gap * (firstLine - 1)) / firstLine).clamp(
                24.0,
                _boxSize.width,
              );
          final size = Size(boxWidth, _boxSize.height);
          width = boxWidth * firstLine + gap * (firstLine - 1);
          height = _boxSize.height * 2 + gap;
          boxes = Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [for (var i = 0; i < firstLine; i++) box(i, size)],
              ),
              const SizedBox(height: gap),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = firstLine; i < _length; i++) ...[
                    if (i > firstLine) const SizedBox(width: gap),
                    box(i, size),
                  ],
                ],
              ),
            ],
          );
        }
        return _buildBoxesStack(width: width, height: height, boxes: boxes);
      },
    );
  }

  Widget _buildBoxesStack({
    required double width,
    required double height,
    required Widget boxes,
  }) {
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        children: [
          IgnorePointer(child: boxes),
          // The real input: invisible, but it receives taps, the keyboard and
          // paste (including SMS autofill) for the whole row.
          Positioned.fill(
            child: Opacity(
              opacity: 0,
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                autofocus: true,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                enableInteractiveSelection: false,
                showCursor: false,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(_length),
                ],
                onTap: () => setState(() {}),
                onChanged: (value) {
                  setState(() => _error = null);
                  if (value.length == _length) unawaited(_verify());
                },
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  counterText: '',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatus() {
    if (_error != null) {
      return Column(
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const FaIcon(
                FontAwesomeIcons.triangleExclamation,
                size: 12,
                color: YakkuPalette.Error,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: AppText(
                  _error!,
                  style: AppTextStyles.error.copyWith(fontSize: 12.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _resendButton(),
        ],
      );
    }
    if (_resendIn > 0) {
      return AppText.captionStrong(_resendLabel);
    }
    return _resendButton();
  }

  Widget _resendButton() {
    final enabled = !_sending && !_verifying && _resendIn == 0;
    return AppTextLinkButton(
      label: _sending ? 'Sending…' : 'Resend code',
      onPressed: enabled ? _resend : null,
      strong: true,
      fontSize: 14,
      fontWeight: AppFontWeights.extrabold,
      color: enabled || _sending
          ? YakkuPalette.primary
          : YakkuPalette.primary.withValues(alpha: 0.4),
    );
  }

  Widget _buildContinue(bool enabled) {
    return AppSecondaryButton(
      label: 'Continue',
      onPressed: enabled ? _verify : null,
      isLoading: _verifying,
    );
  }
}

class _OtpBox extends StatelessWidget {
  const _OtpBox({
    required this.size,
    required this.digit,
    required this.active,
    required this.hasError,
  });

  final Size size;
  final String? digit;
  final bool active;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final Color border;
    if (hasError) {
      border = YakkuPalette.primary;
    } else if (digit != null) {
      border = YakkuPalette.Ink;
    } else if (active) {
      border = YakkuPalette.primary;
    } else {
      border = YakkuPalette.roseBorder;
    }
    return AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      width: size.width,
      height: size.height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: YakkuPalette.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border, width: 1.3),
      ),
      child: AppText(digit ?? '', style: AppTextStyles.brand(fontSize: 22)),
    );
  }
}
