import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:yakku/core/device/device_metadata_provider.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/data/datasources/app_remote_data_source.dart';
import 'package:yakku/data/models/app/app_version_check_data.dart';
import 'package:yakku/presentation/screens/force_update_screen.dart';
import 'package:yakku/presentation/ui/text/yakku_logo.dart';

/// Branded splash shown over the app right after the native splash screen.
///
/// Two separate animations:
/// 1. Intro (1.6 s), every launch: in the centre of the screen "Yakkü" winks
///    and turns into "Yakku.", and stays there.
/// 2. Glide (1 s), every launch: the logo shrinks while it moves diagonally to
///    the top left, where the first intro slide draws its header logo.
///
/// The version check runs in parallel with the intro, and the glide waits for
/// both. If `forceUpdate` → [ForceUpdateScreen] with no glide; else reveal the
/// app. The app never peeks through before that decision.
class SplashOverlay extends StatefulWidget {
  const SplashOverlay({
    super.key,
    required this.child,
    this.appRemote,
    this.metadataProvider,
    this.freezeAfterIntro = false,
  });

  /// Holds the splash after the intro until it is tapped, to look at it while
  /// working on it.
  final bool freezeAfterIntro;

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
    with TickerProviderStateMixin {
  /// The eyes are held still for a moment so the start is seen.
  static const _introHold = 0.25;

  late final AnimationController _intro;
  late final AnimationController _glide;

  bool _frozen = false;
  bool _versionChecked = false;
  AppVersionCheckData? _version;
  _AfterSplash _afterSplash = _AfterSplash.pending;

  @override
  void initState() {
    super.initState();
    _frozen = widget.freezeAfterIntro;
    _intro = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..addStatusListener(_onStatus);
    _glide = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..addStatusListener(_onStatus);
    // Starting after the first frame keeps app start-up from eating into it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _intro.forward();
    });
    _checkVersion();
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && mounted) _finishSplashIfReady();
  }

  /// Lets a frozen splash carry on.
  void _unfreeze() {
    if (!_intro.isCompleted) return;
    _frozen = false;
    _finishSplashIfReady();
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
      final metadata =
          await (widget.metadataProvider ?? DeviceMetadataProvider()).collect();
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

  /// Intro first, then the glide; only then leave for the app. A forced update
  /// skips the glide.
  void _finishSplashIfReady() {
    if (!_intro.isCompleted || _frozen || !_versionChecked || !mounted) return;
    if (_afterSplash != _AfterSplash.pending) return;
    final needsForceUpdate = _version?.forceUpdate == true;
    if (!needsForceUpdate && !_glide.isCompleted) {
      if (!_glide.isAnimating) _glide.forward();
      return;
    }

    setState(() {
      _afterSplash = needsForceUpdate
          ? _AfterSplash.forceUpdate
          : _AfterSplash.app;
    });
  }

  @override
  void dispose() {
    _intro.dispose();
    _glide.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final child = widget.child ?? const SizedBox.shrink();

    if (_afterSplash == _AfterSplash.forceUpdate) {
      return ForceUpdateScreen(
        message: _version?.message ?? '',
        storeUrl: _version?.storeUrl ?? '',
      );
    }

    // The app stays mounted underneath so the first frame after splash is
    // warm, but fully covered until the gate resolves.
    return Stack(
      fit: StackFit.expand,
      children: [
        SplashCover(
          covering: _afterSplash == _AfterSplash.pending,
          child: child,
        ),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          switchInCurve: Curves.easeOut,
          switchOutCurve: Curves.easeIn,
          child: _afterSplash == _AfterSplash.pending
              ? _splash()
              : const SizedBox.shrink(),
        ),
      ],
    );
  }

  Widget _splash() {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      key: const ValueKey('splash'),
      value: SystemUiOverlayStyle.dark,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _unfreeze,
        child: ColoredBox(
          color: YakkuPalette.cream,
          child: LayoutBuilder(
            builder: (context, constraints) => AnimatedBuilder(
              animation: Listenable.merge([_intro, _glide]),
              builder: (context, _) => _logo(context, constraints.biggest),
            ),
          ),
        ),
      ),
    );
  }

  /// The logo in the middle of the screen. The glide moves it to where the
  /// intro header draws it (see `OnboardingScreen`).
  Widget _logo(BuildContext context, Size screen) {
    final bigSize = (screen.width * 0.23).clamp(48.0, 96.0);
    final big = YakkuLogo.sizeFor(bigSize);
    final glide = Curves.easeInOutCubic.transform(_glide.value);
    final position = Offset.lerp(
      Offset((screen.width - big.width) / 2, (screen.height - big.height) / 2),
      Offset(22, MediaQuery.paddingOf(context).top + 18),
      glide,
    )!;

    return Stack(
      children: [
        Positioned(
          left: position.dx,
          top: position.dy,
          child: YakkuLogo(
            fontSize: bigSize + (40 - bigSize) * glide,
            progress: ((_intro.value - _introHold) / (1 - _introHold)).clamp(
              0.0,
              1.0,
            ),
          ),
        ),
      ],
    );
  }
}

/// Tells the screens under [SplashOverlay] whether it still hides them, so
/// they can hold their entrance animations until they are seen.
class SplashCover extends InheritedWidget {
  const SplashCover({super.key, required this.covering, required super.child});

  final bool covering;

  /// False where there is no splash above [context].
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SplashCover>()?.covering ??
      false;

  @override
  bool updateShouldNotify(SplashCover old) => old.covering != covering;
}
