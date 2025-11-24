# Article Tap Navigation Property Test

## Overview
This test validates **Property 7: 記事タップによる遷移** (Article Tap Navigation) as specified in the design document.

## Test File
`article_tap_navigation_property_test.dart`

## What It Tests
The property test validates that for any article in the list:
1. When tapped, the article triggers the navigation callback correctly
2. The correct article data is passed through the navigation
3. The ArticleDetailScreen receives and displays the correct article
4. The back button navigation works correctly

## Running the Test

### Option 1: Using the batch file
```bash
.\run_article_tap_navigation_property_test.bat
```

### Option 2: Direct Flutter command
```bash
flutter test test/screens/article_tap_navigation_property_test.dart
```

### Option 3: Run all tests
```bash
flutter test
```

## Test Details
- **Iterations**: 100 random articles per test
- **Validates**: Requirements 2.5 (article tap navigation)
- **Property**: For any article, tapping it must correctly navigate to the detail view with the correct article data

## Expected Behavior
The test generates 100 random articles and verifies:
- The ArticleListItem widget is tappable (has InkWell)
- Tapping triggers the onTap callback with the correct article
- Article data (id, title, url) is preserved during navigation
- ArticleDetailScreen displays the article title in the AppBar
- Back button navigation returns to the previous screen

## Dependencies
- `flutter_test`: Flutter testing framework
- `faker`: Random data generation for property-based testing
- `qiita_search/models/article.dart`: Article model
- `qiita_search/models/user.dart`: User model
- `qiita_search/widgets/article_list_item.dart`: Article list item widget
- `qiita_search/screens/article_detail_screen.dart`: Article detail screen
