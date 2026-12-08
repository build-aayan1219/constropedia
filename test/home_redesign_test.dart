import 'package:constropedia/models/article.dart';
import 'package:constropedia/screens/home/home_explore_panel.dart';
import 'package:constropedia/screens/home/home_hero.dart';
import 'package:constropedia/screens/home/home_statement_section.dart';
import 'package:constropedia/screens/home/home_tabs.dart';
import 'package:constropedia/screens/home/home_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const categories = [
    'Materials',
    'Structural',
    'Finishing',
    'Site Safety',
    'Tools & Machinery',
  ];

  final sampleArticle = Article(
    id: 'cement',
    title: 'Portland Cement',
    description: 'Hydraulic binder used in concrete construction.',
    content: 'Detailed engineering reference.',
    category: 'Materials',
  );

  Future<void> pumpHomeAtWidth(
    WidgetTester tester,
    double width,
    double height, {
    bool disableAnimations = false,
  }) async {
    tester.view.physicalSize = Size(width, height);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final scrollController = ScrollController();
    final statementKey = GlobalKey();
    addTearDown(scrollController.dispose);

    final isPhone = HomeTokens.isPhone(width);
    final u = HomeTokens.unit(width);

    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(
          size: Size(width, height),
          disableAnimations: disableAnimations,
        ),
        child: MaterialApp(
          home: Scaffold(
            backgroundColor: HomeTokens.canvasBlack,
            body: SingleChildScrollView(
              controller: scrollController,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  HomeHeroSection(
                    u: u,
                    isPhone: isPhone,
                    scrollController: scrollController,
                    selectedTabIndex: 0,
                    onSelectTab: (_) {},
                    onSearch: () {},
                    onBookmarks: () {},
                    onQuizHistory: () {},
                    onLogout: () {},
                    onGetStarted: () {},
                    displayName: 'Aayan',
                    totalArticlesCount: 120,
                    loadingArticlesCount: false,
                    articlesCountError: null,
                    onRetryArticlesCount: () {},
                    quizQuestionsTotal: 50,
                    categories: categories,
                    onOpenCategory: (_) {},
                    onSearchTopic: (_) {},
                    termOfTheDay: sampleArticle,
                    loadingTerm: false,
                    termError: null,
                    isTermBookmarked: false,
                    onRefreshTerm: () {},
                    onToggleTermBookmark: () {},
                    onOpenArticle: (_) {},
                  ),
                  HomeStatementSection(
                    u: u,
                    isPhone: isPhone,
                    scrollController: scrollController,
                    statementKey: statementKey,
                    onScrollToStatement: () {},
                  ),
                  HomeExplorePanel(
                    u: u,
                    isPhone: isPhone,
                    scrollController: scrollController,
                    mixtureCount: 1030,
                    loadingMixtureCount: false,
                    mixtureCountError: null,
                    onRetryMixtureCount: () {},
                    bestQuizPercentage: 90,
                    quizAttemptsCount: 4,
                    loadingQuizHistory: false,
                    quizHistoryError: null,
                    onOpenMixtureData: () {},
                    onOpenQuizCard: () {},
                    onOpenStructural: () {},
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 1500));
  }

  group('Homepage Redesign Responsive Layout Tests', () {
    testWidgets('Renders cleanly at 1440px wide with no overflow', (
      tester,
    ) async {
      await pumpHomeAtWidth(tester, 1440, 900);
      expect(find.text('BUILD'), findsOneWidget);
      expect(find.text('SMART'), findsOneWidget);
      expect(find.text('CONSTROPEDIA'), findsOneWidget);
      expect(find.text('Portland Cement'), findsOneWidget);
      expect(find.text('Lab mix records'), findsOneWidget);
      expect(find.text('PERSONAL BEST'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Renders cleanly at 1024px wide with no overflow', (
      tester,
    ) async {
      await pumpHomeAtWidth(tester, 1024, 768);
      expect(find.text('BUILD'), findsOneWidget);
      expect(find.text('CONSTROPEDIA'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Renders cleanly at 390px phone width with no overflow', (
      tester,
    ) async {
      await pumpHomeAtWidth(tester, 390, 844);
      expect(find.text('BUILD'), findsOneWidget);
      expect(find.text('Portland Cement'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Respects reduced motion (disableAnimations: true)', (
      tester,
    ) async {
      await pumpHomeAtWidth(tester, 1440, 900, disableAnimations: true);
      expect(find.text('BUILD'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Secondary tabs (Categories, Quiz, About Us) render cleanly', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      const u = 1.0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HomeSecondaryTabScaffold(
              u: u,
              isPhone: false,
              selectedTabIndex: 1,
              onSelectTab: (_) {},
              onSearch: () {},
              onBookmarks: () {},
              onLogout: () {},
              onGetStarted: () {},
              child: HomeCategoriesTab(
                u: u,
                isPhone: false,
                categories: categories,
                categoryCounts: const {'Materials': 20},
                loadingCounts: false,
                countsError: null,
                onRetryCounts: () {},
                onOpenCategory: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Knowledge Categories'), findsOneWidget);
      expect(find.text('Materials'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
