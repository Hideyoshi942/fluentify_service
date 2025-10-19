class AchievementResponse {
  final String id;
  final String name;
  final String description;
  final String icon;
  final String color; // hex color
  final bool earned;
  final DateTime? earnedAt;
  final int? progress;
  final int? target;

  AchievementResponse({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
    required this.earned,
    this.earnedAt,
    this.progress,
    this.target,
  });

  factory AchievementResponse.fromJson(Map<String, dynamic> json) {
    return AchievementResponse(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      icon: json['icon'] ?? 'star',
      color: json['color'] ?? '#FFD93D',
      earned: json['earned'] ?? false,
      earnedAt: json['earnedAt'] != null
          ? DateTime.parse(json['earnedAt'])
          : null,
      progress: json['progress'],
      target: json['target'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'icon': icon,
      'color': color,
      'earned': earned,
      'earnedAt': earnedAt?.toIso8601String(),
      'progress': progress,
      'target': target,
    };
  }
}
