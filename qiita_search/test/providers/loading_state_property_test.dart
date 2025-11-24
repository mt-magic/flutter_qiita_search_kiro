import 'package:flutter_test/flutter_test.dart';
import 'package:faker/faker.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:qiita_search/models/article_dto.dart';
import 'package:qiita_search/models/user_dto.dart';
import 'package:qiita_search/models/tag_dto.dart';
import 'package:qiita_search/providers/search_provider.dart';
import 'package:qiita_search/services/qiita_api_client.dart';

@GenerateMocks([QiitaApiClient])
import 'loading_state_property_test.mocks.dart';

/// **Feature: qiita-search, Property 4: ローディング状態の管理**
/// **Validates: 要件 1.4, 3.4**
/// 
/// Property: For any asynchronous operation (search or article detail loading),
/// the loading state should become true when the operation starts and false when it completes.
void main() {
  group('Property 4: Loading State Management', () {
    final faker = Faker();

    test('Loading state transitions correctly during successful search (100 iterations)', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate random search query
        final query = faker.lorem.words(faker.randomGenerator.integer(5, min: 1)).join(' ');
        
        // Setup mock API client
        final mockApiClient = MockQiitaApiClient();
        final provider = SearchProvider(apiClient: mockApiClient);

        // Generate random article data
        final articleCount = faker.randomGenerator.integer(20, min: 1);
        final mockArticles = List.generate(articleCount, (index) {
          return ArticleDto(
            id: faker.guid.guid(),
            title: faker.lorem.sentence(),
            url: faker.internet.httpsUrl(),
            tags: List.generate(
              faker.randomGenerator.integer(5, min: 1),
              (_) => TagDto(name: faker.lorem.word()),
            ),
            user: UserDto(
              id: faker.internet.userName(),
              name: faker.person.name(),
              profileImageUrl: faker.internet.httpsUrl(),
            ),
            createdAt: faker.date.dateTime().toIso8601String(),
            likesCount: faker.randomGenerator.integer(1000),
          );
        });

        // Track loading state changes
        bool loadingBecameTrue = false;
        provider.addListener(() {
          if (provider.isLoading) {
            loadingBecameTrue = true;
          }
        });

        // Mock successful API response with delay to ensure we can observe loading state
        when(mockApiClient.searchArticles(
          any,
          page: anyNamed('page'),
          perPage: anyNamed('perPage'),
        )).thenAnswer((_) async {
          await Future.delayed(Duration(milliseconds: 10));
          return mockArticles;
        });

        // Verify initial state
        expect(provider.isLoading, isFalse,
            reason: 'Loading should be false initially (iteration $i)');

        // Start the search operation and wait for it to complete
        await provider.searchArticles(query);

        // Verify loading state became true at some point
        expect(loadingBecameTrue, isTrue,
            reason: 'Loading should have become true during operation (iteration $i)');

        // Verify loading state is false after completion
        expect(provider.isLoading, isFalse,
            reason: 'Loading should be false when operation completes successfully (iteration $i)');
        
        // Verify the operation succeeded
        expect(provider.articles.length, equals(articleCount),
            reason: 'Articles should be loaded (iteration $i)');
        expect(provider.errorMessage, isNull,
            reason: 'No error message on success (iteration $i)');
      }
    });

    test('Loading state transitions correctly during failed search (100 iterations)', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate random search query
        final query = faker.lorem.words(faker.randomGenerator.integer(5, min: 1)).join(' ');
        
        // Setup mock API client
        final mockApiClient = MockQiitaApiClient();
        final provider = SearchProvider(apiClient: mockApiClient);

        // Generate random error message
        final errorMessage = faker.lorem.sentence();

        // Track loading state changes
        bool loadingBecameTrue = false;
        provider.addListener(() {
          if (provider.isLoading) {
            loadingBecameTrue = true;
          }
        });

        // Mock API error with delay to ensure we can observe loading state
        when(mockApiClient.searchArticles(
          any,
          page: anyNamed('page'),
          perPage: anyNamed('perPage'),
        )).thenAnswer((_) async {
          await Future.delayed(Duration(milliseconds: 10));
          throw QiitaApiException(errorMessage);
        });

        // Verify initial state
        expect(provider.isLoading, isFalse,
            reason: 'Loading should be false initially (iteration $i)');

        // Start the search operation and wait for it to complete
        await provider.searchArticles(query);

        // Verify loading state became true at some point
        expect(loadingBecameTrue, isTrue,
            reason: 'Loading should have become true during operation (iteration $i)');

        // Verify loading state is false after error
        expect(provider.isLoading, isFalse,
            reason: 'Loading should be false when operation completes with error (iteration $i)');
        
        // Verify the operation failed appropriately
        expect(provider.articles, isEmpty,
            reason: 'Articles should be empty on error (iteration $i)');
        expect(provider.errorMessage, equals(errorMessage),
            reason: 'Error message should be set (iteration $i)');
      }
    });

    test('Loading state transitions correctly during retry operation (100 iterations)', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate random search query
        final query = faker.lorem.words(faker.randomGenerator.integer(5, min: 1)).join(' ');
        
        // Setup mock API client
        final mockApiClient = MockQiitaApiClient();
        final provider = SearchProvider(apiClient: mockApiClient);

        // First call fails, second call succeeds
        final errorMessage = faker.lorem.sentence();
        final mockArticles = [
          ArticleDto(
            id: faker.guid.guid(),
            title: faker.lorem.sentence(),
            url: faker.internet.httpsUrl(),
            tags: [TagDto(name: faker.lorem.word())],
            user: UserDto(
              id: faker.internet.userName(),
              name: faker.person.name(),
              profileImageUrl: faker.internet.httpsUrl(),
            ),
            createdAt: faker.date.dateTime().toIso8601String(),
            likesCount: faker.randomGenerator.integer(1000),
          ),
        ];

        when(mockApiClient.searchArticles(
          any,
          page: anyNamed('page'),
          perPage: anyNamed('perPage'),
        )).thenAnswer((_) async {
          await Future.delayed(Duration(milliseconds: 10));
          throw QiitaApiException(errorMessage);
        });

        // First search fails
        await provider.searchArticles(query);
        expect(provider.isLoading, isFalse,
            reason: 'Loading should be false after first failed search (iteration $i)');
        expect(provider.errorMessage, isNotNull,
            reason: 'Error message should be set after failure (iteration $i)');

        // Track loading state changes during retry
        bool loadingBecameTrueDuringRetry = false;
        provider.addListener(() {
          if (provider.isLoading) {
            loadingBecameTrueDuringRetry = true;
          }
        });

        // Setup mock to succeed on retry
        when(mockApiClient.searchArticles(
          any,
          page: anyNamed('page'),
          perPage: anyNamed('perPage'),
        )).thenAnswer((_) async {
          await Future.delayed(Duration(milliseconds: 10));
          return mockArticles;
        });

        // Start retry operation and wait for it to complete
        await provider.retry();

        // Verify loading state became true during retry
        expect(loadingBecameTrueDuringRetry, isTrue,
            reason: 'Loading should have become true during retry (iteration $i)');

        // Verify loading state is false after retry completes
        expect(provider.isLoading, isFalse,
            reason: 'Loading should be false when retry completes (iteration $i)');
        
        // Verify the retry succeeded
        expect(provider.articles.length, equals(1),
            reason: 'Articles should be loaded after successful retry (iteration $i)');
        expect(provider.errorMessage, isNull,
            reason: 'Error message should be cleared on successful retry (iteration $i)');
      }
    });

    test('Loading state remains false for empty query validation (100 iterations)', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate random whitespace-only query
        final whitespaceCount = faker.randomGenerator.integer(10, min: 1);
        final query = ' ' * whitespaceCount;
        
        // Setup mock API client
        final mockApiClient = MockQiitaApiClient();
        final provider = SearchProvider(apiClient: mockApiClient);

        // Verify initial state
        expect(provider.isLoading, isFalse,
            reason: 'Loading should be false initially (iteration $i)');

        // Attempt search with empty query
        await provider.searchArticles(query);

        // Verify loading state never becomes true for validation errors
        expect(provider.isLoading, isFalse,
            reason: 'Loading should remain false for validation errors (iteration $i)');
        
        // Verify validation error is set
        expect(provider.errorMessage, isNotNull,
            reason: 'Validation error message should be set (iteration $i)');
        
        // Verify API was never called
        verifyNever(mockApiClient.searchArticles(
          any,
          page: anyNamed('page'),
          perPage: anyNamed('perPage'),
        ));
      }
    });
  });
}
