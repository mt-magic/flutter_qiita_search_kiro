import 'package:json_annotation/json_annotation.dart';
import 'user.dart';

part 'user_dto.g.dart';

@JsonSerializable()
class UserDto {
  final String id;
  final String name;
  @JsonKey(name: 'profile_image_url')
  final String profileImageUrl;

  UserDto({
    required this.id,
    required this.name,
    required this.profileImageUrl,
  });

  factory UserDto.fromJson(Map<String, dynamic> json) =>
      _$UserDtoFromJson(json);

  Map<String, dynamic> toJson() => _$UserDtoToJson(this);

  User toEntity() {
    return User(
      id: id,
      name: name,
      profileImageUrl: profileImageUrl,
    );
  }
}
