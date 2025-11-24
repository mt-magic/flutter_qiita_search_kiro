import 'package:flutter_test/flutter_test.dart';
import 'package:faker/faker.dart';
import 'package:http/http.dart' as http;
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:qiita_search/services/qiita_api_client.dart';

@GenerateMocks([http.Client])
import 'search_query_api_property_test.mocks.dart';

/// **Feature: qiita-search, Property 1: 検索クエリのAPI送信**
/// **Validates: 要件 1.1**
/// 
/// Property: For any non-empty search query, when a search is executed,
/// a request containing that search query must be sent to the Qiita API.
void main() {
  group('Property 1: Search Query API Transmission', () {
    final faker = Faker();

    test('Search query is properly sent to API (100 iterations)', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate random non-empty search query
        final query = faker.lorem.words(faker.randomGenerator.integer(5, min: 1)).join(' ');
        
        // Setup mock client
        final mockClient = MockClient();
        final apiClient = QiitaApiClient(httpClient: mockClient);

        // Mock successful response
        final mockResponse = '[]';
        when(mockClient.get(any)).thenAnswer(
          (_) async => http.Response(mockResponse, 200),
        );

        // Execute search
        await apiClient.searchArticles(query);

        // Verify that the API was called with the correct query parameter
        final captured = verify(mockClient.get(captureAny)).captured;
        expect(captured.length, equals(1),
            reason: 'API should be called exactly once (iteration $i)');

        final Uri capturedUri = captured[0] as Uri;
        
        // Verify the base URL
        expect(capturedUri.scheme, equals('https'),
            reason: 'API should use HTTPS (iteration $i)');
        expect(capturedUri.host, equals('qiita.com'),
            reason: 'API should call qiita.com (iteration $i)');
        expect(capturedUri.path, equals('/api/v2/items'),
            reason: 'API should call /api/v2/items endpoint (iteration $i)');
        
        // Verify the query parameter contains the search query
        expect(capturedUri.queryParameters.containsKey('query'), isTrue,
            reason: 'Request should contain query parameter (iteration $i)');
        expect(capturedUri.queryParameters['query'], equals(query),
            reason: 'Query parameter should match the search query (iteration $i)');
        
        // Verify default pagination parameters are included
        expect(capturedUri.queryParameters.containsKey('page'), isTrue,
            reason: 'Request should contain page parameter (iteration $i)');
        expect(capturedUri.queryParameters.containsKey('per_page'), isTrue,
            reason: 'Request should contain per_page parameter (iteration $i)');

        apiClient.dispose();
      }
    });

    test('Search query with custom pagination parameters (100 iterations)', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate random search parameters
        final query = faker.lorem.words(faker.randomGenerator.integer(5, min: 1)).join(' ');
        final page = faker.randomGenerator.integer(10, min: 1);
        final perPage = faker.randomGenerator.integer(100, min: 1);
        
        // Setup mock client
        final mockClient = MockClient();
        final apiClient = QiitaApiClient(httpClient: mockClient);

        // Mock successful response
        final mockResponse = '[]';
        when(mockClient.get(any)).thenAnswer(
          (_) async => http.Response(mockResponse, 200),
        );

        // Execute search with custom parameters
        await apiClient.searchArticles(query, page: page, perPage: perPage);

        // Verify that the API was called with all correct parameters
        final captured = verify(mockClient.get(captureAny)).captured;
        final Uri capturedUri = captured[0] as Uri;
        
        // Verify all parameters are correctly transmitted
        expect(capturedUri.queryParameters['query'], equals(query),
            reason: 'Query parameter should match (iteration $i)');
        expect(capturedUri.queryParameters['page'], equals(page.toString()),
            reason: 'Page parameter should match (iteration $i)');
        expect(capturedUri.queryParameters['per_page'], equals(perPage.toString()),
            reason: 'Per page parameter should match (iteration $i)');

        apiClient.dispose();
      }
    });
  });
}
