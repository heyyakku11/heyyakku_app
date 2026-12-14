import 'package:flutter/material.dart';
import 'package:yakku/core/theme/yakku_palette.dart';

/// "Delete this card?": spells out what is lost before the user confirms.
/// Returns true only when they tap "Delete card".
Future<bool> showDeleteCardDialog(
  BuildContext context,
  String question, {
  String title = 'Delete this card?',
  List<String> bullets = const [
    'The link stops working. Friends can\u2019t answer it.',
    'Its answers, reasons and ask back chats are deleted.',
    'This can\u2019t be undone.',
  ],
  String confirmLabel = 'Delete card',
  String keepLabel = 'Keep it',
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => Dialog(
      backgroundColor: YakkuPalette.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 56,
              height: 56,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: YakkuPalette.Error.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.delete_outline_rounded,
                color: YakkuPalette.Error,
                size: 24,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                color: YakkuPalette.Ink,
                fontSize: 26,
                height: 1.1,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.8,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              '“$question”',
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: YakkuPalette.Ink,
                fontSize: 14,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: YakkuPalette.cream,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < bullets.length; i++) ...[
                    if (i > 0) const SizedBox(height: 8),
                    _Bullet(bullets[i]),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 58,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: FilledButton.styleFrom(
                  backgroundColor: YakkuPalette.Error,
                  foregroundColor: YakkuPalette.white,
                  shape: const StadiumBorder(),
                ),
                child: Text(
                  confirmLabel,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).pop(false),
                style: OutlinedButton.styleFrom(
                  foregroundColor: YakkuPalette.Ink,
                  side: const BorderSide(color: YakkuPalette.Ink, width: 1.2),
                  shape: const StadiumBorder(),
                ),
                child: Text(
                  keepLabel,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
  return confirmed == true;
}

class _Bullet extends StatelessWidget {
  const _Bullet(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 1),
          child: Text(
            '·',
            style: TextStyle(
              color: YakkuPalette.Raspberry,
              fontSize: 18,
              height: 1,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: YakkuPalette.Ink,
              fontSize: 13,
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }
}
