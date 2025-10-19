import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../shared/widgets/bottom_navigation.dart';
import '../data/course_repository.dart';
import '../../../shared/dto/response/course/course_response.dart';
import '../../../core/utils/url_utils.dart';
import '../../../shared/widgets/notification_bell.dart';

class LessonScreen extends StatefulWidget {
  const LessonScreen({super.key});

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _activeFilter = 'Tất cả';
  String _selectedCategory = 'Tất cả';
  final CourseRepository _repo = CourseRepository();
  bool _loading = true;
  List<Map<String, dynamic>> _themes = [];
  List<CourseResponse> _allCourses = [];

  @override
  void initState() {
    super.initState();
    _allCourses = [];
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim();
      });
    });
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      setState(() {
        _loading = true;
      });
      final themes = await _repo.getAllCategoriesAndCoursesOfCategory();
      final courses = await _repo.getAllCoursesPublicWithDto(size: 100);
      setState(() {
        _themes = themes;
        _allCourses = courses;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<CourseResponse> _applySearchSortFilter(List<CourseResponse> input) {
    List<CourseResponse> result = List<CourseResponse>.from(input);

    // Filter by category (theme)
    if (_selectedCategory != 'Tất cả') {
      result = result.where((c) => c.theme == _selectedCategory).toList();
    }

    // Search by title
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      result = result
          .where((c) => c.title.toLowerCase().contains(query))
          .toList();
    }

    // Sort by newest first (default)
    result.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return result;
  }

  void _navigateToCourseDetail(CourseResponse course) {
    // Navigate đến course detail
    context.push('/course/${course.id}');
  }

  @override
  Widget build(BuildContext context) {
    final all = _applySearchSortFilter(_allCourses);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildSearchSortFilterBar(),
            if (_loading) const LinearProgressIndicator(minHeight: 2),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Column(
                  children: [
                    // Tất cả các khóa học
                    if (all.isNotEmpty) ...[
                      _buildAllCoursesSection(all),
                      const SizedBox(height: 20),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const AppBottomNavigation(currentRoute: '/lesson'),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
        ),
      ),
      child: Column(
        children: [
          const Align(
            alignment: Alignment.centerRight,
            child: NotificationBell(color: Colors.white, size: 24),
          ),
          const SizedBox(height: 20),
          const Text(
            'Khóa học',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Các khóa học theo ngôn ngữ mục tiêu',
            style: TextStyle(fontSize: 16, color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _buildGridCourseCard(CourseResponse course) {
    final Color primary = const Color(0xFF667EEA);
    return Container(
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
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Course Image
            Flexible(
              flex: 3,
              child: Container(
                height: 50,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.grey[200],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: (course.imageUrl?.isNotEmpty == true)
                      ? Image.network(
                          UrlUtils.convertToLanUrl(course.imageUrl!),
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: primary.withOpacity(0.1),
                              child: const Icon(
                                Icons.menu_book,
                                color: Color(0xFF667EEA),
                                size: 20,
                              ),
                            );
                          },
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Container(
                              color: Colors.grey[200],
                              child: const Center(
                                child: SizedBox(
                                  width: 12,
                                  height: 12,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Color(0xFF667EEA),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        )
                      : Container(
                          color: primary.withOpacity(0.1),
                          child: const Icon(
                            Icons.menu_book,
                            color: Color(0xFF667EEA),
                            size: 20,
                          ),
                        ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            // Course Title
            Flexible(
              flex: 2,
              child: Text(
                course.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 11,
                  color: Color(0xFF2D3748),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Flexible(
              flex: 1,
              child: Row(
                children: [
                  Icon(Icons.flag, size: 9, color: Colors.grey[600]),
                  const SizedBox(width: 2),
                  Expanded(
                    child: Text(
                      course.level,
                      style: const TextStyle(
                        fontSize: 9,
                        color: Color(0xFF718096),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 2),
            Flexible(
              flex: 1,
              child: Row(
                children: [
                  Icon(Icons.language, size: 9, color: Colors.grey[600]),
                  const SizedBox(width: 2),
                  Expanded(
                    child: Text(
                      course.language,
                      style: const TextStyle(
                        fontSize: 9,
                        color: Color(0xFF718096),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: () {
                  _navigateToCourseDetail(course);
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'Học ngay',
                    style: TextStyle(
                      fontSize: 9,
                      color: Color(0xFF667EEA),
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryDropdown() {
    // Tính tổng số bài học của tất cả categories
    final int totalLessons = _themes.fold<int>(
      0,
      (sum, theme) => sum + (theme['count'] as int),
    );

    // Tạo danh sách categories từ _themes với count
    final List<Map<String, dynamic>> categoryItems = [
      {'name': 'Tất cả', 'count': totalLessons},
    ];

    // Thêm các categories từ _themes
    for (var theme in _themes) {
      categoryItems.add({
        'name': theme['theme'] as String,
        'count': theme['count'] as int,
      });
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedCategory,
          isExpanded: true,
          hint: const Text('Chọn danh mục'),
          items: categoryItems.map((item) {
            final categoryName = item['name'] as String;
            final count = item['count'] as int;

            return DropdownMenuItem<String>(
              value: categoryName,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(categoryName),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF667EEA).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '$count bài',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF667EEA),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) {
              setState(() {
                _selectedCategory = value;
              });
            }
          },
        ),
      ),
    );
  }

  Widget _buildSearchSortFilterBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      color: const Color(0xFFF8FAFC),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Tìm kiếm',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF374151),
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Tìm kiếm khoá học...',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey[300]!),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey[300]!),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF667EEA)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Filter theo trạng thái và danh mục
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Lọc theo trạng thái',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF374151),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _activeFilter,
                          isExpanded: true,
                          hint: const Text('Chọn trạng thái'),
                          items: const [
                            DropdownMenuItem(
                              value: 'Tất cả',
                              child: Text('Tất cả'),
                            ),
                            DropdownMenuItem(
                              value: 'Đang học',
                              child: Text('Đang học'),
                            ),
                            DropdownMenuItem(
                              value: 'Đã hoàn thành',
                              child: Text('Đã hoàn thành'),
                            ),
                          ],
                          onChanged: (v) {
                            if (v == null) return;
                            setState(() {
                              _activeFilter = v;
                            });
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Chọn danh mục',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF374151),
                      ),
                    ),
                    const SizedBox(height: 6),
                    _buildCategoryDropdown(),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAllCoursesSection(List<CourseResponse> courses) {
    return Column(
      children: [
        Row(
          children: [
            const Text(
              'Tất cả các khóa học',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF111827),
              ),
            ),
            const Spacer(),
            TextButton(
              onPressed: () => context.push('/courses?section=all'),
              child: const Text('Xem tất cả'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.9,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: courses.length > 6
              ? 6
              : courses.length, // Hiển thị tối đa 6 khóa học
          itemBuilder: (context, index) => _buildGridCourseCard(courses[index]),
        ),
        if (courses.length > 6)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: TextButton(
              onPressed: () => context.push('/courses?section=all'),
              child: Text('Xem thêm ${courses.length - 6} khóa học khác'),
            ),
          ),
      ],
    );
  }
}
