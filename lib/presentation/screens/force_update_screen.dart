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
      'Please update to continue using Yakku.';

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
            padding: const EdgeInsets.fromLTRB(28, 40, 28, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const YakkuWordmark(fontSize: 36),
                const Spacer(),
                const Icon(
                  Icons.system_update_rounded,
                  size: 56,
                  color: YakkuPalette.primary,
                ),
                const SizedBox(height: 20),
                Text(
                  'Update required',
                  style: AppTextStyles.brand(
                    fontSize: 32,
                    color: YakkuPalette.Ink,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  body,
                  style: const TextStyle(
                    color: YakkuPalette.textSecondary,
                    fontSize: 16,
                    height: 1.4,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                AppFilledButton.primary(
                  label: 'Update now',
                  icon: Icons.open_in_new_rounded,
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
