import 'package:flutter/material.dart';

import '../models/article.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../widgets/app_background.dart';
import '../widgets/app_ui.dart';
import '../widgets/category_card.dart';
import 'article_page.dart';
import 'bookmarks_page.dart';
import 'category_page.dart';
import 'quiz_history_page.dart';
import 'quiz_page.dart';
import 'search_page.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  final AuthService _authService = AuthService();

  int _selectedTabIndex = 0; // 0: Home, 1: Categories, 2: Quiz, 3: About Us

  static const List<String> _categories = [
    'Materials',
    'Structural',
    'Finishing',
    'Site Safety',
    'Tools & Machinery',
  ];

  Article? _termOfTheDay;
  bool _loadingTerm = true;
  String? _termError;

  Map<String, int> _categoryCounts = {};
  Set<String> _bookmarkedTitles = {};

  @override
  void initState() {
    super.initState();
    _loadTermOfTheDay();
    _loadCategoryCounts();
    _listenBookmarks();
  }

  Future<void> _loadTermOfTheDay() async {
    setState(() {
      _loadingTerm = true;
      _termError = null;
    });

    try {
      final articles = await _firestoreService.getArticles();
      if (!mounted) return;

      Article? selected;
      if (articles.isNotEmpty) {
        final now = DateTime.now();
        final startOfYear = DateTime(now.year, 1, 1);
        final dayOfYear = now.difference(startOfYear).inDays;
        final index = dayOfYear.abs() % articles.length;
        selected = articles[index];
      }

      setState(() {
        _termOfTheDay = selected;
        _loadingTerm = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadingTerm = false;
        _termError = e.toString();
      });
    }
  }

  Future<void> _loadCategoryCounts() async {
    try {
      final map = <String, int>{};
      for (final cat in _categories) {
        final list = await _firestoreService.getArticlesByCategory(cat);
        map[cat] = list.length;
      }
      if (!mounted) return;
      setState(() {
        _categoryCounts = map;
      });
    } catch (e) {
      debugPrint('Category count notice: $e');
    }
  }

  void _listenBookmarks() {
    _firestoreService.getBookmarks().listen((bookmarks) {
      if (!mounted) return;
      setState(() {
        _bookmarkedTitles = bookmarks
            .map((b) => b['title']?.toString() ?? '')
            .where((t) => t.isNotEmpty)
            .toSet();
      });
    });
  }

  Future<void> _toggleTermBookmark(Article article) async {
    final isSaved = _bookmarkedTitles.contains(article.title);
    try {
      if (isSaved) {
        await _firestoreService.removeBookmark(
          articleId: article.id,
          title: article.title,
        );
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Removed from bookmarks'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else {
        await _firestoreService.addBookmark(
          articleId: article.id,
          title: article.title,
          description: article.description,
          content: article.content,
          category: article.category,
          imageUrl: article.imageUrl,
        );
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Saved to bookmarks'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Bookmark error: $e'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _logout() async {
    await _authService.signOut();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Dark fallback so the screen is never empty while the asset loads
      backgroundColor: const Color(0xFF161514),
      body: AppBackground(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Transparent Top Bar
            _buildTransparentTopBar(),

            // 2. Active Tab Content
            Expanded(
              child: IndexedStack(
                index: _selectedTabIndex,
                children: [
                  _buildHomeTabContent(),
                  _buildCategoriesTabContent(),
                  _buildQuizTabContent(),
                  _buildAboutUsTabContent(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // TRANSPARENT TOP BAR MATCHING REFERENCE HERO
  // ===========================================================================
  Widget _buildTransparentTopBar() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 800;

        if (isNarrow) {
          // Responsive Top Bar (<800px):
          // Top Row: Logo + App Name (Left) | Action Icons + optional Get Started (Right)
          // Horizontally scrollable row below it for tabs: Home, Categories, Quiz, About Us
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            color: Colors.transparent,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    // Left: Logo (32x32 circle) + SizedBox(width: 10) + Text("Constropedia")
                    Flexible(child: _buildBrandLogo()),
                    const Spacer(),

                    // Right: Get Started + Action icons with 8px spacing
                    if (constraints.maxWidth >= 520) ...[
                      _buildGetStartedButton(),
                      const SizedBox(width: 8),
                    ],
                    _buildTopActionIcons(),
                  ],
                ),
                const SizedBox(height: 12),

                // Center tabs in a separate horizontally scrollable row under top bar
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    children: [
                      _buildTextTab('Home', 0),
                      _buildTextTab('Categories', 1),
                      _buildTextTab('Quiz', 2),
                      _buildTextTab('About Us', 3),
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        // Wide Layout (>= 800px):
        // Single Row inside padded container (horizontal padding 24, vertical 12)
        // Left: Logo + Constropedia
        // Center: Expanded/Flexible Row of 4 tab labels (Home, Categories, Quiz, About Us)
        // Right: Get Started + Actions
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          color: Colors.transparent,
          child: Row(
            children: [
              // Left: Logo (32x32 circle) + SizedBox(width: 10) + Text("Constropedia")
              _buildBrandLogo(),

              // Center: Expanded/Flexible so it can NEVER overlap left or right groups
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildTextTab('Home', 0),
                    _buildTextTab('Categories', 1),
                    _buildTextTab('Quiz', 2),
                    _buildTextTab('About Us', 3),
                  ],
                ),
              ),

              // Right: dark pill "Get Started →" + small icons with 8px spacing
              _buildGetStartedButton(),
              const SizedBox(width: 8),
              _buildTopActionIcons(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBrandLogo() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: const Color(0xFFD97706),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.35),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: const Icon(
            Icons.construction_rounded,
            size: 18,
            color: Colors.white,
          ),
        ),
        const SizedBox(width: 10),
        const Text(
          'Constropedia',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18.5,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
          ),
        ),
      ],
    );
  }

  Widget _buildTextTab(String title, int index) {
    final isActive = _selectedTabIndex == index;

    return InkWell(
      onTap: () {
        setState(() {
          _selectedTabIndex = index;
        });
      },
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: TextStyle(
                color: isActive ? Colors.white : Colors.white70,
                fontSize: 14.5,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                letterSpacing: 0.2,
              ),
            ),
            const SizedBox(height: 4),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 2,
              width: isActive ? 28 : 0,
              decoration: BoxDecoration(
                color: const Color(0xFFE6A65D),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGetStartedButton() {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF1E1D1C),
        foregroundColor: Colors.white,
        elevation: 0,
        minimumSize: Size.zero,
        side: BorderSide(
          color: Colors.white.withValues(alpha: 0.20),
          width: 0.8,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
      onPressed: () {
        setState(() {
          _selectedTabIndex = 1; // Navigates to Categories
        });
      },
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Get Started',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
          SizedBox(width: 5),
          Icon(Icons.arrow_forward_rounded, size: 14),
        ],
      ),
    );
  }

  Widget _buildTopActionIcons() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: const Icon(Icons.search_rounded, color: Colors.white, size: 21),
          tooltip: 'Search Terms',
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SearchPage()),
            );
          },
        ),
        const SizedBox(width: 8),
        IconButton(
          icon: const Icon(
            Icons.bookmark_outline_rounded,
            color: Colors.white,
            size: 21,
          ),
          tooltip: 'Bookmarks',
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const BookmarksPage()),
            );
          },
        ),
        const SizedBox(width: 8),
        IconButton(
          icon: const Icon(
            Icons.logout_rounded,
            color: Colors.white70,
            size: 20,
          ),
          tooltip: 'Log out',
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          onPressed: _logout,
        ),
      ],
    );
  }

  // ===========================================================================
  // TAB 1: HOME SCREEN (ONE CONTINUOUS SCREEN OVER THE WALLPAPER)
  // ===========================================================================
  Widget _buildHomeTabContent() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
      child: Align(
        alignment: Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Pill tag: "Build Your Knowledge"
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.25),
                    width: 0.8,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: Color(0xFFE6A65D),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Build Your Knowledge',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // 2. Headline in 3 lines: "Construction" / "Knowledge" (amber) / "Made Simple"
              RichText(
                text: const TextSpan(
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: 42,
                    fontWeight: FontWeight.w900,
                    height: 1.12,
                    letterSpacing: -0.8,
                    color: Colors.white,
                  ),
                  children: [
                    TextSpan(text: 'Construction\n'),
                    TextSpan(
                      text: 'Knowledge\n',
                      style: TextStyle(color: Color(0xFFE6A65D)),
                    ),
                    TextSpan(text: 'Made Simple'),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // 3. Subtitle
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Text(
                  'A reliable reference for construction terminology, material specifications and standard practices, with quizzes to test yourself.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 14,
                    height: 1.5,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // 4. Buttons side by side, NOT full width, 48dp high, pill-shaped
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1E1D1C),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        minimumSize: Size.zero,
                        side: BorderSide(
                          color: Colors.white.withValues(alpha: 0.24),
                          width: 0.8,
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 22),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      onPressed: () {
                        setState(() {
                          _selectedTabIndex = 1; // Categories
                        });
                      },
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Explore Categories',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(width: 6),
                          Icon(Icons.arrow_forward_rounded, size: 16),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 48,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        minimumSize: Size.zero,
                        side: BorderSide(
                          color: Colors.white.withValues(alpha: 0.35),
                          width: 1,
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const SearchPage()),
                        );
                      },
                      icon: const Icon(Icons.search_rounded, size: 16),
                      label: const Text(
                        'Search Terms',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),

              // 5. Frosted-glass stats strip at the bottom of the first section
              GlassCard(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildGlassStat(
                        icon: Icons.menu_book_rounded,
                        value: '100+',
                        label: 'Curated Entries',
                      ),
                    ),
                    Container(
                      height: 32,
                      width: 0.8,
                      color: Colors.white.withValues(alpha: 0.18),
                    ),
                    Expanded(
                      child: _buildGlassStat(
                        icon: Icons.category_rounded,
                        value: '5',
                        label: 'Categories',
                      ),
                    ),
                    Container(
                      height: 32,
                      width: 0.8,
                      color: Colors.white.withValues(alpha: 0.18),
                    ),
                    Expanded(
                      child: _buildGlassStat(
                        icon: Icons.quiz_rounded,
                        value: '10',
                        label: 'Questions/Quiz',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // 6. "Term of the Day" Glass Card (On the same wallpaper)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.wb_sunny_outlined,
                        size: 20,
                        color: Color(0xFFE6A65D),
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Term of the Day',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    tooltip: 'Refresh term',
                    icon: const Icon(
                      Icons.refresh_rounded,
                      size: 20,
                      color: Colors.white70,
                    ),
                    onPressed: _loadTermOfTheDay,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _buildTermOfTheDayGlassCard(),
              const SizedBox(height: 28),

              // 7. "Browse by Category" Chips (On the same wallpaper)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Browse by Category',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: -0.3,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _selectedTabIndex = 1; // Categories
                      });
                    },
                    child: const Text(
                      'See all →',
                      style: TextStyle(
                        color: Color(0xFFE6A65D),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _buildBrowseCategoryGlassChips(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGlassStat({
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 17, color: const Color(0xFFFDE68A)),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 1),
        Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.75),
            fontSize: 10.5,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildTermOfTheDayGlassCard() {
    if (_loadingTerm) {
      return const GlassCard(
        child: SizedBox(
          height: 90,
          child: Center(
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              color: Color(0xFFE6A65D),
            ),
          ),
        ),
      );
    }

    if (_termError != null) {
      return GlassCard(
        child: Text(
          'Error loading term: $_termError',
          style: const TextStyle(fontSize: 12.5, color: Colors.white70),
        ),
      );
    }

    final article = _termOfTheDay;
    if (article == null) {
      return const SizedBox.shrink();
    }

    final isSaved = _bookmarkedTitles.contains(article.title);

    return GlassCard(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ArticlePage(article: article)),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CategoryChip(label: article.category),
              IconButton(
                icon: Icon(
                  isSaved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  color: isSaved ? const Color(0xFFE6A65D) : Colors.white60,
                  size: 22,
                ),
                onPressed: () => _toggleTermBookmark(article),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            article.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 17.5,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            article.description.isNotEmpty
                ? article.description
                : 'Definition and engineering reference in Constropedia.',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12.5,
              height: 1.45,
              color: Colors.white.withValues(alpha: 0.82),
            ),
          ),
          const SizedBox(height: 10),
          const Row(
            children: [
              Text(
                'Read more',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFFE6A65D),
                ),
              ),
              SizedBox(width: 4),
              Icon(
                Icons.arrow_forward_rounded,
                size: 14,
                color: Color(0xFFE6A65D),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBrowseCategoryGlassChips() {
    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final cat = _categories[index];
          final count = _categoryCounts[cat];

          return GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            borderRadius: 22,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CategoryPage(categoryName: cat),
                ),
              );
            },
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  iconForCategory(cat),
                  size: 15,
                  color: const Color(0xFFE6A65D),
                ),
                const SizedBox(width: 7),
                Text(
                  count != null ? '$cat ($count)' : cat,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ===========================================================================
  // TAB 2: CATEGORIES (ON THE SAME WALLPAPER WITH COMPACT GLASS CARDS)
  // ===========================================================================
  Widget _buildCategoriesTabContent() {
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        const Text(
          'Knowledge Categories',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: Colors.white,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Select any category to browse terms, specifications and codes.',
          style: TextStyle(
            fontSize: 13,
            color: Colors.white.withValues(alpha: 0.75),
          ),
        ),
        const SizedBox(height: 14),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _categories.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.45,
          ),
          itemBuilder: (context, index) {
            final cat = _categories[index];
            final count = _categoryCounts[cat];
            return CategoryCard(
              title: cat,
              icon: iconForCategory(cat),
              entryCount: count,
            );
          },
        ),
      ],
    );
  }

  // ===========================================================================
  // TAB 3: QUIZ TAB (ON THE SAME WALLPAPER WITH GLASS CARDS)
  // ===========================================================================
  Widget _buildQuizTabContent() {
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Construction Quizzes',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '10 questions per category to test your knowledge.',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.75),
                    ),
                  ),
                ],
              ),
            ),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                minimumSize: Size.zero,
                side: BorderSide(
                  color: Colors.white.withValues(alpha: 0.35),
                  width: 0.8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const QuizHistoryPage()),
                );
              },
              icon: const Icon(Icons.history_rounded, size: 16),
              label: const Text('History'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ..._categories.map((cat) {
          return GlassCard(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD97706).withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: const Color(0xFFD97706).withValues(alpha: 0.4),
                      width: 0.8,
                    ),
                  ),
                  child: Icon(
                    iconForCategory(cat),
                    color: const Color(0xFFFDE68A),
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cat,
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '10 Questions · Scored & Saved',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: Colors.white.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE6A65D),
                    foregroundColor: const Color(0xFF1E1D1C),
                    elevation: 0,
                    minimumSize: Size.zero,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const QuizPage()),
                    );
                  },
                  child: const Text(
                    'Start',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  // ===========================================================================
  // TAB 4: ABOUT US TAB (ON THE SAME WALLPAPER WITH GLASS CARDS)
  // ===========================================================================
  Widget _buildAboutUsTabContent() {
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
      children: [
        GlassCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: const BoxDecoration(
                  color: Color(0xFFD97706),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.construction_rounded,
                  size: 28,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Constropedia',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Construction Knowledge & Learning App',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFE6A65D),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Constropedia is a curated construction knowledge platform tailored for junior engineers, diploma students, and site supervisors. It provides quick access to standardized terminology, material specifications, and field practices across five core civil engineering disciplines.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.45,
                  color: Colors.white.withValues(alpha: 0.85),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Contact Us',
          style: TextStyle(
            fontSize: 16.5,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        GlassCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Column(
            children: [
              _buildContactItem(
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
              Divider(color: Colors.white.withValues(alpha: 0.12), height: 16),
              _buildContactItem(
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
              Divider(color: Colors.white.withValues(alpha: 0.12), height: 16),
              _buildContactItem(
                icon: Icons.location_on_outlined,
                label: 'Office',
                value: 'Binary & Bricks Pvt Ltd, Pune, Maharashtra, India',
                onTap: null,
              ),
              Divider(color: Colors.white.withValues(alpha: 0.12), height: 16),
              _buildContactItem(
                icon: Icons.schedule_rounded,
                label: 'Hours',
                value: 'Mon - Sat · 10:00 - 19:00 IST',
                onTap: null,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildContactItem({
    required IconData icon,
    required String label,
    required String value,
    required VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFFFDE68A), size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w500,
                      color: Colors.white.withValues(alpha: 0.6),
                    ),
                  ),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: onTap != null
                          ? const Color(0xFFE6A65D)
                          : Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            if (onTap != null)
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 13,
                color: Colors.white.withValues(alpha: 0.5),
              ),
          ],
        ),
      ),
    );
  }
}
