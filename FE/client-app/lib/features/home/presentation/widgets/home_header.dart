import 'package:flutter/material.dart';
import '../../../../shared/widgets/notification_bell.dart';

class HomeHeader extends StatelessWidget {
  final String userName;
  final String currentLanguage;
  final int currentStreak;
  final int totalXP;
  final String currentLevel;

  const HomeHeader({
    super.key,
    required this.userName,
    required this.currentLanguage,
    required this.currentStreak,
    required this.totalXP,
    required this.currentLevel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      decoration: const BoxDecoration(color: Colors.white),
      child: Column(
        children: [
          _buildTopRow(context),
          const SizedBox(height: 12),
          _buildTitleSection(),
        ],
      ),
    );
  }

  Widget _buildTopRow(BuildContext context) {
    return Row(
      children: [
        const Text(
          'FluentlyAI',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Color(0xFF111827),
          ),
        ),
        const Spacer(),
        const NotificationBell(),
      ],
    );
  }

  Widget _buildTitleSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Xin chào, $userName',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF111827),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            const Icon(
              Icons.local_fire_department,
              color: Color(0xFFFF6B6B),
              size: 16,
            ),
            const SizedBox(width: 6),
            Text(
              '$currentStreak ngày duy trì',
              style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
            ),
          ],
        ),
      ],
    );
  }
}
