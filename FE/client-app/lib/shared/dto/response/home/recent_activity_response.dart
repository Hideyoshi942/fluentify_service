class RecentActivityResponse {
  final String id;
  final String type; // 'quiz', 'pronunciation', 'ai_chat', 'lesson'
  final String title;
  final String subtitle;
  final String timeAgo;
  final String color; // hex color
  final double? score; // for quiz activities
  final String? icon; // icon name

  RecentActivityResponse({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.timeAgo,
    required this.color,
    this.score,
    this.icon,
  });

  factory RecentActivityResponse.fromJson(Map<String, dynamic> json) {
    return RecentActivityResponse(
      id: json['id'] ?? '',
      type: json['type'] ?? 'lesson',
      title: json['title'] ?? '',
      subtitle: json['subtitle'] ?? '',
      timeAgo: json['timeAgo'] ?? '',
      color: json['color'] ?? '#667EEA',
      score: json['score']?.toDouble(),
      icon: json['icon'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'title': title,
      'subtitle': subtitle,
      'timeAgo': timeAgo,
      'color': color,
      'score': score,
      'icon': icon,
    };
  }
}
