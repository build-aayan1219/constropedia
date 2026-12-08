import 'package:flutter/material.dart';

import '../models/article.dart';
import '../services/firestore_service.dart';
import '../widgets/app_background.dart';
import '../widgets/app_ui.dart';
import 'article_page.dart';

class SearchPage extends StatefulWidget {
  final String? initialQuery;

  const SearchPage({super.key, this.initialQuery});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final FirestoreService _firestoreService = FirestoreService();
  final TextEditingController _searchController = TextEditingController();

  List<Article> _articles = [];
  bool _isLoading = true;
  String? _errorMessage;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    final initial = widget.initialQuery?.trim() ?? '';
    if (initial.isNotEmpty) {
      _searchController.text = initial;
      _searchQuery = initial.toLowerCase();
    }
    _loadArticles();

    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim().toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadArticles() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final articles = await _firestoreService.getArticles();

      if (!mounted) return;

      setState(() {
        _articles = articles;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });

      debugPrint('Search article loading error: $e');
    }
  }

  List<Article> get _filteredArticles {
    if (_searchQuery.isEmpty) {
      return _articles;
    }

    return _articles.where((article) {
      final title = article.title.toLowerCase();
      final description = article.description.toLowerCase();
      final content = article.content.toLowerCase();
      final category = article.category.toLowerCase();

      return title.contains(_searchQuery) ||
          description.contains(_searchQuery) ||
          content.contains(_searchQuery) ||
          category.contains(_searchQuery);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final results = _filteredArticles;

    return Scaffold(
      backgroundColor: const Color(0xFF161514),
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Search'),
        backgroundColor: Colors.black.withValues(alpha: 0.35),
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        foregroundColor: Colors.white,
      ),
      body: AppBackground(
        child: Column(
          children: [
            // Top padding so the search field clears the transparent AppBar
            SizedBox(height: kToolbarHeight + 8),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: TextField(
                controller: _searchController,
                autofocus: true,
                textInputAction: TextInputAction.search,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Search construction terms...',
                  hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.55)),
                  filled: true,
                  fillColor: Colors.black.withValues(alpha: 0.40),
                  prefixIcon: const Icon(Icons.search_rounded, color: Colors.white70),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.20)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.20)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Color(0xFFE6A65D), width: 1.5),
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          tooltip: 'Clear',
                          icon: const Icon(Icons.clear_rounded, color: Colors.white70),
                          onPressed: () {
                            _searchController.clear();
                          },
                        )
                      : null,
                ),
              ),
            ),
            if (!_isLoading && _errorMessage == null && results.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    _searchQuery.isEmpty
                        ? '${results.length} terms'
                        : '${results.length} results',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.7),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            Expanded(child: _buildBody(results)),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(List<Article> results) {
    if (_isLoading) {
      return const AppLoadingState(message: 'Searching the library...');
    }

    if (_errorMessage != null) {
      return AppErrorState(
        title: 'Unable to load articles',
        details: _errorMessage ?? 'Unknown error',
        onRetry: _loadArticles,
      );
    }

    if (results.isEmpty) {
      final hasSearchText = _searchQuery.isNotEmpty;
      return AppEmptyState(
        icon: hasSearchText
            ? Icons.search_off_rounded
            : Icons.menu_book_outlined,
        title: hasSearchText ? 'No articles found' : 'No articles available',
        message: hasSearchText
            ? 'Try another construction term or category name.'
            : 'There are no articles available right now.',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
      itemCount: results.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final article = results[index];
        return ArticleListCard(
          article: article,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ArticlePage(article: article)),
            );
          },
        );
      },
    );
  }
}
