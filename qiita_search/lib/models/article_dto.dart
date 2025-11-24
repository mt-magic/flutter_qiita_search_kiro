import 'package:json_annotation/json_annotation.dart';
import 'article.dart';
import 'user_dto.dart';
import 'tag_dto.dart';

part 'article_dto.g.dart';

@JsonSerializable()
class ArticleDto {
  final String id;
  final String title;
  final String url;
  final List<TagDto> tags;
  final UserDto user;
  @JsonKey(name: 'created_at')
  final String createdAt;
  @JsonKey(name: 'likes_count')
  final int likesCount;

  ArticleDto({
    required this.id,
    required this.title,
    required this.url,
    required this.tags,
    required this.user,
    required this.createdAt,
    required this.likesCount,
  });

  factory ArticleDto.fromJson(Map<String, dynamic> json) =>
      _$ArticleDtoFromJson(json);

  Map<String, dynamic> toJson() => _$ArticleDtoToJson(this);

  Article toEntity() {
    return Article(
      id: id,
      title: title,
      url: url,
      user: user.toEntity(),
      createdAt: DateTime.parse(createdAt),
      likesCount: likesCount,
      tags: tags.map((tag) => tag.name).toList(),
    );
  }
}
