import 'dart:math';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../learning/data/placement_repository.dart';

class QuickActions extends StatelessWidget {
  const QuickActions({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Hành động nhanh',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2D3748),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _buildActionCard(
              icon: Icons.play_circle_fill,
              title: 'Học bài mới',
              subtitle: 'Đi ngay nào',
              color: const Color(0xFF667EEA),
              onTap: () => context.go('/lesson'),
            ),
            const SizedBox(width: 12),
            _buildActionCard(
              icon: Icons.quiz,
              title: 'Kiểm tra trình độ',
              subtitle: 'Bắt đầu ngay',
              color: const Color(0xFF4ECDC4),
              onTap: () async {
                try {
                  final repo = PlacementRepository();
                  final placements = await repo.getPlacementListForUser();
                  if (placements.isNotEmpty) {
                    final random = Random();
                    final p = placements[random.nextInt(placements.length)];
                    // Navigate directly to exam detail with random item
                    // Use push to keep back stack to Home
                    context.push(
                      '/exam/${p.id}',
                      extra: (p.title ?? '').toString(),
                    );
                  } else {
                    // Fallback to exam list if no items
                    context.go('/exam');
                  }
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Không thể chọn bài thi: $e')),
                  );
                  context.go('/exam');
                }
              },
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _buildActionCard(
              icon: Icons.chat_bubble_outline,
              title: 'Trò chuyện AI',
              subtitle: 'Luyện tập nói',
              color: const Color(0xFFFF6B6B),
              onTap: () => context.go(
                '/ai-practice',
                extra: {'suggestionType': 'speaking'},
              ),
            ),
            const SizedBox(width: 12),
            _buildActionCard(
              icon: Icons.mic,
              title: 'Luyện phát âm',
              subtitle: 'Xuất phát nào',
              color: const Color(0xFFFFD93D),
              onTap: () => context.go(
                '/ai-practice',
                extra: {'suggestionType': 'pronunciation'},
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: Container(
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
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(icon, color: color, size: 20),
                  ),
                  const SizedBox(height: 12),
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
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF718096),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
