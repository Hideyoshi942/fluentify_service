class UserProfileResponse {
  final String id;
  final String email;
  final String username;
  final String gender;
  final DateTime? birthday;
  final String country;
  final String nativeLanguage;
  final String targetLanguage;
  final String proficiencyLevel;
  final String learningGoal;
  final double totalLearningHours;
  final double aiProgressScore;
  final int learningStreak;
  final DateTime? createdAt;
  final bool firstPlacementDone;
  final String? avatarUrl;

  UserProfileResponse({
    required this.id,
    required this.email,
    required this.username,
    required this.gender,
    this.birthday,
    required this.country,
    required this.nativeLanguage,
    required this.targetLanguage,
    required this.proficiencyLevel,
    required this.learningGoal,
    required this.totalLearningHours,
    required this.aiProgressScore,
    required this.learningStreak,
    this.createdAt,
    required this.firstPlacementDone,
    this.avatarUrl,
  });

  factory UserProfileResponse.fromJson(Map<String, dynamic> json) {
    // Handle nested response structure from backend
    Map<String, dynamic> resultData;
    if (json.containsKey('result')) {
      resultData = json['result'];
    } else {
      resultData = json;
    }

    // Backend might use different keys; be tolerant
    final bool firstPlacementDone =
        (resultData['firstPlacementDone'] as bool?) ??
        (resultData['firstPlacementDont'] as bool?) ??
        false;

    return UserProfileResponse(
      id: resultData['id']?.toString() ?? '',
      email: resultData['email'] ?? '',
      username: resultData['username'] ?? '',
      gender: resultData['gender'] ?? '',
      birthday: resultData['birthday'] != null
          ? DateTime.parse(resultData['birthday'])
          : null,
      country: resultData['country'] ?? '',
      nativeLanguage: resultData['nativeLanguage'] ?? '',
      targetLanguage: resultData['targetLanguage'] ?? '',
      proficiencyLevel: resultData['proficiencyLevel'] ?? '',
      learningGoal: resultData['learningGoal'] ?? '',
      totalLearningHours:
          (resultData['totalLearningHours'] as num?)?.toDouble() ?? 0.0,
      aiProgressScore:
          (resultData['aiProgressScore'] as num?)?.toDouble() ?? 0.0,
      learningStreak: (resultData['learningStreak'] is num)
          ? (resultData['learningStreak'] as num).toInt()
          : 0,
      createdAt: resultData['createdAt'] != null
          ? DateTime.tryParse(resultData['createdAt'])
          : null,
      firstPlacementDone: firstPlacementDone,
      avatarUrl: resultData['avatarUrl']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'username': username,
      'gender': gender,
      'birthday': birthday?.toIso8601String(),
      'country': country,
      'nativeLanguage': nativeLanguage,
      'targetLanguage': targetLanguage,
      'proficiencyLevel': proficiencyLevel,
      'learningGoal': learningGoal,
      'totalLearningHours': totalLearningHours,
      'aiProgressScore': aiProgressScore,
      'learningStreak': learningStreak,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
      'firstPlacementDone': firstPlacementDone,
      if (avatarUrl != null) 'avatarUrl': avatarUrl,
    };
  }
}
