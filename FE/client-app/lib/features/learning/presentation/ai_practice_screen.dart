import 'dart:math';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:io';
import 'package:go_router/go_router.dart';
import '../../../shared/widgets/bottom_navigation.dart';
import '../data/ai_practice_repository.dart';
import '../../../shared/widgets/notification_bell.dart';
import '../../profile/domain/profile_service.dart';

class AIPracticeScreen extends StatefulWidget {
  final String? suggestionType; // 'pronunciation', 'speaking', 'writing'

  const AIPracticeScreen({super.key, this.suggestionType});

  @override
  State<AIPracticeScreen> createState() => _AIPracticeScreenState();
}

class _AIPracticeScreenState extends State<AIPracticeScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  final AiPracticeRepository _repo = AiPracticeRepository();
  final ProfileService _profileService = ProfileService();
  bool _loading = true;

  final List<String> _tabs = ['Viết', 'Nói', 'Phát âm'];

  List<Map<String, dynamic>> _writingItems = [];

  List<Map<String, dynamic>> _speakingItems = [];

  List<Map<String, dynamic>> _pronunciationItems = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      setState(() => _loading = true);
      final writings = await _repo.getAllWritingTasks();
      final speakings = await _repo.speakingGetAllUser();
      final pronounces = await _repo.pronounceTaskGetAll();
      setState(() {
        _writingItems = writings;
        _speakingItems = speakings;
        _pronunciationItems = pronounces;
        _loading = false;
      });

      // Auto-select random item if suggestionType is provided
      _autoSelectRandomItem();
    } catch (e) {
      setState(() => _loading = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Tải AI practice thất bại: $e')));
      }
    }
  }

  void _autoSelectRandomItem() {
    if (widget.suggestionType == null) return;

    // Wait for next frame to ensure UI is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _selectRandomItemByType(widget.suggestionType!);
    });
  }

  void _selectRandomItemByType(String type) {
    List<Map<String, dynamic>> items = [];
    int tabIndex = 0;

    switch (type) {
      case 'pronunciation':
        items = _pronunciationItems;
        tabIndex = 2;
        break;
      case 'speaking':
        items = _speakingItems;
        tabIndex = 1;
        break;
      case 'writing':
        items = _writingItems;
        tabIndex = 0;
        break;
      default:
        return;
    }

    // Switch to the correct tab
    if (_tabController.index != tabIndex) {
      _tabController.animateTo(tabIndex);
    }

    // If there are items, select a random one
    if (items.isNotEmpty) {
      final random = Random();
      final randomItem = items[random.nextInt(items.length)];
      _navigateToDetail(randomItem, type);
    } else {
      // Show message if no items available
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Không có bài ${_getTypeDisplayName(type)} nào'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  String _getTypeDisplayName(String type) {
    switch (type) {
      case 'pronunciation':
        return 'Phát âm';
      case 'speaking':
        return 'Nói';
      case 'writing':
        return 'Writing';
      default:
        return 'AI Practice';
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(),

            // Tabs
            _buildTabs(),

            // Content
            if (_loading)
              const LinearProgressIndicator(minHeight: 2)
            else
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildWritingTab(),
                    _buildSpeakingListTab(),
                    _buildPronunciationListTab(),
                  ],
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: const AppBottomNavigation(
        currentRoute: '/ai-practice',
      ),
    );
  }

  Widget _buildHeader() {
    // Header theming per tab
    final int currentTab = _tabController.index;
    String headerTitle;
    String headerSubtitle;
    List<Color> headerGradient;

    if (currentTab == 0) {
      headerTitle = 'Luyện Writing với AI';
      headerSubtitle = 'Rèn luyện kỹ năng viết với đề bài mô tả & biểu đồ';
      headerGradient = const [Color(0xFFFF6B6B), Color(0xFFFF8E8E)];
    } else if (currentTab == 1) {
      headerTitle = 'Luyện Nói với AI';
      headerSubtitle = 'Thực hành hội thoại, phản xạ và ngữ điệu';
      headerGradient = const [Color(0xFF34D399), Color(0xFF10B981)];
    } else {
      headerTitle = 'Luyện Phát âm với AI';
      headerSubtitle = 'Cải thiện phát âm và ngữ âm theo từng từ/câu';
      headerGradient = const [Color(0xFF60A5FA), Color(0xFF3B82F6)];
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: headerGradient,
        ),
      ),
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_tabController.index == 0) ...[
                  TextButton.icon(
                    onPressed: _openCreateWritingDialog,
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                    ),
                    icon: const Icon(Icons.add, color: Colors.white, size: 18),
                    label: const Text('Tạo bài Writing'),
                  ),
                  const SizedBox(width: 4),
                ],
                IconButton(
                  icon: const Icon(
                    Icons.refresh,
                    color: Colors.white,
                    size: 22,
                  ),
                  onPressed: _loadData,
                  tooltip: 'Tải lại',
                ),
                const SizedBox(width: 4),
                const NotificationBell(color: Colors.white, size: 24),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            headerTitle,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            headerSubtitle,
            style: const TextStyle(fontSize: 16, color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Future<void> _openCreateWritingDialog() async {
    final titleController = TextEditingController();
    // final themeController = TextEditingController(); // replaced by dropdown
    String? selectedTheme;
    final descController = TextEditingController();
    String? pickedImagePath;
    List<int>? pickedImageBytes; // for Web
    String? pickedImageName;

    await showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              surfaceTintColor: Colors.white,
              insetPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 24,
              ),
              contentPadding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              title: const Text(
                'Tạo bài Writing',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF111827),
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),
                    TextField(
                      controller: titleController,
                      decoration: InputDecoration(
                        hintText: 'Tiêu đề',
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                            color: Color(0xFFE5E7EB),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                            color: Color(0xFF3B82F6),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      value: selectedTheme,
                      decoration: InputDecoration(
                        hintText: 'Chủ đề (theme)',
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                            color: Color(0xFFE5E7EB),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                            color: Color(0xFF3B82F6),
                          ),
                        ),
                      ),
                      items: const [
                        DropdownMenuItem(value: '', child: Text('Chọn chủ đề')),
                        DropdownMenuItem(
                          value: 'Bar Chart',
                          child: Text('Biểu đồ thanh'),
                        ),
                        DropdownMenuItem(
                          value: 'Line Graph',
                          child: Text('Biểu đồ đường'),
                        ),
                        DropdownMenuItem(value: 'Maps', child: Text('Bản đồ')),
                        DropdownMenuItem(
                          value: 'Multiple Graph',
                          child: Text('Biểu đồ đa dạng'),
                        ),
                        DropdownMenuItem(
                          value: 'Pie Chart',
                          child: Text('Biểu đồ tròn'),
                        ),
                        DropdownMenuItem(
                          value: 'Process Diagram',
                          child: Text('Biểu đồ quy trình'),
                        ),
                        DropdownMenuItem(value: 'Table', child: Text('Bảng')),
                        DropdownMenuItem(value: 'Other', child: Text('Khác')),
                      ],
                      onChanged: (val) {
                        setDialogState(() {
                          selectedTheme = (val == null || val.isEmpty)
                              ? null
                              : val;
                        });
                      },
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: descController,
                      maxLines: 4,
                      decoration: InputDecoration(
                        hintText: 'Đề bài (description)',
                        alignLabelWithHint: true,
                        isDense: true,
                        contentPadding: const EdgeInsets.all(12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                            color: Color(0xFFE5E7EB),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                            color: Color(0xFF3B82F6),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (pickedImagePath != null && pickedImagePath!.isNotEmpty)
                      Container(
                        width: double.infinity,
                        height: 160,
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFE5E7EB)),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: kIsWeb
                            ? Image.network(
                                pickedImagePath!,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const Center(
                                  child: Text('Không thể xem trước ảnh'),
                                ),
                              )
                            : Image.file(
                                File(pickedImagePath!),
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const Center(
                                  child: Text('Không thể xem trước ảnh'),
                                ),
                              ),
                      ),
                    Row(
                      children: [
                        ElevatedButton.icon(
                          onPressed: () async {
                            try {
                              final picker = ImagePicker();
                              final XFile? image = await picker.pickImage(
                                source: ImageSource.gallery,
                                maxWidth: 1600,
                                maxHeight: 1600,
                                imageQuality: 85,
                              );
                              if (image != null) {
                                try {
                                  final bytes = await image.readAsBytes();
                                  setDialogState(() {
                                    pickedImagePath = image.path;
                                    pickedImageBytes = bytes;
                                    pickedImageName = image.name;
                                  });
                                } catch (_) {
                                  setDialogState(() {
                                    pickedImagePath = image.path;
                                    pickedImageBytes = null;
                                    pickedImageName = image.name;
                                  });
                                }
                              }
                            } catch (e) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Lỗi chọn ảnh: $e')),
                              );
                            }
                          },
                          icon: const Icon(Icons.image, size: 18),
                          label: Text(
                            pickedImagePath == null
                                ? 'Chọn ảnh (tùy chọn)'
                                : 'Chọn ảnh khác',
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFF3F4F6),
                            foregroundColor: const Color(0xFF111827),
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (pickedImagePath != null &&
                            pickedImagePath!.isNotEmpty)
                          TextButton.icon(
                            onPressed: () {
                              setDialogState(() {
                                pickedImagePath = null;
                                pickedImageBytes = null;
                                pickedImageName = null;
                              });
                            },
                            icon: const Icon(Icons.close),
                            label: const Text('Bỏ ảnh'),
                            style: TextButton.styleFrom(
                              foregroundColor: const Color(0xFF6B7280),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              actionsPadding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('Hủy'),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF6B7280),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (titleController.text.trim().isEmpty ||
                        (selectedTheme == null || selectedTheme!.isEmpty) ||
                        descController.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Vui lòng nhập đủ Title/Theme/Description',
                          ),
                        ),
                      );
                      return;
                    }
                    Navigator.of(ctx).pop('submit');
                    await _createWriting(
                      titleController.text.trim(),
                      selectedTheme!,
                      descController.text.trim(),
                      pickedImagePath,
                      pickedImageBytes,
                      pickedImageName,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF111827),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text('Tạo'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _createWriting(
    String title,
    String theme,
    String description,
    String? imagePath,
    List<int>? imageBytes,
    String? imageFileName,
  ) async {
    try {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Đang tạo bài...')));

      // Get target language from user profile
      String targetLanguage = 'ENGLISH'; // Default fallback
      try {
        final profile = await _profileService.getMyProfile();
        targetLanguage = profile.targetLanguage.isNotEmpty
            ? profile.targetLanguage
            : 'ENGLISH';
      } catch (e) {
        // If profile fetch fails, use default
        print('Failed to get profile for targetLanguage: $e');
      }

      await _repo.createWritingTask(
        title: title,
        theme: theme,
        description: description,
        targetLanguage: targetLanguage,
        imagePath: imagePath,
        imageBytes: imageBytes,
        imageFileName: imageFileName,
      );
      await _loadData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tạo bài Writing thành công')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Tạo bài thất bại: $e')));
      }
    }
  }

  Widget _buildTabs() {
    return Container(
      color: Colors.white,
      child: TabBar(
        controller: _tabController,
        labelColor: const Color(0xFFFF6B6B),
        unselectedLabelColor: const Color(0xFF9CA3AF),
        indicatorColor: const Color(0xFFFF6B6B),
        indicatorWeight: 3,
        tabs: _tabs.map((tab) => Tab(text: tab)).toList(),
      ),
    );
  }

  Widget _buildWritingTab() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            children: const [
              Text(
                'Danh sách Writing',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF111827),
                ),
              ),
              Spacer(),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: _writingItems.isEmpty
                ? Center(
                    child: Text(
                      'Không có bài Writing',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  )
                : ListView.separated(
                    itemCount: _writingItems.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = _writingItems[index];
                      return GestureDetector(
                        onTap: () => _navigateToDetail(item, 'writing'),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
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
                                  const Icon(
                                    Icons.description,
                                    color: Color(0xFFFF6B6B),
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      ((item['title'] ?? item['theme']) ?? '')
                                          .toString(),
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF1F2937),
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Icon(
                                    Icons.access_time,
                                    size: 14,
                                    color: Colors.grey[600],
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    _safeFormatDate(item['createdAt']),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF6B7280),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  if (item['theme'] != null) ...[
                                    Icon(
                                      Icons.flag,
                                      size: 14,
                                      color: Colors.grey[600],
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      (item['theme'] ?? '').toString(),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF6B7280),
                                      ),
                                    ),
                                  ],
                                  const Spacer(),
                                  if (item['score'] != null)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(
                                          0xFF10B981,
                                        ).withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        'Score: ${item['score']}',
                                        style: const TextStyle(
                                          color: Color(0xFF059669),
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              if ((item['description'] ?? '')
                                  .toString()
                                  .isNotEmpty)
                                Text(
                                  'Đề bài: ${(item['description'] ?? '').toString()}',
                                  textAlign: TextAlign.justify,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF6B7280),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime dt) {
    final now = DateTime.now();
    final difference = now.difference(dt);
    if (difference.inDays >= 1) {
      return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
    }
    if (difference.inHours >= 1) {
      return '${difference.inHours} giờ trước';
    }
    if (difference.inMinutes >= 1) {
      return '${difference.inMinutes} phút trước';
    }
    return 'Vừa xong';
  }

  String _safeFormatDate(dynamic raw) {
    if (raw is DateTime) return _formatDate(raw);
    if (raw is String) {
      final parsed = DateTime.tryParse(raw);
      if (parsed != null) return _formatDate(parsed);
    }
    return '';
  }

  Widget _buildPronunciationListTab() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Danh sách Phát âm',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: _pronunciationItems.isEmpty
                ? Center(
                    child: Text(
                      'Không có bài Phát âm',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  )
                : ListView.separated(
                    itemCount: _pronunciationItems.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = _pronunciationItems[index];
                      return GestureDetector(
                        onTap: () => _navigateToDetail(item, 'pronunciation'),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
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
                                  const Icon(
                                    Icons.record_voice_over,
                                    color: Color(0xFFFF6B6B),
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      (item['text'] ?? '').toString(),
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF1F2937),
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  if ((item['language'] ?? '')
                                      .toString()
                                      .isNotEmpty)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFEEF2FF),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        (item['language'] ?? '').toString(),
                                        style: const TextStyle(
                                          color: Color(0xFF4F46E5),
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              if ((item['transcription'] ?? '')
                                  .toString()
                                  .isNotEmpty)
                                Text(
                                  (item['transcription'] ?? '').toString(),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF6B7280),
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              if ((item['mean'] ?? '')
                                  .toString()
                                  .isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Text(
                                  (item['mean'] ?? '').toString(),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF6B7280),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpeakingListTab() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Danh sách Nói',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: _speakingItems.isEmpty
                ? Center(
                    child: Text(
                      'Không có bài Nói',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  )
                : ListView.separated(
                    itemCount: _speakingItems.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = _speakingItems[index];
                      return GestureDetector(
                        onTap: () => _navigateToDetail(item, 'speaking'),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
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
                                  const Icon(
                                    Icons.mic,
                                    color: Color(0xFFFF6B6B),
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      (item['theme'] ?? '').toString(),
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF1F2937),
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFEF3C7),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      (item['status'] ?? '').toString(),
                                      style: const TextStyle(
                                        color: Color(0xFF92400E),
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Icon(
                                    Icons.topic,
                                    size: 14,
                                    color: Colors.grey[600],
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      (item['context'] ?? '').toString(),
                                      textAlign: TextAlign.justify,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: Color(0xFF6B7280),
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  if ((item['targetLanguage'] ?? '')
                                      .toString()
                                      .isNotEmpty)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFDCFCE7),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        (item['targetLanguage'] ?? '')
                                            .toString(),
                                        style: const TextStyle(
                                          color: Color(0xFF065F46),
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  const SizedBox(width: 8),
                                  if ((item['level'] ?? '')
                                      .toString()
                                      .isNotEmpty)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFEE2E2),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        (item['level'] ?? '').toString(),
                                        style: const TextStyle(
                                          color: Color(0xFF991B1B),
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _navigateToDetail(Map<String, dynamic> item, String type) {
    String route;
    switch (type) {
      case 'writing':
        route = '/ai-writing-detail';
        break;
      case 'speaking':
        route = '/ai-speaking-detail';
        break;
      case 'pronunciation':
        route = '/ai-pronunciation-detail';
        break;
      default:
        // Fallback to writing detail if type is unknown
        route = '/ai-writing-detail';
    }

    context.push(route, extra: {'item': item});
  }
}
