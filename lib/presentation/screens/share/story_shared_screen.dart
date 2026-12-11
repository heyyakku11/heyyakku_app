import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:yakku/core/constants/app_limits.dart';
import 'package:yakku/core/network/dio_error_mapper.dart';
import 'package:yakku/core/share/share_payload.dart';
import 'package:yakku/core/share/share_platform_adapter.dart';
import 'package:yakku/core/storage/account_settings_store.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/presentation/app_scope.dart';
import 'package:yakku/presentation/screens/share/share_destinations.dart';
import 'package:yakku/presentation/ui/text/app_text_styles.dart';
import 'package:yakku/presentation/widgets/app_toast.dart';

/// Shown after the user opens Instagram to post the card to their Story.
class StorySharedScreen extends StatefulWidget {
  const StorySharedScreen({
    super.key,
    required this.buildPayload,
    this.minVotes = AppLimits.minVotesToReveal,
    this.closesIn = const Duration(hours: 24),
    this.destinations = standardShareDestinations,
  });

  final SharePayload Function() buildPayload;
  final int minVotes;
  final Duration closesIn;

  /// The "Share with more friends" buttons.
  final List<ShareDestination> destinations;

  @override
  State<StorySharedScreen> createState() => _StorySharedScreenState();
}

class _StorySharedScreenState extends State<StorySharedScreen> {
  static const _green = Color(0xFF1F5A3A);
  static const _greenTint = Color(0xFFDDF3E4);

  // Push notification state for the current device.
  bool _pushAllowed = false;
  bool _pushReady = false;
  bool _pushUpdating = false;

  final _localSettings = AccountSettingsStore();

  SharePlatformAdapter? _busy;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadPushSetting();
    });
  }

  int get _votes =>
      widget.minVotes > 0 ? widget.minVotes : AppLimits.minVotesToReveal;

  String get _closesLabel {
    final hours = widget.closesIn.inHours;
    return hours >= 1 ? '${hours}h' : '${widget.closesIn.inMinutes}m';
  }

  String get _closesText {
    final hours = widget.closesIn.inHours;

    if (hours >= 1) {
      return 'Closes in $hours ${hours == 1 ? 'hour' : 'hours'}';
    }

    final minutes = widget.closesIn.inMinutes;
    return 'Closes in $minutes ${minutes == 1 ? 'minute' : 'minutes'}';
  }

  // Load current device push notification setting.
  Future<void> _loadPushSetting() async {
    try {
      final saved = await _localSettings.readPushAllowed();

      if (!mounted) return;

      if (saved != null) {
        setState(() {
          _pushAllowed = saved;
          _pushReady = true;
        });
        return;
      }

      final device = await AppScope.of(
        context,
      ).deviceRegistration.loadCurrentDevice();

      await _localSettings.savePushAllowed(device.isPushAllowed);

      if (!mounted) return;

      setState(() {
        _pushAllowed = device.isPushAllowed;
        _pushReady = true;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _pushReady = true;
      });

      _showError(error, fallback: 'Could not load notification setting');
    }
  }

  // Enable push notifications for the current device.
  Future<void> _setPushAllowed() async {
    if (_pushUpdating || _pushAllowed) return;

    setState(() {
      _pushUpdating = true;
    });

    try {
      final updated = await AppScope.of(
        context,
      ).deviceRegistration.setPushAllowed(true);

      await _localSettings.savePushAllowed(updated.isPushAllowed);

      // Synchronize account-level push notification permission.
      // This is best-effort, matching SettingsScreen.
      try {
        if (mounted) {
          await AppScope.of(context).userRemote.updatePermissions(
            pushNotification: updated.isPushAllowed,
          );
        }
      } catch (_) {
        // Device registration succeeded.
        // Account permission synchronization can be retried separately.
      }

      if (!mounted) return;

      setState(() {
        _pushAllowed = updated.isPushAllowed;
      });
    } catch (error) {
      if (!mounted) return;

      _showError(error, fallback: 'Could not enable notifications');
    } finally {
      if (mounted) {
        setState(() {
          _pushUpdating = false;
        });
      }
    }
  }

  void _showError(Object error, {required String fallback}) {
    final message = DioErrorMapper.map(error, fallback: fallback).message;

    AppToast.show(message);
  }

  Future<void> _share(SharePlatformAdapter adapter) async {
    if (_busy != null) return;

    setState(() => _busy = adapter);

    try {
      await runShare(adapter, widget.buildPayload);
    } finally {
      if (mounted) {
        setState(() => _busy = null);
      }
    }
  }

  void _done() {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: YakkuPalette.cream,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 36, 22, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 66,
                height: 66,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _greenTint,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const FaIcon(
                  FontAwesomeIcons.check,
                  size: 22,
                  color: _green,
                ),
              ),

              const SizedBox(height: 22),

              Text(
                'Shared. Answers are on the way.',
                style: AppTextStyles.brand(
                  fontSize: 38,
                  color: YakkuPalette.Ink,
                ),
              ),

              const SizedBox(height: 20),

              _ClosesCard(
                label: _closesLabel,
                title: _closesText,
                body: 'Keep sharing. Results show only after $_votes votes.',
              ),

              const SizedBox(height: 14),

              const _SharedRow(label: 'Instagram Story'),

              // Show Ping Me only when push status is loaded
              // and notifications are currently disabled.
              if (_pushReady && !_pushAllowed) ...[
                const SizedBox(height: 14),
                PingMeCard(
                  isLoading: _pushUpdating,
                  isPinged: false,
                  onPing: _setPushAllowed,
                ),
              ],

              const SizedBox(height: 28),

              const Center(
                child: Text(
                  'Share with more friends',
                  style: TextStyle(
                    color: YakkuPalette.Ink,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              ShareDestinationRow(
                destinations: widget.destinations,
                busy: _busy,
                onTap: _busy == null ? _share : null,
              ),

              const Spacer(),

              SizedBox(
                width: double.infinity,
                height: 58,
                child: FilledButton(
                  onPressed: _done,
                  style: FilledButton.styleFrom(
                    backgroundColor: YakkuPalette.Raspberry,
                    foregroundColor: YakkuPalette.white,
                    shape: const StadiumBorder(),
                  ),
                  child: const Text(
                    'Done',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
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

/// The dark card showing when the shared card closes.
class _ClosesCard extends StatelessWidget {
  const _ClosesCard({
    required this.label,
    required this.title,
    required this.body,
  });

  final String label;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: YakkuPalette.Ink,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: YakkuPalette.Gold, width: 3),
            ),
            child: Text(
              label,
              style: const TextStyle(
                color: YakkuPalette.Gold,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: YakkuPalette.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  body,
                  style: TextStyle(
                    color: YakkuPalette.white.withValues(alpha: 0.75),
                    fontSize: 12.5,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Instagram Story shared confirmation row.
class _SharedRow extends StatelessWidget {
  const _SharedRow({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
      decoration: BoxDecoration(
        color: YakkuPalette.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: YakkuPalette.roseBorder),
      ),
      child: Row(
        children: [
          const FaIcon(
            FontAwesomeIcons.check,
            size: 13,
            color: _StorySharedScreenState._green,
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: YakkuPalette.Ink,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: _StorySharedScreenState._greenTint,
              borderRadius: BorderRadius.circular(999),
            ),
            child: const Text(
              'Shared',
              style: TextStyle(
                color: _StorySharedScreenState._green,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PingMeCard extends StatelessWidget {
  final bool isLoading;
  final bool isPinged;
  final Future<void> Function() onPing;

  const PingMeCard({
    super.key,
    required this.isLoading,
    required this.isPinged,
    required this.onPing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEBF0),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color(0xFFF1CAD6), width: 1),
      ),
      child: Row(
        children: [
          Container(
            height: 50,
            width: 50,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.notifications_none_rounded,
              color: YakkuPalette.Raspberry,
              size: 26,
            ),
          ),

          const SizedBox(width: 12),

          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "Don't miss what they say",
                  style: TextStyle(
                    fontSize: 14,
                    height: 1,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF29252A),
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Answers, reasons, replies.',
                  style: TextStyle(fontSize: 12, color: Color(0xFF777078)),
                ),
              ],
            ),
          ),

          const SizedBox(width: 12),

          OutlinedButton(
            onPressed: (isLoading || isPinged) ? null : onPing,
            style: OutlinedButton.styleFrom(
              backgroundColor: YakkuPalette.white,
              foregroundColor: YakkuPalette.Raspberry,
              side: const BorderSide(color: YakkuPalette.Raspberry, width: 1.3),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              shape: const StadiumBorder(),
            ),
            child: Text(
              'Ping me',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
