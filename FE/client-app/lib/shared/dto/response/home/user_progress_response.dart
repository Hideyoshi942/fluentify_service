class UserProgressResponse {
  final String currentLanguage;
  final int currentStreak;
  final int dailyGoal; // in minutes
  final int todayProgress; // in minutes
  final int totalXP;
  final String currentLevel;
  final double weeklyProgress; // percentage
  final int lessonsCompleted;
  final int totalLessons;

  UserProgressResponse({
    required this.currentLanguage,
    required this.currentStreak,
    required this.dailyGoal,
    required this.todayProgress,
    required this.totalXP,
    required this.currentLevel,
    required this.weeklyProgress,
    required this.lessonsCompleted,
    required this.totalLessons,
  });

  factory UserProgressResponse.fromJson(Map<String, dynamic> json) {
    return UserProgressResponse(
      currentLanguage: json['currentLanguage'] ?? 'Tiếng Anh',
      currentStreak: json['currentStreak'] ?? 0,
      dailyGoal: json['dailyGoal'] ?? 30,
      todayProgress: json['todayProgress'] ?? 0,
      totalXP: json['totalXP'] ?? 0,
      currentLevel: json['currentLevel'] ?? 'Sơ cấp',
      weeklyProgress: (json['weeklyProgress'] ?? 0.0).toDouble(),
      lessonsCompleted: json['lessonsCompleted'] ?? 0,
      totalLessons: json['totalLessons'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'currentLanguage': currentLanguage,
      'currentStreak': currentStreak,
      'dailyGoal': dailyGoal,
      'todayProgress': todayProgress,
      'totalXP': totalXP,
      'currentLevel': currentLevel,
      'weeklyProgress': weeklyProgress,
      'lessonsCompleted': lessonsCompleted,
      'totalLessons': totalLessons,
    };
  }
}
