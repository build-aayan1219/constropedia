import 'package:flutter/material.dart';

import '../models/article.dart';
import '../theme/app_theme.dart';

/// Centralized image resolver for curated articles and concrete mixture components.
class ArticleImageResolver {
  ArticleImageResolver._();

  static String? localAssetPathForArticle(String articleId) {
    final id = articleId.trim();
    if (id.isEmpty || id == 'cement') return null;
    return 'assets/images/articles/$id.jpg';
  }

  static String? localAssetPathForComponent(String fieldName) {
    switch (fieldName) {
      case 'blastFurnaceSlag':
        return 'assets/images/articles/mat_ggbs.jpg';
      case 'flyAsh':
        return 'assets/images/articles/mat_fly_ash.jpg';
      case 'water':
        return 'assets/images/articles/mat_construction_water.jpg';
      case 'superplasticizer':
        return 'assets/images/articles/mat_chemical_admixtures.jpg';
      case 'coarseAggregate':
      case 'fineAggregate':
        return 'assets/images/articles/mat_concrete_aggregates.jpg';
      default:
        return null;
    }
  }
}

/// Renders an article's primary image (network URL or local asset) with
/// rounded corners, loading indicator, and graceful fallback.
class ArticleImageView extends StatelessWidget {
  final Article article;
  final double height;
  final double borderRadius;

  const ArticleImageView({
    super.key,
    required this.article,
    this.height = 240,
    this.borderRadius = AppTheme.radius,
  });

  @override
  Widget build(BuildContext context) {
    final url = article.imageUrl?.trim() ?? '';
    final isNetwork = url.startsWith('http://') || url.startsWith('https://');
    final localAsset = url.startsWith('assets/')
        ? url
        : ArticleImageResolver.localAssetPathForArticle(article.id);

    if (isNetwork) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: Image.network(
          url,
          width: double.infinity,
          height: height,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Container(
              width: double.infinity,
              height: height,
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: const Center(child: CircularProgressIndicator()),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            if (localAsset != null) {
              return _buildAssetImage(context, localAsset);
            }
            return const SizedBox.shrink();
          },
        ),
      );
    }

    if (localAsset != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: _buildAssetImage(context, localAsset),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildAssetImage(BuildContext context, String assetPath) {
    return Image.asset(
      assetPath,
      width: double.infinity,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
    );
  }
}
