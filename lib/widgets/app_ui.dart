import 'package:flutter/material.dart';

import '../models/article.dart';
import '../theme/app_theme.dart';
import 'app_background.dart';
import 'article_image.dart';

class AppSectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;

  const AppSectionHeader({super.key, required this.title, this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.charcoal,
              ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(
            subtitle!,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.muted,
                ),
          ),
        ],
      ],
    );
  }
}

class AppLoadingState extends StatelessWidget {
  final String message;

  const AppLoadingState({super.key, this.message = 'Loading...'});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(color: Color(0xFFE6A65D)),
            const SizedBox(height: 14),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white70,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class AppEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const AppEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.12),
                  width: 1,
                ),
              ),
              child: Icon(icon, size: 36, color: const Color(0xFFE6A65D)),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white70,
                  ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 18),
              SizedBox(
                width: 180,
                child: ElevatedButton(
                  onPressed: onAction,
                  child: Text(actionLabel!),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class AppErrorState extends StatelessWidget {
  final String title;
  final String details;
  final VoidCallback? onRetry;

  const AppErrorState({
    super.key,
    required this.title,
    required this.details,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 48,
              color: AppColors.danger,
            ),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              details,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white70,
                  ),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 18),
              SizedBox(
                width: 180,
                child: ElevatedButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh_rounded, size: 20),
                  label: const Text('Try again'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class CategoryChip extends StatelessWidget {
  final String label;

  const CategoryChip({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    if (label.trim().isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.orangeSoft,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: AppColors.orangeDark,
        ),
      ),
    );
  }
}

class ArticleListCard extends StatelessWidget {
  final Article article;
  final VoidCallback onTap;
  final IconData leadingIcon;

  const ArticleListCard({
    super.key,
    required this.article,
    required this.onTap,
    this.leadingIcon = Icons.menu_book_rounded,
  });

  @override
  Widget build(BuildContext context) {
    final url = article.imageUrl?.trim() ?? '';
    final hasNetworkThumb =
        url.startsWith('http://') || url.startsWith('https://');
    final localAsset = url.startsWith('assets/')
        ? url
        : ArticleImageResolver.localAssetPathForArticle(article.id);

    return GlassCard(
      borderRadius: 16,
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: SizedBox(
        height: 104,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Compact fixed thumbnail or icon (72x72)
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  width: 72,
                  height: 72,
                  color: const Color(0xFFD97706).withValues(alpha: 0.22),
                  child: hasNetworkThumb
                      ? Image.network(
                          url,
                          width: 72,
                          height: 72,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => localAsset != null
                              ? Image.asset(
                                  localAsset,
                                  width: 72,
                                  height: 72,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => Icon(
                                    leadingIcon,
                                    color: const Color(0xFFFDE68A),
                                    size: 26,
                                  ),
                                )
                              : Icon(
                                  leadingIcon,
                                  color: const Color(0xFFFDE68A),
                                  size: 26,
                                ),
                        )
                      : localAsset != null
                          ? Image.asset(
                              localAsset,
                              width: 72,
                              height: 72,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Icon(
                                leadingIcon,
                                color: const Color(0xFFFDE68A),
                                size: 26,
                              ),
                            )
                          : Icon(
                              leadingIcon,
                              color: const Color(0xFFFDE68A),
                              size: 26,
                            ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            article.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        CategoryChip(label: article.category),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      article.description.isNotEmpty
                          ? article.description
                          : 'No description available.',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.35,
                        color: Colors.white.withValues(alpha: 0.72),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: Colors.white.withValues(alpha: 0.6),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class IconBadge extends StatelessWidget {
  final IconData icon;

  const IconBadge({super.key, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.orangeSoft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: AppColors.orangeDark, size: 26),
    );
  }
}

IconData iconForCategory(String category) {
  switch (category) {
    case 'Materials':
      return Icons.layers_outlined;
    case 'Structural':
      return Icons.account_tree_outlined;
    case 'Finishing':
      return Icons.format_paint_outlined;
    case 'Site Safety':
      return Icons.health_and_safety_outlined;
    case 'Tools & Machinery':
      return Icons.precision_manufacturing_outlined;
    default:
      return Icons.construction_outlined;
  }
}

String descriptionForCategory(String category) {
  switch (category) {
    case 'Materials':
      return 'Cement, steel, aggregates and binders.';
    case 'Structural':
      return 'Foundations, frames and load paths.';
    case 'Finishing':
      return 'Plaster, paint, floors and interiors.';
    case 'Site Safety':
      return 'PPE, hazards and site procedures.';
    case 'Tools & Machinery':
      return 'Equipment used on construction sites.';
    default:
      return 'Explore construction terms in this topic.';
  }
}
