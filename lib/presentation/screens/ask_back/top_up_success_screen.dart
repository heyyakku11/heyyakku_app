import 'package:flutter/material.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/presentation/ui/text/app_text_styles.dart';

/// Shows [TopUpSuccessScreen] full screen over the chat. Completes when the
/// user taps "Back to the chat" (or goes back).
Future<void> showTopUpSuccess(BuildContext context, {required int asks}) {
  return Navigator.of(context, rootNavigator: true).push<void>(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => TopUpSuccessScreen(asks: asks),
    ),
  );
}

/// "3 asks added": shown after a conversation top-up is paid and the asks are
/// on the chat. A soft green wash at the top, a tick, what was added and how
/// many asks the user has now, and one button back to the chat.
class TopUpSuccessScreen extends StatelessWidget {
  const TopUpSuccessScreen({super.key, required this.asks});

  /// Asks added to this chat. The chat had none left, so this is also how many
  /// the user has now.
  final int asks;

  @override
  Widget build(BuildContext context) {
    final noun = asks == 1 ? 'ask' : 'asks';
    return Scaffold(
      backgroundColor: YakkuPalette.cream,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFE6F5EB), YakkuPalette.cream],
            stops: [0, 0.3],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          key: const ValueKey('top-up-success-check'),
                          width: 64,
                          height: 64,
                          decoration: const BoxDecoration(
                            color: YakkuPalette.accentGreen,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.check_rounded,
                            size: 30,
                            color: YakkuPalette.forestGreen,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          '$asks $noun added',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.brand(
                            fontSize: 26,
                            color: YakkuPalette.Ink,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Keep asking. You have $asks left in this chat.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: YakkuPalette.textSecondary,
                            fontSize: 13,
                            height: 1.3,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _Dash(),
                            SizedBox(width: 6),
                            _Dash(),
                            SizedBox(width: 6),
                            _Dash(),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                FilledButton(
                  key: const ValueKey('top-up-success-back'),
                  onPressed: () => Navigator.of(context).pop(),
                  style: FilledButton.styleFrom(
                    backgroundColor: YakkuPalette.primary,
                    foregroundColor: YakkuPalette.white,
                    minimumSize: const Size.fromHeight(56),
                    shape: const StadiumBorder(),
                  ),
                  child: const Text(
                    'Back to the chat',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Dash extends StatelessWidget {
  const _Dash();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 3,
      decoration: BoxDecoration(
        color: const Color(0xFFE3DCDE),
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}
