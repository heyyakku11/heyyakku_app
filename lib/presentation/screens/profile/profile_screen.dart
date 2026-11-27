import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:yakku/core/router/app_routes.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/core/auth/auth_controller.dart';
import 'package:yakku/core/profile/avatar_preferences.dart';
import 'package:yakku/data/models/plans/yakku_plan.dart';
import 'package:yakku/data/models/user/user_profile_response.dart';
import 'package:yakku/presentation/app_scope.dart';
import 'package:yakku/presentation/auth/open_sign_up.dart';
import 'package:yakku/presentation/screens/create/create_screen.dart';
import 'package:yakku/presentation/screens/personality/personality_navigation.dart';
import 'package:yakku/presentation/screens/profile/draft_screen.dart';
import 'package:yakku/presentation/screens/profile/my_cards_screen.dart';
import 'package:yakku/presentation/screens/profile/saved_polls_screen.dart';
import 'package:yakku/presentation/screens/profile/edit_profile_screen.dart';
import 'package:yakku/presentation/screens/profile/settings_screen.dart';
import 'package:yakku/presentation/screens/profile/widgets/profile_avatar.dart';
import 'package:yakku/presentation/screens/profile/widgets/profile_personality_card.dart';
import 'package:yakku/presentation/screens/profile/widgets/profile_plan_card.dart';
import 'package:yakku/presentation/screens/profile/widgets/profile_stats_row.dart';
import 'package:yakku/presentation/widgets/app_toast.dart';
import 'package:yakku/presentation/widgets/profile_option_tile.dart';
import 'package:yakku/presentation/widgets/yakku_plans_sheet.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.isActive = true});

  /// True while the profile tab is the visible one; the profile is reloaded each
  /// time it becomes visible so the stats reflect what the user just did.
  final bool isActive;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _avatarPrefs = AvatarPreferences();
  AvatarColor _avatarColor =
      AvatarPreferences.lastKnown ?? AvatarColors.defaultColor;
  AuthController? _authController;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _authController = AppScope.of(context).authController;
      _authController!.addListener(_onAuthChanged);
      _loadAvatar();
      _loadProfile();
    });
  }

  @override
  void didUpdateWidget(covariant ProfileScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.isActive && widget.isActive && _authController != null) {
      _loadProfile();
    }
  }

  @override
  void dispose() {
    _authController?.removeListener(_onAuthChanged);
    super.dispose();
  }

  Future<void> _loadAvatar() async {
    final color = await _avatarPrefs.load();
    if (!mounted) return;
    setState(() => _avatarColor = color);
  }

  /// Opens the edit screen (new name, avatar colour); the colour is picked up
  /// again when it closes. A new name arrives through the auth controller.
  Future<void> _openEdit(String name) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            EditProfileScreen(name: name, avatarColor: _avatarColor),
      ),
    );
    if (mounted) await _loadAvatar();
  }

  void _onAuthChanged() {
    if (!mounted) return;
    // Signing out clears the saved profile (see ProfileStore).
    if (!AppScope.of(context).authController.isLoggedIn) return;
    _loadProfile();
  }

  /// Refreshes in the background. The screen already shows what is saved on
  /// the device; each API result is saved there and the screen reads it back.
  Future<void> _loadProfile() async {
    final scope = AppScope.of(context);
    if (!scope.authController.isLoggedIn) return;

    unawaited(AppScope.of(context).personalityCards.refresh());

    try {
      final me = await scope.userRemote.getMe();
      if (!mounted || !AppScope.of(context).authController.isLoggedIn) return;
      // Name and cards made, then the plan: saved first, shown from there.
      await scope.profile.apply(me);
      await scope.plans.applyProfile(me);
    } catch (_) {
      // The screen keeps showing what is saved.
    }

    await scope.plans.refreshCatalog();
  }

  // The plan card reads the plans saved on the device (see PlansStore).
  UserPlanResponse? get _currentPlan => AppScope.of(context).plans.currentPlan;
  List<YakkuPlan> get _plans => AppScope.of(context).plans.catalog;

  List<YakkuPlan> get _upgradePlans {
    final effective = effectivePlanCode(
      code: _currentPlan?.code,
      isExpired: _currentPlan?.isExpired ?? false,
    );
    return plansAboveCurrent(catalog: _plans, effectiveCode: effective);
  }

  /// Ask back messages each person gets on the current plan, from the catalog.
  int? get _askBackLimit {
    final code = _currentPlan?.code;
    for (final plan in _plans) {
      if (plan.code == code) return plan.askBackMessageLimit;
    }
    return null;
  }

  bool get _showPlanCard {
    final effective = effectivePlanCode(
      code: _currentPlan?.code,
      isExpired: _currentPlan?.isExpired ?? false,
    );
    final activePaid = _currentPlan != null &&
        !(_currentPlan!.isExpired) &&
        (effective == YakkuPlan.liteCode || effective == YakkuPlan.loveCode);
    return activePaid || _upgradePlans.isNotEmpty;
  }

  Future<void> _onSeePlans({String? initialPlanCode}) async {
    await showYakkuPlans(
      context,
      initialPlanCode: initialPlanCode,
      scenario: YakkuPlansScenario.general,
    );
    if (mounted) await _loadProfile();
  }

  Future<void> _setCommunitySharing(bool value) async {
    final saved = await AppScope.of(
      context,
    ).personalityCards.setCommunitySharing(value);
    if (!saved && mounted) {
      AppToast.show('Could not update community sharing. Try again.');
    }
  }

  Future<void> _openWhenLoggedIn(Widget screen) async {
    final loggedIn = AppScope.of(context).authController.isLoggedIn;
    if (!loggedIn) {
      openSignUp(context);
      return;
    }
    if (!mounted) return;
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (context) => screen));
    // Cards may have been deleted, closed or reshared on the screen just left: the count badges follow the server.
    if (mounted) await _loadProfile();
  }

  @override
  Widget build(BuildContext context) {
    final auth = AppScope.of(context).authController;
    final drafts = AppScope.of(context).draftPolls;
    final askBackInbox = AppScope.of(context).askBackInbox;
    final plans = AppScope.of(context).plans;
    final profile = AppScope.of(context).profile;
    final personality = AppScope.of(context).personalityCards;
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge([
            auth,
            drafts,
            askBackInbox,
            plans,
            profile,
            personality,
          ]),
          builder: (context, _) {
            final loggedIn = auth.isLoggedIn;
            final displayName = profile.name ?? _nonEmpty(auth.displayName);
            final name = displayName ?? 'You';

            // No placeholder screen: the page always draws straight away from
            // what is saved on the device (name, cards made, plans). The API
            // only updates that saved copy in the background.

            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  if (loggedIn) ...[
                    ProfileAvatar(color: _avatarColor.color),
                    const SizedBox(height: 14),
                    Text(
                      name,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 6),
                    GestureDetector(
                      onTap: () => _openEdit(name),
                      behavior: HitTestBehavior.opaque,
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.edit_outlined,
                              size: 14,
                              color: YakkuPalette.Raspberry,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'Edit name and avatar',
                              style: TextStyle(
                                color: YakkuPalette.Raspberry,
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (personality.card?.isCompleted ?? false) ...[
                      const SizedBox(height: 14),
                      ProfilePersonalityCard(
                        card: personality.card!,
                        traitCount: personality.traits.length,
                        topTraits: personality.topTraits,
                        showInCommunity: personality.card!.shareToCommunity,
                        onAskNow: () {},
                        onFullResult: () =>
                            openPersonalityResult(context, personality.card!),
                        onShowInCommunityChanged: _setCommunitySharing,
                      ),
                    ],
                    if (_showPlanCard) ...[
                      const SizedBox(height: 14),
                      ProfilePlanCard(
                        currentPlan: _currentPlan,
                        upgradePlans: _upgradePlans,
                        askBackLimit: _askBackLimit,
                        onSeePlans: () => _onSeePlans(),
                        onAskNew: () => showCreatePollSheet(context),
                        onGetLove: () =>
                            _onSeePlans(initialPlanCode: YakkuPlan.loveCode),
                      ),
                    ],
                    const SizedBox(height: 16),
                    ProfileStatsRow(
                      cardsAsked: profile.cardsMade,
                      votesCast: profile.votesCast,
                    ),
                  ],
                  const SizedBox(height: 16),
                  Material(
                    color: theme.cardTheme.color ?? YakkuPalette.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
                      side: const BorderSide(color: YakkuPalette.hairline),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        ProfileOptionTile(
                          icon: Icons.content_copy_outlined,
                          label: 'My cards',
                          badgeCount: profile.cardsMade,
                          showDivider: true,
                          onTap: () => _openWhenLoggedIn(const MyCardsScreen()),
                        ),
                        if (drafts.drafts.isNotEmpty)
                          ProfileOptionTile(
                            icon: Icons.description_outlined,
                            label: 'Drafts',
                            badgeCount: drafts.drafts.length,
                            showDivider: true,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (context) => const DraftScreen(),
                                ),
                              );
                            },
                          ),
                        ProfileOptionTile(
                          icon: Icons.undo,
                          label: 'My ask backs',
                          badgeCount: askBackInbox.yourTurnCount,
                          highlightBadge: true,
                          showDivider: true,
                          onTap: () async {
                            if (!auth.isLoggedIn) {
                              openSignUp(context);
                              return;
                            }
                            if (!context.mounted) return;
                            await context.push(AppRoutes.askBack);
                          },
                        ),
                        ProfileOptionTile(
                          icon: Icons.bookmark_border,
                          label: 'Saved questions',
                          showDivider: true,
                          onTap: () =>
                              _openWhenLoggedIn(const SavedPollsScreen()),
                        ),
                        ProfileOptionTile(
                          icon: Icons.settings_outlined,
                          label: 'Settings',
                          onTap: () =>
                              _openWhenLoggedIn(const SettingsScreen()),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

String? _nonEmpty(String? value) {
  final trimmed = value?.trim();
  if (trimmed == null || trimmed.isEmpty) return null;
  return trimmed;
}
