import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:yakku/core/storage/preference_storage_service.dart';
import 'package:yakku/core/storage/storage_keys.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/presentation/ui/text/app_text_styles.dart';

/// "Add the link sticker so friends can answer": shown before the Instagram
/// Story opens, because Instagram cannot attach the link by itself. The link is
/// already on the clipboard when this appears.
///
/// Skipped when the user has tapped "Don't show again". Returns true when they
/// should proceed to open Instagram (sheet "Open Instagram", or tip hidden).
Future<bool> showInstagramStoryTipSheet(BuildContext context) async {
  final prefs = PreferenceStorageService();
  final hide = await prefs.readBool(StorageKeys.hideInstagramStoryTip) ?? false;
  if (hide) return true;
  if (!context.mounted) return false;

  final open = await showModalBottomSheet<bool>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (sheetContext) => const _InstagramStoryTipSheet(),
  );
  return open ?? false;
}

Future<void> _persistHideInstagramStoryTip() async {
  await PreferenceStorageService().updateBool(
    StorageKeys.hideInstagramStoryTip,
    true,
  );
}

class _InstagramStoryTipSheet extends StatelessWidget {
  const _InstagramStoryTipSheet();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: YakkuPalette.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: YakkuPalette.Line,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const _LinkCopiedTag(),
              const SizedBox(height: 14),
              Text(
                'Add the link sticker so friends can answer',
                style: AppTextStyles.brand(
                  fontSize: 26,
                  color: YakkuPalette.Ink,
                ).copyWith(
                  fontWeight: FontWeight.w700,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 20),
              const _Step(
                number: 1,
                child: Text('Tap the sticker icon at the top of your Story'),
              ),
              const SizedBox(height: 14),
              _Step(
                number: 2,
                child: Text.rich(
                  TextSpan(
                    text: 'Pick ',
                    children: [
                      TextSpan(
                        text: 'Link',
                        style: _stepStyle.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const _Step(
                number: 3,
                child: Text('Paste. Your link is already copied'),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  style: FilledButton.styleFrom(
                    backgroundColor: YakkuPalette.Raspberry,
                    foregroundColor: YakkuPalette.white,
                    shape: const StadiumBorder(),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      FaIcon(FontAwesomeIcons.instagram, size: 18),
                      SizedBox(width: 10),
                      Text(
                        'Open Instagram',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Center(
                child: TextButton(
                  onPressed: () async {
                    await _persistHideInstagramStoryTip();
                    if (!context.mounted) return;
                    // Dismiss only — next Story tap shares without this sheet.
                    Navigator.of(context).pop(false);
                  },
                  child: const Text(
                    "Don't show again",
                    style: TextStyle(
                      color: YakkuPalette.Muted,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const _stepStyle = TextStyle(
  color: YakkuPalette.Ink,
  fontSize: 15,
  height: 1.3,
  fontWeight: FontWeight.w500,
);

/// Full-width mint pill — matches the design “LINK COPIED” tag width.
class _LinkCopiedTag extends StatelessWidget {
  const _LinkCopiedTag();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: YakkuPalette.mint,
          borderRadius: BorderRadius.circular(999),
        ),
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Text(
            'LINK COPIED',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: YakkuPalette.Success,
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.4,
            ),
          ),
        ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.number, required this.child});

  final int number;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: YakkuPalette.pinkWash,
          ),
          child: Text(
            '$number',
            style: const TextStyle(
              color: YakkuPalette.Ink,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: DefaultTextStyle.merge(style: _stepStyle, child: child),
        ),
      ],
    );
  }
}
