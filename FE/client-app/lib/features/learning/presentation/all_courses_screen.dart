import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../shared/widgets/bottom_navigation.dart';
import '../data/course_repository.dart';
import '../../../shared/dto/response/course/course_response.dart';
import '../../../core/utils/url_utils.dart';

class AllCoursesScreen extends StatefulWidget {
  final String initialSection;

  const AllCoursesScreen({super.key, this.initialSection = 'all'});

  @override
  State<AllCoursesScreen> createState() => _AllCoursesScreenState();
}

class _AllCoursesScreenState extends State<AllCoursesScreen> {
  final TextEditingController _searchController = TextEditingController();
  final CourseRepository _repo = CourseRepository();

  String _searchQuery = '';
  String _selectedCategory = 'Tất cả';
  String _sortBy = 'createdAt';
  String _sortDirection = 'desc';
  bool _loading = true;
  bool _loadingMore = false;

  List<CourseResponse> _courses = [];
  List<Map<String, dynamic>> _themes = [];
  int _currentPage = 0;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim();
      });
    });
    _loadData();
  }

  Future<void> _loadData({bool loadMore = false}) async {
    try {
      if (!loadMore) {
        setState(() {
          _loading = true;
          _currentPage = 0;
          _courses.clear();
        });
      } else {
        setState(() {
          _loadingMore = true;
        });
      }

      final themes = await _repo.getAllCategoriesAndCoursesOfCategory();

      // Tạo keyword để filter theo category nếu cần
      String searchKeyword = _searchQuery;
      if (_selectedCategory != 'Tất cả') {
        searchKeyword = _searchQuery.isEmpty
            ? _selectedCategory
            : '$_searchQuery $_selectedCategory';
      }

      final courses = await _repo.getAllCoursesPublishedWithDto(
        keyword: searchKeyword,
        page: _currentPage,
        size: 20,
        sort: _sortBy,
        direction: _sortDirection,
      );

      setState(() {
        _themes = themes;
        if (loadMore) {
          _courses.addAll(courses);
        } else {
          _courses = courses;
        }
        _currentPage++;
        _hasMore =
            courses.length ==
            20; // Nếu trả về đủ 20 items thì còn có thể load more
        _loading = false;
        _loadingMore = false;
      });
    } catch (e) {
      setState(() {
        _loading = false;
        _loadingMore = false;
      });
    }
  }

  Future<void> _refresh() async {
    await _loadData();
  }

  Future<void> _loadMore() async {
    if (_hasMore && !_loadingMore) {
      await _loadData(loadMore: true);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<CourseResponse> _applyFilters(List<CourseResponse> courses) {
    // Không cần filter local nữa vì đã filter ở API level
    return courses;
  }

  void _onCategoryChanged(String category) {
    setState(() {
      _selectedCategory = category;
    });
    // Reload data với filter mới
    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    final filteredCourses = _applyFilters(_courses);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildSearchAndFilterBar(),
            if (_loading)
              const LinearProgressIndicator(minHeight: 2)
            else
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _refresh,
                  child: filteredCourses.isEmpty
                      ? _buildEmptyState()
                      : _buildCoursesList(filteredCourses),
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
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => context.pop(),
              ),
              const Expanded(
                child: Text(
                  'Tất cả khóa học',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(width: 48), // Balance the back button
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${_courses.length} khóa học có sẵn',
            style: const TextStyle(fontSize: 14, color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilterBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      color: const Color(0xFFF8FAFC),
      child: Column(
        children: [
          // Search
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Tìm kiếm khóa học...',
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
            onSubmitted: (_) => _loadData(),
          ),
          const SizedBox(height: 12),
          // Filters Row
          Row(
            children: [
              Expanded(child: _buildCategoryDropdown()),
              const SizedBox(width: 12),
              Expanded(child: _buildSortDropdown()),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryDropdown() {
    // Tính tổng số khóa học
    final int totalCourses = _courses.length;

    // Tạo danh sách categories với count
    final List<Map<String, dynamic>> categoryItems = [
      {'name': 'Tất cả', 'count': totalCourses},
    ];

    // Thêm các categories từ _themes với count từ API
    for (var theme in _themes) {
      final themeName = theme['theme'] as String;
      final themeCount = theme['count'] as int; // Sử dụng count từ API
      categoryItems.add({'name': themeName, 'count': themeCount});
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
          hint: const Text('Danh mục'),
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
                      '$count',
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
              _onCategoryChanged(value);
            }
          },
        ),
      ),
    );
  }

  Widget _buildSortDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: '${_sortBy}_$_sortDirection',
          isExpanded: true,
          hint: const Text('Sắp xếp'),
          items: const [
            DropdownMenuItem(value: 'createdAt_desc', child: Text('Mới nhất')),
            DropdownMenuItem(value: 'createdAt_asc', child: Text('Cũ nhất')),
            DropdownMenuItem(value: 'title_asc', child: Text('A-Z')),
            DropdownMenuItem(value: 'title_desc', child: Text('Z-A')),
          ],
          onChanged: (value) {
            if (value != null) {
              final parts = value.split('_');
              setState(() {
                _sortBy = parts[0];
                _sortDirection = parts[1];
              });
              _loadData();
            }
          },
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'Không tìm thấy khóa học nào',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Thử thay đổi từ khóa tìm kiếm hoặc bộ lọc',
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildCoursesList(List<CourseResponse> courses) {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: courses.length + (_hasMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == courses.length) {
          return _buildLoadMoreButton();
        }
        return _buildCourseCard(courses[index]);
      },
    );
  }

  Widget _buildLoadMoreButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Center(
        child: _loadingMore
            ? const CircularProgressIndicator()
            : ElevatedButton(
                onPressed: _loadMore,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF667EEA),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Tải thêm'),
              ),
      ),
    );
  }

  Widget _buildCourseCard(CourseResponse course) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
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
      child: InkWell(
        onTap: () {
          context.push('/course/${course.id}');
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Course Image
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: Colors.grey[200],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: (course.imageUrl?.isNotEmpty == true)
                      ? Image.network(
                          UrlUtils.convertToLanUrl(course.imageUrl!),
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: const Color(0xFF667EEA).withOpacity(0.1),
                              child: const Icon(
                                Icons.menu_book,
                                color: Color(0xFF667EEA),
                                size: 32,
                              ),
                            );
                          },
                        )
                      : Container(
                          color: const Color(0xFF667EEA).withOpacity(0.1),
                          child: const Icon(
                            Icons.menu_book,
                            color: Color(0xFF667EEA),
                            size: 32,
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 16),
              // Course Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      course.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2D3748),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      course.description,
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF667EEA).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            course.level,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF667EEA),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            course.language,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              // Arrow Icon
              const Icon(
                Icons.arrow_forward_ios,
                color: Color(0xFF667EEA),
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
