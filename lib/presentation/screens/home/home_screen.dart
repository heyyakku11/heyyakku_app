import 'package:flutter/material.dart';
import 'package:yakku/core/network/dio_error_mapper.dart';
import 'package:yakku/data/models/home/fun_card_group.dart';
import 'package:yakku/data/models/home/mirror_check.dart';
import 'package:yakku/data/repositories/check_api_repository.dart';
import 'package:yakku/data/repositories/home_repository.dart';
import 'package:yakku/presentation/app_scope.dart';
import 'package:yakku/presentation/dashboard.dart';
import 'package:yakku/presentation/screens/community/community_placeholder.dart';
import 'package:yakku/presentation/screens/home/widgets/home_feed_body.dart';
import 'package:yakku/presentation/screens/home/widgets/home_feed_skeleton.dart';
import 'package:yakku/presentation/screens/home/widgets/home_feed_tabs.dart';
import 'package:yakku/presentation/screens/splash_overlay.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  CheckApiRepository? _checkApi;
  HomeRepository? _home;
  bool? _wasLoggedIn;

  /// Whether the splash still hides this screen.
  bool? _covered;

  List<MirrorCheck> _checks = const [];
  List<FunCardGroup> _funGroups = const [];
  bool _loading = true;
  String? _error;
  HomeFeedTab _tab = HomeFeedTab.friends;
  final PageController _pageController = PageController();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scope = AppScope.of(context);
    final home = scope.home;
    if (!identical(_home, home)) {
      _home?.removeListener(_load);
      _home = home..addListener(_load);
    }

    if (!identical(_checkApi, scope.checkApi)) {
      _checkApi?.removeListener(_load);
      _checkApi = scope.checkApi..addListener(_load);
    }

    // Reload when the user signs in or out (their made checks change), and
    // when the splash lifts.
    final loggedIn = scope.authController.isLoggedIn;
    final covered = SplashCover.of(context);
    if (_wasLoggedIn != loggedIn || _covered != covered) {
      _wasLoggedIn = loggedIn;
      _covered = covered;
      _load();
    }
  }

  @override
  void dispose() {
    _checkApi?.removeListener(_load);
    _home?.removeListener(_load);
    _pageController.dispose();
    super.dispose();
  }

  /// Tapping a tab slides the content across with the same easing as the pill.
  void _selectTab(HomeFeedTab tab) {
    if (tab == _tab) return;
    setState(() => _tab = tab);
    DashboardTabs.friendsTabActive.value = tab == HomeFeedTab.friends;
    _pageController.animateToPage(
      tab.index,
      duration: HomeFeedTabs.slideDuration,
      curve: HomeFeedTabs.slideCurve,
    );
  }

  Future<void> _refresh() => _load();

  void _apply(HomeChecks data) {
    _checks = [for (final check in data.checks) MirrorCheck.fromCheck(check)];
    _funGroups = [
      for (final type in data.funTypes)
        FunCardGroup(
          typeId: type.typeId,
          name: type.name,
          totalCount: type.totalCount,
          cards: [
            for (final card in type.cards)
              MirrorCheck.fromCheck(card, isFun: true),
          ],
        ),
    ];
  }

  Future<void> _load() async {
    final home = _home;
    if (home == null) return;
    final covered = _covered ?? false;

    // Show what is already on the device right away, then refresh from the API.
    // This is also how a card the user just made leaves the feed at once.
    final cached = await home.cachedHome();
    if (!mounted) return;
    if (cached != null) {
      setState(() {
        _apply(cached);
        _loading = false;
      });
    }
    // Behind the splash only the saved copy is shown.
    if (covered) return;

    try {
      final data = await home.refreshHome(loggedIn: _wasLoggedIn ?? false);
      if (!mounted) return;
      setState(() {
        _apply(data);
        _error = null;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = DioErrorMapper.map(
          error,
          fallback: 'Could not load checks. Pull down to retry.',
        ).message;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            HomeBrandHeader(onProfileTap: DashboardTabs.showProfile),
            HomeFeedTabs(value: _tab, onChanged: _selectTab),
            Expanded(
              child: PageView(
                controller: _pageController,
                // Swiping changes the tab too, and the pill follows.
                onPageChanged: (index) {
                  final tab = HomeFeedTab.values[index];
                  setState(() => _tab = tab);
                  DashboardTabs.friendsTabActive.value =
                      tab == HomeFeedTab.friends;
                },
                children: [
                  KeepAlivePage(
                    child: RefreshIndicator(
                      onRefresh: _refresh,
                      child: _loading
                          ? const HomeFeedSkeleton()
                          : HomeFeedBody(
                              mirrorChecks: _checks,
                              funGroups: _funGroups,
                              errorMessage: _checks.isEmpty ? _error : null,
                            ),
                    ),
                  ),
                  // Community is not open yet: the same preview as its own tab,
                  // without the heading (the home header is already above).
                  KeepAlivePage(
                    child: CommunityPlaceholder(
                      showTitle: false,
                      isActive: _tab == HomeFeedTab.community,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
