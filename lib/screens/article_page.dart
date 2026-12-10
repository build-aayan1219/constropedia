import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../models/article.dart';
import '../models/mixture_record.dart';
import '../services/firestore_service.dart';
import '../theme/app_theme.dart';
import '../widgets/article_image.dart';
import '../widgets/app_ui.dart';
import 'cement_mixture_data_page.dart';
import 'component_detail_page.dart';

class ArticlePage extends StatefulWidget {
  final Article article;

  const ArticlePage({super.key, required this.article});

  @override
  State<ArticlePage> createState() => _ArticlePageState();
}

class _ArticlePageState extends State<ArticlePage> {
  final FirestoreService _firestoreService = FirestoreService();

  bool isBookmarked = false;
  bool isLoading = true;

  ConcreteMixtureRecord? _sampleMixtureRecord;
  bool _isLoadingMixture = false;
  String? _mixtureError;

  bool get _isCementArticle {
    final id = widget.article.id.trim().toLowerCase();
    return id == 'cement' || id == 'mat_cement';
  }

  String? get _supplementaryDatasetSubtitle {
    switch (widget.article.id) {
      case 'mat_ggbs':
      case 'mat_fly_ash':
      case 'mat_concrete_aggregates':
      case 'mat_construction_water':
      case 'mat_chemical_admixtures':
        return 'Explore 1,030 laboratory concrete mix records containing actual ${widget.article.title.toLowerCase()} quantities, curing age, and compressive strength.';
      case 'tm_ctm_machine':
        return 'Supplementary resource: 1,030 laboratory compressive strength (MPa) results (does not include machine testing logs).';
      case 'str_concrete_curing':
        return 'Supplementary resource: 1,030 laboratory records with curing age (days) and compressive strength (does not detail curing methods).';
      case 'tm_concrete_mixer':
      case 'tm_concrete_pump':
        return 'Supplementary resource: 1,030 laboratory concrete mix proportions (does not include equipment performance metrics).';
      default:
        return null;
    }
  }

  @override
  void initState() {
    super.initState();
    checkBookmark();
    if (_isCementArticle) {
      _loadSampleMixture();
    }
  }

  Future<void> _loadSampleMixture() async {
    setState(() {
      _isLoadingMixture = true;
      _mixtureError = null;
    });

    try {
      final sample = await _firestoreService.getSampleMixtureRecord(
        articleId: 'cement',
      );

      if (!mounted) return;
      setState(() {
        _sampleMixtureRecord = sample;
        _isLoadingMixture = false;
        if (sample == null) {
          _mixtureError = 'Unable to load mixture data. Please tap retry.';
        }
      });
    } catch (e) {
      debugPrint('Error loading mixture sample: $e');
      if (!mounted) return;
      setState(() {
        _mixtureError = 'Unable to load mixture data. Please try again.\n$e';
        _isLoadingMixture = false;
      });
    }
  }

  Future<void> checkBookmark() async {
    try {
      final bookmarked = await _firestoreService.isBookmarked(
        articleId: widget.article.id,
        title: widget.article.title,
      );

      if (!mounted) return;

      setState(() {
        isBookmarked = bookmarked;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      debugPrint('Error checking bookmark: $e');
    }
  }

  Future<void> toggleBookmark() async {
    if (isLoading) return;

    setState(() {
      isLoading = true;
    });

    try {
      if (isBookmarked) {
        await _firestoreService.removeBookmark(
          articleId: widget.article.id,
          title: widget.article.title,
        );

        if (!mounted) return;

        setState(() {
          isBookmarked = false;
          isLoading = false;
        });

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Removed from bookmarks')));
      } else {
        await _firestoreService.addBookmark(
          articleId: widget.article.id,
          title: widget.article.title,
          description: widget.article.description,
          content: widget.article.content,
          category: widget.article.category,
          imageUrl: widget.article.imageUrl,
        );

        if (!mounted) return;

        setState(() {
          isBookmarked = true;
          isLoading = false;
        });

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Added to bookmarks')));
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.\n$e')),
      );

      debugPrint('Bookmark error: $e');
    }
  }

  Widget _buildMixtureLinkCard({
    required String title,
    required String subtitle,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppSectionHeader(title: title, subtitle: subtitle),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CementMixtureDataPage(
                        articleId: _isCementArticle ? 'cement' : widget.article.id,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.table_chart_outlined),
                label: const Text('View mixture data'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildArticleImage() {
    return ArticleImageView(
      article: widget.article,
      height: 240,
      borderRadius: AppTheme.radius,
    );
  }

  @override
  Widget build(BuildContext context) {
    final article = widget.article;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Article'),
        actions: [
          IconButton(
            tooltip: isBookmarked ? 'Remove bookmark' : 'Add bookmark',
            onPressed: isLoading ? null : toggleBookmark,
            icon: Icon(
              isBookmarked
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              color: isBookmarked ? AppColors.orange : null,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildArticleImage(),
                const SizedBox(height: 18),
                Align(
                  alignment: Alignment.centerLeft,
                  child: CategoryChip(label: article.category),
                ),
                const SizedBox(height: 10),
                Text(
                  article.title,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 20),
                const AppSectionHeader(title: 'Definition'),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        article.description,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const AppSectionHeader(title: 'Content'),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: article.content.isNotEmpty
                          ? MarkdownBody(
                              data: article.content,
                              selectable: true,
                              styleSheet: MarkdownStyleSheet.fromTheme(
                                Theme.of(context),
                              ).copyWith(
                                p: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.copyWith(height: 1.65),
                                h2: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(
                                      color: AppColors.orange,
                                      fontWeight: FontWeight.w800,
                                      height: 1.6,
                                    ),
                                h3: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w700),
                                listBullet: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.copyWith(color: AppColors.orange),
                                strong: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                            )
                          : Text(
                              'No content available for this article.',
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (_isCementArticle) ...[
                  _buildConcreteMixtureSection(),
                  const SizedBox(height: 24),
                ] else if (_supplementaryDatasetSubtitle != null) ...[
                  _buildMixtureLinkCard(
                    title: 'Concrete Mixture Lab Dataset',
                    subtitle: _supplementaryDatasetSubtitle!,
                  ),
                  const SizedBox(height: 24),
                ],
                if (ArticleImageResolver.localAssetPathForArticle(
                      article.id,
                    ) !=
                    null) ...[
                  Text(
                    'Image source: Wikimedia Commons (CC / Public Domain).',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                  const SizedBox(height: 16),
                ],
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: isLoading ? null : toggleBookmark,
                    icon: Icon(
                      isBookmarked
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                    ),
                    label: Text(
                      isBookmarked ? 'Remove bookmark' : 'Bookmark article',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildConcreteMixtureSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AppSectionHeader(
          title: 'Concrete mixture components',
          subtitle:
              'Standard component proportions and performance metrics from laboratory concrete mixes.',
        ),
        const SizedBox(height: 14),
        if (_isLoadingMixture)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 12),
                  Text('Loading mixture components...'),
                ],
              ),
            ),
          )
        else if (_mixtureError != null)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  Text(
                    _mixtureError!,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: _loadSampleMixture,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          )
        else if (_sampleMixtureRecord == null)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  const Text('No mixture data available.'),
                  const SizedBox(height: 10),
                  ElevatedButton.icon(
                    onPressed: _loadSampleMixture,
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Reload'),
                  ),
                ],
              ),
            ),
          )
        else ...[
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _sampleMixtureRecord!.components.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.45,
            ),
            itemBuilder: (context, idx) {
              final comp = _sampleMixtureRecord!.components[idx];
              return _buildComponentCard(comp);
            },
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CementMixtureDataPage(),
                  ),
                );
              },
              icon: const Icon(Icons.table_chart_outlined),
              label: const Text('View mixture data'),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildComponentCard(MixtureComponentItem comp) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTheme.radius),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ComponentDetailPage(component: comp),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                comp.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Flexible(
                    child: Text(
                      comp.value,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.orangeDark,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    comp.unit,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
