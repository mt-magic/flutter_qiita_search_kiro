import 'package:flutter/foundation.dart';
import '../models/article.dart';
import '../services/qiita_api_client.dart';

class SearchProvider extends ChangeNotifier {
  final QiitaApiClient _apiClient;

  List<Article> _articles = [];
  bool _isLoading = false;
  String? _errorMessage;
  String? _lastQuery;

  SearchProvider({QiitaApiClient? apiClient})
      : _apiClient = apiClient ?? QiitaApiClient();

  List<Article> get articles => _articles;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Searches for articles using the provided query.
  /// 
  /// Validates that the query is not empty or whitespace-only.
  /// Handles errors and provides retry functionality.
  /// 
  /// Requirements: 1.1, 1.2, 1.3, 1.4, 1.5, 5.4, 5.5
  Future<void> searchArticles(String query, {int page = 1, int perPage = 20}) async {
    // Requirement 1.3: Validate empty/whitespace query
    if (query.trim().isEmpty) {
      _errorMessage = '検索キーワードを入力してください';
      _articles = [];
      notifyListeners();
      return;
    }

    // Requirement 1.4: Set loading state
    _isLoading = true;
    _errorMessage = null;
    _lastQuery = query;
    notifyListeners();

    try {
      // Requirement 1.1: Send search query to Qiita API
      final articleDtos = await _apiClient.searchArticles(
        query,
        page: page,
        perPage: perPage,
      );

      // Requirement 1.2: Display article list
      _articles = articleDtos.map((dto) => dto.toEntity()).toList();
      _errorMessage = null;
    } on QiitaApiException catch (e) {
      // Requirement 1.5, 5.3, 5.4: Display appropriate error message
      _errorMessage = e.message;
      _articles = [];
    } catch (e) {
      // Generic error handling
      _errorMessage = 'エラーが発生しました。もう一度お試しください';
      _articles = [];
    } finally {
      // Requirement 1.4: Clear loading state
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Retries the last search operation.
  /// 
  /// Requirement 5.5: Retry functionality after error
  Future<void> retry() async {
    if (_lastQuery != null) {
      await searchArticles(_lastQuery!);
    }
  }

  /// Clears the error message.
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Clears all search results and state.
  void clear() {
    _articles = [];
    _errorMessage = null;
    _lastQuery = null;
    _isLoading = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _apiClient.dispose();
    super.dispose();
  }
}
