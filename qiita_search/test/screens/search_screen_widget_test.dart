import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:provider/provider.dart';
import 'package:qiita_search/models/article.dart';
import 'package:qiita_search/models/article_dto.dart';
import 'package:qiita_search/models/user.dart';
import 'package:qiita_search/models/user_dto.dart';
import 'package:qiita_search/models/tag_dto.dart';
import 'package:qiita_search/providers/search_provider.dart';
import 'package:qiita_search/screens/search_screen.dart';
import 'package:qiita_search/services/qiita_api_client.dart';

import 'search_screen_widget_test.mocks.dart';

@GenerateMocks([QiitaApiClient])
void main() {
  late MockQiitaApiClient mockApiClient;
  late SearchProvider searchProvider;

  setUp(() {
    mockApiClient = MockQiitaApiClient();
    searchProvider = SearchProvider(apiClient: mockApiClient);
  });

  Widget createTestWidget() {
    return MaterialApp(
      home: ChangeNotifierProvider<SearchProvider>.value(
        value: searchProvider,
        child: const SearchScreen(),
      ),
    );
  }

  group('SearchScreen Widget Tests', () {
    testWidgets('should display app bar with title', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.text('Qiita Search'), findsOneWidget);
      expect(find.byType(AppBar), findsOneWidget);
    });

    testWidgets('should display search field with hint text', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('キーワードで検索'), findsOneWidget);
      expect(find.byIcon(Icons.search), findsOneWidget);
    });

    testWidgets('should display empty state message initially', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.text('検索結果が見つかりませんでした'), findsOneWidget);
    });

    testWidgets('should display error message and retry button on error', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      // Trigger empty search to get error
      await tester.enterText(find.byType(TextField), '');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(find.text('検索キーワードを入力してください'), findsOneWidget);
      expect(find.text('再試行'), findsOneWidget);
      expect(find.byType(ElevatedButton), findsOneWidget);
    });

    testWidgets('should display article list when articles are loaded', (WidgetTester tester) async {
      final mockArticleDtos = [
        ArticleDto(
          id: '1',
          title: 'Test Article 1',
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

      await tester.pumpWidget(createTestWidget());

      // Trigger search
      await tester.enterText(find.byType(TextField), 'Flutter');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(find.byType(ListView), findsOneWidget);
      expect(find.text('Test Article 1'), findsOneWidget);
    });

    testWidgets('should show loading indicator during search', (WidgetTester tester) async {
      // Make the API call take some time
      when(mockApiClient.searchArticles(
        any,
        page: anyNamed('page'),
        perPage: anyNamed('perPage'),
      )).thenAnswer((_) async {
        await Future.delayed(const Duration(milliseconds: 100));
        return [];
      });

      await tester.pumpWidget(createTestWidget());

      // Trigger search
      await tester.enterText(find.byType(TextField), 'Flutter');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();

      // Should show loading indicator
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Wait for completion
      await tester.pumpAndSettle();
    });

    testWidgets('retry button should trigger retry', (WidgetTester tester) async {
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

      // First call fails, second succeeds
      when(mockApiClient.searchArticles(
        any,
        page: anyNamed('page'),
        perPage: anyNamed('perPage'),
      )).thenThrow(QiitaApiException('テストエラー'));

      await tester.pumpWidget(createTestWidget());

      // Trigger search that will fail
      await tester.enterText(find.byType(TextField), 'Flutter');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      // Should show error
      expect(find.text('テストエラー'), findsOneWidget);

      // Now make it succeed
      when(mockApiClient.searchArticles(
        any,
        page: anyNamed('page'),
        perPage: anyNamed('perPage'),
      )).thenAnswer((_) async => mockArticleDtos);

      // Tap retry button
      await tester.tap(find.text('再試行'));
      await tester.pumpAndSettle();

      // Should show articles now
      expect(find.text('Test Article'), findsOneWidget);
    });
  });
}
