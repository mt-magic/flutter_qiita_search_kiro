import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:qiita_search/services/qiita_api_client.dart';

@GenerateMocks([http.Client])
import 'qiita_api_client_test.mocks.dart';

void main() {
  group('QiitaApiClient', () {
    late MockClient mockClient;
    late QiitaApiClient apiClient;

    setUp(() {
      mockClient = MockClient();
      apiClient = QiitaApiClient(httpClient: mockClient);
    });

    test('searchArticles returns list of articles on success', () async {
      final mockResponse = '''
      [
        {
          "id": "test123",
          "title": "Test Article",
          "url": "https://qiita.com/test/items/test123",
          "tags": [{"name": "Flutter"}],
          "user": {
            "id": "testuser",
            "name": "Test User",
            "profile_image_url": "https://example.com/avatar.png"
          },
          "created_at": "2024-01-01T00:00:00+09:00",
          "likes_count": 10
        }
      ]
      ''';

      when(mockClient.get(any)).thenAnswer(
        (_) async => http.Response(mockResponse, 200),
      );

      final articles = await apiClient.searchArticles('Flutter');

      expect(articles.length, 1);
      expect(articles[0].id, 'test123');
      expect(articles[0].title, 'Test Article');
    });

    test('searchArticles throws exception on 400 error', () async {
      when(mockClient.get(any)).thenAnswer(
        (_) async => http.Response('Bad Request', 400),
      );

      expect(
        () => apiClient.searchArticles(''),
        throwsA(isA<QiitaApiException>()),
      );
    });

    test('searchArticles throws exception on 500 error', () async {
      when(mockClient.get(any)).thenAnswer(
        (_) async => http.Response('Server Error', 500),
      );

      expect(
        () => apiClient.searchArticles('Flutter'),
        throwsA(isA<QiitaApiException>()),
      );
    });

    test('searchArticles throws exception on network error', () async {
      when(mockClient.get(any)).thenThrow(http.ClientException('Network error'));

      expect(
        () => apiClient.searchArticles('Flutter'),
        throwsA(isA<QiitaApiException>()),
      );
    });
  });
}
