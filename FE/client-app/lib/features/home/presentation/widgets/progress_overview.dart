import 'package:flutter/material.dart';
import '../../../../shared/dto/response/home/user_progress_response.dart';

class ProgressOverview extends StatelessWidget {
  final UserProgressResponse? userProgress;

  const ProgressOverview({super.key, this.userProgress});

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
            'Tiến độ tuần này',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF2D3748),
            ),
          ),
          const SizedBox(height: 16),
          if (userProgress == null)
            const Center(
              child: Text(
                'Chưa có dữ liệu tiến độ',
                style: TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
              ),
            )
          else
            Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildProgressDay('T2', 0.8, true),
                    _buildProgressDay('T3', 1.0, true),
                    _buildProgressDay('T4', 0.6, true),
                    _buildProgressDay('T5', 0.9, true),
                    _buildProgressDay('T6', 0.7, true),
                    _buildProgressDay('T7', 0.3, false),
                    _buildProgressDay('CN', 0.0, false),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildProgressStat(
                      'Tiến độ tuần',
                      '${(userProgress!.weeklyProgress * 100).round()}%',
                      const Color(0xFF667EEA),
                    ),
                    _buildProgressStat(
                      'Bài học hoàn thành',
                      '${userProgress!.lessonsCompleted}/${userProgress!.totalLessons}',
                      const Color(0xFF4ECDC4),
                    ),
                  ],
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildProgressDay(String day, double progress, bool completed) {
    return Column(
      children: [
        Text(
          day,
          style: const TextStyle(fontSize: 12, color: Color(0xFF718096)),
        ),
        const SizedBox(height: 8),
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: completed
                ? const Color(0xFF48BB78)
                : const Color(0xFFE2E8F0),
            borderRadius: BorderRadius.circular(15),
          ),
          child: completed
              ? const Icon(Icons.check, color: Colors.white, size: 16)
              : null,
        ),
      ],
    );
  }

  Widget _buildProgressStat(String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Color(0xFF718096)),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }
}
