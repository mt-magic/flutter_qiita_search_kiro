import 'user.dart';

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

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Article &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          url == other.url &&
          user == other.user &&
          createdAt == other.createdAt &&
          likesCount == other.likesCount &&
          _listEquals(tags, other.tags);

  @override
  int get hashCode =>
      id.hashCode ^
      title.hashCode ^
      url.hashCode ^
      user.hashCode ^
      createdAt.hashCode ^
      likesCount.hashCode ^
      tags.hashCode;

  bool _listEquals(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
