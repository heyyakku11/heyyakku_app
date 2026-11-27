import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:yakku/core/device/device_metadata_provider.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/data/datasources/app_remote_data_source.dart';
import 'package:yakku/data/models/app/app_version_check_data.dart';
import 'package:yakku/presentation/screens/force_update_screen.dart';
import 'package:yakku/presentation/ui/ui.dart';

/// Branded splash shown over the app right after the native splash screen.
///
/// Sequence:
/// 1. Play the Yakku splash animation (version check runs in parallel).
/// 2. When both finish: if `forceUpdate` → [ForceUpdateScreen]; else reveal
///    the app. The app never peeks through before that decision.
class SplashOverlay extends StatefulWidget {
  const SplashOverlay({
    super.key,
    required this.child,
    this.appRemote,
    this.metadataProvider,
  });

  final Widget? child;

  /// Public app version client. When null, the version gate is skipped.
  final AppRemoteDataSource? appRemote;

  /// Supplies platform + installed semver for the version check.
  final DeviceMetadataProvider? metadataProvider;

  @override
  State<SplashOverlay> createState() => _SplashOverlayState();
}

enum _AfterSplash { pending, app, forceUpdate }

class _SplashOverlayState extends State<SplashOverlay>
    with SingleTickerProviderStateMixin {
  static const _total = Duration(milliseconds: 3300);

  late final AnimationController _controller;

  bool _animationDone = false;
  bool _versionChecked = false;
  AppVersionCheckData? _version;
  _AfterSplash _afterSplash = _AfterSplash.pending;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: _total)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          _animationDone = true;
          _finishSplashIfReady();
        }
      })
      ..forward();
    _checkVersion();
  }

  Future<void> _checkVersion() async {
    final remote = widget.appRemote;
    if (remote == null) {
      if (kDebugMode) {
        debugPrint('[APP] Version check skipped: no AppRemoteDataSource');
      }
      _markVersionChecked();
      return;
    }

    try {
      final metadata = await (widget.metadataProvider ?? DeviceMetadataProvider())
          .collect();
      final platform = metadata.platform.trim().toLowerCase();
      final version = metadata.appVersion?.trim() ?? '';
      if (kDebugMode) {
        debugPrint(
          '[APP] Version check request platform=$platform version=$version',
        );
      }
      if (version.isEmpty || (platform != 'android' && platform != 'ios')) {
        if (kDebugMode) {
          debugPrint(
            '[APP] Version check skipped: unsupported platform "$platform"',
          );
        }
        _markVersionChecked();
        return;
      }

      final result = await remote.checkVersion(
        platform: platform,
        version: version,
      );
      if (!mounted) return;
      _version = result;
      if (kDebugMode) {
        debugPrint(
          '[APP] Version check result forceUpdate=${result.forceUpdate} '
          'updateRequired=${result.updateRequired} '
          'min=${result.minSupportedVersion} latest=${result.latestVersion}',
        );
      }
    } catch (error) {
      // Offline / API failure must not trap the user on splash.
      if (kDebugMode) {
        debugPrint('[APP] Version check skipped after error: $error');
      }
    } finally {
      _markVersionChecked();
    }
  }

  void _markVersionChecked() {
    if (!mounted) return;
    _versionChecked = true;
    _finishSplashIfReady();
  }

  /// Splash plays fully first; only then leave for force-update or the app.
  void _finishSplashIfReady() {
    if (!_animationDone || !_versionChecked || !mounted) return;
    if (_afterSplash != _AfterSplash.pending) return;

    final needsForceUpdate = _version?.forceUpdate == true;
    setState(() {
      _afterSplash =
          needsForceUpdate ? _AfterSplash.forceUpdate : _AfterSplash.app;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final child = widget.child ?? const SizedBox.shrink();

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 280),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      child: switch (_afterSplash) {
        _AfterSplash.forceUpdate => KeyedSubtree(
          key: const ValueKey('force-update'),
          child: ForceUpdateScreen(
            message: _version?.message ?? '',
            storeUrl: _version?.storeUrl ?? '',
          ),
        ),
        _AfterSplash.app => KeyedSubtree(
          key: const ValueKey('app'),
          child: child,
        ),
        _AfterSplash.pending => KeyedSubtree(
          key: const ValueKey('splash'),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Keep the app mounted underneath so the first frame after
              // splash is warm, but fully covered until the gate resolves.
              child,
              ColoredBox(
                color: YakkuPalette.primary,
                child: Center(child: _Wordmark(progress: _controller)),
              ),
            ],
          ),
        ),
      },
    );
  }
}

class _Wordmark extends StatelessWidget {
  const _Wordmark({required this.progress});

  final Animation<double> progress;

  static const _letters = ['Y', 'a', 'k', 'k', 'u'];
  static final _style = AppTextStyles.brand(
    fontSize: 80.64,
    color: YakkuPalette.white,
  );

  // Phase fractions are of the 2.3s intro; _k rescales them to the full timeline
  // (intro + 1s hold + fade).
  static const _k = 2300 / 3300;

  // Letters stagger across 0.05-0.55 of the intro, each lasting 0.2.
  static const _letterStart = 0.05;
  static const _letterStep = 0.075;
  static const _letterSpan = 0.2;

  // Dot drops after the last letter lands.
  static const _dotStart = 0.5;
  static const _dotEnd = 0.85;
  static const _dropHeight = 200.0;

  @override
  Widget build(BuildContext context) {
    final dotDrop = CurvedAnimation(
      parent: progress,
      curve: const Interval(
        _dotStart * _k,
        _dotEnd * _k,
        curve: Curves.bounceOut,
      ),
    );
    final dotAppear = CurvedAnimation(
      parent: progress,
      curve: const Interval(_dotStart * _k, (_dotStart + 0.05) * _k),
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 0; i < _letters.length; i++)
          _PopLetter(
            letter: _letters[i],
            style: _style,
            animation: CurvedAnimation(
              parent: progress,
              curve: Interval(
                (_letterStart + i * _letterStep) * _k,
                (_letterStart + i * _letterStep + _letterSpan) * _k,
                curve: Curves.easeOutBack,
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.only(left: 4.3, bottom: 6),
          child: AnimatedBuilder(
            animation: progress,
            builder: (context, child) {
              return Opacity(
                opacity: dotAppear.value.clamp(0.0, 1.0),
                child: Transform.translate(
                  offset: Offset(0, -_dropHeight * (1 - dotDrop.value)),
                  child: child,
                ),
              );
            },
            child: const DecoratedBox(
              decoration: BoxDecoration(
                color: YakkuPalette.Gold,
                shape: BoxShape.circle,
              ),
              child: SizedBox(width: 15.84, height: 15.84),
            ),
          ),
        ),
      ],
    );
  }
}

class _PopLetter extends StatelessWidget {
  const _PopLetter({
    required this.letter,
    required this.style,
    required this.animation,
  });

  final String letter;
  final TextStyle style;
  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final t = animation.value;
        return Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, 16 * (1 - t)),
            child: Transform.scale(
              scale: t,
              alignment: Alignment.bottomCenter,
              child: child,
            ),
          ),
        );
      },
      child: Text(letter, style: style),
    );
  }
}
