import 'package:flutter_test/flutter_test.dart';
import 'package:faker/faker.dart';
import 'package:http/http.dart' as http;
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:qiita_search/services/qiita_api_client.dart';

@GenerateMocks([http.Client])
import 'error_message_property_test.mocks.dart';

/// **Feature: qiita-search, Property 5: エラーメッセージの表示**
/// **Validates: 要件 1.5, 5.3, 5.4**
/// 
/// Property: For any API error response, when an error occurs,
/// an appropriate error message must be displayed and a retry option must be provided.
void main() {
  group('Property 5: Error Message Display', () {
    final faker = Faker();

    test('Network errors produce appropriate error messages (100 iterations)', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate random search query
        final query = faker.lorem.words(faker.randomGenerator.integer(5, min: 1)).join(' ');
        
        // Setup mock client
        final mockClient = MockClient();
        final apiClient = QiitaApiClient(httpClient: mockClient);

        // Mock network error (ClientException)
        when(mockClient.get(any)).thenThrow(
          http.ClientException('Network error'),
        );

        // Execute search and expect exception
        try {
          await apiClient.searchArticles(query);
          fail('Should throw QiitaApiException (iteration $i)');
        } on QiitaApiException catch (e) {
          // Verify appropriate error message for network errors
          expect(e.message, equals('インターネット接続を確認してください'),
              reason: 'Network error should produce appropriate message (iteration $i)');
          expect(e.statusCode, isNull,
              reason: 'Network error should not have status code (iteration $i)');
        }

        apiClient.dispose();
      }
    });

    test('400 Bad Request errors produce appropriate error messages (100 iterations)', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate random search query
        final query = faker.lorem.words(faker.randomGenerator.integer(5, min: 1)).join(' ');
        
        // Setup mock client
        final mockClient = MockClient();
        final apiClient = QiitaApiClient(httpClient: mockClient);

        // Mock 400 error
        when(mockClient.get(any)).thenAnswer(
          (_) async => http.Response('Bad Request', 400),
        );

        // Execute search and expect exception
        try {
          await apiClient.searchArticles(query);
          fail('Should throw QiitaApiException (iteration $i)');
        } on QiitaApiException catch (e) {
          // Verify appropriate error message for 400 errors
          expect(e.message, equals('無効なリクエストパラメータです'),
              reason: '400 error should produce appropriate message (iteration $i)');
          expect(e.statusCode, equals(400),
              reason: '400 error should have status code 400 (iteration $i)');
        }

        apiClient.dispose();
      }
    });

    test('401 Unauthorized errors produce appropriate error messages (100 iterations)', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate random search query
        final query = faker.lorem.words(faker.randomGenerator.integer(5, min: 1)).join(' ');
        
        // Setup mock client
        final mockClient = MockClient();
        final apiClient = QiitaApiClient(httpClient: mockClient);

        // Mock 401 error
        when(mockClient.get(any)).thenAnswer(
          (_) async => http.Response('Unauthorized', 401),
        );

        // Execute search and expect exception
        try {
          await apiClient.searchArticles(query);
          fail('Should throw QiitaApiException (iteration $i)');
        } on QiitaApiException catch (e) {
          // Verify appropriate error message for 401 errors
          expect(e.message, equals('認証エラーが発生しました'),
              reason: '401 error should produce appropriate message (iteration $i)');
          expect(e.statusCode, equals(401),
              reason: '401 error should have status code 401 (iteration $i)');
        }

        apiClient.dispose();
      }
    });

    test('404 Not Found errors produce appropriate error messages (100 iterations)', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate random search query
        final query = faker.lorem.words(faker.randomGenerator.integer(5, min: 1)).join(' ');
        
        // Setup mock client
        final mockClient = MockClient();
        final apiClient = QiitaApiClient(httpClient: mockClient);

        // Mock 404 error
        when(mockClient.get(any)).thenAnswer(
          (_) async => http.Response('Not Found', 404),
        );

        // Execute search and expect exception
        try {
          await apiClient.searchArticles(query);
          fail('Should throw QiitaApiException (iteration $i)');
        } on QiitaApiException catch (e) {
          // Verify appropriate error message for 404 errors
          expect(e.message, equals('記事が見つかりませんでした'),
              reason: '404 error should produce appropriate message (iteration $i)');
          expect(e.statusCode, equals(404),
              reason: '404 error should have status code 404 (iteration $i)');
        }

        apiClient.dispose();
      }
    });

    test('429 Rate Limit errors produce appropriate error messages (100 iterations)', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate random search query
        final query = faker.lorem.words(faker.randomGenerator.integer(5, min: 1)).join(' ');
        
        // Setup mock client
        final mockClient = MockClient();
        final apiClient = QiitaApiClient(httpClient: mockClient);

        // Mock 429 error
        when(mockClient.get(any)).thenAnswer(
          (_) async => http.Response('Too Many Requests', 429),
        );

        // Execute search and expect exception
        try {
          await apiClient.searchArticles(query);
          fail('Should throw QiitaApiException (iteration $i)');
        } on QiitaApiException catch (e) {
          // Verify appropriate error message for 429 errors
          expect(e.message, equals('リクエストが多すぎます。しばらく待ってからお試しください'),
              reason: '429 error should produce appropriate message (iteration $i)');
          expect(e.statusCode, equals(429),
              reason: '429 error should have status code 429 (iteration $i)');
        }

        apiClient.dispose();
      }
    });

    test('500 Server errors produce appropriate error messages (100 iterations)', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate random search query
        final query = faker.lorem.words(faker.randomGenerator.integer(5, min: 1)).join(' ');
        
        // Setup mock client
        final mockClient = MockClient();
        final apiClient = QiitaApiClient(httpClient: mockClient);

        // Generate random 5xx status code
        final statusCode = 500 + faker.randomGenerator.integer(99);
        
        // Mock 5xx error
        when(mockClient.get(any)).thenAnswer(
          (_) async => http.Response('Server Error', statusCode),
        );

        // Execute search and expect exception
        try {
          await apiClient.searchArticles(query);
          fail('Should throw QiitaApiException (iteration $i)');
        } on QiitaApiException catch (e) {
          // Verify appropriate error message for 5xx errors
          expect(e.message, equals('サーバーエラーが発生しました。しばらくしてからお試しください'),
              reason: '5xx error should produce appropriate message (iteration $i)');
          expect(e.statusCode, equals(statusCode),
              reason: '5xx error should have correct status code (iteration $i)');
        }

        apiClient.dispose();
      }
    });

    test('Format errors produce appropriate error messages (100 iterations)', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate random search query
        final query = faker.lorem.words(faker.randomGenerator.integer(5, min: 1)).join(' ');
        
        // Setup mock client
        final mockClient = MockClient();
        final apiClient = QiitaApiClient(httpClient: mockClient);

        // Mock invalid JSON response
        when(mockClient.get(any)).thenAnswer(
          (_) async => http.Response('Invalid JSON {{{', 200),
        );

        // Execute search and expect exception
        try {
          await apiClient.searchArticles(query);
          fail('Should throw QiitaApiException (iteration $i)');
        } on QiitaApiException catch (e) {
          // Verify appropriate error message for format errors
          expect(e.message, equals('無効なレスポンス形式です'),
              reason: 'Format error should produce appropriate message (iteration $i)');
        }

        apiClient.dispose();
      }
    });

    test('Unknown errors produce generic error messages (100 iterations)', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate random search query
        final query = faker.lorem.words(faker.randomGenerator.integer(5, min: 1)).join(' ');
        
        // Setup mock client
        final mockClient = MockClient();
        final apiClient = QiitaApiClient(httpClient: mockClient);

        // Generate random non-standard status code (not 200, 400, 401, 404, 429, or 5xx)
        final statusCodes = [300, 301, 302, 303, 304, 305, 306, 307, 308, 402, 403, 405, 406, 407, 408, 409, 410];
        final statusCode = statusCodes[faker.randomGenerator.integer(statusCodes.length)];
        
        // Mock unknown error
        when(mockClient.get(any)).thenAnswer(
          (_) async => http.Response('Unknown Error', statusCode),
        );

        // Execute search and expect exception
        try {
          await apiClient.searchArticles(query);
          fail('Should throw QiitaApiException (iteration $i)');
        } on QiitaApiException catch (e) {
          // Verify generic error message for unknown errors
          expect(e.message, equals('エラーが発生しました。もう一度お試しください'),
              reason: 'Unknown error should produce generic message (iteration $i)');
          expect(e.statusCode, equals(statusCode),
              reason: 'Unknown error should have correct status code (iteration $i)');
        }

        apiClient.dispose();
      }
    });
  });
}
