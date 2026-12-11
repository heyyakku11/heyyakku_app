import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:yakku/core/share/adapters/instagram_share_adapter.dart';
import 'package:yakku/core/share/adapters/whatsapp_share_adapter.dart';
import 'package:yakku/core/share/card_share_tracking.dart';
import 'package:yakku/core/share/share_payload.dart';
import 'package:yakku/core/share/share_platform_adapter.dart';
import 'package:yakku/core/share/share_result.dart';
import 'package:yakku/core/share/story_image_service.dart';
import 'package:yakku/core/constants/app_limits.dart';
import 'package:yakku/core/constants/app_spacing.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/presentation/screens/share/share_destinations.dart';
import 'package:yakku/presentation/screens/share/story_shared_screen.dart';
import 'package:yakku/presentation/ui/borders/app_border_styles.dart';
import 'package:yakku/presentation/widgets/confetti_burst.dart';
import 'package:yakku/presentation/widgets/instagram_story_tip_sheet.dart';

/// The share step shared by every card type: a preview of what friends see
/// and the destinations to send it to (Instagram Story, Instagram, WhatsApp,
/// Snapchat, Facebook, Copy link).
class CardShareScreen extends StatefulWidget {
  const CardShareScreen({
    super.key,
    required this.buildPayload,
    required this.preview,
    required this.story,
    this.minVotes = AppLimits.minVotesToReveal,
    this.title,
    this.celebrate = false,
    this.onShared,
    this.attachLink = true,
    this.showStoryTip = true,
    this.confirmAfterStory = true,
    this.sharePosterImage = false,
    this.destinations = standardShareDestinations,
  });

  /// Plays a one-shot confetti burst when the screen opens. Only set for a
  /// card that was just created; reopening the share screen later never
  /// celebrates.
  final bool celebrate;

  /// Called when a share that makes the card live succeeds.
  final VoidCallback? onShared;

  /// Optional heading shown above the preview (for example "Share your result").
  final String? title;

  /// Votes needed before results show, mentioned on the "sent" screen.
  final int minVotes;

  /// Builds what is shared (the link and headline). May throw a
  /// [SharePayloadException], which is reported as a toast.
  final SharePayload Function() buildPayload;

  /// The card friends will see, shown at the top of the screen.
  final Widget preview;

  /// The same card laid out on a 360x640 canvas, rendered to an image for
  /// Instagram Stories and WhatsApp.
  final Widget story;

  /// Copies the public URL before opening Instagram. Off when the share is
  /// the card image only, so nothing lands on the clipboard.
  final bool attachLink;

  /// Shows the "add a link sticker" sheet before Instagram Story. Off for a
  /// result card, which has no link to paste.
  final bool showStoryTip;

  /// Opens the "votes are on the way" screen after Instagram Story. Off for a
  /// finished result.
  final bool confirmAfterStory;

  /// When true, destination icons share the story poster PNG (result cards)
  /// instead of the vote URL. Builds [resultShareDestinations] from [story].
  final bool sharePosterImage;

  /// Icons under the story button. Ignored when [sharePosterImage] is true.
  final List<ShareDestination> destinations;

  @override
  State<CardShareScreen> createState() => _CardShareScreenState();
}

class _CardShareScreenState extends State<CardShareScreen> {
  final _storyImages = StoryImageService();
  late final SharePlatformAdapter _instagramStory = InstagramShareAdapter(
    InstagramDestination.story,
    copyLink: widget.attachLink,
    // The Story image is this card, not the generic poll card.
    renderStoryImage: (_, _) => _storyImages.renderWidget(widget.story),
  );
  late final List<ShareDestination> _destinations = widget.sharePosterImage
      ? resultShareDestinations(
          renderPoster: () => _storyImages.renderWidget(widget.story),
        )
      : widget.attachLink
      ? [
          for (final destination in widget.destinations)
            // WhatsApp gets the card image and the link, like the Story.
            destination.adapter is WhatsAppShareAdapter
                ? destination.withAdapter(
                    WhatsAppShareAdapter(
                      renderCard: () => _storyImages.renderWidget(widget.story),
                    ),
                  )
                : destination,
        ]
      : widget.destinations;

  SharePlatformAdapter? _busy;

  /// "Share to Instagram Story": copy the link, show the link-sticker tip
  /// (unless "Don't show again"), then open Instagram.
  Future<void> _onStoryTap() async {
    if (_busy != null) return;

    if (widget.attachLink) {
      try {
        final url = widget.buildPayload().url.toString();
        await Clipboard.setData(ClipboardData(text: url));
      } catch (_) {
        // The share below copies it again and reports any real problem.
      }
    }
    if (!mounted) return;
    if (widget.showStoryTip) {
      // Tip sheet returns true to proceed; skipped entirely after "Don't show again".
      final open = await showInstagramStoryTipSheet(context);
      if (!open || !mounted) return;
    }

    final result = await _share(_instagramStory);
    if (result is! ShareSuccess || !mounted || !widget.confirmAfterStory) {
      return;
    }
    // Instagram has been opened with the card: confirm it on a "sent" screen.
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => StorySharedScreen(
          buildPayload: widget.buildPayload,
          minVotes: widget.minVotes,
          destinations: _destinations,
        ),
      ),
    );
  }

  Future<ShareResult?> _share(SharePlatformAdapter adapter) async {
    if (_busy != null) return null;
    setState(() => _busy = adapter);
    try {
      final result = await runShare(adapter, widget.buildPayload);
      if (result is ShareSuccess && cardShareRouteFor(adapter.id) != null) {
        widget.onShared?.call();
      }
      return result;
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  /// Screen padding: 30 top/bottom, 20 left/right.
  static const EdgeInsets _screenPadding = EdgeInsets.fromLTRB(20, 10, 20, 30);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: YakkuPalette.cream,
      body: Stack(
        children: [
          SafeArea(
            child: Padding(
              padding: _screenPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    tooltip: 'Back',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 44,
                      minHeight: 44,
                    ),
                    alignment: Alignment.centerLeft,
                    icon: const FaIcon(
                      FontAwesomeIcons.chevronLeft,
                      size: 18,
                      color: YakkuPalette.Ink,
                    ),
                  ),
                  if (widget.title != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: SizedBox(
                        width: double.infinity,
                        child: Text(
                          widget.title!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: YakkuPalette.Ink,
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.8,
                          ),
                        ),
                      ),
                    ),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Center check / fun / custom previews (personality already centers).
                          Align(
                            alignment: Alignment.topCenter,
                            child: widget.preview,
                          ),
                          const SizedBox(height: AppSpacing.xxl),
                          _StoryButton(
                            busy: _busy == _instagramStory,
                            onPressed: _busy == null ? _onStoryTap : null,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          const StoryPrivacyNote(),
                        ],
                      ),
                    ),
                  ),
                  // Footer: destinations stay pinned to the bottom of the screen.
                  const SizedBox(height: AppSpacing.xxl),
                  ShareDestinationRow(
                    busy: _busy,
                    destinations: _destinations,
                    onTap: _busy == null ? _share : null,
                  ),
                ],
              ),
            ),
          ),
          // One-shot celebration, only for a freshly created card.
          if (widget.celebrate) const Positioned.fill(child: ConfettiBurst()),
        ],
      ),
    );
  }
}

class _StoryButton extends StatelessWidget {
  const _StoryButton({required this.busy, required this.onPressed});

  final bool busy;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(999)),
        boxShadow: [BoxShadow(color: YakkuPalette.Ink, offset: Offset(0, 4))],
      ),
      // No fixed height: 54 is only the minimum, so the button grows when the
      // label wraps to a second line (narrow screen / large font).
      child: SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(54),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            backgroundColor: YakkuPalette.Raspberry,
            disabledBackgroundColor: YakkuPalette.Raspberry.withValues(
              alpha: 0.6,
            ),
            foregroundColor: YakkuPalette.white,
            disabledForegroundColor: YakkuPalette.white,
            elevation: 0,
            shadowColor: Colors.transparent,
            side: const BorderSide(
              color: YakkuPalette.Ink,
              width: AppBorderStyles.width,
            ),
            shape: const StadiumBorder(),
          ),
          child: busy
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: YakkuPalette.white,
                  ),
                )
              : const Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    FaIcon(FontAwesomeIcons.instagram, size: 24),
                    SizedBox(width: 10),
                    // Flexible so the label wraps instead of overflowing.
                    Flexible(
                      child: Text(
                        'Share to Instagram Story',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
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

/// "🔒 Only you see your guess."
class StoryPrivacyNote extends StatelessWidget {
  const StoryPrivacyNote({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.lock_outline_rounded, size: 14, color: YakkuPalette.Ink),
          SizedBox(width: 6),
          Text(
            'Friends see the question. Never your guess.',
            style: TextStyle(
              color: YakkuPalette.Ink,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
