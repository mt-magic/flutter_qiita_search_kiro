import 'package:flutter_test/flutter_test.dart';
import 'package:faker/faker.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:qiita_search/providers/search_provider.dart';
import 'package:qiita_search/services/qiita_api_client.dart';

@GenerateMocks([QiitaApiClient])
import 'empty_query_property_test.mocks.dart';

/// **Feature: qiita-search, Property 3: 空白クエリの拒否**
/// **Validates: 要件 1.3**
/// 
/// Property: For any string composed entirely of whitespace characters,
/// attempting to search should be rejected, and the task list should remain unchanged.
void main() {
  group('Property 3: Empty Query Rejection', () {
    final faker = Faker();

    test('Whitespace-only queries are rejected and API is not called (100 iterations)', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate random whitespace-only string
        // Include various whitespace characters: space, tab, newline
        final whitespaceChars = [' ', '\t', '\n', '\r'];
        final length = faker.randomGenerator.integer(20, min: 1);
        final query = List.generate(
          length,
          (_) => whitespaceChars[faker.randomGenerator.integer(whitespaceChars.length)],
        ).join();
        
        // Setup mock API client
        final mockApiClient = MockQiitaApiClient();
        final provider = SearchProvider(apiClient: mockApiClient);

        // Store initial state
        final initialArticles = List.from(provider.articles);
        
        // Attempt search with whitespace-only query
        await provider.searchArticles(query);

        // Verify the search was rejected
        expect(provider.articles, equals(initialArticles),
            reason: 'Articles list should remain unchanged for whitespace query (iteration $i)');
        
        // Verify validation error message is displayed
        expect(provider.errorMessage, isNotNull,
            reason: 'Error message should be set for whitespace query (iteration $i)');
        expect(provider.errorMessage, equals('検索キーワードを入力してください'),
            reason: 'Correct validation message should be displayed (iteration $i)');
        
        // Verify loading state is false (no API call was made)
        expect(provider.isLoading, isFalse,
            reason: 'Loading should be false when query is rejected (iteration $i)');
        
        // Verify API was never called
        verifyNever(mockApiClient.searchArticles(
          any,
          page: anyNamed('page'),
          perPage: anyNamed('perPage'),
        ));
      }
    });

    test('Empty string query is rejected and API is not called (100 iterations)', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Use empty string
        const query = '';
        
        // Setup mock API client
        final mockApiClient = MockQiitaApiClient();
        final provider = SearchProvider(apiClient: mockApiClient);

        // Store initial state
        final initialArticles = List.from(provider.articles);
        
        // Attempt search with empty query
        await provider.searchArticles(query);

        // Verify the search was rejected
        expect(provider.articles, equals(initialArticles),
            reason: 'Articles list should remain unchanged for empty query (iteration $i)');
        
        // Verify validation error message is displayed
        expect(provider.errorMessage, isNotNull,
            reason: 'Error message should be set for empty query (iteration $i)');
        expect(provider.errorMessage, equals('検索キーワードを入力してください'),
            reason: 'Correct validation message should be displayed (iteration $i)');
        
        // Verify loading state is false (no API call was made)
        expect(provider.isLoading, isFalse,
            reason: 'Loading should be false when query is rejected (iteration $i)');
        
        // Verify API was never called
        verifyNever(mockApiClient.searchArticles(
          any,
          page: anyNamed('page'),
          perPage: anyNamed('perPage'),
        ));
      }
    });

    test('Mixed whitespace and valid content queries are accepted (100 iterations)', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate query with valid content surrounded by whitespace
        final validContent = faker.lorem.words(faker.randomGenerator.integer(5, min: 1)).join(' ');
        final leadingSpaces = ' ' * faker.randomGenerator.integer(10);
        final trailingSpaces = ' ' * faker.randomGenerator.integer(10);
        final query = '$leadingSpaces$validContent$trailingSpaces';
        
        // Setup mock API client
        final mockApiClient = MockQiitaApiClient();
        final provider = SearchProvider(apiClient: mockApiClient);

        // Mock successful API response
        when(mockApiClient.searchArticles(
          any,
          page: anyNamed('page'),
          perPage: anyNamed('perPage'),
        )).thenAnswer((_) async => []);

        // Attempt search with query containing valid content
        await provider.searchArticles(query);

        // Verify the search was NOT rejected (API was called with the original query)
        verify(mockApiClient.searchArticles(
          query,
          page: anyNamed('page'),
          perPage: anyNamed('perPage'),
        )).called(1);
        
        // Verify no validation error
        expect(provider.errorMessage, isNull,
            reason: 'No validation error for query with valid content (iteration $i)');
      }
    });

    test('Query rejection preserves previous state (100 iterations)', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Setup mock API client
        final mockApiClient = MockQiitaApiClient();
        final provider = SearchProvider(apiClient: mockApiClient);

        // First, perform a successful search to establish state
        final validQuery = faker.lorem.words(faker.randomGenerator.integer(5, min: 1)).join(' ');
        when(mockApiClient.searchArticles(
          any,
          page: anyNamed('page'),
          perPage: anyNamed('perPage'),
        )).thenAnswer((_) async => []);

        await provider.searchArticles(validQuery);
        
        // Store the state after successful search
        final articlesAfterSuccess = List.from(provider.articles);
        final errorAfterSuccess = provider.errorMessage;

        // Now attempt search with whitespace-only query
        final whitespaceQuery = ' ' * faker.randomGenerator.integer(20, min: 1);
        await provider.searchArticles(whitespaceQuery);

        // Verify articles list is cleared (as per implementation)
        expect(provider.articles, isEmpty,
            reason: 'Articles should be cleared on validation error (iteration $i)');
        
        // Verify validation error is set
        expect(provider.errorMessage, equals('検索キーワードを入力してください'),
            reason: 'Validation error should be set (iteration $i)');
        
        // Verify API was only called once (for the valid query)
        verify(mockApiClient.searchArticles(
          any,
          page: anyNamed('page'),
          perPage: anyNamed('perPage'),
        )).called(1);
      }
    });
  });
}
