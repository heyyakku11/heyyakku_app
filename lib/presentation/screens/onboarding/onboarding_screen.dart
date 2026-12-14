import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:yakku/core/deep_link/poll_deep_link.dart';
import 'package:yakku/core/router/app_routes.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/presentation/app_scope.dart';
import 'package:yakku/presentation/screens/onboarding/widgets/onboarding_page_dots.dart';
import 'package:yakku/presentation/screens/onboarding/widgets/slide_ask.dart';
import 'package:yakku/presentation/screens/onboarding/widgets/slide_community.dart';
import 'package:yakku/presentation/screens/onboarding/widgets/slide_how_it_works.dart';
import 'package:yakku/presentation/ui/text/yakku_logo.dart';
import 'package:yakku/presentation/ui/ui.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  static const _slideCount = 3;
  static const _stepLabels = ['Ask', 'Guess', 'Share', 'Result'];
  static const _pageDuration = Duration(milliseconds: 320);

  final _pageController = PageController();
  // Drives the slide 2 demo: one 0..1 run per sub tab, then on to the next tab.
  // Each tab has its own length (see SlideHowItWorks.stepDurations).
  late final AnimationController _stepController;
  int _page = 0;
  int _step = 0;

  @override
  void initState() {
    super.initState();
    _stepController = AnimationController(vsync: this)
      ..addStatusListener((status) {
        if (status != AnimationStatus.completed || !mounted || _page != 1) {
          return;
        }
        setState(() => _step = (_step + 1) % _stepLabels.length);
        _playStep();
      });
  }

  @override
  void dispose() {
    _stepController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int page) {
    setState(() {
      _page = page;
      if (page == 1) _step = 0;
    });
    if (page == 1) {
      _playStep();
    } else {
      _stepController.stop();
    }
  }

  void _playStep() {
    _stepController.duration = SlideHowItWorks.stepDurations[_step];
    _stepController.forward(from: 0);
  }

  void _selectStep(int step) {
    setState(() => _step = step);
    _playStep();
  }

  String get _buttonLabel => switch (_page) {
    0 => 'Next',
    1 => 'Next',
    _ => 'Get started',
  };

  void _goToPage(int page) {
    _pageController.animateToPage(
      page,
      duration: _pageDuration,
      curve: Curves.easeOutCubic,
    );
  }

  void _onPrimaryPressed() {
    switch (_page) {
      case 0:
        _goToPage(1);
      case 1:
        // The sub tabs are changed by tapping them; Next leaves the slide.
        _goToPage(2);
      default:
        _finishOnboarding();
    }
  }

  /// Marks onboarding done, then replaces this route with sign-up.
  /// The flag stays true after logout, so this screen is not shown again.
  Future<void> _finishOnboarding() async {
    final from = GoRouterState.of(
      context,
    ).uri.queryParameters[PollDeepLink.returnToParam];
    await AppScope.of(context).authController.completeOnboarding();
    if (!mounted) return;
    if (from == null || from.isEmpty) {
      context.go(AppRoutes.signUp);
      return;
    }
    context.go(
      Uri(
        path: AppRoutes.signUp,
        queryParameters: {PollDeepLink.returnToParam: from},
      ).toString(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: YakkuPalette.cream,
      body: SafeArea(child: _buildCarousel()),
    );
  }

  Widget _buildCarousel() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const YakkuLogo(),
              TextButton(
                onPressed: _finishOnboarding,
                style: TextButton.styleFrom(
                  foregroundColor: YakkuPalette.textSecondary,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  minimumSize: const Size(0, 32),
                ),
                child: const Text(
                  'Skip',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Expanded(
            child: PageView(
              controller: _pageController,
              // Slides only advance from the button, not by swiping.
              physics: const NeverScrollableScrollPhysics(),
              onPageChanged: _onPageChanged,
              children: [
                const SlideAsk(),
                SlideHowItWorks(
                  step: _step,
                  labels: _stepLabels,
                  progress: _stepController,
                  onStepSelected: _selectStep,
                ),
                const SlideCommunity(),
              ],
            ),
          ),
          const SizedBox(height: 12),
          OnboardingPageDots(
            count: _slideCount,
            index: _page,
            onSelected: _goToPage,
          ),
          const SizedBox(height: 12),
          AppPrimaryButton(label: _buttonLabel, onPressed: _onPrimaryPressed),
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}
