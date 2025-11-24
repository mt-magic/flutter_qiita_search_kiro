# 設計ドキュメント

## 概要

Qiita Searchは、FlutterフレームワークとDartプログラミング言語を使用して構築されるクロスプラットフォームモバイルアプリケーションです。このアプリケーションは、Qiita APIを利用して記事を検索・取得し、ユーザーフレンドリーなインターフェースで表示します。

アーキテクチャは、関心の分離を促進し、テスト可能性と保守性を向上させるために、レイヤー化されたアプローチに従います。

## アーキテクチャ

アプリケーションは以下のレイヤーで構成されます：

### プレゼンテーション層
- UI画面とウィジェット
- 状態管理（Provider/Riverpodを使用）
- ユーザー入力の処理

### ドメイン層
- ビジネスロジック
- エンティティモデル
- リポジトリインターフェース

### データ層
- Qiita API通信
- データモデル（JSON シリアライゼーション）
- リポジトリ実装

### アーキテクチャ図

```mermaid
graph TB
    UI[UI Layer - Widgets]
    State[State Management - Provider]
    Domain[Domain Layer - Business Logic]
    Repo[Repository Interface]
    DataSource[Data Source - Qiita API Client]
    API[Qiita REST API]
    
    UI --> State
    State --> Domain
    Domain --> Repo
    Repo --> DataSource
    DataSource --> API
```

## デザインテーマ

### カラーパレット
- **Primary Color**: Qiita Green (`#55C500`)
- **Background**: White / Light Gray (`#F5F5F5`)
- **Card Background**: White
- **Text Primary**: Dark Gray (`#333333`)
- **Text Secondary**: Medium Gray (`#666666`)

## 画面設計

### 1. Search Screen (ホーム画面)

#### レイアウト構成
- **App Bar**
  - タイトル: "Qiita Search"
  - 背景色: Qiita Green (`#55C500`)
  - テキスト色: White

- **Search Bar** (画面上部)
  - テキスト入力フィールド
  - 検索アイコン（虫眼鏡）
  - プレースホルダー: "キーワードで検索"
  - 背景: White
  - 角丸デザイン

- **List View** (記事一覧)
  - 各記事をカード形式で表示
  - カード内レイアウト:
    - 左側: ユーザーアバター画像（円形）
    - 右側:
      - 記事タイトル（太字、2行まで表示）
      - @ユーザーID（グレー）
      - LGTM数（ハートアイコン + 数値）
      - 投稿日時
  - カード間のマージン: 8px
  - カードの影: 軽いシャドウ

- **ローディング状態**
  - 中央にCircularProgressIndicator
  - 色: Qiita Green

- **エラー状態**
  - エラーメッセージ
  - 再試行ボタン（Qiita Green）

- **空の状態**
  - "検索結果が見つかりませんでした"メッセージ
  - 検索のヒント表示

### 2. Detail Screen (記事詳細画面)

#### レイアウト構成
- **App Bar**
  - 戻るボタン（左上）
  - タイトル: 記事タイトル（省略表示）
  - 背景色: Qiita Green

- **Web View**
  - 選択された記事のURLを表示
  - URL: `https://qiita.com/items/{article_id}`
  - フルスクリーン表示
  - ネイティブブラウザ機能（ズーム、スクロール）

- **ローディング状態**
  - WebView読み込み中にプログレスバー表示

## コンポーネントとインターフェース

### 1. UI コンポーネント

#### SearchScreen
- AppBar（タイトル付き）
- 検索入力フィールド（検索アイコン付き）
- 記事一覧（ListView）
- ローディングインジケーター
- エラーメッセージ表示
- 空の状態表示

#### ArticleListItem (カードウィジェット)
- ユーザーアバター画像（CircleAvatar）
- 記事タイトル（太字、最大2行）
- ユーザーID（@付き）
- LGTM数（アイコン + 数値）
- 投稿日時
- タップ可能なカード（InkWell）

#### ArticleDetailScreen
- AppBar（戻るボタン付き）
- WebView（記事URL表示）
- プログレスインジケーター（読み込み中）

### 2. 状態管理

#### SearchProvider
```dart
class SearchProvider extends ChangeNotifier {
  List<Article> articles;
  bool isLoading;
  String? errorMessage;
  
  Future<void> searchArticles(String query);
  void clearError();
}
```

#### ArticleDetailProvider
```dart
class ArticleDetailProvider extends ChangeNotifier {
  Article? article;
  bool isLoading;
  String? errorMessage;
  
  Future<void> loadArticleDetail(String articleId);
}
```

### 3. リポジトリインターフェース

```dart
abstract class QiitaRepository {
  Future<List<Article>> searchArticles(String query, {int page, int perPage});
  Future<Article> getArticleDetail(String articleId);
}
```

### 4. データソース

```dart
class QiitaApiClient {
  final String baseUrl = 'https://qiita.com/api/v2';
  final http.Client httpClient;
  
  Future<List<ArticleDto>> searchArticles(String query, {int page, int perPage});
  Future<ArticleDto> getArticle(String articleId);
}
```

## データモデル

### Article エンティティ
```dart
class Article {
  final String id;
  final String title;
  final String url;
  final User user;
  final DateTime createdAt;
  final int likesCount;
  final List<String> tags;
  
  Article({
    required this.id,
    required this.title,
    required this.url,
    required this.user,
    required this.createdAt,
    required this.likesCount,
    required this.tags,
  });
}
```

### User エンティティ
```dart
class User {
  final String id;
  final String name;
  final String profileImageUrl;
  
  User({
    required this.id,
    required this.name,
    required this.profileImageUrl,
  });
}
```

### ArticleDto (Data Transfer Object)
```dart
class ArticleDto {
  final String id;
  final String title;
  final String url;
  final List<TagDto> tags;
  final UserDto user;
  final String createdAt;
  final int likesCount;
  
  factory ArticleDto.fromJson(Map<String, dynamic> json);
  Map<String, dynamic> toJson();
  Article toEntity();
}
```

### UserDto (Data Transfer Object)
```dart
class UserDto {
  final String id;
  final String name;
  final String profileImageUrl;
  
  factory UserDto.fromJson(Map<String, dynamic> json);
  Map<String, dynamic> toJson();
  User toEntity();
}
```

### TagDto (Data Transfer Object)
```dart
class TagDto {
  final String name;
  
  factory TagDto.fromJson(Map<String, dynamic> json);
  Map<String, dynamic> toJson();
}
```

## 正確性プロパティ

*プロパティとは、システムのすべての有効な実行において真であるべき特性または動作です。本質的には、システムが何をすべきかについての形式的な記述です。プロパティは、人間が読める仕様と機械で検証可能な正確性保証との橋渡しとなります。*


### プロパティ1: 検索クエリのAPI送信
*任意の*非空白の検索クエリに対して、検索を実行すると、その検索クエリを含むリクエストがQiita APIに送信されなければならない
**検証: 要件 1.1**

### プロパティ2: 検索結果の表示
*任意の*有効なAPI検索レスポンスに対して、レスポンスを処理すると、記事一覧が正しく表示されなければならない
**検証: 要件 1.2**

### プロパティ3: 空白クエリの拒否
*任意の*空白文字のみで構成される文字列に対して、検索を試みると、検索が防止され、検証メッセージが表示されなければならない
**検証: 要件 1.3**

### プロパティ4: ローディング状態の管理
*任意の*非同期操作（検索または記事詳細読み込み）に対して、操作開始時にローディング状態がtrueになり、完了時にfalseになるべきである
**検証: 要件 1.4, 3.5**

### プロパティ5: エラーメッセージの表示
*任意の*APIエラーレスポンスに対して、エラーが発生すると、適切なエラーメッセージが表示され、再試行オプションが提供されなければならない
**検証: 要件 1.5, 5.3, 5.4**

### プロパティ6: 記事一覧項目の必須情報
*任意の*記事に対して、一覧表示時にタイトル、著者名、公開日が含まれなければならない
**検証: 要件 2.1**

### プロパティ7: 記事タップによる遷移
*任意の*記事一覧内の記事に対して、タップすると、その記事の詳細ビューに正しく遷移しなければならない
**検証: 要件 2.5**

### プロパティ8: 記事詳細のURL表示
*任意の*記事に対して、詳細ビューを表示すると、WebViewでその記事のURLが正しく読み込まれなければならない
**検証: 要件 3.1**



### プロパティ10: 再試行機能
*任意の*エラー状態に対して、再試行を実行すると、前回と同じ操作が再度実行されなければならない
**検証: 要件 5.5**

### プロパティ11: JSONシリアライゼーションの往復
*任意の*ArticleDtoオブジェクトに対して、toJson()してからfromJson()すると、元のオブジェクトと等価なオブジェクトが得られなければならない
**検証: データ整合性の保証**

## エラーハンドリング

### エラーの種類

1. **ネットワークエラー**
   - インターネット接続なし
   - タイムアウト
   - DNS解決失敗

2. **APIエラー**
   - 400 Bad Request: 無効なリクエストパラメータ
   - 401 Unauthorized: 認証エラー（必要な場合）
   - 404 Not Found: 記事が見つからない
   - 429 Too Many Requests: レート制限
   - 500 Internal Server Error: サーバーエラー

3. **パースエラー**
   - 無効なJSONレスポンス
   - 予期しないデータ構造

### エラーハンドリング戦略

```dart
class Result<T> {
  final T? data;
  final String? error;
  final bool isSuccess;
  
  Result.success(this.data) : error = null, isSuccess = true;
  Result.failure(this.error) : data = null, isSuccess = false;
}
```

各リポジトリメソッドは`Result`型を返し、UIレイヤーで適切にエラーを処理します。

### ユーザーへのエラーメッセージ

- ネットワークエラー: "インターネット接続を確認してください"
- タイムアウト: "リクエストがタイムアウトしました。もう一度お試しください"
- サーバーエラー: "サーバーエラーが発生しました。しばらくしてからお試しください"
- レート制限: "リクエストが多すぎます。しばらく待ってからお試しください"
- 一般エラー: "エラーが発生しました。もう一度お試しください"

すべてのエラーメッセージには「再試行」ボタンが表示されます。

## テスト戦略

### ユニットテスト

ユニットテストは以下をカバーします：

1. **データモデル**
   - JSON シリアライゼーション/デシリアライゼーション
   - エンティティへの変換

2. **リポジトリ**
   - 正常系のデータ取得
   - エラーハンドリング

3. **状態管理**
   - 状態遷移の検証
   - エラー状態の管理

### プロパティベーステスト

プロパティベーステストには、Dartの`test`パッケージと組み合わせて使用できる`faker`パッケージを使用します。各プロパティベーステストは最低100回の反復を実行します。

各プロパティベーステストは、設計ドキュメントの正確性プロパティを明示的に参照する必要があります。タグ形式は以下の通りです：
`**Feature: qiita-search, Property {番号}: {プロパティテキスト}**`

テスト対象のプロパティ：

1. **プロパティ1-3**: 検索機能の入力検証とAPI呼び出し
2. **プロパティ4**: ローディング状態の遷移
3. **プロパティ5**: エラーハンドリングと再試行
4. **プロパティ6-8**: 記事表示の完全性
5. **プロパティ9**: Markdownレンダリング
6. **プロパティ11**: JSONシリアライゼーションの往復

### 統合テスト

統合テストは以下をカバーします：

1. **画面遷移フロー**
   - 検索 → 記事一覧 → 記事詳細
   - 戻るナビゲーション

2. **エンドツーエンドシナリオ**
   - 検索から記事閲覧までの完全なフロー

### ウィジェットテスト

ウィジェットテストは以下をカバーします：

1. **UI要素の存在確認**
   - 検索フィールド、ボタン、リストアイテム
   - エラーメッセージ、ローディングインジケーター

2. **ユーザーインタラクション**
   - テキスト入力、ボタンタップ
   - スクロール動作

## 技術スタック

### フレームワークとライブラリ

- **Flutter SDK**: 3.0以上
- **Dart**: 3.0以上
- **状態管理**: Provider
- **HTTP通信**: `http` パッケージ
- **JSONシリアライゼーション**: `json_annotation` + `json_serializable`
- **WebView**: `webview_flutter`
- **テスト**: `test`, `flutter_test`, `mockito`, `faker`

### API仕様

Qiita API v2を使用：
- ベースURL: `https://qiita.com/api/v2`
- エンドポイント:
  - `GET /items?query={query}&page={page}&per_page={per_page}` - 記事検索
  - `GET /items/{item_id}` - 記事詳細取得

### 開発環境

- Android Studio または Visual Studio Code
- Flutter DevTools
- Android Emulator / iOS Simulator

## セキュリティ考慮事項

1. **API通信**: HTTPS通信を使用
2. **入力検証**: ユーザー入力のサニタイゼーション
3. **エラー情報**: 機密情報を含まないエラーメッセージ

## パフォーマンス考慮事項

1. **画像の遅延読み込み**: 記事一覧でのプロフィール画像
2. **リストの最適化**: `ListView.builder`を使用した効率的なレンダリング
3. **キャッシング**: 検索結果の一時的なキャッシュ（オプション）
4. **デバウンス**: 検索入力のデバウンス処理

## 今後の拡張可能性

1. お気に入り機能
2. オフライン閲覧
3. 検索履歴
4. フィルタリング（タグ、日付範囲）
5. ダークモード対応
