import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../models/article.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../services/local_quiz_data.dart';
import 'article_page.dart';
import 'bookmarks_page.dart';
import 'category_page.dart';
import 'cement_mixture_data_page.dart';
import 'home/home_explore_panel.dart';
import 'home/home_hero.dart';
import 'home/home_statement_section.dart';
import 'home/home_tabs.dart';
import 'home/home_tokens.dart';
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
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final ScrollController _scrollController = ScrollController();
  final GlobalKey _statementKey = GlobalKey();

  int _selectedTabIndex = 0; // 0: Home, 1: Categories, 2: Quiz, 3: About Us

  static const List<String> _categories = [
    'Materials',
    'Structural',
    'Finishing',
    'Site Safety',
    'Tools & Machinery',
  ];

  // User profile
  String _displayName = '';

  // Term of the Day
  Article? _termOfTheDay;
  bool _loadingTerm = true;
  String? _termError;

  // Real Firestore aggregate counts
  int? _totalArticlesCount;
  bool _loadingArticlesCount = true;
  String? _articlesCountError;

  int? _mixtureCount;
  bool _loadingMixtureCount = true;
  String? _mixtureCountError;

  Map<String, int> _categoryCounts = {};
  bool _loadingCategoryCounts = true;
  String? _categoryCountsError;

  // Real streams
  StreamSubscription<List<Map<String, dynamic>>>? _bookmarksSub;
  Set<String> _bookmarkedTitles = {};

  StreamSubscription<List<Map<String, dynamic>>>? _quizHistorySub;
  int? _bestQuizPercentage;
  int _quizAttemptsCount = 0;
  bool _loadingQuizHistory = true;
  String? _quizHistoryError;

  late final int _quizQuestionsTotal;

  @override
  void initState() {
    super.initState();
    _quizQuestionsTotal = LocalQuizData.getAllQuestions().length;
    _loadDisplayName();
    _loadTermOfTheDay();
    _loadTotalArticlesCount();
    _loadMixtureCount();
    _loadCategoryCounts();
    _listenBookmarks();
    _listenQuizHistory();
  }

  @override
  void dispose() {
    _bookmarksSub?.cancel();
    _quizHistorySub?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadDisplayName() async {
    try {
      final user = _authService.currentUser;
      if (user?.displayName != null && user!.displayName!.trim().isNotEmpty) {
        if (!mounted) return;
        setState(() {
          _displayName = user.displayName!.trim();
        });
        return;
      }

      final profile = await _firestoreService.getUserProfile();
      final name = profile.data()?['name']?.toString().trim() ?? '';
      if (!mounted) return;
      setState(() {
        _displayName = name;
      });
    } catch (e) {
      debugPrint('Unable to load user profile: $e');
    }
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

  Future<void> _loadTotalArticlesCount() async {
    setState(() {
      _loadingArticlesCount = true;
      _articlesCountError = null;
    });

    try {
      final aggregate = await _firestore.collection('articles').count().get();
      if (!mounted) return;
      setState(() {
        _totalArticlesCount = aggregate.count;
        _loadingArticlesCount = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadingArticlesCount = false;
        _articlesCountError = e.toString();
      });
    }
  }

  Future<void> _loadMixtureCount() async {
    setState(() {
      _loadingMixtureCount = true;
      _mixtureCountError = null;
    });

    try {
      final aggregate = await _firestore
          .collection('articles')
          .doc('cement')
          .collection('mixtureData')
          .count()
          .get();
      if (!mounted) return;
      setState(() {
        _mixtureCount = aggregate.count;
        _loadingMixtureCount = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadingMixtureCount = false;
        _mixtureCountError = e.toString();
      });
    }
  }

  Future<void> _loadCategoryCounts() async {
    setState(() {
      _loadingCategoryCounts = true;
      _categoryCountsError = null;
    });

    try {
      final results = await Future.wait(
        _categories.map((cat) async {
          final snap = await _firestore
              .collection('articles')
              .where('category', isEqualTo: cat)
              .count()
              .get();
          return MapEntry(cat, snap.count ?? 0);
        }),
      );
      if (!mounted) return;
      setState(() {
        _categoryCounts = Map.fromEntries(results);
        _loadingCategoryCounts = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadingCategoryCounts = false;
        _categoryCountsError = e.toString();
      });
    }
  }

  void _listenBookmarks() {
    _bookmarksSub = _firestoreService.getBookmarks().listen(
      (bookmarks) {
        if (!mounted) return;
        setState(() {
          _bookmarkedTitles = bookmarks
              .map((b) => b['title']?.toString() ?? '')
              .where((t) => t.isNotEmpty)
              .toSet();
        });
      },
      onError: (e) {
        debugPrint('Bookmark listener error: $e');
      },
    );
  }

  void _listenQuizHistory() {
    _quizHistorySub = _firestoreService.getQuizHistory().listen(
      (history) {
        if (!mounted) return;
        int? best;
        for (final attempt in history) {
          final pct = (attempt['percentage'] as num?)?.toInt() ?? 0;
          if (best == null || pct > best) {
            best = pct;
          }
        }
        setState(() {
          _bestQuizPercentage = best;
          _quizAttemptsCount = history.length;
          _loadingQuizHistory = false;
          _quizHistoryError = null;
        });
      },
      onError: (e) {
        if (!mounted) return;
        setState(() {
          _loadingQuizHistory = false;
          _quizHistoryError = e.toString();
        });
      },
    );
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

  void _openSearch([String? initialQuery]) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SearchPage(initialQuery: initialQuery),
      ),
    );
  }

  void _openBookmarks() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const BookmarksPage()),
    );
  }

  void _openQuizHistory() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const QuizHistoryPage()),
    );
  }

  void _openCategory(String category) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CategoryPage(categoryName: category),
      ),
    );
  }

  void _openArticle(Article article) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ArticlePage(article: article)),
    );
  }

  void _openMixtureData() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CementMixtureDataPage()),
    );
  }

  void _openQuizPage() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const QuizPage()),
    );
  }

  void _scrollToStatement() {
    final ctx = _statementKey.currentContext;
    if (ctx == null) return;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    Scrollable.ensureVisible(
      ctx,
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 650),
      curve: Curves.easeInOutCubic,
      alignment: 0.1,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HomeTokens.canvasBlack,
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final isPhone = HomeTokens.isPhone(width);
            final u = HomeTokens.unit(width);

            if (_selectedTabIndex == 0) {
              return SingleChildScrollView(
                controller: _scrollController,
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    HomeHeroSection(
                      u: u,
                      isPhone: isPhone,
                      scrollController: _scrollController,
                      selectedTabIndex: _selectedTabIndex,
                      onSelectTab: (idx) => setState(() => _selectedTabIndex = idx),
                      onSearch: () => _openSearch(),
                      onBookmarks: _openBookmarks,
                      onQuizHistory: _openQuizHistory,
                      onLogout: _logout,
                      onGetStarted: () => setState(() => _selectedTabIndex = 1),
                      displayName: _displayName,
                      totalArticlesCount: _totalArticlesCount,
                      loadingArticlesCount: _loadingArticlesCount,
                      articlesCountError: _articlesCountError,
                      onRetryArticlesCount: _loadTotalArticlesCount,
                      quizQuestionsTotal: _quizQuestionsTotal,
                      categories: _categories,
                      onOpenCategory: _openCategory,
                      onSearchTopic: (topic) => _openSearch(topic),
                      termOfTheDay: _termOfTheDay,
                      loadingTerm: _loadingTerm,
                      termError: _termError,
                      isTermBookmarked: _termOfTheDay != null &&
                          _bookmarkedTitles.contains(_termOfTheDay!.title),
                      onRefreshTerm: _loadTermOfTheDay,
                      onToggleTermBookmark: () {
                        if (_termOfTheDay != null) {
                          _toggleTermBookmark(_termOfTheDay!);
                        }
                      },
                      onOpenArticle: _openArticle,
                    ),
                    HomeStatementSection(
                      u: u,
                      isPhone: isPhone,
                      scrollController: _scrollController,
                      statementKey: _statementKey,
                      onScrollToStatement: _scrollToStatement,
                    ),
                    HomeExplorePanel(
                      u: u,
                      isPhone: isPhone,
                      scrollController: _scrollController,
                      mixtureCount: _mixtureCount,
                      loadingMixtureCount: _loadingMixtureCount,
                      mixtureCountError: _mixtureCountError,
                      onRetryMixtureCount: _loadMixtureCount,
                      bestQuizPercentage: _bestQuizPercentage,
                      quizAttemptsCount: _quizAttemptsCount,
                      loadingQuizHistory: _loadingQuizHistory,
                      quizHistoryError: _quizHistoryError,
                      onOpenMixtureData: _openMixtureData,
                      onOpenQuizCard: _quizAttemptsCount > 0
                          ? _openQuizHistory
                          : _openQuizPage,
                      onOpenStructural: () => _openCategory('Structural'),
                    ),
                  ],
                ),
              );
            }

            return HomeSecondaryTabScaffold(
              u: u,
              isPhone: isPhone,
              selectedTabIndex: _selectedTabIndex,
              onSelectTab: (idx) => setState(() => _selectedTabIndex = idx),
              onSearch: () => _openSearch(),
              onBookmarks: _openBookmarks,
              onLogout: _logout,
              onGetStarted: () => setState(() => _selectedTabIndex = 1),
              child: switch (_selectedTabIndex) {
                1 => HomeCategoriesTab(
                    u: u,
                    isPhone: isPhone,
                    categories: _categories,
                    categoryCounts: _categoryCounts,
                    loadingCounts: _loadingCategoryCounts,
                    countsError: _categoryCountsError,
                    onRetryCounts: _loadCategoryCounts,
                    onOpenCategory: _openCategory,
                  ),
                2 => HomeQuizTab(
                    u: u,
                    isPhone: isPhone,
                    categories: _categories,
                    onStartQuiz: _openQuizPage,
                    onOpenHistory: _openQuizHistory,
                  ),
                _ => HomeAboutTab(u: u, isPhone: isPhone),
              },
            );
          },
        ),
      ),
    );
  }
}
