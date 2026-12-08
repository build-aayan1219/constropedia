import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

import '../../models/article.dart';
import '../../widgets/app_ui.dart';
import 'home_nav_bar.dart';
import 'home_tokens.dart';

class HomeHeroSection extends StatefulWidget {
  final double u;
  final bool isPhone;
  final ScrollController scrollController;

  // Nav callbacks
  final int selectedTabIndex;
  final ValueChanged<int> onSelectTab;
  final VoidCallback onSearch;
  final VoidCallback onBookmarks;
  final VoidCallback onQuizHistory;
  final VoidCallback onLogout;
  final VoidCallback onGetStarted;

  // Data
  final String displayName;
  final int? totalArticlesCount;
  final bool loadingArticlesCount;
  final String? articlesCountError;
  final VoidCallback onRetryArticlesCount;

  final int quizQuestionsTotal;
  final List<String> categories;
  final ValueChanged<String> onOpenCategory;
  final ValueChanged<String> onSearchTopic;

  // Term of the day
  final Article? termOfTheDay;
  final bool loadingTerm;
  final String? termError;
  final bool isTermBookmarked;
  final VoidCallback onRefreshTerm;
  final VoidCallback onToggleTermBookmark;
  final ValueChanged<Article> onOpenArticle;

  const HomeHeroSection({
    super.key,
    required this.u,
    required this.isPhone,
    required this.scrollController,
    required this.selectedTabIndex,
    required this.onSelectTab,
    required this.onSearch,
    required this.onBookmarks,
    required this.onQuizHistory,
    required this.onLogout,
    required this.onGetStarted,
    required this.displayName,
    required this.totalArticlesCount,
    required this.loadingArticlesCount,
    required this.articlesCountError,
    required this.onRetryArticlesCount,
    required this.quizQuestionsTotal,
    required this.categories,
    required this.onOpenCategory,
    required this.onSearchTopic,
    required this.termOfTheDay,
    required this.loadingTerm,
    required this.termError,
    required this.isTermBookmarked,
    required this.onRefreshTerm,
    required this.onToggleTermBookmark,
    required this.onOpenArticle,
  });

  @override
  State<HomeHeroSection> createState() => _HomeHeroSectionState();
}

class _HomeHeroSectionState extends State<HomeHeroSection>
    with TickerProviderStateMixin {
  late final AnimationController _titleController;
  late final AnimationController _photoController;
  late final AnimationController _staggerController;

  @override
  void initState() {
    super.initState();
    _titleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1110),
    );
    _photoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    );
    _staggerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _titleController.forward();
    _photoController.forward();
    _staggerController.forward();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _photoController.dispose();
    _staggerController.dispose();
    super.dispose();
  }

  double _todayProgress() {
    final now = DateTime.now();
    final seconds = now.hour * 3600 + now.minute * 60 + now.second;
    return (seconds / 86400.0).clamp(0.03, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      _titleController.value = 1.0;
      _photoController.value = 1.0;
      _staggerController.value = 1.0;
    }

    if (widget.isPhone) {
      return _buildPhoneHero(context, reduceMotion);
    }
    return _buildWideHero(context, reduceMotion);
  }

  // ===========================================================================
  // WIDE HERO (1440 x 938u)
  // ===========================================================================
  Widget _buildWideHero(BuildContext context, bool reduceMotion) {
    final u = widget.u;
    final heroHeight = 938 * u;

    return Container(
      width: double.infinity,
      height: heroHeight,
      decoration: const BoxDecoration(color: HomeTokens.heroPaper),
      clipBehavior: Clip.hardEdge,
      child: Stack(
        children: [
          // 1. Engineer studio photo at (338u, -86u), 764 x 1024u with 0.12x scroll drift
          Positioned(
            left: 338 * u,
            top: -86 * u,
            width: 764 * u,
            height: 1024 * u,
            child: _buildEngineerPhoto(reduceMotion),
          ),

          // 2. Top Nav Bar (nav at 57, 61 + top right date/actions/Get Started)
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: _staggerItem(
              index: 0,
              reduceMotion: reduceMotion,
              dropFromTop: true,
              child: HomeTopNavBar(
                selectedIndex: widget.selectedTabIndex,
                onSelectTab: widget.onSelectTab,
                onSearch: widget.onSearch,
                onBookmarks: widget.onBookmarks,
                onLogout: widget.onLogout,
                onGetStarted: widget.onGetStarted,
                u: u,
                isPhone: false,
              ),
            ),
          ),

          // 3. Title at (57, 246): BUILD / SMART + ('26)
          Positioned(
            left: 57 * u,
            top: 246 * u,
            child: _buildDisplayTitle(u, reduceMotion),
          ),

          // 4. About at y 458 + Explore Categories ↗ at y 584
          Positioned(
            left: 57 * u,
            top: 458 * u,
            width: 270 * u,
            child: _staggerItem(
              index: 1,
              reduceMotion: reduceMotion,
              child: _buildAboutBlock(u),
            ),
          ),
          Positioned(
            left: 57 * u,
            top: 584 * u,
            child: _staggerItem(
              index: 2,
              reduceMotion: reduceMotion,
              child: _buildExploreCategoriesButton(u),
            ),
          ),

          // 5. Stats frame at (57, 693), 341 x 208u
          Positioned(
            left: 57 * u,
            top: 693 * u,
            width: 341 * u,
            height: 208 * u,
            child: _staggerItem(
              index: 3,
              reduceMotion: reduceMotion,
              child: _buildStatsFrame(u, isPhone: false),
            ),
          ),

          // 6. Brand plate over the engineer's back at (532, 444), 364 x 73u
          Positioned(
            left: 532 * u,
            top: 444 * u,
            width: 364 * u,
            height: 73 * u,
            child: _staggerItem(
              index: 4,
              reduceMotion: reduceMotion,
              child: _buildBrandPlate(u),
            ),
          ),

          // 7. Wordmark row at y 864 across the jacket
          Positioned(
            left: 440 * u,
            right: 440 * u,
            top: 864 * u,
            child: _staggerItem(
              index: 5,
              reduceMotion: reduceMotion,
              child: _buildWordmarkRow(u),
            ),
          ),

          // 8. Right column: Greeting pill at (right: 57u, top: 258u)
          Positioned(
            right: 57 * u,
            top: 258 * u,
            child: _staggerItem(
              index: 2,
              reduceMotion: reduceMotion,
              child: _buildGreetingPill(u),
            ),
          ),

          // 9. Right column: "Today's term / ● is live" at y 442
          Positioned(
            right: 57 * u,
            top: 442 * u,
            child: _staggerItem(
              index: 3,
              reduceMotion: reduceMotion,
              child: _buildTodayLiveLabel(u),
            ),
          ),

          // 10. Right column: Term of the Day card
          Positioned(
            right: 57 * u,
            top: 506 * u,
            width: 318 * u,
            child: _staggerItem(
              index: 4,
              reduceMotion: reduceMotion,
              child: _buildTermOfTheDayCard(u, reduceMotion),
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // PHONE HERO (<= 760 px, single column)
  // ===========================================================================
  Widget _buildPhoneHero(BuildContext context, bool reduceMotion) {
    final u = widget.u;

    return Container(
      width: double.infinity,
      color: HomeTokens.heroPaper,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HomeTopNavBar(
            selectedIndex: widget.selectedTabIndex,
            onSelectTab: widget.onSelectTab,
            onSearch: widget.onSearch,
            onBookmarks: widget.onBookmarks,
            onLogout: widget.onLogout,
            onGetStarted: widget.onGetStarted,
            u: u,
            isPhone: true,
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(16 * u, 16 * u, 16 * u, 20 * u),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDisplayTitle(u, reduceMotion, isPhone: true),
                SizedBox(height: 18 * u),
                _buildAboutBlock(u, isPhone: true),
                SizedBox(height: 16 * u),
                _buildExploreCategoriesButton(u, isPhone: true),
              ],
            ),
          ),

          // Full-width engineer photo (470u) with brand plate and wordmarks over it
          SizedBox(
            width: double.infinity,
            height: 470 * u,
            child: Stack(
              fit: StackFit.expand,
              children: [
                _buildEngineerPhoto(reduceMotion, isPhone: true),
                Positioned(
                  left: 24 * u,
                  right: 24 * u,
                  top: 205 * u,
                  height: 64 * u,
                  child: _buildBrandPlate(u),
                ),
                Positioned(
                  left: 16 * u,
                  right: 16 * u,
                  bottom: 20 * u,
                  child: _buildWordmarkRow(u),
                ),
              ],
            ),
          ),

          // Below photo: greeting pill, stats frame (2 columns), Term of the Day
          Padding(
            padding: EdgeInsets.fromLTRB(16 * u, 20 * u, 16 * u, 28 * u),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: _buildGreetingPill(u),
                ),
                SizedBox(height: 14 * u),
                _buildStatsFrame(u, isPhone: true),
                SizedBox(height: 20 * u),
                Align(
                  alignment: Alignment.centerRight,
                  child: _buildTodayLiveLabel(u),
                ),
                SizedBox(height: 10 * u),
                _buildTermOfTheDayCard(u, reduceMotion),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // HERO SUB-WIDGETS
  // ===========================================================================
  Widget _buildEngineerPhoto(bool reduceMotion, {bool isPhone = false}) {
    Widget photo = ShaderMask(
      shaderCallback: (Rect bounds) {
        return const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Colors.transparent,
            Colors.white,
            Colors.white,
            Colors.transparent,
          ],
          stops: [0.0, 0.06, 0.94, 1.0],
        ).createShader(bounds);
      },
      blendMode: BlendMode.dstIn,
      child: Image.asset(
        'assets/images/home_engineer.jpg',
        fit: BoxFit.cover,
        alignment: Alignment.topCenter,
      ),
    );

    if (!reduceMotion && !isPhone) {
      photo = AnimatedBuilder(
        animation: widget.scrollController,
        builder: (context, child) {
          final offset = widget.scrollController.hasClients
              ? widget.scrollController.offset.clamp(0.0, 1200.0)
              : 0.0;
          return Transform.translate(
            offset: Offset(0, offset * 0.12),
            child: child,
          );
        },
        child: photo,
      );
    }

    if (reduceMotion) return photo;

    return AnimatedBuilder(
      animation: _photoController,
      builder: (context, child) {
        final t = Curves.easeOutCubic.transform(_photoController.value);
        final dy = 40.0 * (1.0 - t);
        final blur = 6.0 * (1.0 - t);
        return Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, dy),
            child: blur > 0.2
                ? ImageFiltered(
                    imageFilter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
                    child: child,
                  )
                : child,
          ),
        );
      },
      child: photo,
    );
  }

  Widget _buildDisplayTitle(
    double u,
    bool reduceMotion, {
    bool isPhone = false,
  }) {
    final fontSize = isPhone ? math.max(54.0, 62 * u) : HomeTokens.fs(90, u);
    final style = HomeTokens.archivo(
      size: fontSize,
      weight: 640,
      widthAxis: 104,
      color: HomeTokens.heroInk,
      height: 0.86,
      letterSpacing: -0.06 * fontSize,
    );

    Widget buildMaskedLine(String text, int index) {
      if (reduceMotion) return Text(text, style: style);

      final start = index * 0.10; // ~110ms stagger over 1110ms
      final end = (start + 0.88).clamp(0.0, 1.0);
      final anim = CurvedAnimation(
        parent: _titleController,
        curve: Interval(start, end, curve: Curves.easeOutCubic),
      );

      return ClipRect(
        child: AnimatedBuilder(
          animation: anim,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(0, fontSize * (1.05 - anim.value)),
              child: child,
            );
          },
          child: Text(text, style: style),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              buildMaskedLine('BUILD', 0),
              SizedBox(width: 8 * u),
              Padding(
                padding: EdgeInsets.only(top: 6 * u),
                child: Text(
                  "('26)",
                  style: HomeTokens.interTight(
                    size: HomeTokens.fs(13, u),
                    weight: 500,
                    color: HomeTokens.heroInk.withValues(alpha: 0.75),
                  ),
                ),
              ),
            ],
          ),
        ),
        buildMaskedLine('SMART', 1),
      ],
    );
  }

  Widget _buildAboutBlock(double u, {bool isPhone = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '● (ABOUT)',
          style: HomeTokens.interTight(
            size: HomeTokens.fs(12, u),
            weight: 600,
            color: HomeTokens.heroInk,
            letterSpacing: 0.4,
          ),
        ),
        SizedBox(height: 10 * u),
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: isPhone ? 320 * u : 265 * u),
          child: Text(
            'Construction terms, materials and site practice, made simple to learn.',
            style: HomeTokens.interTight(
              size: HomeTokens.fs(14, u),
              weight: 500,
              color: HomeTokens.heroInk,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildExploreCategoriesButton(double u, {bool isPhone = false}) {
    return HomeHoverButton(
      onTap: () => widget.onSelectTab(1),
      backgroundColor: HomeTokens.heroInk,
      padding: EdgeInsets.symmetric(
        horizontal: isPhone ? 18 : 20 * u,
        vertical: isPhone ? 12 : 13 * u,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Explore Categories',
            style: HomeTokens.interTight(
              size: HomeTokens.fs(13.5, u),
              weight: 600,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 8),
          const Icon(
            Icons.north_east_rounded,
            size: 15,
            color: Colors.white,
          ),
        ],
      ),
    );
  }

  Widget _buildStatsFrame(double u, {required bool isPhone}) {
    final radius = BorderRadius.circular(10 * u);

    final darkCard = Container(
      padding: EdgeInsets.all(12 * u),
      decoration: BoxDecoration(
        color: HomeTokens.heroInk,
        borderRadius: BorderRadius.circular(8 * u),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Top: Firestore real article count
            _buildEntriesCountBlock(u),
            SizedBox(height: 8 * u),

            // Middle: 5 categories as tiny icon + name marks
            Wrap(
              spacing: 6 * u,
              runSpacing: 4 * u,
              children: widget.categories.map((cat) {
                return InkWell(
                  onTap: () => widget.onOpenCategory(cat),
                  borderRadius: BorderRadius.circular(4),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          iconForCategory(cat),
                          size: 11,
                          color: HomeTokens.lightText.withValues(alpha: 0.78),
                        ),
                        const SizedBox(width: 3),
                        Flexible(
                          child: Text(
                            cat,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: HomeTokens.interTight(
                              size: 11,
                              weight: 500,
                              color: HomeTokens.lightText.withValues(alpha: 0.85),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            SizedBox(height: 8 * u),

          // Bottom: white "Search terms ↗" bar
          HomeHoverButton(
            onTap: widget.onSearch,
            backgroundColor: Colors.white,
            minHeight: 36,
            padding: EdgeInsets.symmetric(horizontal: 10 * u, vertical: 7 * u),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    'Search terms',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: HomeTokens.interTight(
                      size: HomeTokens.fs(12, u),
                      weight: 600,
                      color: HomeTokens.heroInk,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.north_east_rounded,
                  size: 13,
                  color: HomeTokens.heroInk,
                ),
              ],
            ),
          ),
          ],
        ),
      ),
    );

    final photoCard = GestureDetector(
      onTap: () => widget.onSelectTab(2),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A1A),
            borderRadius: BorderRadius.circular(8 * u),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                'assets/images/home_quiz_worker.jpg',
                fit: BoxFit.cover,
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.65),
                      Colors.black.withValues(alpha: 0.25),
                      Colors.black.withValues(alpha: 0.80),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(12 * u),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 1,
                          width: double.infinity,
                          color: HomeTokens.hairline28,
                        ),
                        SizedBox(height: 8 * u),
                        Text(
                          'Quiz · 10 questions',
                          style: HomeTokens.interTight(
                            size: HomeTokens.fs(11.5, u),
                            weight: 600,
                            color: HomeTokens.lightText,
                          ),
                        ),
                      ],
                    ),
                    Align(
                      alignment: Alignment.bottomRight,
                      child: HomeCountUpText(
                        targetValue: widget.quizQuestionsTotal,
                        style: HomeTokens.archivo(
                          size: HomeTokens.fs(24, u),
                          weight: 640,
                          color: HomeTokens.lightText,
                        ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return Container(
      padding: EdgeInsets.all(8 * u),
      decoration: BoxDecoration(
        color: HomeTokens.statsFrameBg,
        borderRadius: radius,
      ),
      child: isPhone
          ? SizedBox(
              height: 220 * u,
              child: Row(
                children: [
                  Expanded(child: darkCard),
                  SizedBox(width: 8 * u),
                  Expanded(child: photoCard),
                ],
              ),
            )
          : Row(
              children: [
                Expanded(flex: 11, child: darkCard),
                SizedBox(width: 8 * u),
                Expanded(flex: 9, child: photoCard),
              ],
            ),
    );
  }

  Widget _buildEntriesCountBlock(double u) {
    if (widget.loadingArticlesCount) {
      return Row(
        children: [
          const SizedBox(
            width: 14,
            height: 14,
            child: CircularProgressIndicator(
              strokeWidth: 1.6,
              color: Colors.white70,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'Entries',
            style: HomeTokens.interTight(
              size: HomeTokens.fs(12, u),
              weight: 500,
              color: HomeTokens.lightText.withValues(alpha: 0.72),
            ),
          ),
        ],
      );
    }

    if (widget.articlesCountError != null || widget.totalArticlesCount == null) {
      if (widget.articlesCountError != null) {
        return InkWell(
          onTap: widget.onRetryArticlesCount,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.refresh_rounded, size: 14, color: Colors.white70),
              const SizedBox(width: 4),
              Text(
                'Retry entries',
                style: HomeTokens.interTight(
                  size: 11.5,
                  weight: 500,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        );
      }
      return const SizedBox.shrink();
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        HomeCountUpText(
          targetValue: widget.totalArticlesCount!,
          style: HomeTokens.archivo(
            size: HomeTokens.fs(28, u),
            weight: 640,
            color: Colors.white,
          ),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            'Entries',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: HomeTokens.interTight(
              size: HomeTokens.fs(12, u),
              weight: 500,
              color: HomeTokens.lightText.withValues(alpha: 0.72),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBrandPlate(double u) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10 * u),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 16 * u),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.68),
            borderRadius: BorderRadius.circular(10 * u),
            border: Border.all(color: HomeTokens.hairline28, width: 1),
          ),
          child: Row(
            children: [
              // Two-part triangular mark
              CustomPaint(
                size: Size(24 * u, 22 * u),
                painter: _ConstropediaTriangularMarkPainter(),
              ),
              SizedBox(width: 12 * u),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'CONSTROPEDIA',
                    style: HomeTokens.archivo(
                      size: HomeTokens.fs(25, u),
                      weight: 700,
                      widthAxis: 112,
                      color: Colors.white,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 8 * u),
              PopupMenuButton<String>(
                tooltip: 'Quick navigation',
                color: const Color(0xFF141414),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: const BorderSide(color: HomeTokens.hairline28),
                ),
                onSelected: (value) {
                  switch (value) {
                    case 'search':
                      widget.onSearch();
                      break;
                    case 'bookmarks':
                      widget.onBookmarks();
                      break;
                    case 'history':
                      widget.onQuizHistory();
                      break;
                    case 'logout':
                      widget.onLogout();
                      break;
                  }
                },
                itemBuilder: (context) => [
                  _menuItem('search', Icons.search_rounded, 'Search Terms'),
                  _menuItem('bookmarks', Icons.bookmark_border_rounded, 'Bookmarks'),
                  _menuItem('history', Icons.history_rounded, 'Quiz History'),
                  _menuItem('logout', Icons.logout_rounded, 'Log out'),
                ],
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Container(width: 20, height: 2, color: Colors.white),
                        const SizedBox(height: 5),
                        Container(width: 14, height: 2, color: Colors.white),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  PopupMenuItem<String> _menuItem(String value, IconData icon, String label) {
    return PopupMenuItem<String>(
      value: value,
      child: Row(
        children: [
          Icon(icon, size: 17, color: HomeTokens.lightText),
          const SizedBox(width: 10),
          Text(
            label,
            style: HomeTokens.interTight(
              size: 13.5,
              weight: 500,
              color: HomeTokens.lightText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWordmarkRow(double u) {
    const topics = ['Cement', 'Steel', 'Aggregates'];

    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 10 * u,
      runSpacing: 6 * u,
      children: [
        for (int i = 0; i < topics.length; i++) ...[
          InkWell(
            onTap: () => widget.onSearchTopic(topics[i]),
            borderRadius: BorderRadius.circular(6),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              child: Text(
                topics[i],
                style: HomeTokens.archivo(
                  size: HomeTokens.fs(14, u),
                  weight: 500,
                  widthAxis: 106,
                  color: Colors.white,
                  letterSpacing: 0.4,
                ),
              ),
            ),
          ),
          if (i < topics.length - 1)
            Text(
              '·',
              style: HomeTokens.interTight(
                size: HomeTokens.fs(15, u),
                weight: 600,
                color: Colors.white.withValues(alpha: 0.72),
              ),
            ),
        ],
      ],
    );
  }

  Widget _buildGreetingPill(double u) {
    final name = widget.displayName.trim().isNotEmpty
        ? widget.displayName.trim()
        : 'Learner';

    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: EdgeInsets.fromLTRB(6 * u, 6 * u, 14 * u, 6 * u),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.62),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.7),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 24 * u,
                height: 24 * u,
                decoration: const BoxDecoration(
                  color: HomeTokens.heroInk,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check_rounded,
                  size: 14 * u,
                  color: Colors.white,
                ),
              ),
              SizedBox(width: 8 * u),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 180 * u),
                child: Text(
                  'Hello, $name',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: HomeTokens.interTight(
                    size: HomeTokens.fs(13, u),
                    weight: 600,
                    color: HomeTokens.heroInk,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTodayLiveLabel(double u) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          "Today's term",
          style: HomeTokens.interTight(
            size: HomeTokens.fs(13, u),
            weight: 600,
            color: HomeTokens.heroInk,
          ),
        ),
        SizedBox(height: 2 * u),
        Text(
          '● is live',
          style: HomeTokens.interTight(
            size: HomeTokens.fs(12.5, u),
            weight: 500,
            color: HomeTokens.heroInk.withValues(alpha: 0.75),
          ),
        ),
      ],
    );
  }

  Widget _buildTermOfTheDayCard(double u, bool reduceMotion) {
    if (widget.loadingTerm) {
      return Container(
        height: 240 * u,
        decoration: BoxDecoration(
          color: const Color(0xFF181818),
          borderRadius: BorderRadius.circular(10 * u),
        ),
        child: const Center(
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: Colors.white,
          ),
        ),
      );
    }

    if (widget.termError != null) {
      return Container(
        padding: EdgeInsets.all(16 * u),
        decoration: BoxDecoration(
          color: const Color(0xFF181818),
          borderRadius: BorderRadius.circular(10 * u),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Unable to load Term of the Day',
              style: HomeTokens.interTight(
                size: HomeTokens.fs(13.5, u),
                weight: 600,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 8 * u),
            HomeHoverButton(
              onTap: widget.onRefreshTerm,
              backgroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Text(
                'Retry',
                style: HomeTokens.interTight(
                  size: 12.5,
                  weight: 600,
                  color: HomeTokens.heroInk,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final article = widget.termOfTheDay;
    if (article == null) {
      return Container(
        padding: EdgeInsets.all(16 * u),
        decoration: BoxDecoration(
          color: const Color(0xFF181818),
          borderRadius: BorderRadius.circular(10 * u),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'No terms available yet.',
              style: HomeTokens.interTight(
                size: HomeTokens.fs(13, u),
                weight: 500,
                color: Colors.white70,
              ),
            ),
            HomeTapTarget(
              onTap: widget.onRefreshTerm,
              tooltip: 'Refresh',
              child: const Icon(Icons.refresh_rounded, color: Colors.white, size: 18),
            ),
          ],
        ),
      );
    }

    return _TermOfTheDayCardView(
      article: article,
      u: u,
      reduceMotion: reduceMotion,
      progress: _todayProgress(),
      isBookmarked: widget.isTermBookmarked,
      onRefresh: widget.onRefreshTerm,
      onToggleBookmark: widget.onToggleTermBookmark,
      onOpen: () => widget.onOpenArticle(article),
    );
  }

  Widget _staggerItem({
    required int index,
    required bool reduceMotion,
    required Widget child,
    bool dropFromTop = false,
  }) {
    if (reduceMotion) return child;

    final start = (index * 0.055).clamp(0.0, 0.5);
    final end = (start + 0.50).clamp(0.0, 1.0);
    final anim = CurvedAnimation(
      parent: _staggerController,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );

    return AnimatedBuilder(
      animation: anim,
      builder: (context, c) {
        final offset = (dropFromTop ? -14.0 : 14.0) * (1.0 - anim.value);
        return Opacity(
          opacity: anim.value,
          child: Transform.translate(offset: Offset(0, offset), child: c),
        );
      },
      child: child,
    );
  }
}

class _TermOfTheDayCardView extends StatefulWidget {
  final Article article;
  final double u;
  final bool reduceMotion;
  final double progress;
  final bool isBookmarked;
  final VoidCallback onRefresh;
  final VoidCallback onToggleBookmark;
  final VoidCallback onOpen;

  const _TermOfTheDayCardView({
    required this.article,
    required this.u,
    required this.reduceMotion,
    required this.progress,
    required this.isBookmarked,
    required this.onRefresh,
    required this.onToggleBookmark,
    required this.onOpen,
  });

  @override
  State<_TermOfTheDayCardView> createState() => _TermOfTheDayCardViewState();
}

class _TermOfTheDayCardViewState extends State<_TermOfTheDayCardView>
    with SingleTickerProviderStateMixin {
  bool _hovered = false;
  late final AnimationController _progressController;

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..forward();
  }

  @override
  void dispose() {
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final u = widget.u;
    final hasImage = widget.article.imageUrl != null &&
        widget.article.imageUrl!.trim().isNotEmpty;

    Widget imageWidget = hasImage
        ? ColorFiltered(
            colorFilter: const ColorFilter.matrix(<double>[
              0.2126, 0.7152, 0.0722, 0, 0,
              0.2126, 0.7152, 0.0722, 0, 0,
              0.2126, 0.7152, 0.0722, 0, 0,
              0,      0,      0,      1, 0,
            ]),
            child: Image.network(
              widget.article.imageUrl!,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Image.asset(
                'assets/images/home_term_fallback.jpg',
                fit: BoxFit.cover,
              ),
            ),
          )
        : Image.asset(
            'assets/images/home_term_fallback.jpg',
            fit: BoxFit.cover,
          );

    if (!widget.reduceMotion) {
      imageWidget = AnimatedScale(
        scale: _hovered ? 1.06 : 1.0,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        child: imageWidget,
      );
    }

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onOpen,
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF141414),
            borderRadius: BorderRadius.circular(10 * u),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              // 196u greyscale image with overlay eyebrow & round arrow
              SizedBox(
                height: 196 * u,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    imageWidget,
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withValues(alpha: 0.75),
                            Colors.black.withValues(alpha: 0.18),
                            Colors.black.withValues(alpha: 0.80),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.all(14 * u),
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Term of the Day',
                                      style: HomeTokens.interTight(
                                        size: 11,
                                        weight: 500,
                                        color: Colors.white.withValues(alpha: 0.72),
                                      ),
                                    ),
                                    SizedBox(height: 3 * u),
                                    Text(
                                      widget.article.title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: HomeTokens.interTight(
                                        size: HomeTokens.fs(15, u),
                                        weight: 700,
                                        color: Colors.white,
                                      ),
                                    ),
                                    SizedBox(height: 2 * u),
                                    Text(
                                      '[${widget.article.category}]',
                                      style: HomeTokens.interTight(
                                        size: 11,
                                        weight: 500,
                                        color: Colors.white.withValues(alpha: 0.75),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  HomeTapTarget(
                                    onTap: widget.onRefresh,
                                    tooltip: 'Refresh term',
                                    child: const Icon(
                                      Icons.refresh_rounded,
                                      size: 18,
                                      color: Colors.white,
                                    ),
                                  ),
                                  HomeTapTarget(
                                    onTap: widget.onToggleBookmark,
                                    tooltip: widget.isBookmarked
                                        ? 'Remove bookmark'
                                        : 'Save bookmark',
                                    child: Icon(
                                      widget.isBookmarked
                                          ? Icons.bookmark_rounded
                                          : Icons.bookmark_border_rounded,
                                      size: 18,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),

                          // Bottom row: progress bar + frosted round arrow button
                          Row(
                            children: [
                              Expanded(
                                child: Container(
                                  height: 2,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.35),
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                  alignment: Alignment.centerLeft,
                                  child: widget.reduceMotion
                                      ? FractionallySizedBox(
                                          widthFactor: widget.progress,
                                          child: Container(color: Colors.white),
                                        )
                                      : AnimatedBuilder(
                                          animation: _progressController,
                                          builder: (context, _) {
                                            final t = Curves.easeOutCubic.transform(
                                              _progressController.value,
                                            );
                                            return FractionallySizedBox(
                                              widthFactor: widget.progress * t,
                                              child: Container(color: Colors.white),
                                            );
                                          },
                                        ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              ClipOval(
                                child: BackdropFilter(
                                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                                  child: Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.20),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white.withValues(alpha: 0.35),
                                        width: 1,
                                      ),
                                    ),
                                    child: AnimatedRotation(
                                      turns: (!widget.reduceMotion && _hovered)
                                          ? 0.125
                                          : 0.0,
                                      duration: const Duration(milliseconds: 220),
                                      child: const Icon(
                                        Icons.north_east_rounded,
                                        size: 18,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConstropediaTriangularMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    // Left large triangle
    final leftTri = Path()
      ..moveTo(0, size.height)
      ..lineTo(size.width * 0.45, 0)
      ..lineTo(size.width * 0.62, size.height)
      ..close();
    canvas.drawPath(leftTri, paint);

    // Right accent triangle
    final rightPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.62)
      ..style = PaintingStyle.fill;
    final rightTri = Path()
      ..moveTo(size.width * 0.68, size.height)
      ..lineTo(size.width * 0.85, size.height * 0.34)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(rightTri, rightPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
