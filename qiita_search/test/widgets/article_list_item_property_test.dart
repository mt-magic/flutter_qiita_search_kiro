import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:faker/faker.dart';
import 'package:qiita_search/models/article.dart';
import 'package:qiita_search/models/user.dart';
import 'package:qiita_search/widgets/article_list_item.dart';
import 'package:intl/intl.dart';
import 'package:flutter/painting.dart';

/// **Feature: qiita-search, Property 6: 記事一覧項目の必須情報**
/// **Validates: Requirements 2.1**
/// 
/// Property: For any article, when displayed in the list, it must contain
/// the title, author name, and publication date.
void main() {
  group('Property 6: Article List Item Required Information', () {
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

    testWidgets('Article list item contains title, author name, and publication date (100 iterations)',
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
        
        // Format the expected date string
        final expectedDate = DateFormat('yyyy/MM/dd HH:mm').format(article.createdAt);

        // Build the widget
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: ArticleListItem(
                article: article,
                onTap: () {},
              ),
            ),
          ),
        );
        
        // Pump frames to build the widget tree (but don't wait for images)
        await tester.pump();

        // Verify title is present
        expect(
          find.text(article.title),
          findsOneWidget,
          reason: 'Article title should be displayed (iteration $i)',
        );

        // Verify author name (displayed as @userId) is present
        expect(
          find.text('@${article.user.id}'),
          findsOneWidget,
          reason: 'Author name should be displayed (iteration $i)',
        );

        // Verify publication date is present
        expect(
          find.text(expectedDate),
          findsOneWidget,
          reason: 'Publication date should be displayed (iteration $i)',
        );
      }
    });
  });
}
