import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:yakku/core/network/dio_error_mapper.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/data/models/personality/personality_card.dart';
import 'package:yakku/presentation/app_scope.dart';
import 'package:yakku/presentation/screens/personality/personality_result_share_screen.dart';
import 'package:yakku/presentation/ui/stickers/app_sticker.dart';
import 'package:yakku/presentation/ui/text/app_text_styles.dart';
import 'package:yakku/presentation/widgets/skeleton.dart';

/// Completed personality result: You vs Your circle, what friends picked, and
/// share. Layout matches the product result card (dark versus panel + bars).
class PersonalityResultScreen extends StatefulWidget {
  const PersonalityResultScreen({super.key, required this.shareCode});

  final String shareCode;

  @override
  State<PersonalityResultScreen> createState() =>
      _PersonalityResultScreenState();
}

class _PersonalityResultScreenState extends State<PersonalityResultScreen> {
  PersonalityResults? _results;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await AppScope.of(
        context,
      ).userRemote.getPersonalityResults(widget.shareCode);
      if (!mounted) return;
      setState(() {
        _results = results;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = DioErrorMapper.map(
          error,
          fallback: 'Could not load your result',
        ).message;
      });
    }
  }

  Future<void> _shareResult(PersonalityResults results) async {
    final guessed = results.selfTraits.length;
    final bangOn = guessed > 0 && results.commonTraits.length >= guessed;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => PersonalityResultShareScreen(
          shareCode: widget.shareCode,
          mine: [for (final t in results.selfTraits) t.name],
          circle: [for (final t in results.crowdTopTraits.take(3)) t.name],
          verdict: guessed == 0
              ? null
              : (bangOn ? 'Bang on.' : 'Plot twist.'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: YakkuPalette.cream,
      body: SafeArea(
        child: Column(
          children: [
            _TopBar(onBack: () => Navigator.of(context).maybePop()),
            Expanded(child: _body()),
          ],
        ),
      ),
    );
  }

  Widget _body() {
    if (_loading) return const _PersonalityResultSkeleton();
    final results = _results;
    if (results == null) {
      return _ErrorView(message: _error, onRetry: _load);
    }

    final matched = results.commonTraits.length;
    final guessed = results.selfTraits.length;
    final bangOn = guessed > 0 && matched >= guessed;
    final selfIds = {for (final t in results.selfTraits) t.id};
    final picked = [
      for (final t in results.crowdTopTraits)
        if (t.votes > 0) t,
    ];
    final traitCount = AppScope.of(context).personalityCards.traits.length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      children: [
        const Align(
          alignment: Alignment.centerLeft,
          child: _WhoYouArePill(),
        ),
        const SizedBox(height: 10),
        Text(
          'Describe me in 3 words',
          style: AppTextStyles.brand(fontSize: 30),
        ),
        const SizedBox(height: 18),
        _VersusCard(
          mine: [for (final t in results.selfTraits) t.name],
          circle: [
            for (final t in results.crowdTopTraits.take(3)) t.name,
          ],
          friends: results.totalVotes,
          matched: matched,
          guessed: guessed,
          bangOn: bangOn,
          onShare: () => _shareResult(results),
        ),
        if (picked.isNotEmpty) ...[
          const SizedBox(height: 28),
          const Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'What they picked',
                style: TextStyle(
                  color: YakkuPalette.Ink,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                '% of friends',
                style: TextStyle(
                  color: YakkuPalette.textSecondary,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < picked.length; i++) ...[
            _PickedRow(
              label: picked[i].name,
              fraction: results.totalVotes > 0
                  ? picked[i].votes / results.totalVotes
                  : 0,
              mine: selfIds.contains(picked[i].id),
              top: i == 0,
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              _caption(picked, selfIds, traitCount),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: YakkuPalette.textSecondary,
                fontSize: 13,
                height: 1.4,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              onPressed: onBack,
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: YakkuPalette.textPrimary,
                size: 18,
              ),
            ),
          ),
          const Text(
            'Results',
            style: TextStyle(
              color: YakkuPalette.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _WhoYouArePill extends StatelessWidget {
  const _WhoYouArePill();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: YakkuPalette.Raspberry,
        borderRadius: BorderRadius.circular(999),
      ),
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Text(
          'WHO YOU ARE',
          style: TextStyle(
            color: YakkuPalette.white,
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}

class _PersonalityResultSkeleton extends StatelessWidget {
  const _PersonalityResultSkeleton();

  @override
  Widget build(BuildContext context) {
    return const SkeletonPulse(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 6, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: SkeletonBox(width: 110, height: 28, radius: 999),
            ),
            SizedBox(height: 12),
            SkeletonBox(height: 34, radius: 10),
            SizedBox(height: 20),
            SkeletonBox(height: 220, radius: 28),
            SizedBox(height: 28),
            Align(
              alignment: Alignment.centerLeft,
              child: SkeletonBox(width: 160, height: 16, radius: 8),
            ),
            SizedBox(height: 12),
            SkeletonBox(height: 220, radius: 22),
          ],
        ),
      ),
    );
  }
}

/// Dark You vs Your circle card with Plot twist / Bang on sticker and share.
class _VersusCard extends StatelessWidget {
  const _VersusCard({
    required this.mine,
    required this.circle,
    required this.friends,
    required this.matched,
    required this.guessed,
    required this.bangOn,
    required this.onShare,
  });

  final List<String> mine;
  final List<String> circle;
  final int friends;
  final int matched;
  final int guessed;
  final bool bangOn;
  final VoidCallback onShare;

  static const _night = Color(0xFF1F191C);

  @override
  Widget build(BuildContext context) {
    final matchLabel = guessed <= 0
        ? '$friends ${friends == 1 ? 'friend' : 'friends'}'
        : '$friends ${friends == 1 ? 'friend' : 'friends'} · $matched of $guessed matched';

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 24),
          decoration: BoxDecoration(
            color: _night,
            borderRadius: BorderRadius.circular(28),
          ),
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _SidePanel(
                            color: YakkuPalette.cardPink,
                            tag: 'You',
                            traits: mine,
                            light: false,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _SidePanel(
                            color: YakkuPalette.white,
                            tag: 'Your circle',
                            traits: circle,
                            light: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 38,
                    height: 38,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _night,
                      shape: BoxShape.circle,
                      border: Border.all(color: YakkuPalette.white, width: 2),
                    ),
                    child: const Text(
                      'vs',
                      style: TextStyle(
                        color: YakkuPalette.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.fromLTRB(6, 0, 2, 2),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        matchLabel,
                        style: const TextStyle(
                          color: YakkuPalette.white70,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _ShareResultButton(onTap: onShare),
                  ],
                ),
              ),
            ],
          ),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Center(
            child: bangOn
                ? const AppVerdictSticker.bangOn()
                : const AppVerdictSticker.plotTwist(),
          ),
        ),
      ],
    );
  }
}

class _SidePanel extends StatelessWidget {
  const _SidePanel({
    required this.color,
    required this.tag,
    required this.traits,
    required this.light,
  });

  final Color color;
  final String tag;
  final List<String> traits;
  final bool light;

  @override
  Widget build(BuildContext context) {
    final tagColor = light ? YakkuPalette.textSecondary : YakkuPalette.Ink;
    final traitColor = YakkuPalette.Ink;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tag,
              style: TextStyle(
                color: tagColor,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            if (traits.isEmpty)
              Text(
                '—',
                style: TextStyle(
                  color: traitColor.withValues(alpha: 0.45),
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              )
            else
              for (var i = 0; i < traits.length; i++) ...[
                if (i > 0) const SizedBox(height: 4),
                Text(
                  traits[i],
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: traitColor,
                    fontSize: 18,
                    height: 1.15,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
              ],
          ],
        ),
      ),
    );
  }
}

/// Yellow share pill with a 2s attention shake.
class _ShareResultButton extends StatefulWidget {
  const _ShareResultButton({required this.onTap});

  final VoidCallback onTap;

  @override
  State<_ShareResultButton> createState() => _ShareResultButtonState();
}

class _ShareResultButtonState extends State<_ShareResultButton>
    with SingleTickerProviderStateMixin {
  static const _restTilt = -0.05;
  static const _night = Color(0xFF1F191C);
  static const _yellow = Color(0xFFFFC72C);
  static const _yellowEdge = Color(0xFFD99A00);

  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pill = GestureDetector(
      onTap: widget.onTap,
      child: Container(
        padding: const EdgeInsets.only(bottom: 4),
        decoration: BoxDecoration(
          color: _yellowEdge,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: _yellow,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: _night, width: 1.5),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.ios_share_rounded, size: 16, color: _night),
              SizedBox(width: 8),
              Text(
                'Share result',
                style: TextStyle(
                  color: _night,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        const burst = 0.55 / 2.0;
        final t = _controller.value;
        final active = t < burst;
        final local = active ? (t / burst) : 0.0;
        final decay = active ? (1 - Curves.easeOut.transform(local)) : 0.0;
        final wave = math.sin(local * math.pi * 6) * decay;
        return Transform.rotate(
          angle: _restTilt + wave * 0.12,
          child: child,
        );
      },
      child: pill,
    );
  }
}

/// "Each friend picks 3 of 10." plus, when friends saw a trait the owner did
/// not pick, what the circle sees more than the owner thinks.
String _caption(
  List<PersonalityTraitCount> picked,
  Set<String> selfIds,
  int traitCount,
) {
  final base = traitCount > 0
      ? 'Each friend picks 3 of $traitCount.'
      : 'Each friend picks 3 traits.';
  for (final trait in picked) {
    if (!selfIds.contains(trait.id)) {
      return '$base Your circle sees you as more “${trait.name}” than you '
          'think.';
    }
  }
  return base;
}

/// One "What they picked" row: a tinted bar filled to the share of friends who
/// picked the trait, the label (with a "You" chip when the owner picked it too)
/// and the percentage.
class _PickedRow extends StatelessWidget {
  const _PickedRow({
    required this.label,
    required this.fraction,
    required this.mine,
    required this.top,
  });

  final String label;
  final double fraction;
  final bool mine;

  /// The most-picked trait gets a raspberry border and a bolder bar.
  final bool top;

  static const _radius = 18.0;

  @override
  Widget build(BuildContext context) {
    final borderWidth = top ? 2.0 : 1.2;
    final borderColor = top ? YakkuPalette.Raspberry : YakkuPalette.roseBorder;
    final innerRadius = (_radius - borderWidth).clamp(0.0, _radius);
    final value = fraction.clamp(0.0, 1.0);
    final percent = (value * 100).round();

    return DecoratedBox(
      decoration: BoxDecoration(
        color: YakkuPalette.white,
        borderRadius: BorderRadius.circular(_radius),
        border: Border.all(color: borderColor, width: borderWidth),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(innerRadius),
        child: Stack(
          children: [
            Positioned.fill(
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: value,
                child: ColoredBox(
                  color: top
                      ? YakkuPalette.Raspberry.withValues(alpha: 0.22)
                      : YakkuPalette.blushFill,
                ),
              ),
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          text: label,
                          children: [
                            if (mine) ...[
                              const TextSpan(text: '  '),
                              WidgetSpan(
                                alignment: PlaceholderAlignment.middle,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: YakkuPalette.primaryBright,
                                    ),
                                  ),
                                  child: const Text(
                                    'You',
                                    style: TextStyle(
                                      color: YakkuPalette.primaryBright,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: YakkuPalette.Ink,
                          fontSize: 15,
                          height: 1.2,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '$percent%',
                      style: const TextStyle(
                        color: YakkuPalette.Ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String? message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message ?? 'Could not load your result',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: YakkuPalette.textSecondary,
                fontSize: 14,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: onRetry,
              style: OutlinedButton.styleFrom(
                foregroundColor: YakkuPalette.Ink,
                side: const BorderSide(color: YakkuPalette.Ink, width: 1.2),
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 14,
                ),
              ),
              child: const Text(
                'Try again',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
