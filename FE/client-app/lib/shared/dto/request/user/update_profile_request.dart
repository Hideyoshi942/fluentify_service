class UpdateProfileRequest {
  final String username;
  final String gender;
  final DateTime? birthday;
  final String country;
  final String nativeLanguage;
  final String targetLanguage;
  final String proficiencyLevel;
  final String learningGoal;

  UpdateProfileRequest({
    required this.username,
    required this.gender,
    this.birthday,
    required this.country,
    required this.nativeLanguage,
    required this.targetLanguage,
    required this.proficiencyLevel,
    required this.learningGoal,
  });

  factory UpdateProfileRequest.fromJson(Map<String, dynamic> json) {
    return UpdateProfileRequest(
      username: json['username'] ?? '',
      gender: json['gender'] ?? '',
      birthday: json['birthday'] != null ? DateTime.parse(json['birthday']) : null,
      country: json['country'] ?? '',
      nativeLanguage: json['nativeLanguage'] ?? '',
      targetLanguage: json['targetLanguage'] ?? '',
      proficiencyLevel: json['proficiencyLevel'] ?? '',
      learningGoal: json['learningGoal'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'gender': gender,
      'birthday': birthday?.toIso8601String(),
      'country': country,
      'nativeLanguage': nativeLanguage,
      'targetLanguage': targetLanguage,
      'proficiencyLevel': proficiencyLevel,
      'learningGoal': learningGoal,
    };
  }
}

