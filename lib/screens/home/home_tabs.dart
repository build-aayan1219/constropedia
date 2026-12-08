import 'package:flutter/material.dart';

import '../../widgets/app_ui.dart';
import 'home_nav_bar.dart';
import 'home_tokens.dart';

/// Section 7: Monochrome editorial Categories, Quiz, and About Us tabs.
class HomeSecondaryTabScaffold extends StatelessWidget {
  final double u;
  final bool isPhone;
  final int selectedTabIndex;
  final ValueChanged<int> onSelectTab;
  final VoidCallback onSearch;
  final VoidCallback onBookmarks;
  final VoidCallback onLogout;
  final VoidCallback onGetStarted;
  final Widget child;

  const HomeSecondaryTabScaffold({
    super.key,
    required this.u,
    required this.isPhone,
    required this.selectedTabIndex,
    required this.onSelectTab,
    required this.onSearch,
    required this.onBookmarks,
    required this.onLogout,
    required this.onGetStarted,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: HomeTokens.canvasBlack,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HomeTopNavBar(
            selectedIndex: selectedTabIndex,
            onSelectTab: onSelectTab,
            onSearch: onSearch,
            onBookmarks: onBookmarks,
            onLogout: onLogout,
            onGetStarted: onGetStarted,
            u: u,
            isPhone: isPhone,
            darkSurface: true,
          ),
          SizedBox(height: isPhone ? 8 * u : 24 * u),
          const Divider(height: 1, color: HomeTokens.hairline14),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class HomeCategoriesTab extends StatelessWidget {
  final double u;
  final bool isPhone;
  final List<String> categories;
  final Map<String, int> categoryCounts;
  final bool loadingCounts;
  final String? countsError;
  final VoidCallback onRetryCounts;
  final ValueChanged<String> onOpenCategory;

  const HomeCategoriesTab({
    super.key,
    required this.u,
    required this.isPhone,
    required this.categories,
    required this.categoryCounts,
    required this.loadingCounts,
    required this.countsError,
    required this.onRetryCounts,
    required this.onOpenCategory,
  });

  @override
  Widget build(BuildContext context) {
    final horizontalPad = isPhone ? 16 * u : 57 * u;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(horizontalPad, 28 * u, horizontalPad, 48 * u),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 1326 * u),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '● (CATEGORIES)',
                          style: HomeTokens.interTight(
                            size: 12,
                            weight: 600,
                            color: HomeTokens.mutedText,
                            letterSpacing: 0.6,
                          ),
                        ),
                        SizedBox(height: 10 * u),
                        Text(
                          'Knowledge Categories',
                          style: HomeTokens.archivo(
                            size: HomeTokens.fs(isPhone ? 28 : 40, u),
                            weight: 640,
                            color: HomeTokens.lightText,
                          ),
                        ),
                        SizedBox(height: 6 * u),
                        Text(
                          'Select any category to browse terms, specifications and codes.',
                          style: HomeTokens.interTight(
                            size: HomeTokens.fs(14, u),
                            weight: 500,
                            color: HomeTokens.lightText.withValues(alpha: 0.72),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (countsError != null)
                    HomeHoverButton(
                      onTap: onRetryCounts,
                      backgroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      child: Text(
                        'Retry counts',
                        style: HomeTokens.interTight(
                          size: 12.5,
                          weight: 600,
                          color: HomeTokens.heroInk,
                        ),
                      ),
                    ),
                ],
              ),
              SizedBox(height: 24 * u),
              if (categories.isEmpty)
                Text(
                  'No categories available.',
                  style: HomeTokens.interTight(
                    size: 14,
                    weight: 500,
                    color: HomeTokens.mutedText,
                  ),
                )
              else
                LayoutBuilder(
                  builder: (context, constraints) {
                    final cols = isPhone
                        ? 1
                        : (constraints.maxWidth > 900 ? 3 : 2);
                    const spacing = 14.0;
                    final itemWidth =
                        (constraints.maxWidth - spacing * (cols - 1)) / cols;

                    return Wrap(
                      spacing: spacing,
                      runSpacing: spacing,
                      children: categories.map((cat) {
                        final count = categoryCounts[cat];
                        return SizedBox(
                          width: itemWidth,
                          child: _MonochromeCategoryTile(
                            u: u,
                            title: cat,
                            icon: iconForCategory(cat),
                            subtitle: descriptionForCategory(cat),
                            count: count,
                            loading: loadingCounts && count == null,
                            onTap: () => onOpenCategory(cat),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MonochromeCategoryTile extends StatefulWidget {
  final double u;
  final String title;
  final IconData icon;
  final String subtitle;
  final int? count;
  final bool loading;
  final VoidCallback onTap;

  const _MonochromeCategoryTile({
    required this.u,
    required this.title,
    required this.icon,
    required this.subtitle,
    required this.count,
    required this.loading,
    required this.onTap,
  });

  @override
  State<_MonochromeCategoryTile> createState() =>
      _MonochromeCategoryTileState();
}

class _MonochromeCategoryTileState extends State<_MonochromeCategoryTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final dy = (!reduceMotion && _hovered) ? -2.0 : 0.0;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 180),
        transform: Matrix4.translationValues(0, dy, 0),
        decoration: BoxDecoration(
          color: _hovered ? const Color(0xFF101010) : HomeTokens.canvasBlack,
          borderRadius: BorderRadius.circular(8 * widget.u),
          border: Border.all(
            color: _hovered ? Colors.white54 : HomeTokens.hairline28,
            width: 1,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(8 * widget.u),
            onTap: widget.onTap,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: HomeTokens.hairline28),
                        ),
                        child: Icon(
                          widget.icon,
                          size: 20,
                          color: HomeTokens.lightText,
                        ),
                      ),
                      if (widget.loading)
                        const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 1.6,
                            color: Colors.white54,
                          ),
                        )
                      else if (widget.count != null)
                        Text(
                          '${widget.count} ${widget.count == 1 ? 'entry' : 'entries'}',
                          style: HomeTokens.interTight(
                            size: 12,
                            weight: 600,
                            color: HomeTokens.mutedText,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    widget.title,
                    style: HomeTokens.interTight(
                      size: 17,
                      weight: 700,
                      color: HomeTokens.lightText,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: HomeTokens.interTight(
                      size: 13,
                      weight: 500,
                      color: HomeTokens.mutedText,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Text(
                        'Browse',
                        style: HomeTokens.interTight(
                          size: 13,
                          weight: 600,
                          color: HomeTokens.lightText,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.north_east_rounded,
                        size: 14,
                        color: HomeTokens.lightText,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class HomeQuizTab extends StatelessWidget {
  final double u;
  final bool isPhone;
  final List<String> categories;
  final VoidCallback onStartQuiz;
  final VoidCallback onOpenHistory;

  const HomeQuizTab({
    super.key,
    required this.u,
    required this.isPhone,
    required this.categories,
    required this.onStartQuiz,
    required this.onOpenHistory,
  });

  @override
  Widget build(BuildContext context) {
    final horizontalPad = isPhone ? 16 * u : 57 * u;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(horizontalPad, 28 * u, horizontalPad, 48 * u),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 1326 * u),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '● (QUIZ)',
                          style: HomeTokens.interTight(
                            size: 12,
                            weight: 600,
                            color: HomeTokens.mutedText,
                            letterSpacing: 0.6,
                          ),
                        ),
                        SizedBox(height: 10 * u),
                        Text(
                          'Construction Quizzes',
                          style: HomeTokens.archivo(
                            size: HomeTokens.fs(isPhone ? 28 : 40, u),
                            weight: 640,
                            color: HomeTokens.lightText,
                          ),
                        ),
                        SizedBox(height: 6 * u),
                        Text(
                          '10 questions per category to test your knowledge.',
                          style: HomeTokens.interTight(
                            size: HomeTokens.fs(14, u),
                            weight: 500,
                            color: HomeTokens.lightText.withValues(alpha: 0.72),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  HomeHoverButton(
                    onTap: onOpenHistory,
                    backgroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 10,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.history_rounded,
                          size: 16,
                          color: HomeTokens.heroInk,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'History',
                          style: HomeTokens.interTight(
                            size: 13,
                            weight: 600,
                            color: HomeTokens.heroInk,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 24 * u),
              ...categories.map((cat) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: HomeTokens.canvasBlack,
                    borderRadius: BorderRadius.circular(8 * u),
                    border: Border.all(color: HomeTokens.hairline28, width: 1),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: HomeTokens.hairline28),
                        ),
                        child: Icon(
                          iconForCategory(cat),
                          size: 20,
                          color: HomeTokens.lightText,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              cat,
                              style: HomeTokens.interTight(
                                size: 16,
                                weight: 700,
                                color: HomeTokens.lightText,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '10 Questions · Scored & Saved',
                              style: HomeTokens.interTight(
                                size: 12.5,
                                weight: 500,
                                color: HomeTokens.mutedText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      HomeHoverButton(
                        onTap: onStartQuiz,
                        backgroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 10,
                        ),
                        child: Text(
                          'Start',
                          style: HomeTokens.interTight(
                            size: 13,
                            weight: 700,
                            color: HomeTokens.heroInk,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}

class HomeAboutTab extends StatelessWidget {
  final double u;
  final bool isPhone;

  const HomeAboutTab({
    super.key,
    required this.u,
    required this.isPhone,
  });

  @override
  Widget build(BuildContext context) {
    final horizontalPad = isPhone ? 16 * u : 57 * u;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(horizontalPad, 28 * u, horizontalPad, 48 * u),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 880 * u),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: EdgeInsets.all(isPhone ? 20 : 28),
                decoration: BoxDecoration(
                  color: HomeTokens.canvasBlack,
                  borderRadius: BorderRadius.circular(8 * u),
                  border: Border.all(color: HomeTokens.hairline28, width: 1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '● (ABOUT US)',
                      style: HomeTokens.interTight(
                        size: 12,
                        weight: 600,
                        color: HomeTokens.mutedText,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Constropedia',
                      style: HomeTokens.archivo(
                        size: HomeTokens.fs(isPhone ? 28 : 36, u),
                        weight: 640,
                        color: HomeTokens.lightText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Construction Knowledge & Learning App',
                      style: HomeTokens.interTight(
                        size: 14,
                        weight: 600,
                        color: HomeTokens.mutedText,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Constropedia is a curated construction knowledge platform tailored for junior engineers, diploma students, and site supervisors. It provides quick access to standardized terminology, material specifications, and field practices across five core civil engineering disciplines.',
                      style: HomeTokens.interTight(
                        size: 14.5,
                        weight: 500,
                        color: HomeTokens.lightText.withValues(alpha: 0.85),
                        height: 1.55,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: EdgeInsets.all(isPhone ? 20 : 28),
                decoration: BoxDecoration(
                  color: HomeTokens.canvasBlack,
                  borderRadius: BorderRadius.circular(8 * u),
                  border: Border.all(color: HomeTokens.hairline28, width: 1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Contact Us',
                      style: HomeTokens.archivo(
                        size: 20,
                        weight: 640,
                        color: HomeTokens.lightText,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _contactRow(
                      context,
                      icon: Icons.phone_outlined,
                      label: 'Phone',
                      value: '+91 88 0678 0101',
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Dialing: +91 88 0678 0101'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                    ),
                    const Divider(color: HomeTokens.hairline14, height: 24),
                    _contactRow(
                      context,
                      icon: Icons.email_outlined,
                      label: 'Email',
                      value: 'contact@binaryandbricks.com',
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Opening email: contact@binaryandbricks.com',
                            ),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                    ),
                    const Divider(color: HomeTokens.hairline14, height: 24),
                    _contactRow(
                      context,
                      icon: Icons.location_on_outlined,
                      label: 'Office',
                      value: 'Binary & Bricks Pvt Ltd, Pune, Maharashtra, India',
                    ),
                    const Divider(color: HomeTokens.hairline14, height: 24),
                    _contactRow(
                      context,
                      icon: Icons.schedule_rounded,
                      label: 'Hours',
                      value: 'Mon - Sat · 10:00 - 19:00 IST',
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

  Widget _contactRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    VoidCallback? onTap,
  }) {
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 19, color: HomeTokens.lightText),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: HomeTokens.interTight(
                    size: 11.5,
                    weight: 500,
                    color: HomeTokens.mutedText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: HomeTokens.interTight(
                    size: 14,
                    weight: 600,
                    color: HomeTokens.lightText,
                  ),
                ),
              ],
            ),
          ),
          if (onTap != null)
            const Icon(
              Icons.north_east_rounded,
              size: 16,
              color: HomeTokens.lightText,
            ),
        ],
      ),
    );

    if (onTap == null) return row;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: row,
    );
  }
}
