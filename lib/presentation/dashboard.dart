import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:yakku/core/constants/app_layout.dart';
import 'package:yakku/core/storage/account_settings_store.dart';
import 'package:yakku/core/theme/app_fonts.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/presentation/widgets/app_toast.dart';
import 'package:yakku/core/network/dio_error_mapper.dart';
import 'package:yakku/presentation/app_scope.dart';
import 'package:yakku/presentation/screens/create/create_screen.dart';
import 'package:yakku/presentation/screens/community/community_placeholder.dart';
import 'package:yakku/presentation/screens/home/home_screen.dart';
import 'package:yakku/data/models/notification/app_notification.dart';
import 'package:yakku/presentation/screens/inbox/inbox_screen.dart';
import 'package:yakku/presentation/screens/inbox/open_notification_target.dart';
import 'package:yakku/presentation/screens/profile/profile_screen.dart';
import 'package:yakku/presentation/screens/splash_overlay.dart';
import 'package:yakku/presentation/ui/ui.dart';

/// Lets screens pushed above the dashboard ask it to switch tab.
abstract final class DashboardTabs {
  static final ValueNotifier<int?> _request = ValueNotifier<int?>(null);

  /// Brings the Home tab to the front (call after popping back to the dashboard).
  static void showHome() => _request.value = 0;

  /// Brings the Profile tab to the front (the avatar in the Home header uses this).
  static void showProfile() => _request.value = 3;

  /// Whether Home is showing its Friends part (not Community). The Home
  /// screen keeps this up to date; the create button is only offered on Friends.
  static final ValueNotifier<bool> friendsTabActive = ValueNotifier<bool>(true);
}

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> with WidgetsBindingObserver {
  static const _homeNavIndex = 0;
  static const _activityNavIndex = 1;
  static const _communityNavIndex = 2;
  static const _profileNavIndex = 3;

  int _navIndex = 0;
  late final PageController _pageController;
  bool _notificationPromptStarted = false;

  /// True once the dashboard has been seen and its requests have started.
  bool _started = false;

  /// Unread notifications, shown as a badge on the Activity tab.
  int _unreadCount = 0;
  StreamSubscription<RemoteMessage>? _pushSub;
  StreamSubscription<RemoteMessage>? _pushOpenedSub;
  Listenable? _readChanges;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _pageController = PageController();
    DashboardTabs._request.addListener(_onTabRequest);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Runs again when the splash lifts.
    if (_started || SplashCover.of(context)) return;
    _started = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => _startRequests());
  }

  void _startRequests() {
    if (!mounted) return;
    final scope = AppScope.of(context);
    if (scope.authController.isLoggedIn) {
      unawaited(scope.plans.refresh());
      unawaited(scope.askBackInbox.start());
    }
    _syncDeviceAndNotifications();
    // Also loads the personality card.
    _listenForUnread();
  }

  void _onTabRequest() {
    final index = DashboardTabs._request.value;
    if (index == null || !mounted) return;
    DashboardTabs._request.value = null;
    _onNavTap(index);
  }

  Future<void> _syncDeviceAndNotifications() async {
    if (!mounted || _notificationPromptStarted) return;
    _notificationPromptStarted = true;

    final scope = AppScope.of(context);
    final registration = scope.deviceRegistration;

    try {
      final shouldPrompt = await registration.shouldPromptForPermission();
      if (!mounted) return;

      if (!shouldPrompt) {
        registration.syncDeviceInBackground();
        return;
      }

      // Ask the OS directly — no in-app permission dialog.
      final granted = await registration.applyAllowChoice();
      if (!mounted) return;

      // First answer also drives ask-back; Settings can change them later.
      try {
        final permissions = await scope.userRemote.updatePermissions(
          allowAskBack: granted,
          pushNotification: granted,
        );
        await AccountSettingsStore().savePermissions(permissions);
      } catch (_) {
        // Settings can still be changed later; don't block the user.
      }
    } catch (error) {
      if (!mounted) return;
      final message = DioErrorMapper.map(
        error,
        fallback: 'Could not save notification preference',
      ).message;
      AppToast.show(message);
    }
  }

  /// Keeps the Activity badge fresh: on start, on sign-in/out, when the app
  /// returns to the foreground, and when a push arrives while it is open.
  void _listenForUnread() {
    if (!mounted) return;
    AppScope.of(context).authController.addListener(_refreshUnread);
    try {
      // A card's results being opened reads its notifications.
      _readChanges = AppScope.of(context).notifications.readChanges
        ..addListener(_refreshUnread);
    } catch (_) {
      // The badge still refreshes on resume and on push.
    }
    try {
      _pushSub = FirebaseMessaging.onMessage.listen((_) => _refreshUnread());
      // A tap on a push while the app is in the background...
      _pushOpenedSub = FirebaseMessaging.onMessageOpenedApp.listen(
        _openFromPush,
      );
      // ...or the push that launched the app from a closed state.
      FirebaseMessaging.instance.getInitialMessage().then((message) {
        if (message != null) _openFromPush(message);
      });
    } catch (_) {
      // Firebase is optional here; the badge still refreshes on resume.
    }
    _refreshUnread();
  }

  /// Tapping a push opens the results (or progress) screen of the card it is
  /// about: the payload carries `screen`, `contentType` (poll|check|personality)
  /// and `contentId`.
  void _openFromPush(RemoteMessage message) {
    if (!mounted) return;
    final scope = AppScope.of(context);
    if (!scope.authController.isLoggedIn) return;

    final data = message.data;

    final notificationId = data['notificationId']?.toString();
    if (notificationId != null && notificationId.isNotEmpty) {
      scope.activity
          .markRead(notificationId)
          .then((_) {
            _refreshUnread();
          })
          .catchError((_) {});
    }

    // Prefer structured target fields when present; fall back to flat push keys.
    final target = NotificationTarget.tryParse({
      'screen': data['screen'],
      'conversationId': data['conversationId'],
      'contentId': data['contentId'],
      'contentType': data['contentType'],
    });
    if (target == null) {
      // No destination attached: land on the Activity tab instead.
      _onNavTap(_activityNavIndex);
      return;
    }
    openNotificationTarget(context, target);
  }

  Future<void> _refreshUnread() async {
    if (!mounted) return;
    final scope = AppScope.of(context);
    if (!scope.authController.isLoggedIn) {
      if (_unreadCount != 0) setState(() => _unreadCount = 0);
      return;
    }
    // A push or coming back to the app may mean a friend voted: keep the
    // personality card current on every screen that shows it.
    unawaited(scope.personalityCards.refresh());
    try {
      final count = await scope.activity.unreadCount();
      if (!mounted) return;
      // Nothing is unread while the user is reading the Activity tab's list.
      if (count != _unreadCount) setState(() => _unreadCount = count);
    } catch (_) {
      // Keep the last known count.
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _started) _refreshUnread();
  }

  @override
  void dispose() {
    DashboardTabs._request.removeListener(_onTabRequest);
    WidgetsBinding.instance.removeObserver(this);
    _pushSub?.cancel();
    _pushOpenedSub?.cancel();
    _readChanges?.removeListener(_refreshUnread);
    _pageController.dispose();
    super.dispose();
  }

  void _openCreateSheet() {
    showCreatePollSheet(context);
  }

  /// Leaving the Activity tab reads every unread notification.
  void _markActivityReadOnExit(int nextNavIndex) {
    if (_navIndex != _activityNavIndex || nextNavIndex == _activityNavIndex) {
      return;
    }
    final scope = AppScope.of(context);
    if (!scope.authController.isLoggedIn) return;
    if (_unreadCount != 0) setState(() => _unreadCount = 0);
    scope.activity.markAllRead().catchError((_) {
      // Best effort: they stay unread and are read on the next exit.
    });
  }

  void _onPageChanged(int index) {
    _markActivityReadOnExit(index);
    setState(() => _navIndex = index);
  }

  void _onNavTap(int index) {
    if (index == _navIndex) return;
    _markActivityReadOnExit(index);
    setState(() => _navIndex = index);
    _pageController.jumpToPage(index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        onPageChanged: _onPageChanged,
        children: [
          const HomeScreen(),
          InboxScreen(onAskSomething: () => _onNavTap(_homeNavIndex)),
          CommunityPlaceholder(isActive: _navIndex == _communityNavIndex),
          ProfileScreen(isActive: _navIndex == _profileNavIndex),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: _navIndex == _homeNavIndex
          ? ValueListenableBuilder<bool>(
              valueListenable: DashboardTabs.friendsTabActive,
              builder: (context, friends, _) => friends
                  ? AppFloatingButton(onPressed: _openCreateSheet)
                  : const SizedBox.shrink(),
            )
          : null,
      bottomNavigationBar: _BottomBar(
        currentIndex: _navIndex,
        showActivityDot: _unreadCount > 0,
        onTap: _onNavTap,
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.currentIndex,
    required this.showActivityDot,
    required this.onTap,
  });

  final int currentIndex;
  final bool showActivityDot;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: YakkuPalette.Line)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: AppLayout.bottomNavHeight,
          child: Row(
            children: [
              // Outline icons only — selected state is color, not a filled glyph.
              _NavItem(
                label: 'Home',
                icon: Icons.home_outlined,
                selected: currentIndex == 0,
                onTap: () => onTap(0),
              ),
              _NavItem(
                label: 'Activity',
                icon: Icons.notifications_none_outlined,
                selected: currentIndex == 1,
                showDot: showActivityDot,
                onTap: () => onTap(1),
              ),
              _NavItem(
                label: 'Community',
                icon: Icons.people_outline,
                selected: currentIndex == 2,
                onTap: () => onTap(2),
              ),
              _NavItem(
                label: 'You',
                icon: Icons.person_outline,
                selected: currentIndex == 3,
                onTap: () => onTap(3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.showDot = false,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final bool showDot;
  final VoidCallback onTap;

  // The Material defaults.
  static const double _iconSize = 24;
  static const double _labelSize = 12;

  @override
  Widget build(BuildContext context) {
    final color = selected ? YakkuPalette.Raspberry : YakkuPalette.Muted;
    return Expanded(
      child: InkResponse(
        onTap: onTap,
        radius: 40,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Badge(
              isLabelVisible: showDot,
              smallSize: 9,
              backgroundColor: YakkuPalette.Dot,
              child: Icon(icon, color: color, size: _iconSize),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontFamily: AppFonts.sans,
                fontSize: _labelSize,
                color: color,
                fontWeight: selected
                    ? AppFontWeights.bold
                    : AppFontWeights.medium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
