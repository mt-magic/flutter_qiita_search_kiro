# Qiita Search

A Flutter application to search and view Qiita articles.

## Features

- Search Qiita articles by keyword
- View article list with details
- Read full articles in WebView
- Cross-platform support (Android & iOS)

## Getting Started

### Prerequisites

- Flutter SDK 3.0 or higher
- Dart 3.0 or higher

### Installation

1. Clone the repository
2. Run `flutter pub get` to install dependencies
3. Run `flutter run` to start the app

### Dependencies

- http: HTTP client for API requests
- provider: State management
- webview_flutter: WebView for displaying articles
- json_annotation & json_serializable: JSON serialization

## Project Structure

```
lib/
├── models/         # Data models and DTOs
├── screens/        # UI screens
├── providers/      # State management
├── repositories/   # Data repositories
├── services/       # API clients
└── main.dart       # App entry point
```

## API

This app uses the Qiita API v2:
- Base URL: https://qiita.com/api/v2
- Endpoint: GET /items (search articles)
