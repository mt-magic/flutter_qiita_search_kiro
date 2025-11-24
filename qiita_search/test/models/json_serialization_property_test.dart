import 'package:flutter_test/flutter_test.dart';
import 'package:faker/faker.dart';
import 'package:qiita_search/models/article_dto.dart';
import 'package:qiita_search/models/user_dto.dart';
import 'package:qiita_search/models/tag_dto.dart';

/// **Feature: qiita-search, Property 11: JSONシリアライゼーションの往復**
/// **Validates: データ整合性の保証**
/// 
/// Property: For any ArticleDto object, calling toJson() then fromJson()
/// should produce an equivalent object.
void main() {
  group('Property 11: JSON Serialization Round-trip', () {
    final faker = Faker();

    // Helper function to generate random ArticleDto
    ArticleDto generateRandomArticleDto() {
      final tagCount = faker.randomGenerator.integer(5, min: 0);
      final tags = List.generate(
        tagCount,
        (_) => TagDto(name: faker.lorem.word()),
      );

      final user = UserDto(
        id: faker.guid.guid(),
        name: faker.person.name(),
        profileImageUrl: faker.internet.httpsUrl(),
      );

      return ArticleDto(
        id: faker.guid.guid(),
        title: faker.lorem.sentence(),
        url: faker.internet.httpsUrl(),
        tags: tags,
        user: user,
        createdAt: faker.date.dateTime().toIso8601String(),
        likesCount: faker.randomGenerator.integer(1000, min: 0),
      );
    }

    test('ArticleDto round-trip property (100 iterations)', () {
      const iterations = 100;
      
      for (int i = 0; i < iterations; i++) {
        // Generate random ArticleDto
        final original = generateRandomArticleDto();
        
        // Serialize to JSON
        final json = original.toJson();
        
        // Deserialize from JSON
        final roundTripped = ArticleDto.fromJson(json);
        
        // Verify equivalence
        expect(roundTripped.id, equals(original.id),
            reason: 'ID should match after round-trip (iteration $i)');
        expect(roundTripped.title, equals(original.title),
            reason: 'Title should match after round-trip (iteration $i)');
        expect(roundTripped.url, equals(original.url),
            reason: 'URL should match after round-trip (iteration $i)');
        expect(roundTripped.createdAt, equals(original.createdAt),
            reason: 'CreatedAt should match after round-trip (iteration $i)');
        expect(roundTripped.likesCount, equals(original.likesCount),
            reason: 'LikesCount should match after round-trip (iteration $i)');
        
        // Verify user
        expect(roundTripped.user.id, equals(original.user.id),
            reason: 'User ID should match after round-trip (iteration $i)');
        expect(roundTripped.user.name, equals(original.user.name),
            reason: 'User name should match after round-trip (iteration $i)');
        expect(roundTripped.user.profileImageUrl, equals(original.user.profileImageUrl),
            reason: 'User profile image URL should match after round-trip (iteration $i)');
        
        // Verify tags
        expect(roundTripped.tags.length, equals(original.tags.length),
            reason: 'Tags count should match after round-trip (iteration $i)');
        for (int j = 0; j < original.tags.length; j++) {
          expect(roundTripped.tags[j].name, equals(original.tags[j].name),
              reason: 'Tag $j name should match after round-trip (iteration $i)');
        }
      }
    });

    test('UserDto round-trip property (100 iterations)', () {
      const iterations = 100;
      
      for (int i = 0; i < iterations; i++) {
        // Generate random UserDto
        final original = UserDto(
          id: faker.guid.guid(),
          name: faker.person.name(),
          profileImageUrl: faker.internet.httpsUrl(),
        );
        
        // Serialize to JSON
        final json = original.toJson();
        
        // Deserialize from JSON
        final roundTripped = UserDto.fromJson(json);
        
        // Verify equivalence
        expect(roundTripped.id, equals(original.id),
            reason: 'ID should match after round-trip (iteration $i)');
        expect(roundTripped.name, equals(original.name),
            reason: 'Name should match after round-trip (iteration $i)');
        expect(roundTripped.profileImageUrl, equals(original.profileImageUrl),
            reason: 'Profile image URL should match after round-trip (iteration $i)');
      }
    });

    test('TagDto round-trip property (100 iterations)', () {
      const iterations = 100;
      
      for (int i = 0; i < iterations; i++) {
        // Generate random TagDto
        final original = TagDto(name: faker.lorem.word());
        
        // Serialize to JSON
        final json = original.toJson();
        
        // Deserialize from JSON
        final roundTripped = TagDto.fromJson(json);
        
        // Verify equivalence
        expect(roundTripped.name, equals(original.name),
            reason: 'Name should match after round-trip (iteration $i)');
      }
    });
  });
}
