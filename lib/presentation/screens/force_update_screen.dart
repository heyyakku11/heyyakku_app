import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/presentation/ui/ui.dart';
import 'package:yakku/presentation/widgets/app_toast.dart';

/// Blocking screen when the installed build is below the server's min supported
/// version. The only action is opening the store link from the version API.
class ForceUpdateScreen extends StatelessWidget {
  const ForceUpdateScreen({
    super.key,
    required this.message,
    required this.storeUrl,
  });

  final String message;
  final String storeUrl;

  static const _fallbackMessage =
      'This version is out of date. Update to keep using Yakku. '
      'It only takes a few seconds.';

  Future<void> _openStore() async {
    final raw = storeUrl.trim();
    if (raw.isEmpty) {
      AppToast.show('Update link is not available yet');
      return;
    }
    final uri = Uri.tryParse(raw);
    if (uri == null || !(uri.isScheme('http') || uri.isScheme('https'))) {
      AppToast.show('Update link is not available yet');
      return;
    }
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened) AppToast.show('Could not open the store');
  }

  @override
  Widget build(BuildContext context) {
    final body = message.trim().isEmpty ? _fallbackMessage : message.trim();

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: YakkuPalette.cream,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(28, 24, 28, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(),
                const Center(child: YakkuWordmark(fontSize: 40)),
                const SizedBox(height: 14),
                Text(
                  'Time for an update',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.brand(
                    fontSize: 28,
                    color: YakkuPalette.Ink,
                  ),
                ),
                const SizedBox(height: 14),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    body,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: YakkuPalette.textSecondary,
                      fontSize: 15,
                      height: 1.45,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const Spacer(flex: 2),
                AppFilledButton.primary(
                  label: 'Update Yakku',
                  onPressed: _openStore,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
