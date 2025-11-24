import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qiita_search/models/article.dart';
import 'package:qiita_search/models/user.dart';
import 'package:qiita_search/screens/article_detail_screen.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

// Mock WebView Platform for testing
class MockWebViewPlatform extends WebViewPlatform {
  @override
  PlatformWebViewController createPlatformWebViewController(
    PlatformWebViewControllerCreationParams params,
  ) {
    return MockPlatformWebViewController(params);
  }

  @override
  PlatformWebViewWidget createPlatformWebViewWidget(
    PlatformWebViewWidgetCreationParams params,
  ) {
    return MockPlatformWebViewWidget(params);
  }

  @override
  PlatformWebViewCookieManager createPlatformCookieManager(
    PlatformWebViewCookieManagerCreationParams params,
  ) {
    return MockPlatformWebViewCookieManager(params);
  }

  @override
  PlatformNavigationDelegate createPlatformNavigationDelegate(
    PlatformNavigationDelegateCreationParams params,
  ) {
    return MockPlatformNavigationDelegate(params);
  }
}

class MockPlatformWebViewController extends PlatformWebViewController {
  MockPlatformWebViewController(super.params) : super.implementation();

  @override
  Future<void> loadRequest(LoadRequestParams params) async {}

  @override
  Future<void> setJavaScriptMode(JavaScriptMode javaScriptMode) async {}

  @override
  Future<void> setBackgroundColor(Color color) async {}

  @override
  Future<void> setPlatformNavigationDelegate(
      PlatformNavigationDelegate handler) async {}
}

class MockPlatformWebViewWidget extends PlatformWebViewWidget {
  MockPlatformWebViewWidget(super.params) : super.implementation();

  @override
  Widget build(BuildContext context) {
    return Container(); // Return empty container for testing
  }
}

class MockPlatformWebViewCookieManager extends PlatformWebViewCookieManager {
  MockPlatformWebViewCookieManager(super.params) : super.implementation();

  @override
  Future<bool> clearCookies() async => false;

  @override
  Future<void> setCookie(WebViewCookie cookie) async {}
}

class MockPlatformNavigationDelegate extends PlatformNavigationDelegate {
  MockPlatformNavigationDelegate(super.params) : super.implementation();

  @override
  Future<void> setOnPageFinished(PageEventCallback onPageFinished) async {}

  @override
  Future<void> setOnPageStarted(PageEventCallback onPageStarted) async {}

  @override
  Future<void> setOnProgress(ProgressCallback onProgress) async {}

  @override
  Future<void> setOnWebResourceError(
      WebResourceErrorCallback onWebResourceError) async {}
}

void main() {
  late Article testArticle;

  setUpAll(() {
    // Set up mock WebView platform for all tests
    WebViewPlatform.instance = MockWebViewPlatform();
  });

  setUp(() {
    testArticle = Article(
      id: 'test123',
      title: 'Test Article Title',
      url: 'https://qiita.com/items/test123',
      user: User(
        id: 'testuser',
        name: 'Test User',
        profileImageUrl: 'https://example.com/avatar.png',
      ),
      createdAt: DateTime.parse('2024-01-01T00:00:00Z'),
      likesCount: 10,
      tags: ['Flutter', 'Dart'],
    );
  });

  Widget createTestWidget(Article article) {
    return MaterialApp(
      home: ArticleDetailScreen(article: article),
    );
  }

  group('ArticleDetailScreen Widget Tests', () {
    testWidgets('should display app bar with article title', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget(testArticle));

      expect(find.text('Test Article Title'), findsOneWidget);
      expect(find.byType(AppBar), findsOneWidget);
    });

    testWidgets('should display back button in app bar', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ArticleDetailScreen(article: testArticle),
                    ),
                  );
                },
                child: const Text('Navigate'),
              ),
            ),
          ),
        ),
      );

      // Navigate to detail screen
      await tester.tap(find.text('Navigate'));
      await tester.pumpAndSettle();

      // Should have back button
      expect(find.byType(BackButton), findsOneWidget);
    });

    testWidgets('should display WebView widget', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget(testArticle));

      expect(find.byType(WebViewWidget), findsOneWidget);
    });

    testWidgets('should display loading indicator initially', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget(testArticle));

      // Loading indicator should be present initially
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('should use Qiita green color for app bar', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget(testArticle));

      final AppBar appBar = tester.widget(find.byType(AppBar));
      expect(appBar.backgroundColor, const Color(0xFF55C500));
      expect(appBar.foregroundColor, Colors.white);
    });

    testWidgets('should truncate long article titles', (WidgetTester tester) async {
      final longTitleArticle = Article(
        id: 'test123',
        title: 'This is a very long article title that should be truncated in the app bar to prevent overflow issues',
        url: 'https://qiita.com/items/test123',
        user: User(
          id: 'testuser',
          name: 'Test User',
          profileImageUrl: 'https://example.com/avatar.png',
        ),
        createdAt: DateTime.parse('2024-01-01T00:00:00Z'),
        likesCount: 10,
        tags: ['Flutter'],
      );

      await tester.pumpWidget(createTestWidget(longTitleArticle));

      // Find the Text widget in the AppBar
      final Text titleWidget = tester.widget(find.descendant(
        of: find.byType(AppBar),
        matching: find.byType(Text),
      ).first);

      // Verify it has ellipsis overflow
      expect(titleWidget.overflow, TextOverflow.ellipsis);
    });
  });
}
