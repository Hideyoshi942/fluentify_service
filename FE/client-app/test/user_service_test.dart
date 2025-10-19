import 'package:flutter_test/flutter_test.dart';
import 'package:app/features/auth/domain/user_service.dart';
import 'package:app/features/auth/data/user_repository.dart';
import 'package:app/shared/dto/request/auth/user_creation_request.dart';
import 'package:app/shared/dto/response/auth/user_response.dart';
import 'package:dio/dio.dart';

void main() {
  group('UserService', () {
    late UserService userService;
    late MockUserRepository mockRepository;

    setUp(() {
      mockRepository = MockUserRepository();
      userService = UserService(userRepository: mockRepository);
    });

    group('registerUser', () {
      test('should call repository with correct parameters', () async {
        // Arrange
        const username = 'testuser';
        const email = 'test@example.com';
        const password = 'TestPassword123';
        const country = 'US';
        
        final expectedRequest = UserCreationRequest(
          username: username,
          email: email.toLowerCase(),
          password: password,
          country: country,
        );
        
        final expectedResponse = UserResponse(
          id: '1',
          username: username,
          email: email.toLowerCase(),
          emailVerified: false,
          noPassword: false,
          role: 'user',
        );
        
        mockRepository.whenRegisterUser(expectedRequest, expectedResponse);

        // Act
        final result = await userService.registerUser(
          username: username,
          email: email,
          password: password,
          country: country,
        );

        // Assert
        expect(result, equals(expectedResponse));
        mockRepository.verifyRegisterUserCalled(expectedRequest);
      });

      test('should throw exception when username is empty', () async {
        // Act & Assert
        expect(
          () => userService.registerUser(
            username: '',
            email: 'test@example.com',
            password: 'TestPassword123',
            country: 'US',
          ),
          throwsA(isA<Exception>()),
        );
      });

      test('should throw exception when email is empty', () async {
        // Act & Assert
        expect(
          () => userService.registerUser(
            username: 'testuser',
            email: '',
            password: 'TestPassword123',
            country: 'US',
          ),
          throwsA(isA<Exception>()),
        );
      });

      test('should throw exception when password is empty', () async {
        // Act & Assert
        expect(
          () => userService.registerUser(
            username: 'testuser',
            email: 'test@example.com',
            password: '',
            country: 'US',
          ),
          throwsA(isA<Exception>()),
        );
      });

      test('should throw exception when country is empty', () async {
        // Act & Assert
        expect(
          () => userService.registerUser(
            username: 'testuser',
            email: 'test@example.com',
            password: 'TestPassword123',
            country: '',
          ),
          throwsA(isA<Exception>()),
        );
      });
    });
  });
}

// Mock repository for testing
class MockUserRepository implements UserRepository {
  UserCreationRequest? _lastRequest;
  UserResponse? _expectedResponse;
  bool _wasCalled = false;

  void whenRegisterUser(UserCreationRequest request, UserResponse response) {
    _expectedResponse = response;
  }

  void verifyRegisterUserCalled(UserCreationRequest expectedRequest) {
    expect(_wasCalled, isTrue);
    expect(_lastRequest?.username, equals(expectedRequest.username));
    expect(_lastRequest?.email, equals(expectedRequest.email));
    expect(_lastRequest?.password, equals(expectedRequest.password));
    expect(_lastRequest?.country, equals(expectedRequest.country));
  }

  @override
  Future<Map<String, dynamic>> registerUser(UserCreationRequest request) async {
    _lastRequest = request;
    _wasCalled = true;
    
    if (_expectedResponse != null) {
      return {
        'user': _expectedResponse!,
      };
    }
    
    throw Exception('Mock repository not configured');
  }

  @override
  Dio get identityServiceClient => Dio(); // Mock implementation
}
