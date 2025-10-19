import 'package:flutter_test/flutter_test.dart';
import 'package:app/shared/dto/response/auth/user_response.dart';

void main() {
  group('Authentication DTO Tests', () {
    test('UserResponse should be created correctly', () {
      final userResponse = UserResponse(
        id: 'test-id',
        username: 'testuser',
        email: 'test@example.com',
        emailVerified: true,
        noPassword: false,
        role: 'user',
      );
      
      expect(userResponse.id, equals('test-id'));
      expect(userResponse.username, equals('testuser'));
      expect(userResponse.email, equals('test@example.com'));
      expect(userResponse.emailVerified, isTrue);
      expect(userResponse.noPassword, isFalse);
      expect(userResponse.role, equals('user'));
    });

    test('UserResponse should serialize to JSON correctly', () {
      final userResponse = UserResponse(
        id: 'test-id',
        username: 'testuser',
        email: 'test@example.com',
        emailVerified: true,
        noPassword: false,
        role: 'user',
      );
      
      final json = userResponse.toJson();
      
      expect(json['id'], equals('test-id'));
      expect(json['username'], equals('testuser'));
      expect(json['email'], equals('test@example.com'));
      expect(json['emailVerified'], isTrue);
      expect(json['noPassword'], isFalse);
      expect(json['role'], equals('user'));
    });

    test('UserResponse should deserialize from JSON correctly', () {
      final json = {
        'id': 'test-id',
        'username': 'testuser',
        'email': 'test@example.com',
        'emailVerified': true,
        'noPassword': false,
        'role': 'user',
      };
      
      final userResponse = UserResponse.fromJson(json);
      
      expect(userResponse.id, equals('test-id'));
      expect(userResponse.username, equals('testuser'));
      expect(userResponse.email, equals('test@example.com'));
      expect(userResponse.emailVerified, isTrue);
      expect(userResponse.noPassword, isFalse);
      expect(userResponse.role, equals('user'));
    });
  });
}
