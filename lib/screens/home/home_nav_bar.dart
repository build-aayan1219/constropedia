import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'home_tokens.dart';

/// Editorial monochrome top navigation bar with segmented pill, real date,
/// search/bookmarks/logout actions, and "Get Started" CTA.
class HomeTopNavBar extends StatefulWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelectTab;
  final VoidCallback onSearch;
  final VoidCallback onBookmarks;
  final VoidCallback onLogout;
  final VoidCallback onGetStarted;
  final bool darkSurface;
  final double u;
  final bool isPhone;

  const HomeTopNavBar({
    super.key,
    required this.selectedIndex,
    required this.onSelectTab,
    required this.onSearch,
    required this.onBookmarks,
    required this.onLogout,
    required this.onGetStarted,
    required this.u,
    required this.isPhone,
    this.darkSurface = false,
  });

  @override
  State<HomeTopNavBar> createState() => _HomeTopNavBarState();
}

class _HomeTopNavBarState extends State<HomeTopNavBar> {
  static const List<String> _tabs = [
    'Home',
    'Categories',
    'Quiz',
    'About Us',
  ];

  int? _hoveredTab;
  final List<GlobalKey> _tabKeys = List.generate(4, (_) => GlobalKey());
  final GlobalKey _pillKey = GlobalKey();
  double _indicatorLeft = 0;
  double _indicatorWidth = 0;
  bool _measured = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateIndicator());
  }

  @override
  void didUpdateWidget(covariant HomeTopNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex ||
        oldWidget.u != widget.u ||
        oldWidget.isPhone != widget.isPhone) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _updateIndicator());
    }
  }

  void _updateIndicator() {
    if (!mounted) return;
    final targetIndex = _hoveredTab ?? widget.selectedIndex;
    final pillCtx = _pillKey.currentContext;
    final tabCtx = _tabKeys[targetIndex].currentContext;
    if (pillCtx == null || tabCtx == null) return;

    final pillBox = pillCtx.findRenderObject() as RenderBox?;
    final tabBox = tabCtx.findRenderObject() as RenderBox?;
    if (pillBox == null || tabBox == null || !pillBox.hasSize || !tabBox.hasSize) {
      return;
    }

    final offset = tabBox.localToGlobal(Offset.zero, ancestor: pillBox);
    setState(() {
      _indicatorLeft = offset.dx;
      _indicatorWidth = tabBox.size.width;
      _measured = true;
    });
  }

  String _formattedToday() {
    final now = DateTime.now();
    const months = [
      'JAN',
      'FEB',
      'MAR',
      'APR',
      'MAY',
      'JUN',
      'JUL',
      'AUG',
      'SEP',
      'OCT',
      'NOV',
      'DEC',
    ];
    final dd = now.day.toString().padLeft(2, '0');
    return '$dd ${months[now.month - 1]} ${now.year}';
  }

  @override
  Widget build(BuildContext context) {
    final u = widget.u;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final pillHeight = math.max(44.0, 48 * u);
    final iconColor = widget.darkSurface ? HomeTokens.lightText : HomeTokens.heroInk;

    final segmentedPill = Container(
      key: _pillKey,
      height: pillHeight,
      padding: EdgeInsets.all(4 * math.min(u, 1.1)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        border: widget.darkSurface
            ? Border.all(color: HomeTokens.hairline28, width: 1)
            : null,
      ),
      child: Stack(
        alignment: Alignment.centerLeft,
        children: [
          if (_measured)
            AnimatedPositioned(
              duration: reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              left: _indicatorLeft - (4 * math.min(u, 1.1)),
              top: 0,
              bottom: 0,
              width: _indicatorWidth,
              child: Container(
                decoration: BoxDecoration(
                  color: HomeTokens.heroInk,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(_tabs.length, (index) {
              final target = _hoveredTab ?? widget.selectedIndex;
              final isHighlighted = target == index;
              return MouseRegion(
                cursor: SystemMouseCursors.click,
                onEnter: (_) {
                  setState(() => _hoveredTab = index);
                  _updateIndicator();
                },
                onExit: (_) {
                  setState(() => _hoveredTab = null);
                  _updateIndicator();
                },
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => widget.onSelectTab(index),
                  child: Container(
                    key: _tabKeys[index],
                    constraints: const BoxConstraints(minWidth: 44, minHeight: 40),
                    padding: EdgeInsets.symmetric(
                      horizontal: widget.isPhone ? 12 : math.max(14.0, 18 * u),
                    ),
                    alignment: Alignment.center,
                    child: AnimatedDefaultTextStyle(
                      duration: reduceMotion
                          ? Duration.zero
                          : const Duration(milliseconds: 180),
                      style: HomeTokens.interTight(
                        size: HomeTokens.fs(widget.isPhone ? 12.5 : 13.5, u),
                        weight: isHighlighted ? 600 : 500,
                        color: isHighlighted ? Colors.white : HomeTokens.heroInk,
                      ),
                      child: Text(_tabs[index]),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );

    if (widget.isPhone) {
      return Padding(
        padding: EdgeInsets.fromLTRB(16 * u, 16 * u, 16 * u, 8 * u),
        child: Row(
          children: [
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: segmentedPill,
              ),
            ),
            const SizedBox(width: 6),
            HomeTapTarget(
              onTap: widget.onSearch,
              tooltip: 'Search terms',
              child: Icon(Icons.search_rounded, size: 20, color: iconColor),
            ),
            HomeTapTarget(
              onTap: widget.onBookmarks,
              tooltip: 'Bookmarks',
              child: Icon(Icons.bookmark_border_rounded, size: 20, color: iconColor),
            ),
            HomeTapTarget(
              onTap: widget.onLogout,
              tooltip: 'Log out',
              child: Icon(Icons.logout_rounded, size: 19, color: iconColor),
            ),
            const SizedBox(width: 4),
            HomeHoverButton(
              onTap: widget.onGetStarted,
              backgroundColor:
                  widget.darkSurface ? Colors.white : HomeTokens.heroInk,
              borderRadius: BorderRadius.circular(10),
              minWidth: 44,
              minHeight: 44,
              padding: EdgeInsets.zero,
              child: Icon(
                Icons.north_east_rounded,
                size: 18,
                color: widget.darkSurface ? HomeTokens.heroInk : Colors.white,
              ),
            ),
          ],
        ),
      );
    }

    // Wide layout: left segmented pill, right real date + icon actions + Get Started ↗
    return Padding(
      padding: EdgeInsets.fromLTRB(57 * u, 56 * u, 57 * u, 0),
      child: Row(
        children: [
          segmentedPill,
          const Spacer(),
          Text(
            _formattedToday(),
            style: HomeTokens.interTight(
              size: HomeTokens.fs(13, u),
              weight: 500,
              color: widget.darkSurface
                  ? HomeTokens.lightText.withValues(alpha: 0.72)
                  : HomeTokens.heroInk.withValues(alpha: 0.72),
              letterSpacing: 0.4,
            ),
          ),
          SizedBox(width: 14 * u),
          HomeTapTarget(
            onTap: widget.onSearch,
            tooltip: 'Search terms',
            child: Icon(Icons.search_rounded, size: 20, color: iconColor),
          ),
          HomeTapTarget(
            onTap: widget.onBookmarks,
            tooltip: 'Bookmarks',
            child: Icon(Icons.bookmark_border_rounded, size: 20, color: iconColor),
          ),
          HomeTapTarget(
            onTap: widget.onLogout,
            tooltip: 'Log out',
            child: Icon(Icons.logout_rounded, size: 19, color: iconColor),
          ),
          SizedBox(width: 12 * u),
          HomeHoverButton(
            onTap: widget.onGetStarted,
            backgroundColor:
                widget.darkSurface ? Colors.white : HomeTokens.heroInk,
            minWidth: math.max(128.0, 144 * u),
            minHeight: math.max(44.0, 46 * u),
            padding: EdgeInsets.symmetric(horizontal: 18 * u, vertical: 10 * u),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Get Started',
                  style: HomeTokens.interTight(
                    size: HomeTokens.fs(13.5, u),
                    weight: 600,
                    color: widget.darkSurface ? HomeTokens.heroInk : Colors.white,
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  Icons.north_east_rounded,
                  size: 15,
                  color: widget.darkSurface ? HomeTokens.heroInk : Colors.white,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
