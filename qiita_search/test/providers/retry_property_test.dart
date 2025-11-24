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
import 'retry_property_test.mocks.dart';

/// **Feature: qiita-search, Property 10: 再試行機能**
/// **Validates: 要件 5.5**
/// 
/// Property: For any error state, executing retry should re-execute the same operation
/// that was previously attempted.
void main() {
  group('Property 10: Retry Functionality', () {
    final faker = Faker();

    test('Retry re-executes the same search query after error (100 iterations)', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate random search query
        final query = faker.lorem.words(faker.randomGenerator.integer(5, min: 1)).join(' ');
        
        // Setup mock API client
        final mockApiClient = MockQiitaApiClient();
        final provider = SearchProvider(apiClient: mockApiClient);

        // Generate random error message
        final errorMessage = faker.lorem.sentence();

        // Mock API to fail on first call
        when(mockApiClient.searchArticles(
          any,
          page: anyNamed('page'),
          perPage: anyNamed('perPage'),
        )).thenAnswer((_) async {
          throw QiitaApiException(errorMessage);
        });

        // First search fails
        await provider.searchArticles(query);
        
        // Verify error state
        expect(provider.errorMessage, equals(errorMessage),
            reason: 'Error message should be set after failure (iteration $i)');
        expect(provider.articles, isEmpty,
            reason: 'Articles should be empty after error (iteration $i)');

        // Reset mock to track retry call
        reset(mockApiClient);
        
        // Generate random article data for successful retry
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

        // Mock API to succeed on retry
        when(mockApiClient.searchArticles(
          any,
          page: anyNamed('page'),
          perPage: anyNamed('perPage'),
        )).thenAnswer((_) async => mockArticles);

        // Execute retry
        await provider.retry();

        // Verify that the same query was used in the retry
        verify(mockApiClient.searchArticles(
          query,
          page: anyNamed('page'),
          perPage: anyNamed('perPage'),
        )).called(1);
        
        // Verify the retry succeeded
        expect(provider.articles.length, equals(articleCount),
            reason: 'Articles should be loaded after successful retry (iteration $i)');
        expect(provider.errorMessage, isNull,
            reason: 'Error message should be cleared on successful retry (iteration $i)');
      }
    });

    test('Retry with different queries uses the last query (100 iterations)', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate multiple random search queries
        final query1 = faker.lorem.words(faker.randomGenerator.integer(5, min: 1)).join(' ');
        final query2 = faker.lorem.words(faker.randomGenerator.integer(5, min: 1)).join(' ');
        final query3 = faker.lorem.words(faker.randomGenerator.integer(5, min: 1)).join(' ');
        
        // Setup mock API client
        final mockApiClient = MockQiitaApiClient();
        final provider = SearchProvider(apiClient: mockApiClient);

        // Mock API to succeed for all queries
        when(mockApiClient.searchArticles(
          any,
          page: anyNamed('page'),
          perPage: anyNamed('perPage'),
        )).thenAnswer((_) async => []);

        // Execute multiple searches
        await provider.searchArticles(query1);
        await provider.searchArticles(query2);
        await provider.searchArticles(query3);

        // Reset mock to track retry call
        reset(mockApiClient);
        
        when(mockApiClient.searchArticles(
          any,
          page: anyNamed('page'),
          perPage: anyNamed('perPage'),
        )).thenAnswer((_) async => []);

        // Execute retry
        await provider.retry();

        // Verify that only the last query (query3) was used in the retry
        verify(mockApiClient.searchArticles(
          query3,
          page: anyNamed('page'),
          perPage: anyNamed('perPage'),
        )).called(1);
        
        // Verify that earlier queries were not retried
        verifyNever(mockApiClient.searchArticles(
          query1,
          page: anyNamed('page'),
          perPage: anyNamed('perPage'),
        ));
        verifyNever(mockApiClient.searchArticles(
          query2,
          page: anyNamed('page'),
          perPage: anyNamed('perPage'),
        ));
      }
    });

    test('Retry after successful search re-executes the same query (100 iterations)', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate random search query
        final query = faker.lorem.words(faker.randomGenerator.integer(5, min: 1)).join(' ');
        
        // Setup mock API client
        final mockApiClient = MockQiitaApiClient();
        final provider = SearchProvider(apiClient: mockApiClient);

        // Generate random article data
        final articleCount1 = faker.randomGenerator.integer(20, min: 1);
        final mockArticles1 = List.generate(articleCount1, (index) {
          return ArticleDto(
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
          );
        });

        // Mock API to succeed
        when(mockApiClient.searchArticles(
          any,
          page: anyNamed('page'),
          perPage: anyNamed('perPage'),
        )).thenAnswer((_) async => mockArticles1);

        // First search succeeds
        await provider.searchArticles(query);
        
        expect(provider.articles.length, equals(articleCount1),
            reason: 'Articles should be loaded after first search (iteration $i)');

        // Reset mock to track retry call
        reset(mockApiClient);
        
        // Generate different article data for retry
        final articleCount2 = faker.randomGenerator.integer(20, min: 1);
        final mockArticles2 = List.generate(articleCount2, (index) {
          return ArticleDto(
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
          );
        });

        when(mockApiClient.searchArticles(
          any,
          page: anyNamed('page'),
          perPage: anyNamed('perPage'),
        )).thenAnswer((_) async => mockArticles2);

        // Execute retry
        await provider.retry();

        // Verify that the same query was used in the retry
        verify(mockApiClient.searchArticles(
          query,
          page: anyNamed('page'),
          perPage: anyNamed('perPage'),
        )).called(1);
        
        // Verify the retry succeeded with new data
        expect(provider.articles.length, equals(articleCount2),
            reason: 'Articles should be updated after retry (iteration $i)');
      }
    });

    test('Retry does nothing when no previous query exists (100 iterations)', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Setup mock API client
        final mockApiClient = MockQiitaApiClient();
        final provider = SearchProvider(apiClient: mockApiClient);

        // Verify initial state
        expect(provider.articles, isEmpty,
            reason: 'Articles should be empty initially (iteration $i)');
        expect(provider.errorMessage, isNull,
            reason: 'Error message should be null initially (iteration $i)');

        // Execute retry without any previous search
        await provider.retry();

        // Verify that API was never called
        verifyNever(mockApiClient.searchArticles(
          any,
          page: anyNamed('page'),
          perPage: anyNamed('perPage'),
        ));
        
        // Verify state remains unchanged
        expect(provider.articles, isEmpty,
            reason: 'Articles should remain empty (iteration $i)');
        expect(provider.errorMessage, isNull,
            reason: 'Error message should remain null (iteration $i)');
      }
    });

    test('Retry after error can fail again with different error (100 iterations)', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate random search query
        final query = faker.lorem.words(faker.randomGenerator.integer(5, min: 1)).join(' ');
        
        // Setup mock API client
        final mockApiClient = MockQiitaApiClient();
        final provider = SearchProvider(apiClient: mockApiClient);

        // Generate random error messages
        final errorMessage1 = faker.lorem.sentence();
        final errorMessage2 = faker.lorem.sentence();

        // Mock API to fail on first call
        when(mockApiClient.searchArticles(
          any,
          page: anyNamed('page'),
          perPage: anyNamed('perPage'),
        )).thenAnswer((_) async {
          throw QiitaApiException(errorMessage1);
        });

        // First search fails
        await provider.searchArticles(query);
        
        expect(provider.errorMessage, equals(errorMessage1),
            reason: 'First error message should be set (iteration $i)');

        // Reset mock to track retry call
        reset(mockApiClient);
        
        // Mock API to fail again with different error
        when(mockApiClient.searchArticles(
          any,
          page: anyNamed('page'),
          perPage: anyNamed('perPage'),
        )).thenAnswer((_) async {
          throw QiitaApiException(errorMessage2);
        });

        // Execute retry
        await provider.retry();

        // Verify that the same query was used in the retry
        verify(mockApiClient.searchArticles(
          query,
          page: anyNamed('page'),
          perPage: anyNamed('perPage'),
        )).called(1);
        
        // Verify the retry failed with new error
        expect(provider.errorMessage, equals(errorMessage2),
            reason: 'Second error message should be set after retry (iteration $i)');
        expect(provider.articles, isEmpty,
            reason: 'Articles should remain empty after failed retry (iteration $i)');
      }
    });
  });
}
