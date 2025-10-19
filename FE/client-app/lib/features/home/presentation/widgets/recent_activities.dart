import 'package:flutter/material.dart';
import '../../../../shared/dto/response/home/recent_activity_response.dart';

class RecentActivities extends StatelessWidget {
  final List<RecentActivityResponse> activities;

  const RecentActivities({super.key, required this.activities});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Hoạt động gần đây',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF2D3748),
            ),
          ),
          const SizedBox(height: 16),
          if (activities.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'Chưa có hoạt động nào',
                  style: TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
                ),
              ),
            )
          else
            ...activities
                .take(3)
                .map(
                  (activity) => Column(
                    children: [
                      _buildActivityFromResponse(activity),
                      if (activity != activities.take(3).last)
                        const SizedBox(height: 12),
                    ],
                  ),
                ),
        ],
      ),
    );
  }

  Widget _buildActivityFromResponse(RecentActivityResponse activity) {
    return _buildActivity(
      icon: _getIconForType(activity.type),
      title: activity.title,
      subtitle: activity.subtitle,
      time: activity.timeAgo,
      color: Color(int.parse(activity.color.replaceFirst('#', '0xFF'))),
    );
  }

  IconData _getIconForType(String type) {
    switch (type) {
      case 'quiz':
        return Icons.quiz;
      case 'pronunciation':
        return Icons.record_voice_over;
      case 'ai_chat':
        return Icons.chat;
      case 'lesson':
        return Icons.school;
      default:
        return Icons.assignment;
    }
  }

  Widget _buildActivity({
    required IconData icon,
    required String title,
    required String subtitle,
    required String time,
    required Color color,
  }) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF2D3748),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 12, color: Color(0xFF718096)),
              ),
            ],
          ),
        ),
        Text(
          time,
          style: const TextStyle(fontSize: 12, color: Color(0xFF718096)),
        ),
      ],
    );
  }
}
