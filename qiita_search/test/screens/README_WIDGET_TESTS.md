# Widget Tests Documentation

## Overview

This directory contains widget tests for the Qiita Search application screens.

## Test Files

### 1. search_screen_widget_test.dart

Tests for the SearchScreen widget covering:

- **App Bar Display**: Verifies the app bar shows "Qiita Search" title
- **Search Field**: Checks for TextField with hint text "キーワードで検索" and search icon
- **Empty State**: Validates "検索結果が見つかりませんでした" message when no results
- **Error State**: Tests error message display and retry button functionality
- **Article List**: Verifies article list displays correctly when articles are loaded
- **Loading State**: Confirms CircularProgressIndicator shows during search
- **Retry Functionality**: Tests that retry button triggers a new search attempt

### 2. article_detail_screen_widget_test.dart

Tests for the ArticleDetailScreen widget covering:

- **App Bar Display**: Verifies app bar shows article title
- **Back Button**: Confirms back button is present for navigation
- **WebView Display**: Checks WebViewWidget is rendered
- **Loading Indicator**: Validates CircularProgressIndicator shows initially
- **Color Theme**: Verifies Qiita green color (#55C500) is used
- **Title Truncation**: Tests that long titles are truncated with ellipsis

## Requirements Validated

These widget tests validate the following requirements from the specification:

- **Requirement 1.1**: Search query submission
- **Requirement 1.3**: Empty query validation
- **Requirement 1.4**: Loading indicator display
- **Requirement 1.5**: Error message display
- **Requirement 2.1**: Article list display
- **Requirement 2.4**: Empty state message
- **Requirement 3.1**: Article URL display in WebView
- **Requirement 3.2**: App bar with article title
- **Requirement 3.3**: Back navigation button
- **Requirement 3.4**: Loading indicator during article load
- **Requirement 6.1**: Clean and intuitive interface

## Running the Tests

### Generate Mock Files

Before running the tests, you need to generate mock files:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

This will generate:
- `test/screens/search_screen_widget_test.mocks.dart`

### Run All Widget Tests

```bash
flutter test test/screens/search_screen_widget_test.dart test/screens/article_detail_screen_widget_test.dart
```

### Run Individual Test Files

```bash
# Search screen tests
flutter test test/screens/search_screen_widget_test.dart

# Article detail screen tests
flutter test test/screens/article_detail_screen_widget_test.dart
```

### Using the Batch File (Windows)

A convenience batch file is provided:

```bash
.\run_widget_tests.bat
```

This will:
1. Generate mock files
2. Run all widget tests

## Test Structure

All widget tests follow this pattern:

1. **Setup**: Create test data and mock dependencies
2. **Widget Creation**: Build the widget with MaterialApp wrapper
3. **Interaction**: Simulate user interactions (taps, text input)
4. **Verification**: Assert expected UI elements and behaviors

## Dependencies

The widget tests use:

- `flutter_test`: Flutter's testing framework
- `mockito`: For mocking dependencies (QiitaApiClient)
- `provider`: For state management testing

## Notes

- Widget tests use `pumpAndSettle()` to wait for all animations and async operations
- Mock API client is used to avoid real network calls
- Tests verify both UI elements and user interactions
- Color values are tested to ensure brand consistency (Qiita Green: #55C500)
