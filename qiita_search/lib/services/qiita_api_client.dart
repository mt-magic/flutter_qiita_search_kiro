import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/article_dto.dart';

class QiitaApiException implements Exception {
  final String message;
  final int? statusCode;

  QiitaApiException(this.message, {this.statusCode});

  @override
  String toString() => 'QiitaApiException: $message';
}

class QiitaApiClient {
  final String baseUrl = 'https://qiita.com/api/v2';
  final http.Client httpClient;

  QiitaApiClient({http.Client? httpClient})
      : httpClient = httpClient ?? http.Client();

  Future<List<ArticleDto>> searchArticles(
    String query, {
    int page = 1,
    int perPage = 20,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/items').replace(
        queryParameters: {
          'query': query,
          'page': page.toString(),
          'per_page': perPage.toString(),
        },
      );

      final response = await httpClient.get(uri);

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList
            .map((json) => ArticleDto.fromJson(json as Map<String, dynamic>))
            .toList();
      } else if (response.statusCode == 400) {
        throw QiitaApiException(
          '無効なリクエストパラメータです',
          statusCode: 400,
        );
      } else if (response.statusCode == 401) {
        throw QiitaApiException(
          '認証エラーが発生しました',
          statusCode: 401,
        );
      } else if (response.statusCode == 404) {
        throw QiitaApiException(
          '記事が見つかりませんでした',
          statusCode: 404,
        );
      } else if (response.statusCode == 429) {
        throw QiitaApiException(
          'リクエストが多すぎます。しばらく待ってからお試しください',
          statusCode: 429,
        );
      } else if (response.statusCode >= 500) {
        throw QiitaApiException(
          'サーバーエラーが発生しました。しばらくしてからお試しください',
          statusCode: response.statusCode,
        );
      } else {
        throw QiitaApiException(
          'エラーが発生しました。もう一度お試しください',
          statusCode: response.statusCode,
        );
      }
    } on http.ClientException catch (e) {
      throw QiitaApiException('インターネット接続を確認してください');
    } on FormatException catch (e) {
      throw QiitaApiException('無効なレスポンス形式です');
    } catch (e) {
      if (e is QiitaApiException) {
        rethrow;
      }
      throw QiitaApiException('エラーが発生しました。もう一度お試しください');
    }
  }

  void dispose() {
    httpClient.close();
  }
}
