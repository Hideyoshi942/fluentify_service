import '../../../shared/dto/response/user/user_profile_response.dart';
import '../../profile/data/profile_repository.dart';

class UserProfileService {
  final ProfileRepository _profileRepository = ProfileRepository();

  /// Get current user profile with avatar
  Future<UserProfileResponse?> getCurrentUserProfile() async {
    try {
      return await _profileRepository.getMyProfile();
    } catch (e) {
      // Return null if failed to get profile (user not logged in, network error, etc.)
      return null;
    }
  }

  /// Get user avatar URL
  Future<String?> getUserAvatarUrl() async {
    try {
      final profile = await getCurrentUserProfile();
      return profile?.avatarUrl;
    } catch (e) {
      return null;
    }
  }
}
