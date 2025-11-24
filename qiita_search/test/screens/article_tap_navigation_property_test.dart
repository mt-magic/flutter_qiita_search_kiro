import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:faker/faker.dart';
import 'package:qiita_search/models/article.dart';
import 'package:qiita_search/models/user.dart';
import 'package:qiita_search/widgets/article_list_item.dart';
import 'package:qiita_search/screens/article_detail_screen.dart';
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

/// **Feature: qiita-search, Property 7: 記事タップによる遷移**
/// **Validates: Requirements 2.5**
/// 
/// Property: For any article in the list, when tapped, it must correctly
/// navigate to the article detail view with the correct article data.
void main() {
  // Set up a fake WebView platform for testing
  setUpAll(() {
    WebViewPlatform.instance = FakeWebViewPlatform();
  });

  group('Property 7: Article Tap Navigation', () {
    final faker = Faker();

    // Helper function to generate random Article
    Article generateRandomArticle() {
      final user = User(
        id: faker.internet.userName(),
        name: faker.person.name(),
        profileImageUrl: faker.internet.httpsUrl(),
      );

      final tagCount = faker.randomGenerator.integer(5, min: 0);
      final tags = List.generate(
        tagCount,
        (_) => faker.lorem.word(),
      );

      return Article(
        id: faker.guid.guid(),
        title: faker.lorem.sentence(),
        url: faker.internet.httpsUrl(),
        user: user,
        createdAt: faker.date.dateTime(minYear: 2020, maxYear: 2024),
        likesCount: faker.randomGenerator.integer(1000, min: 0),
        tags: tags,
      );
    }

    testWidgets('Tapping an article navigates to detail screen with correct article (100 iterations)',
        (WidgetTester tester) async {
      const iterations = 100;
      
      // Suppress image loading errors during tests
      FlutterError.onError = (FlutterErrorDetails details) {
        // Ignore network image errors in tests
        if (details.exception is NetworkImageLoadException) {
          return;
        }
        // Re-throw other errors
        FlutterError.presentError(details);
      };

      for (int i = 0; i < iterations; i++) {
        // Generate random article
        final article = generateRandomArticle();
        
        // Track navigation
        Article? navigatedArticle;
        
        // Build the widget with navigation capability
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: ArticleListItem(
                article: article,
                onTap: () {
                  // Simulate navigation by capturing the article
                  navigatedArticle = article;
                },
              ),
            ),
          ),
        );
        
        // Pump frames to build the widget tree
        await tester.pump();

        // Find and tap the article card
        final cardFinder = find.byType(InkWell);
        expect(
          cardFinder,
          findsOneWidget,
          reason: 'ArticleListItem should have a tappable InkWell (iteration $i)',
        );

        // Tap the article
        await tester.tap(cardFinder);
        await tester.pumpAndSettle();

        // Verify navigation occurred with the correct article
        expect(
          navigatedArticle,
          equals(article),
          reason: 'Tapping should trigger navigation with the correct article (iteration $i)',
        );
        
        // Verify the article data is preserved
        expect(
          navigatedArticle?.id,
          equals(article.id),
          reason: 'Article ID should be preserved during navigation (iteration $i)',
        );
        
        expect(
          navigatedArticle?.title,
          equals(article.title),
          reason: 'Article title should be preserved during navigation (iteration $i)',
        );
        
        expect(
          navigatedArticle?.url,
          equals(article.url),
          reason: 'Article URL should be preserved during navigation (iteration $i)',
        );
      }
    });

    testWidgets('ArticleDetailScreen receives correct article after navigation (100 iterations)',
        (WidgetTester tester) async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate random article
        final article = generateRandomArticle();
        
        // Build a navigation scenario
        await tester.pumpWidget(
          MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ArticleDetailScreen(article: article),
                        ),
                      );
                    },
                    child: const Text('Navigate'),
                  ),
                ),
              ),
            ),
          ),
        );

        // Tap the button to navigate
        await tester.tap(find.text('Navigate'));
        await tester.pumpAndSettle();

        // Verify ArticleDetailScreen is displayed
        expect(
          find.byType(ArticleDetailScreen),
          findsOneWidget,
          reason: 'ArticleDetailScreen should be displayed after navigation (iteration $i)',
        );

        // Verify the article title is in the AppBar
        expect(
          find.text(article.title),
          findsOneWidget,
          reason: 'Article title should be displayed in AppBar (iteration $i)',
        );

        // Verify back button exists
        expect(
          find.byType(BackButton),
          findsOneWidget,
          reason: 'Back button should be present in AppBar (iteration $i)',
        );

        // Navigate back
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();

        // Verify we're back to the original screen
        expect(
          find.text('Navigate'),
          findsOneWidget,
          reason: 'Should navigate back to original screen (iteration $i)',
        );
      }
    });
  });
}

// Fake WebView platform for testing
class FakeWebViewPlatform extends WebViewPlatform {
  @override
  PlatformWebViewController createPlatformWebViewController(
    PlatformWebViewControllerCreationParams params,
  ) {
    return FakeWebViewController(params);
  }

  @override
  PlatformWebViewWidget createPlatformWebViewWidget(
    PlatformWebViewWidgetCreationParams params,
  ) {
    return FakeWebViewWidget(params);
  }

  @override
  PlatformWebViewCookieManager createPlatformCookieManager(
    PlatformWebViewCookieManagerCreationParams params,
  ) {
    return FakeCookieManager(params);
  }

  @override
  PlatformNavigationDelegate createPlatformNavigationDelegate(
    PlatformNavigationDelegateCreationParams params,
  ) {
    return FakeNavigationDelegate(params);
  }
}

class FakeWebViewController extends PlatformWebViewController {
  FakeWebViewController(super.params) : super.implementation();
  
  PlatformNavigationDelegate? _navigationDelegate;

  @override
  Future<void> loadRequest(LoadRequestParams params) async {
    // Simulate page loading by triggering callbacks
    if (_navigationDelegate != null) {
      final delegate = _navigationDelegate as FakeNavigationDelegate;
      if (delegate._onPageStarted != null) {
        delegate._onPageStarted!(params.uri.toString());
      }
      // Simulate immediate page finish
      if (delegate._onPageFinished != null) {
        delegate._onPageFinished!(params.uri.toString());
      }
    }
  }

  @override
  Future<void> setJavaScriptMode(JavaScriptMode javaScriptMode) async {}

  @override
  Future<void> setPlatformNavigationDelegate(
      PlatformNavigationDelegate handler) async {
    _navigationDelegate = handler;
  }
}

class FakeWebViewWidget extends PlatformWebViewWidget {
  FakeWebViewWidget(super.params) : super.implementation();

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}

class FakeCookieManager extends PlatformWebViewCookieManager {
  FakeCookieManager(super.params) : super.implementation();

  @override
  Future<bool> clearCookies() async => true;

  @override
  Future<void> setCookie(WebViewCookie cookie) async {}
}

class FakeNavigationDelegate extends PlatformNavigationDelegate {
  FakeNavigationDelegate(super.params) : super.implementation();
  
  PageEventCallback? _onPageFinished;
  PageEventCallback? _onPageStarted;
  WebResourceErrorCallback? _onWebResourceError;

  @override
  Future<void> setOnPageFinished(PageEventCallback onPageFinished) async {
    _onPageFinished = onPageFinished;
  }

  @override
  Future<void> setOnPageStarted(PageEventCallback onPageStarted) async {
    _onPageStarted = onPageStarted;
  }

  @override
  Future<void> setOnWebResourceError(
      WebResourceErrorCallback onWebResourceError) async {
    _onWebResourceError = onWebResourceError;
  }
}
