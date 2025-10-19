import '../data/profile_repository.dart';
import 'package:image_picker/image_picker.dart';
import '../../../shared/dto/request/user/update_profile_request.dart';
import '../../../shared/dto/response/user/user_profile_response.dart';
import '../../auth/domain/auth_service.dart';
import '../../auth/data/auth_repository.dart';

class ProfileService {
  final ProfileRepository _profileRepository;

  ProfileService({ProfileRepository? profileRepository})
    : _profileRepository = profileRepository ?? ProfileRepository();

  Future<UserProfileResponse> getMyProfile() async {
    try {
      // Ensure we have a valid token before calling profile
      final auth = AuthService.instance;
      await auth.initialize();
      final token = auth.authToken;
      if (token == null || token.isEmpty) {
        throw Exception('Not authenticated');
      }

      final authRepo = AuthRepository();
      bool valid = false;
      try {
        valid = await authRepo.isValidToken(token);
      } catch (_) {}

      if (!valid) {
        try {
          final refreshed = await authRepo.refreshToken(token);
          final newToken = refreshed['token'] as String?;
          if (newToken != null && newToken.isNotEmpty) {
            await auth.updateToken(newToken);
          } else {
            throw Exception('Unable to refresh token');
          }
        } catch (e) {
          throw Exception('Unauthorized access');
        }
      }

      return await _profileRepository.getMyProfile();
    } catch (e) {
      throw Exception('Failed to get profile: $e');
    }
  }

  Future<UserProfileResponse> updateMyProfile({
    required String username,
    required String gender,
    DateTime? birthday,
    required String country,
    required String nativeLanguage,
    required String targetLanguage,
    required String proficiencyLevel,
    required String learningGoal,
  }) async {
    // Validate input parameters
    if (username.trim().isEmpty) {
      throw Exception('Username cannot be empty');
    }

    if (gender.trim().isEmpty) {
      throw Exception('Gender cannot be empty');
    }

    if (country.trim().isEmpty) {
      throw Exception('Country cannot be empty');
    }

    if (nativeLanguage.trim().isEmpty) {
      throw Exception('Native language cannot be empty');
    }

    if (targetLanguage.trim().isEmpty) {
      throw Exception('Target language cannot be empty');
    }

    if (proficiencyLevel.trim().isEmpty) {
      throw Exception('Proficiency level cannot be empty');
    }

    if (learningGoal.trim().isEmpty) {
      throw Exception('Learning goal cannot be empty');
    }

    try {
      final request = UpdateProfileRequest(
        username: username.trim(),
        gender: gender.trim(),
        birthday: birthday,
        country: country.trim(),
        nativeLanguage: nativeLanguage.trim(),
        targetLanguage: targetLanguage.trim(),
        proficiencyLevel: proficiencyLevel.trim(),
        learningGoal: learningGoal.trim(),
      );

      return await _profileRepository.updateMyProfile(request);
    } catch (e) {
      throw Exception('Failed to update profile: $e');
    }
  }

  Future<String> updateMyProfileAvatarFile(XFile file) async {
    if (file.path.trim().isEmpty && file.name.trim().isEmpty) {
      throw Exception('Invalid image');
    }

    try {
      return await _profileRepository.updateMyProfileAvatarFile(file);
    } catch (e) {
      throw Exception('Failed to update avatar: $e');
    }
  }
}
