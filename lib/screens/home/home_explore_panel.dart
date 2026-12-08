import 'dart:ui';

import 'package:flutter/material.dart';

import 'home_tokens.dart';

/// Section 6: Bordered panel (1302 x 429u) replacing "Trusted by".
class HomeExplorePanel extends StatefulWidget {
  final double u;
  final bool isPhone;
  final ScrollController scrollController;

  // Real data
  final int? mixtureCount;
  final bool loadingMixtureCount;
  final String? mixtureCountError;
  final VoidCallback onRetryMixtureCount;

  final int? bestQuizPercentage;
  final int quizAttemptsCount;
  final bool loadingQuizHistory;
  final String? quizHistoryError;

  // Navigation callbacks
  final VoidCallback onOpenMixtureData;
  final VoidCallback onOpenQuizCard;
  final VoidCallback onOpenStructural;

  const HomeExplorePanel({
    super.key,
    required this.u,
    required this.isPhone,
    required this.scrollController,
    required this.mixtureCount,
    required this.loadingMixtureCount,
    required this.mixtureCountError,
    required this.onRetryMixtureCount,
    required this.bestQuizPercentage,
    required this.quizAttemptsCount,
    required this.loadingQuizHistory,
    required this.quizHistoryError,
    required this.onOpenMixtureData,
    required this.onOpenQuizCard,
    required this.onOpenStructural,
  });

  @override
  State<HomeExplorePanel> createState() => _HomeExplorePanelState();
}

class _HomeExplorePanelState extends State<HomeExplorePanel>
    with SingleTickerProviderStateMixin {
  final GlobalKey _panelKey = GlobalKey();
  bool _enteredView = false;
  late final AnimationController _popController;

  @override
  void initState() {
    super.initState();
    _popController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    widget.scrollController.addListener(_checkVisibility);
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkVisibility());
  }

  @override
  void dispose() {
    widget.scrollController.removeListener(_checkVisibility);
    _popController.dispose();
    super.dispose();
  }

  void _checkVisibility() {
    if (_enteredView || !mounted) return;
    final box = _panelKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;

    final viewportHeight = MediaQuery.sizeOf(context).height;
    final dy = box.localToGlobal(Offset.zero).dy;
    if (dy < viewportHeight * 0.92) {
      setState(() {
        _enteredView = true;
      });
      _popController.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    final u = widget.u;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion && !_enteredView) {
      _enteredView = true;
      _popController.value = 1.0;
    }

    return Container(
      width: double.infinity,
      color: HomeTokens.canvasBlack,
      padding: EdgeInsets.fromLTRB(
        widget.isPhone ? 16 * u : 69 * u,
        0,
        widget.isPhone ? 16 * u : 69 * u,
        widget.isPhone ? 72 * u : 150 * u,
      ),
      child: Center(
        child: Container(
          key: _panelKey,
          width: widget.isPhone ? double.infinity : 1302 * u,
          height: widget.isPhone ? null : 429 * u,
          decoration: BoxDecoration(
            color: HomeTokens.canvasBlack,
            borderRadius: BorderRadius.circular(14 * u),
            border: Border.all(color: HomeTokens.hairline28, width: 1),
          ),
          clipBehavior: Clip.antiAlias,
          child: widget.isPhone
              ? _buildPhonePanel(u, reduceMotion)
              : _buildWidePanel(u, reduceMotion),
        ),
      ),
    );
  }

  Widget _buildWidePanel(double u, bool reduceMotion) {
    return Stack(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(44 * u, 24 * u, 0, 24 * u),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Left column: heading + 3-line description
              SizedBox(
                width: 390 * u,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildHeadingWithTiles(u, showSecondTile: true),
                    SizedBox(height: 12 * u),
                    Text(
                      'Inspect real concrete batch proportions, curing ages and compressive strength results recorded across lab mixtures.',
                      style: HomeTokens.interTight(
                        size: HomeTokens.fs(14.5, u),
                        weight: 500,
                        color: HomeTokens.lightText.withValues(alpha: 0.72),
                        height: 1.48,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 32 * u),

              // Cards row (326u tall, right image card cut off by panel's right edge)
              Expanded(
                child: SizedBox(
                  height: 326 * u,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const NeverScrollableScrollPhysics(),
                    child: Row(
                      children: [
                        _buildMixtureCard(u, reduceMotion, width: 293 * u),
                        SizedBox(width: 16 * u),
                        _buildQuizBestCard(u, reduceMotion, width: 298 * u),
                        SizedBox(width: 16 * u),
                        _buildStructuralImageCard(
                          u,
                          reduceMotion,
                          width: 240 * u,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPhonePanel(double u, bool reduceMotion) {
    return Padding(
      padding: EdgeInsets.all(20 * u),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildHeadingWithTiles(u, showSecondTile: false),
          SizedBox(height: 14 * u),
          Text(
            'Inspect real concrete batch proportions, curing ages and compressive strength results recorded across lab mixtures.',
            style: HomeTokens.interTight(
              size: HomeTokens.fs(14, u),
              weight: 500,
              color: HomeTokens.lightText.withValues(alpha: 0.72),
              height: 1.48,
            ),
          ),
          SizedBox(height: 24 * u),
          SizedBox(
            height: 290 * u,
            child: _buildMixtureCard(u, reduceMotion, width: double.infinity),
          ),
          SizedBox(height: 14 * u),
          SizedBox(
            height: 250 * u,
            child: _buildQuizBestCard(u, reduceMotion, width: double.infinity),
          ),
          SizedBox(height: 14 * u),
          SizedBox(
            height: 200 * u,
            child: _buildStructuralImageCard(
              u,
              reduceMotion,
              width: double.infinity,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeadingWithTiles(double u, {required bool showSecondTile}) {
    final fontSize = widget.isPhone ? HomeTokens.fs(34, u) : HomeTokens.fs(48, u);
    final style = HomeTokens.interTight(
      size: fontSize,
      weight: 500,
      color: HomeTokens.lightText,
      height: 1.05,
      letterSpacing: -0.025 * fontSize,
    );

    final tileSize = widget.isPhone ? 58 * u : 88 * u;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Text('Explore\nReal Mix\nDesign\nData', style: style),
        // Asterisk frosted tile at top right of line 1
        Positioned(
          left: widget.isPhone ? 155 * u : 208 * u,
          top: -8 * u,
          child: _buildGlassIconTile(
            size: tileSize,
            u: u,
            child: Text(
              '*',
              style: HomeTokens.archivo(
                size: widget.isPhone ? 34 * u : 48 * u,
                weight: 500,
                color: Colors.white,
              ),
            ),
          ),
        ),
        // Four-dot frosted tile over "Data" (hidden on phone)
        if (showSecondTile)
          Positioned(
            left: 142 * u,
            bottom: -10 * u,
            child: _buildGlassIconTile(
              size: tileSize,
              u: u,
              child: SizedBox(
                width: 24 * u,
                height: 24 * u,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [_dot(u), _dot(u)],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [_dot(u), _dot(u)],
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _dot(double u) => Container(
        width: 7 * u,
        height: 7 * u,
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
      );

  Widget _buildGlassIconTile({
    required double size,
    required double u,
    required Widget child,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12 * u),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(12 * u),
            border: Border.all(color: HomeTokens.hairline28, width: 1),
          ),
          alignment: Alignment.center,
          child: child,
        ),
      ),
    );
  }

  Widget _buildMixtureCard(
    double u,
    bool reduceMotion, {
    required double width,
  }) {
    const icons = [
      Icons.grain_rounded, // cement
      Icons.layers_rounded, // slag
      Icons.blur_on_rounded, // fly ash
      Icons.water_drop_outlined, // water
      Icons.science_outlined, // superplasticizer
      Icons.landscape_outlined, // coarse aggregate
      Icons.texture_rounded, // fine aggregate
      Icons.schedule_rounded, // curing age
    ];

    return _HoverLiftCard(
      width: width,
      color: HomeTokens.panelLightCard,
      borderRadius: BorderRadius.circular(8 * u),
      reduceMotion: reduceMotion,
      onTap: widget.onOpenMixtureData,
      child: Padding(
        padding: EdgeInsets.all(20 * u),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // 4 x 2 grid of 48u round icons
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: icons.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 10 * u,
                crossAxisSpacing: 10 * u,
                childAspectRatio: 1,
              ),
              itemBuilder: (context, index) {
                Widget circle = Container(
                  width: 48 * u,
                  height: 48 * u,
                  decoration: const BoxDecoration(
                    color: HomeTokens.heroInk,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icons[index],
                    size: 20 * u,
                    color: Colors.white,
                  ),
                );

                if (reduceMotion) return circle;

                final start = (index * 0.06).clamp(0.0, 0.55);
                final end = (start + 0.45).clamp(0.0, 1.0);
                final anim = CurvedAnimation(
                  parent: _popController,
                  curve: Interval(start, end, curve: Curves.easeOutBack),
                );
                return AnimatedBuilder(
                  animation: anim,
                  builder: (context, child) {
                    final scale = 0.4 + 0.6 * anim.value;
                    return Transform.scale(scale: scale, child: child);
                  },
                  child: circle,
                );
              },
            ),

            // Bottom real count
            _buildMixtureCountFooter(u),
          ],
        ),
      ),
    );
  }

  Widget _buildMixtureCountFooter(double u) {
    if (widget.loadingMixtureCount) {
      return Row(
        children: [
          const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: HomeTokens.heroInk,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'Lab mix records',
            style: HomeTokens.interTight(
              size: HomeTokens.fs(13, u),
              weight: 500,
              color: HomeTokens.heroInk.withValues(alpha: 0.72),
            ),
          ),
        ],
      );
    }

    if (widget.mixtureCountError != null) {
      return InkWell(
        onTap: widget.onRetryMixtureCount,
        child: Row(
          children: [
            const Icon(Icons.refresh_rounded, size: 16, color: HomeTokens.heroInk),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                'Tap to retry mix count',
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
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.mixtureCount != null)
          HomeCountUpText(
            targetValue: widget.mixtureCount!,
            trigger: _enteredView,
            style: HomeTokens.archivo(
              size: HomeTokens.fs(38, u),
              weight: 640,
              color: HomeTokens.heroInk,
            ),
          ),
        SizedBox(height: 2 * u),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                'Lab mix records',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: HomeTokens.interTight(
                  size: HomeTokens.fs(13.5, u),
                  weight: 600,
                  color: HomeTokens.heroInk.withValues(alpha: 0.78),
                ),
              ),
            ),
            const SizedBox(width: 4),
            const Icon(
              Icons.north_east_rounded,
              size: 16,
              color: HomeTokens.heroInk,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuizBestCard(
    double u,
    bool reduceMotion, {
    required double width,
  }) {
    return _HoverLiftCard(
      width: width,
      color: HomeTokens.panelDarkCard,
      borderRadius: BorderRadius.circular(8 * u),
      reduceMotion: reduceMotion,
      onTap: widget.onOpenQuizCard,
      child: Padding(
        padding: EdgeInsets.all(22 * u),
        child: _buildQuizCardContent(u),
      ),
    );
  }

  Widget _buildQuizCardContent(double u) {
    if (widget.loadingQuizHistory) {
      return const Center(
        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
      );
    }

    if (widget.quizHistoryError != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Unable to load quiz history',
            style: HomeTokens.interTight(
              size: HomeTokens.fs(14, u),
              weight: 600,
              color: HomeTokens.lightText,
            ),
          ),
          SizedBox(height: 6 * u),
          Text(
            'Tap to open quiz progress',
            style: HomeTokens.interTight(
              size: HomeTokens.fs(12.5, u),
              weight: 500,
              color: HomeTokens.mutedText,
            ),
          ),
        ],
      );
    }

    final best = widget.bestQuizPercentage;
    final attempts = widget.quizAttemptsCount;

    if (best == null || attempts == 0) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: HomeTokens.hairline28),
            ),
            child: Text(
              'QUIZ BENCHMARK',
              style: HomeTokens.archivo(
                size: 11,
                weight: 600,
                color: HomeTokens.lightText,
                letterSpacing: 0.6,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Take your first quiz',
                style: HomeTokens.archivo(
                  size: HomeTokens.fs(24, u),
                  weight: 640,
                  color: HomeTokens.lightText,
                  height: 1.15,
                ),
              ),
              SizedBox(height: 8 * u),
              Text(
                '10 questions per category.\nScores save to your history.',
                style: HomeTokens.interTight(
                  size: HomeTokens.fs(13, u),
                  weight: 500,
                  color: HomeTokens.lightText.withValues(alpha: 0.72),
                  height: 1.4,
                ),
              ),
            ],
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Laurel badge reading PERSONAL BEST
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.workspace_premium_outlined,
              size: 18,
              color: HomeTokens.lightText,
            ),
            const SizedBox(width: 6),
            Text(
              'PERSONAL BEST',
              style: HomeTokens.archivo(
                size: 11,
                weight: 600,
                widthAxis: 108,
                color: HomeTokens.lightText,
                letterSpacing: 0.8,
              ),
            ),
          ],
        ),

        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HomeCountUpText(
              targetValue: best,
              trigger: _enteredView,
              suffix: '%',
              style: HomeTokens.archivo(
                size: HomeTokens.fs(52, u),
                weight: 680,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 6 * u),
            Text(
              'Best quiz score across $attempts ${attempts == 1 ? 'attempt' : 'attempts'} taken.',
              maxLines: 2,
              style: HomeTokens.interTight(
                size: HomeTokens.fs(13, u),
                weight: 500,
                color: HomeTokens.lightText.withValues(alpha: 0.72),
                height: 1.4,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStructuralImageCard(
    double u,
    bool reduceMotion, {
    required double width,
  }) {
    return _HoverLiftCard(
      width: width,
      color: const Color(0xFF151515),
      borderRadius: BorderRadius.circular(8 * u),
      reduceMotion: reduceMotion,
      onTap: widget.onOpenStructural,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/home_structural_detail.jpg',
            fit: BoxFit.cover,
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.80),
                ],
              ),
            ),
          ),
          Positioned(
            left: 14 * u,
            bottom: 14 * u,
            right: 14 * u,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'STRUCTURAL',
                  style: HomeTokens.archivo(
                    size: 11,
                    weight: 600,
                    color: Colors.white70,
                    letterSpacing: 0.7,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Explore category →',
                  style: HomeTokens.interTight(
                    size: HomeTokens.fs(13, u),
                    weight: 600,
                    color: Colors.white,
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

class _HoverLiftCard extends StatefulWidget {
  final double width;
  final Color color;
  final BorderRadius borderRadius;
  final bool reduceMotion;
  final VoidCallback onTap;
  final Widget child;

  const _HoverLiftCard({
    required this.width,
    required this.color,
    required this.borderRadius,
    required this.reduceMotion,
    required this.onTap,
    required this.child,
  });

  @override
  State<_HoverLiftCard> createState() => _HoverLiftCardState();
}

class _HoverLiftCardState extends State<_HoverLiftCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final dy = (!widget.reduceMotion && _hovered) ? -6.0 : 0.0;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: widget.reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(0, dy, 0),
        width: widget.width,
        decoration: BoxDecoration(
          color: widget.color,
          borderRadius: widget.borderRadius,
        ),
        clipBehavior: Clip.antiAlias,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
