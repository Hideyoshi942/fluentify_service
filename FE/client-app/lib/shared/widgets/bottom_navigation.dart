import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppBottomNavigation extends StatelessWidget {
  final String currentRoute;

  const AppBottomNavigation({
    super.key,
    required this.currentRoute,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildNavItem(
            context,
            icon: Icons.home_rounded,
            activeIcon: Icons.home,
            label: 'Trang chủ',
            route: '/home',
            isSelected: currentRoute == '/home',
          ),
          _buildNavItem(
            context,
            icon: Icons.book_outlined,
            activeIcon: Icons.book_rounded,
            label: 'Học tập',
            route: '/lesson',
            isSelected: currentRoute == '/lesson',
          ),
          _buildNavItem(
            context,
            icon: Icons.psychology_outlined,
            activeIcon: Icons.psychology_rounded,
            label: 'AI',
            route: '/ai-practice',
            isSelected: currentRoute == '/ai-practice',
          ),
          _buildNavItem(
            context,
            icon: Icons.quiz_outlined,
            activeIcon: Icons.quiz_rounded,
            label: 'Kiểm tra',
            route: '/exam',
            isSelected: currentRoute == '/exam',
          ),
          _buildNavItem(
            context,
            icon: Icons.person_outline,
            activeIcon: Icons.person_rounded,
            label: 'Cá nhân',
            route: '/profile',
            isSelected: currentRoute == '/profile',
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context, {
    required IconData icon,
    IconData? activeIcon,
    required String label,
    required String route,
    bool isSelected = false,
  }) {
    return GestureDetector(
      onTap: () {
        if (!isSelected) {
          context.go(route);
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        decoration: BoxDecoration(
          color: isSelected 
              ? const Color(0xFF667EEA).withOpacity(0.1) 
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected ? (activeIcon ?? icon) : icon,
              size: 22,
              color: isSelected 
                  ? const Color(0xFF667EEA) 
                  : const Color(0xFF9CA3AF),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isSelected 
                    ? const Color(0xFF667EEA) 
                    : const Color(0xFF9CA3AF),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
