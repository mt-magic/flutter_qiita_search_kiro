import 'package:json_annotation/json_annotation.dart';

part 'tag_dto.g.dart';

@JsonSerializable()
class TagDto {
  final String name;

  TagDto({
    required this.name,
  });

  factory TagDto.fromJson(Map<String, dynamic> json) =>
      _$TagDtoFromJson(json);

  Map<String, dynamic> toJson() => _$TagDtoToJson(this);
}
