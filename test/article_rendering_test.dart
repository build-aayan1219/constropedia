import 'package:constropedia/models/article.dart';
import 'package:constropedia/models/mixture_record.dart';
import 'package:constropedia/screens/component_detail_page.dart';
import 'package:constropedia/theme/app_theme.dart';
import 'package:constropedia/widgets/article_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final sampleArticle = Article(
    id: 'mat_reinforcing_steel',
    title: 'Reinforcing Steel (TMT & HYSD Bars)',
    description: 'High-strength deformed steel bars embedded in concrete.',
    content:
        '## Introduction\nSteel resists **tensile** stresses.\n\n- Fe 500D\n- Fe 550D',
    category: 'Materials',
    imageUrl: '',
  );

  group('ArticleImageResolver Tests', () {
    test('Resolves local asset paths for non-cement articles', () {
      expect(
        ArticleImageResolver.localAssetPathForArticle('mat_fly_ash'),
        'assets/images/articles/mat_fly_ash.jpg',
      );
      expect(
        ArticleImageResolver.localAssetPathForArticle('cement'),
        'assets/images/articles/cement.jpg',
      );
    });

    test('Resolves component image assets', () {
      expect(
        ArticleImageResolver.localAssetPathForComponent('blastFurnaceSlag'),
        'assets/images/articles/mat_ggbs.jpg',
      );
      expect(
        ArticleImageResolver.localAssetPathForComponent('flyAsh'),
        'assets/images/articles/mat_fly_ash.jpg',
      );
      expect(
        ArticleImageResolver.localAssetPathForComponent('water'),
        'assets/images/articles/mat_construction_water.jpg',
      );
      expect(
        ArticleImageResolver.localAssetPathForComponent('superplasticizer'),
        'assets/images/articles/mat_chemical_admixtures.jpg',
      );
      expect(
        ArticleImageResolver.localAssetPathForComponent('coarseAggregate'),
        'assets/images/articles/mat_concrete_aggregates.jpg',
      );
    });
  });

  group('ArticlePage Theme & Markdown Tests', () {
    testWidgets('Renders Markdown and readable text in Dark Mode (mobile 390px)', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ArticleImageView(article: sampleArticle),
                  Text(
                    sampleArticle.title,
                    style: AppTheme.darkTheme.textTheme.headlineMedium,
                  ),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: MarkdownBody(data: sampleArticle.content),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Reinforcing Steel (TMT & HYSD Bars)'), findsOneWidget);
      expect(find.byType(MarkdownBody), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Renders cleanly in Light Mode (desktop 1280px)', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 820),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ArticleImageView(article: sampleArticle),
                    Text(
                      sampleArticle.title,
                      style: AppTheme.lightTheme.textTheme.headlineMedium,
                    ),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: MarkdownBody(data: sampleArticle.content),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Reinforcing Steel (TMT & HYSD Bars)'), findsOneWidget);
      expect(find.byType(MarkdownBody), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('ComponentDetailPage renders in Dark Mode without errors', (
      tester,
    ) async {
      const comp = MixtureComponentItem(
        name: 'Fly Ash',
        value: '120',
        unit: 'kg/m³',
        fieldName: 'flyAsh',
        description: 'Fine pozzolanic particles.',
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: const ComponentDetailPage(component: comp),
        ),
      );
      await tester.pump();

      expect(find.text('Fly Ash'), findsNWidgets(2));
      expect(find.text('Read related article'), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  });
}
