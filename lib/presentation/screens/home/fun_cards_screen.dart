import 'package:flutter/material.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/data/models/home/mirror_check.dart';
import 'package:yakku/data/models/checks/check_response.dart';
import 'package:yakku/data/repositories/check_api_repository.dart';
import 'package:yakku/data/repositories/home_repository.dart';
import 'package:yakku/presentation/app_scope.dart';
import 'package:yakku/presentation/screens/home/widgets/just_for_fun_section.dart';
import 'package:yakku/presentation/screens/home/widgets/sub_cards.dart';
import 'package:yakku/presentation/screens/home/widgets/write_own_question_cta.dart';

/// Opens the full list of active just-for-fun cards of one type ([title] is the type name).
void openFunCards(
  BuildContext context,
  List<MirrorCheck> initial, {
  String title = JustForFunSection.defaultTitle,
  required String typeId,
}) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) =>
          FunCardsScreen(initial: initial, title: title, typeId: typeId),
    ),
  );
}

/// Every active just-for-fun card of one type the caller has not made yet, in a grid. Shows what the home feed
/// already had straight away, then refreshes (and again when a card is made).
class FunCardsScreen extends StatefulWidget {
  const FunCardsScreen({
    super.key,
    required this.initial,
    this.title = JustForFunSection.defaultTitle,
    required this.typeId,
  });

  final List<MirrorCheck> initial;

  /// The card type: its name is the screen heading, and its id loads the full list.
  final String title;
  final String typeId;

  @override
  State<FunCardsScreen> createState() => _FunCardsScreenState();
}

class _FunCardsScreenState extends State<FunCardsScreen> {
  late List<MirrorCheck> _cards = widget.initial;
  CheckApiRepository? _api;
  HomeRepository? _home;
  bool _failed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scope = AppScope.of(context);
    final home = scope.home;
    if (!identical(_home, home)) {
      _home?.removeListener(_reload);
      _home = home..addListener(_reload);
    }
    final api = scope.checkApi;
    if (!identical(_api, api)) {
      _api?.removeListener(_reload);
      _api = api..addListener(_reload);
      _reload();
    }
  }

  @override
  void dispose() {
    _api?.removeListener(_reload);
    _home?.removeListener(_reload);
    super.dispose();
  }

  List<MirrorCheck> _unmade(List<CheckResponse> cards) => [
    for (final card in cards)
      if (!card.used) MirrorCheck.fromCheck(card, isFun: true),
  ];

  Future<void> _reload() async {
    final home = _home;
    if (home == null) return;

    // Show the list stored on the device before asking the API, so a card the
    // user just made drops out before the refresh returns.
    final cached = await home.cachedFunList(widget.typeId);
    if (!mounted) return;
    if (cached.isNotEmpty) setState(() => _cards = _unmade(cached));

    try {
      final cards = await home.refreshFunList(widget.typeId);
      if (!mounted) return;
      setState(() {
        _cards = _unmade(cards);
        _failed = false;
      });
    } catch (_) {
      if (!mounted) return;
      // Keep showing what we have; only say so when there is nothing to show.
      setState(() => _failed = _cards.isEmpty);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: YakkuPalette.cream,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _reload,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 20, 12),
                  // A small back arrow on its own line, then the card type's name as the page heading.
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      IconButton(
                        tooltip: 'Back',
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 32,
                          minHeight: 32,
                        ),
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SectionTag(widget.title),
                    ],
                  ),
                ),
              ),
              if (_cards.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Text(
                        _failed
                            ? 'Could not load the cards. Pull down to retry.'
                            : 'You have made every card for now. Check back soon.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: YakkuPalette.Ink,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                  sliver: SliverGrid.builder(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          // Height:width = 1:1.4 → width/height = 1.4
                          childAspectRatio: SubMirrorCheckCard.aspectRatio,
                        ),
                    itemCount: _cards.length,
                    itemBuilder: (context, index) => SubMirrorCheckCard(
                      check: _cards[index],
                      showTitle: false,
                      compact: true,
                      headingFontSize: 18,
                    ),
                  ),
                ),
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20, 12, 20, 28),
                  child: WriteOwnQuestionCta(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
