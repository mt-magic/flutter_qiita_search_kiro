class User {
  final String id;
  final String name;
  final String profileImageUrl;

  User({
    required this.id,
    required this.name,
    required this.profileImageUrl,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is User &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          profileImageUrl == other.profileImageUrl;

  @override
  int get hashCode => id.hashCode ^ name.hashCode ^ profileImageUrl.hashCode;
}
