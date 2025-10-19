import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import '../data/course_repository.dart';
import '../../../shared/dto/response/course/course_response.dart';
import '../../../shared/dto/response/course/course_section_response.dart';
import '../../../shared/dto/response/course/lesson_response.dart';
import '../../../core/utils/url_utils.dart';

class CourseDetailScreen extends StatefulWidget {
  final String courseId;

  const CourseDetailScreen({super.key, required this.courseId});

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen> {
  final CourseRepository _repo = CourseRepository();
  CourseResponse? _course;
  bool _loading = true;
  String? _error;
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _loadCourseDetail();
  }

  Future<void> _loadCourseDetail() async {
    try {
      setState(() {
        _loading = true;
        _error = null;
      });

      final course = await _repo.getCourseById(widget.courseId);

      setState(() {
        _course = course;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  void _navigateToFirstLesson() async {
    if (_course == null) return;

    try {
      // Tìm lesson đầu tiên (orderIndex nhỏ nhất)
      String? firstLessonId;
      int minOrderIndex = 999999;

      for (final section in _course!.courseSections) {
        for (final lesson in section.lessons) {
          final orderIndex = int.tryParse(lesson.orderIndex) ?? 0;
          if (orderIndex < minOrderIndex) {
            minOrderIndex = orderIndex;
            firstLessonId = lesson.id;
          }
        }
      }

      if (firstLessonId != null) {
        // Navigate đến lesson detail
        context.push('/lesson/$firstLessonId');
      } else {
        // Nếu không có lesson nào, hiển thị thông báo
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Khóa học này chưa có bài học nào'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      // Nếu có lỗi, hiển thị thông báo
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lỗi: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _shareCourse() {
    if (_course == null) return;

    final shareText = _createShareText();
    final shareSubject = '🌟 Khóa học ${_course!.title} - Fluently';

    Share.share(shareText, subject: shareSubject)
        .then((_) {
          _showShareSuccessFeedback();
        })
        .catchError((error) {
          _showShareErrorFeedback();
        });
  }

  String _createShareText() {
    return '''
🌟 KHÓA HỌC: ${_course!.title.toUpperCase()}

📚 Danh mục: ${_course!.theme}
🎯 Cấp độ: ${_course!.level}
🌍 Ngôn ngữ: ${_course!.language}
📅 Ngày tạo: ${_course!.createdAt.day}/${_course!.createdAt.month}/${_course!.createdAt.year}

📝 Mô tả:
${_course!.description}

🚀 Tại sao nên học khóa học này?
• Nội dung chất lượng cao
• Phương pháp học hiện đại
• Phù hợp với mọi trình độ
• Hỗ trợ 24/7

💡 Hãy tham gia ngay để nâng cao kỹ năng của bạn!

#HọcTập #${_course!.theme.replaceAll(' ', '')} #${_course!.language} #Fluently #OnlineLearning #Education #SkillDevelopment

📱 Tải ứng dụng Fluently để trải nghiệm:
🔗 Link: https://fluently.app
    ''';
  }

  void _showShareSuccessFeedback() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Text('Đã chia sẻ khóa học "${_course!.title}"'),
          ],
        ),
        backgroundColor: const Color(0xFF4CAF50),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  void _showShareErrorFeedback() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            const Text('Không thể chia sẻ khóa học'),
          ],
        ),
        backgroundColor: const Color(0xFFF44336),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  void _toggleFavorite() {
    setState(() {
      _isFavorite = !_isFavorite;
    });

    // Show feedback
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              _isFavorite ? Icons.favorite : Icons.favorite_border,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              _isFavorite
                  ? 'Đã thêm vào danh sách yêu thích'
                  : 'Đã xóa khỏi danh sách yêu thích',
            ),
          ],
        ),
        backgroundColor: _isFavorite
            ? const Color(0xFFE91E63)
            : const Color(0xFF4CAF50),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SafeArea(
        child: Column(
          children: [
            // Custom App Bar
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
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
                  IconButton(
                    icon: const Icon(
                      Icons.arrow_back,
                      color: Color(0xFF1F2937),
                    ),
                    onPressed: () => context.pop(),
                  ),
                  const Expanded(
                    child: Text(
                      'Chi tiết khóa học',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.share, color: Color(0xFF1F2937)),
                    onPressed: _course != null ? _shareCourse : null,
                  ),
                ],
              ),
            ),

            // Content
            Expanded(child: _buildContent()),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF667EEA)),
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'Có lỗi xảy ra',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _error!,
              style: TextStyle(fontSize: 14, color: Colors.grey[500]),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadCourseDetail,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF667EEA),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Thử lại'),
            ),
          ],
        ),
      );
    }

    if (_course == null) {
      return const Center(child: Text('Không tìm thấy khóa học'));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCourseHeader(),
          const SizedBox(height: 24),
          _buildCourseInfo(),
          const SizedBox(height: 24),
          _buildCourseDescription(),
          const SizedBox(height: 24),
          _buildCourseSections(),
          const SizedBox(height: 24),
          _buildActionButtons(),
        ],
      ),
    );
  }

  Widget _buildCourseHeader() {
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
          // Course Image
          Container(
            height: 200,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Colors.grey[200],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: (_course!.imageUrl?.isNotEmpty == true)
                  ? Image.network(
                      UrlUtils.convertToLanUrl(_course!.imageUrl!),
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: const Color(0xFF667EEA).withOpacity(0.1),
                          child: const Icon(
                            Icons.menu_book,
                            color: Color(0xFF667EEA),
                            size: 64,
                          ),
                        );
                      },
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          color: Colors.grey[200],
                          child: const Center(
                            child: CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Color(0xFF667EEA),
                              ),
                            ),
                          ),
                        );
                      },
                    )
                  : Container(
                      color: const Color(0xFF667EEA).withOpacity(0.1),
                      child: const Icon(
                        Icons.menu_book,
                        color: Color(0xFF667EEA),
                        size: 64,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 16),
          // Course Title
          Text(
            _course!.title,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 8),
          // Course Theme
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF667EEA).withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _course!.theme,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF667EEA),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCourseInfo() {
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
            'Thông tin khóa học',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 16),
          _buildInfoRow(Icons.flag, 'Cấp độ', _course!.level),
          const SizedBox(height: 12),
          _buildInfoRow(Icons.language, 'Ngôn ngữ', _course!.language),
          const SizedBox(height: 12),
          _buildInfoRow(
            Icons.calendar_today,
            'Ngày tạo',
            '${_course!.createdAt.day}/${_course!.createdAt.month}/${_course!.createdAt.year}',
          ),
          const SizedBox(height: 12),
          _buildInfoRow(
            Icons.visibility,
            'Trạng thái',
            _course!.published ? 'Đã xuất bản' : 'Chưa xuất bản',
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey[600]),
        const SizedBox(width: 12),
        Text(
          '$label:',
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF1F2937),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCourseDescription() {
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
            'Mô tả khóa học',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _course!.description,
            style: const TextStyle(
              fontSize: 16,
              color: Color(0xFF1F2937),
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return IntrinsicHeight(
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 56,
              decoration: BoxDecoration(
                border: Border.all(
                  color: _isFavorite
                      ? const Color(0xFFE91E63)
                      : const Color(0xFF667EEA),
                ),
                borderRadius: BorderRadius.circular(12),
                color: _isFavorite
                    ? const Color(0xFFE91E63).withOpacity(0.1)
                    : Colors.transparent,
              ),
              child: IconButton(
                onPressed: _toggleFavorite,
                icon: Icon(
                  _isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: _isFavorite
                      ? const Color(0xFFE91E63)
                      : const Color(0xFF667EEA),
                  size: 24,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: SizedBox(
              height: 56,
              child: ElevatedButton(
                onPressed: () {
                  _navigateToFirstLesson();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF667EEA),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text(
                  'Bắt đầu học',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCourseSections() {
    if (_course == null || _course!.courseSections.isEmpty) {
      return const SizedBox.shrink();
    }

    // Sort sections by numeric orderIndex (fallback to string compare)
    final sortedSections = [..._course!.courseSections]
      ..sort((a, b) {
        final ai = int.tryParse(a.orderIndex);
        final bi = int.tryParse(b.orderIndex);
        if (ai != null && bi != null) return ai.compareTo(bi);
        return a.orderIndex.compareTo(b.orderIndex);
      });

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
          Row(
            children: [
              const Icon(Icons.list_alt, color: Color(0xFF667EEA), size: 24),
              const SizedBox(width: 12),
              const Text(
                'Nội dung khóa học',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF667EEA).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${_course!.courseSections.length} chương',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF667EEA),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildCourseStats(),
          const SizedBox(height: 16),
          ...sortedSections.map((section) => _buildSectionCard(section)),
        ],
      ),
    );
  }

  Widget _buildCourseStats() {
    final totalLessons = _course!.courseSections.fold<int>(
      0,
      (sum, section) => sum + section.lessons.length,
    );

    final totalExercises = _course!.courseSections.fold<int>(
      0,
      (sum, section) =>
          sum +
          section.lessons.fold<int>(
            0,
            (lessonSum, lesson) => lessonSum + lesson.exercises.length,
          ),
    );

    final totalQuestions = _course!.courseSections.fold<int>(
      0,
      (sum, section) =>
          sum +
          section.lessons.fold<int>(
            0,
            (lessonSum, lesson) =>
                lessonSum +
                lesson.exercises.fold<int>(
                  0,
                  (exerciseSum, exercise) =>
                      exerciseSum + exercise.questions.length,
                ),
          ),
    );

    final totalDuration = _course!.courseSections.fold<int>(
      0,
      (sum, section) =>
          sum +
          section.lessons.fold<int>(
            0,
            (lessonSum, lesson) => lessonSum + lesson.durationSec,
          ),
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF667EEA).withOpacity(0.1),
            const Color(0xFF764BA2).withOpacity(0.1),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF667EEA).withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildStatItem(
              Icons.play_lesson,
              'Bài học',
              totalLessons.toString(),
              const Color(0xFF667EEA),
            ),
          ),
          Container(width: 1, height: 40, color: Colors.grey[300]),
          Expanded(
            child: _buildStatItem(
              Icons.quiz,
              'Bài tập',
              totalExercises.toString(),
              const Color(0xFF4CAF50),
            ),
          ),
          Container(width: 1, height: 40, color: Colors.grey[300]),
          Expanded(
            child: _buildStatItem(
              Icons.help_outline,
              'Câu hỏi',
              totalQuestions.toString(),
              const Color(0xFFFF9800),
            ),
          ),
          Container(width: 1, height: 40, color: Colors.grey[300]),
          Expanded(
            child: _buildStatItem(
              Icons.access_time,
              'Thời lượng',
              _formatDuration(totalDuration),
              const Color(0xFF9C27B0),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(
    IconData icon,
    String label,
    String value,
    Color color,
  ) {
    return Column(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionCard(CourseSectionResponse section) {
    return _AnimatedExpansionTile(
      section: section,
      children: section.lessons
          .map((lesson) => _buildLessonItem(lesson))
          .toList(),
    );
  }

  Widget _buildLessonItem(LessonResponse lesson) {
    final totalQuestions = lesson.exercises.fold<int>(
      0,
      (sum, exercise) => sum + exercise.questions.length,
    );

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      height: 80, // Cố định chiều cao
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(6),
            ),
            child: Center(
              child: Text(
                lesson.orderIndex,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[700],
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    lesson.title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1F2937),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 2),
                Flexible(
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 2,
                    children: [
                      _buildInfoChip(
                        Icons.access_time,
                        _formatDuration(lesson.durationSec),
                        Colors.grey[600]!,
                      ),
                      if (lesson.exercises.isNotEmpty) ...[
                        _buildInfoChip(
                          Icons.quiz,
                          '${lesson.exercises.length} bài tập',
                          Colors.grey[600]!,
                        ),
                        if (totalQuestions > 0)
                          _buildInfoChip(
                            Icons.help_outline,
                            '$totalQuestions câu hỏi',
                            Colors.grey[500]!,
                          ),
                      ],
                      if (lesson.mediaUrl != null)
                        _buildInfoChip(
                          Icons.video_library,
                          'Video',
                          Colors.grey[600]!,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFF667EEA).withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: IconButton(
              onPressed: () {
                // Navigate to lesson detail
                context.push('/lesson/${lesson.id}');
              },
              icon: const Icon(
                Icons.play_circle_outline,
                color: Color(0xFF667EEA),
                size: 24,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String text, Color color) {
    return SizedBox(
      width: 70,
      height: 18,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 8, color: color),
            const SizedBox(width: 2),
            Flexible(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 8,
                  color: color,
                  fontWeight: FontWeight.w500,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDuration(int seconds) {
    if (seconds < 60) {
      return '${seconds}s';
    } else if (seconds < 3600) {
      final minutes = seconds ~/ 60;
      return '${minutes}m';
    } else {
      final hours = seconds ~/ 3600;
      final minutes = (seconds % 3600) ~/ 60;
      return '${hours}h ${minutes}m';
    }
  }
}

class _AnimatedExpansionTile extends StatefulWidget {
  final CourseSectionResponse section;
  final List<Widget> children;

  const _AnimatedExpansionTile({required this.section, required this.children});

  @override
  State<_AnimatedExpansionTile> createState() => _AnimatedExpansionTileState();
}

class _AnimatedExpansionTileState extends State<_AnimatedExpansionTile>
    with SingleTickerProviderStateMixin {
  bool _isExpanded = false;
  late AnimationController _animationController;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _rotationAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _toggleExpansion() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[200]!),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: _toggleExpansion,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: const Color(0xFF667EEA).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        widget.section.orderIndex,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF667EEA),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.section.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${widget.section.lessons.length} bài học',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  AnimatedBuilder(
                    animation: _rotationAnimation,
                    builder: (context, child) {
                      return Icon(
                        _isExpanded
                            ? Icons.keyboard_arrow_up
                            : Icons.keyboard_arrow_down,
                        color: Colors.grey[600],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            child: _isExpanded
                ? Container(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Column(children: widget.children),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
