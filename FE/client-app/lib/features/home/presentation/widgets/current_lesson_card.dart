import 'dart:math';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../learning/data/course_repository.dart';
import '../../../../shared/dto/response/course/course_response.dart';
import '../../../../core/utils/url_utils.dart';

class CurrentLessonCard extends StatefulWidget {
  const CurrentLessonCard({super.key});

  @override
  State<CurrentLessonCard> createState() => _CurrentLessonCardState();
}

class _CurrentLessonCardState extends State<CurrentLessonCard> {
  final CourseRepository _repo = CourseRepository();
  CourseResponse? _course;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadRandomCourse();
  }

  Future<void> _loadRandomCourse() async {
    try {
      setState(() => _loading = true);
      final courses = await _repo.getAllCoursesPublicWithDto(size: 50);
      if (!mounted) return;
      if (courses.isNotEmpty) {
        final rnd = Random();
        setState(() {
          _course = courses[rnd.nextInt(courses.length)];
          _loading = false;
        });
      } else {
        setState(() => _loading = false);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Row(
        children: const [
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          SizedBox(width: 12),
          Text('Đang tải khóa học...'),
        ],
      );
    }

    if (_course == null) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: _buildCourseImage(_course!.imageUrl),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _course!.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2D3748),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _buildChip(_course!.language, const Color(0xFF4ECDC4)),
                    const SizedBox(width: 8),
                    _buildChip(_course!.theme, const Color(0xFF667EEA)),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              // Optional: navigate to course detail if route exists
              context.push('/course/${_course!.id}');
            },
            icon: const Icon(
              Icons.arrow_forward_ios,
              color: Color(0xFF4ECDC4),
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCourseImage(String? url) {
    final img = (url == null || url.isEmpty)
        ? null
        : UrlUtils.convertToLanUrl(url);
    return Container(
      width: 56,
      height: 56,
      color: const Color(0xFFF3F4F6),
      child: img == null
          ? const Icon(Icons.menu_book, color: Color(0xFF9CA3AF))
          : Image.network(
              img,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) =>
                  const Icon(Icons.menu_book, color: Color(0xFF9CA3AF)),
            ),
    );
  }

  Widget _buildChip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
