@echo off
echo Generating mock files...
echo.
flutter pub run build_runner build --delete-conflicting-outputs

echo.
echo Running widget tests...
echo.
flutter test test/screens/search_screen_widget_test.dart test/screens/article_detail_screen_widget_test.dart
