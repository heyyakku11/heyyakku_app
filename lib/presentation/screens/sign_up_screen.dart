import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:yakku/core/constants/api_constants.dart';
import 'package:yakku/core/router/app_routes.dart';
import 'package:yakku/core/theme/app_fonts.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/presentation/app_scope.dart';
import 'package:yakku/presentation/ui/ui.dart';

/// Phone sign-up. Reached after onboarding (or on later launches and after
/// logout) by replacing the route, and it can't be popped: there is nothing
/// behind it to go back to.
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  static const _phoneLength = 10;

  final _phoneController = TextEditingController();
  final _phoneFocus = FocusNode();
  bool _isAdult = false;

  // Errors stay hidden until "Send code" is tapped.
  bool _showPhoneError = false;
  bool _showAgeError = false;

  @override
  void dispose() {
    _termsTap.dispose();
    _privacyTap.dispose();
    _phoneController.dispose();
    _phoneFocus.dispose();
    super.dispose();
  }

  String get _digits => _phoneController.text.replaceAll(' ', '');

  /// Checks the phone number, then the age box. If both pass, queues the OTP on
  /// the background worker and moves straight on; the OTP screen observes the
  /// in-flight send and reports a failure there.
  void _sendCode() {
    if (_digits.length != _phoneLength) {
      setState(() {
        _showPhoneError = true;
        _showAgeError = false;
      });
      _focusPhone();
      return;
    }
    FocusScope.of(context).unfocus();
    if (!_isAdult) {
      setState(() => _showAgeError = true);
      return;
    }
    AppScope.of(context).loginAuth.sendOtpInBackground(phone: '+91$_digits');
    context.pushNamed(AppRoutes.otpName, extra: _digits);
  }

  void _focusPhone() {
    if (_phoneFocus.hasFocus) {
      // Already focused, but the keyboard may have been closed.
      SystemChannels.textInput.invokeMethod<void>('TextInput.show');
    } else {
      _phoneFocus.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: YakkuPalette.cream,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 16),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    // Subtract the vertical padding so the content fills the
                    // screen exactly, without forcing a tiny scroll.
                    minHeight: (constraints.maxHeight - 18 - 16).clamp(
                      0.0,
                      double.infinity,
                    ),
                  ),
                  child: IntrinsicHeight(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _Wordmark(),
                        const SizedBox(height: 28),
                        const AppText.h1('Sign up'),
                        const SizedBox(height: 22),
                        _buildBanner(),
                        const SizedBox(height: 28),
                        AppText(
                          'Phone number',
                          style: AppTextStyles.label.copyWith(fontSize: 14),
                        ),
                        const SizedBox(height: 10),
                        _buildPhoneRow(),
                        if (_showPhoneError) ...[
                          const SizedBox(height: 10),
                          _buildError(
                            _digits.isEmpty
                                ? 'Enter your phone number to continue.'
                                : 'Enter a valid 10-digit phone number.',
                          ),
                        ],
                        const SizedBox(height: 18),
                        _buildAgeCheck(),
                        const Spacer(),
                        const SizedBox(height: 24),
                        _buildSendButton(),
                        const SizedBox(height: 14),
                        _buildTerms(),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      decoration: BoxDecoration(
        color: YakkuPalette.accentGreen,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _ShieldOutline(size: 20, color: YakkuPalette.Success),
          SizedBox(width: 12),
          // Expanded gives the text a bounded width, so it wraps onto the
          // next line on narrow screens or with a larger system font size.
          Expanded(child: AppText.bodyStrong('Private and anonymous. Always.')),
        ],
      ),
    );
  }

  Widget _buildPhoneRow() {
    return Row(
      children: [
        Container(
          height: AppFieldStyles.height,
          width: 64,
          alignment: Alignment.center,
          decoration: AppFieldStyles.compactBox(),
          child: AppText(
            '+91',
            style: AppTextStyles.bodyStrong.copyWith(fontSize: 16),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: SizedBox(
            height: AppFieldStyles.height,
            child: TextField(
              controller: _phoneController,
              focusNode: _phoneFocus,
              onChanged: (_) => setState(() => _showPhoneError = false),
              // Fill the full field height so the border matches the +91 box
              // exactly; otherwise the border hugs the text's own height.
              expands: true,
              maxLines: null,
              minLines: null,
              textAlignVertical: TextAlignVertical.center,
              keyboardType: TextInputType.phone,
              cursorColor: YakkuPalette.primary,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(_phoneLength),
                _PhoneGroupFormatter(),
              ],
              style: AppFieldStyles.valueStyle.copyWith(
                fontWeight: AppFontWeights.extrabold,
              ),
              decoration: InputDecoration(
                hintText: '98765 43210',
                hintStyle: AppFieldStyles.hintStyle,
                filled: true,
                fillColor: YakkuPalette.white,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 0,
                ),
                enabledBorder: AppFieldStyles.focusedOutline(
                  cornerRadius: AppFieldStyles.compactRadius,
                ),
                focusedBorder: AppFieldStyles.focusedOutline(
                  cornerRadius: AppFieldStyles.compactRadius,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAgeCheck() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () => setState(() {
            _isAdult = !_isAdult;
            _showAgeError = false;
          }),
          behavior: HitTestBehavior.opaque,
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: _isAdult ? YakkuPalette.primary : YakkuPalette.white,
                  borderRadius: BorderRadius.circular(8),
                  // An unticked box keeps the raspberry outline: it's required.
                  border: Border.all(color: YakkuPalette.primary, width: 1.5),
                ),
                alignment: Alignment.center,
                child: _isAdult
                    ? const FaIcon(
                        FontAwesomeIcons.check,
                        size: 12,
                        color: YakkuPalette.white,
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              AppText(
                "I'm 18 or older",
                style: AppTextStyles.body.copyWith(
                  fontWeight: AppFontWeights.extrabold,
                ),
              ),
            ],
          ),
        ),
        if (_showAgeError) ...[
          const SizedBox(height: 14),
          _buildError('Tick “I’m 18 or older” to continue.'),
        ],
      ],
    );
  }

  Widget _buildError(String message) {
    return Row(
      children: [
        const FaIcon(
          FontAwesomeIcons.triangleExclamation,
          size: 14,
          color: YakkuPalette.Error,
        ),
        const SizedBox(width: 8),
        Expanded(child: AppText.error(message)),
      ],
    );
  }

  Widget _buildSendButton() {
    return AppPrimaryButton(label: 'Send code', onPressed: _sendCode);
  }

  late final TapGestureRecognizer _termsTap = TapGestureRecognizer()
    ..onTap = () => _openPage(ApiConstants.termsUrl);
  late final TapGestureRecognizer _privacyTap = TapGestureRecognizer()
    ..onTap = () => _openPage(ApiConstants.policyUrl);

  Future<void> _openPage(String url) async {
    final opened = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!opened && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not open the page')));
    }
  }

  Widget _buildTerms() {
    final base = AppTextStyles.caption.copyWith(
      color: YakkuPalette.textSecondary,
      fontSize: 11,
    );
    final link = base.copyWith(
      color: YakkuPalette.primary,
      decoration: TextDecoration.underline,
    );
    return Text.rich(
      TextSpan(
        text: 'By signing up you agree to the ',
        style: base,
        children: [
          TextSpan(text: 'Terms', recognizer: _termsTap, style: link),
          const TextSpan(text: ' and '),
          TextSpan(
            text: 'Privacy policy',
            recognizer: _privacyTap,
            style: link,
          ),
          const TextSpan(
            text: ', and to get messages from Yakku on SMS and WhatsApp.',
          ),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}

/// Shows a 10-digit number as "98765 43210". Expects digits only as input.
class _PhoneGroupFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text;
    final text = digits.length > 5
        ? '${digits.substring(0, 5)} ${digits.substring(5)}'
        : digits;
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

class _Wordmark extends StatelessWidget {
  const _Wordmark();

  @override
  Widget build(BuildContext context) => const YakkuWordmark();
}

/// Outlined shield (Font Awesome's free set only has filled ones).
class _ShieldOutline extends StatelessWidget {
  const _ShieldOutline({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size.square(size), painter: _ShieldPainter(color));
  }
}

class _ShieldPainter extends CustomPainter {
  const _ShieldPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // Drawn on a 24x24 grid, then scaled to the requested size.
    final s = size.width / 24;
    final path = Path()
      ..moveTo(12 * s, 2.5 * s)
      ..lineTo(20.5 * s, 5.8 * s)
      ..lineTo(20.5 * s, 12 * s)
      ..cubicTo(20.5 * s, 17 * s, 16.8 * s, 20.5 * s, 12 * s, 22 * s)
      ..cubicTo(7.2 * s, 20.5 * s, 3.5 * s, 17 * s, 3.5 * s, 12 * s)
      ..lineTo(3.5 * s, 5.8 * s)
      ..close();
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4 * s
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_ShieldPainter oldDelegate) => oldDelegate.color != color;
}
