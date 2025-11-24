import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:qiita_search/models/article.dart';
import 'package:qiita_search/models/article_dto.dart';
import 'package:qiita_search/models/user.dart';
import 'package:qiita_search/models/user_dto.dart';
import 'package:qiita_search/models/tag_dto.dart';
import 'package:qiita_search/providers/search_provider.dart';
import 'package:qiita_search/services/qiita_api_client.dart';

import 'search_provider_test.mocks.dart';

@GenerateMocks([QiitaApiClient])
void main() {
  late MockQiitaApiClient mockApiClient;
  late SearchProvider provider;

  setUp(() {
    mockApiClient = MockQiitaApiClient();
    provider = SearchProvider(apiClient: mockApiClient);
  });

  group('SearchProvider', () {
    test('initial state should be empty', () {
      expect(provider.articles, isEmpty);
      expect(provider.isLoading, false);
      expect(provider.errorMessage, isNull);
    });

    test('should reject empty query and show validation message', () async {
      await provider.searchArticles('');

      expect(provider.articles, isEmpty);
      expect(provider.errorMessage, '検索キーワードを入力してください');
      expect(provider.isLoading, false);
      verifyNever(mockApiClient.searchArticles(any, page: anyNamed('page'), perPage: anyNamed('perPage')));
    });

    test('should reject whitespace-only query and show validation message', () async {
      await provider.searchArticles('   ');

      expect(provider.articles, isEmpty);
      expect(provider.errorMessage, '検索キーワードを入力してください');
      expect(provider.isLoading, false);
      verifyNever(mockApiClient.searchArticles(any, page: anyNamed('page'), perPage: anyNamed('perPage')));
    });

    test('should search articles successfully', () async {
      final mockArticleDtos = [
        ArticleDto(
          id: '1',
          title: 'Test Article',
          url: 'https://qiita.com/items/1',
          tags: [TagDto(name: 'Flutter')],
          user: UserDto(
            id: 'user1',
            name: 'Test User',
            profileImageUrl: 'https://example.com/avatar.png',
          ),
          createdAt: '2024-01-01T00:00:00Z',
          likesCount: 10,
        ),
      ];

      when(mockApiClient.searchArticles(
        'Flutter',
        page: anyNamed('page'),
        perPage: anyNamed('perPage'),
      )).thenAnswer((_) async => mockArticleDtos);

      await provider.searchArticles('Flutter');

      expect(provider.articles.length, 1);
      expect(provider.articles[0].title, 'Test Article');
      expect(provider.errorMessage, isNull);
      expect(provider.isLoading, false);
      verify(mockApiClient.searchArticles('Flutter', page: 1, perPage: 20)).called(1);
    });

    test('should handle API errors', () async {
      when(mockApiClient.searchArticles(
        any,
        page: anyNamed('page'),
        perPage: anyNamed('perPage'),
      )).thenThrow(QiitaApiException('サーバーエラーが発生しました。しばらくしてからお試しください'));

      await provider.searchArticles('Flutter');

      expect(provider.articles, isEmpty);
      expect(provider.errorMessage, 'サーバーエラーが発生しました。しばらくしてからお試しください');
      expect(provider.isLoading, false);
    });

    test('should retry last search', () async {
      final mockArticleDtos = [
        ArticleDto(
          id: '1',
          title: 'Test Article',
          url: 'https://qiita.com/items/1',
          tags: [TagDto(name: 'Flutter')],
          user: UserDto(
            id: 'user1',
            name: 'Test User',
            profileImageUrl: 'https://example.com/avatar.png',
          ),
          createdAt: '2024-01-01T00:00:00Z',
          likesCount: 10,
        ),
      ];

      when(mockApiClient.searchArticles(
        'Flutter',
        page: anyNamed('page'),
        perPage: anyNamed('perPage'),
      )).thenAnswer((_) async => mockArticleDtos);

      await provider.searchArticles('Flutter');
      await provider.retry();

      verify(mockApiClient.searchArticles('Flutter', page: 1, perPage: 20)).called(2);
    });

    test('should clear error message', () async {
      await provider.searchArticles('');
      expect(provider.errorMessage, isNotNull);

      provider.clearError();
      expect(provider.errorMessage, isNull);
    });

    test('should clear all state', () async {
      final mockArticleDtos = [
        ArticleDto(
          id: '1',
          title: 'Test Article',
          url: 'https://qiita.com/items/1',
          tags: [TagDto(name: 'Flutter')],
          user: UserDto(
            id: 'user1',
            name: 'Test User',
            profileImageUrl: 'https://example.com/avatar.png',
          ),
          createdAt: '2024-01-01T00:00:00Z',
          likesCount: 10,
        ),
      ];

      when(mockApiClient.searchArticles(
        any,
        page: anyNamed('page'),
        perPage: anyNamed('perPage'),
      )).thenAnswer((_) async => mockArticleDtos);

      await provider.searchArticles('Flutter');
      provider.clear();

      expect(provider.articles, isEmpty);
      expect(provider.errorMessage, isNull);
      expect(provider.isLoading, false);
    });
  });
}
