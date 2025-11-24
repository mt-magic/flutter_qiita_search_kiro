import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/search_provider.dart';
import '../models/article.dart';
import '../widgets/article_list_item.dart';
import 'article_detail_screen.dart';

/// Search screen for Qiita articles
/// 
/// Requirements: 1.1, 1.3, 6.1
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _performSearch(BuildContext context) {
    final query = _searchController.text;
    context.read<SearchProvider>().searchArticles(query);
  }

  Widget _buildArticleList(List<Article> articles) {
    return ListView.builder(
      itemCount: articles.length,
      itemBuilder: (context, index) {
        final article = articles[index];
        return ArticleListItem(
          article: article,
          onTap: () {
            // Navigate to article detail screen - Requirements 2.5, 3.3
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ArticleDetailScreen(article: article),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildErrorState(BuildContext context, String errorMessage) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              errorMessage,
              style: const TextStyle(
                fontSize: 16,
                color: Color(0xFF666666),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                context.read<SearchProvider>().retry();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF55C500),
                foregroundColor: Colors.white,
              ),
              child: const Text('再試行'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Qiita Search'),
        backgroundColor: const Color(0xFF55C500),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'キーワードで検索',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                  borderSide: const BorderSide(color: Colors.grey, width: 1.0),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                  borderSide: const BorderSide(color: Color(0xFF55C500), width: 2.0),
                ),
              ),
              onSubmitted: (_) => _performSearch(context),
            ),
          ),
          // Article list with loading, error, and empty states
          Expanded(
            child: Consumer<SearchProvider>(
              builder: (context, provider, child) {
                // Loading state - Requirement 1.4
                if (provider.isLoading) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFF55C500),
                    ),
                  );
                }
                
                // Error state - Requirements 1.5, 5.4
                if (provider.errorMessage != null) {
                  return _buildErrorState(context, provider.errorMessage!);
                }
                
                // Empty state - Requirement 2.4
                if (provider.articles.isEmpty) {
                  return const Center(
                    child: Text(
                      '検索結果が見つかりませんでした',
                      style: TextStyle(
                        fontSize: 16,
                        color: Color(0xFF666666),
                      ),
                    ),
                  );
                }
                
                // Article list
                return _buildArticleList(provider.articles);
              },
            ),
          ),
        ],
      ),
    );
  }
}
