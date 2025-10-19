import 'package:flutter/material.dart';

class LanguageStats extends StatelessWidget {
  final String currentLanguage;

  const LanguageStats({
    super.key,
    required this.currentLanguage,
  });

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
          Text(
            'Kỹ năng $currentLanguage',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF2D3748),
            ),
          ),
          const SizedBox(height: 16),
          _buildSkillProgress('Từ vựng', 0.75, const Color(0xFF667EEA)),
          const SizedBox(height: 12),
          _buildSkillProgress('Ngữ pháp', 0.60, const Color(0xFF4ECDC4)),
          const SizedBox(height: 12),
          _buildSkillProgress('Nghe', 0.45, const Color(0xFFFFD93D)),
          const SizedBox(height: 12),
          _buildSkillProgress('Nói', 0.30, const Color(0xFFFF6B6B)),
        ],
      ),
    );
  }

  Widget _buildSkillProgress(String skill, double progress, Color color) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              skill,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Color(0xFF4A5568),
              ),
            ),
            Text(
              '${(progress * 100).round()}%',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF718096),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: progress,
          backgroundColor: const Color(0xFFE2E8F0),
          valueColor: AlwaysStoppedAnimation<Color>(color),
          minHeight: 6,
        ),
      ],
    );
  }
}
