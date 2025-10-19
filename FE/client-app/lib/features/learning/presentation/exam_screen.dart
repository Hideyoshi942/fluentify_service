import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../shared/widgets/bottom_navigation.dart';
import '../data/placement_repository.dart';
import '../../../shared/dto/response/placement/placement_models.dart';
import '../../../shared/dto/response/placement/placement_enums.dart';
import '../../../config/http_client.dart';
import '../../../config/configuration.dart';
import '../../../shared/widgets/notification_bell.dart';

class ExamScreen extends StatefulWidget {
  const ExamScreen({super.key});

  @override
  State<ExamScreen> createState() => _ExamScreenState();
}

class _ExamScreenState extends State<ExamScreen> {
  final PlacementRepository _repo = PlacementRepository();
  bool _loading = true;
  List<PlacementResponse> _placements = [];
  LanguageTag? _targetLanguage;
  String _tabLabel1 = 'IELTS';
  String _tabLabel2 = 'TOEIC';

  @override
  void initState() {
    super.initState();
    _loadProfileAndPlacements();
  }

  Future<void> _loadProfileAndPlacements() async {
    try {
      setState(() => _loading = true);
      // Load profile to get targetLanguage
      try {
        final resp = await identityServiceClient.get(ApiConfig.getMyProfile);
        final data = resp.data;
        if (data is Map<String, dynamic>) {
          final result = (data['result'] as Map<String, dynamic>?) ?? data;
          final tl = (result['targetLanguage'] ?? '').toString().toUpperCase();
          if (tl == 'ENGLISH') {
            _targetLanguage = LanguageTag.english;
            _tabLabel1 = 'IELTS';
            _tabLabel2 = 'TOEIC';
          } else if (tl == 'JAPANESE' || tl == 'JAPAN') {
            _targetLanguage = LanguageTag.japanese;
            _tabLabel1 = 'JLPT';
            _tabLabel2 = 'NAT_TEST';
          }
        }
      } catch (_) {}

      final list = await _repo.getPlacementListForUser();
      if (!mounted) return;
      setState(() {
        _placements = list;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Không thể tải danh sách bài thi: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: DefaultTabController(
                length: 2,
                child: Column(
                  children: [
                    _buildTabs(),
                    Expanded(
                      child: _loading
                          ? const Center(child: CircularProgressIndicator())
                          : TabBarView(
                              children: [
                                _buildExamListByType(index: 0),
                                _buildExamListByType(index: 1),
                              ],
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const AppBottomNavigation(currentRoute: '/exam'),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF4ECDC4), Color(0xFF44A08D)],
        ),
      ),
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(
                    Icons.refresh,
                    color: Colors.white,
                    size: 22,
                  ),
                  onPressed: _loadProfileAndPlacements,
                  tooltip: 'Tải lại',
                ),
                const SizedBox(width: 6),
                const NotificationBell(color: Colors.white, size: 24),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Thi',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Các bài thi theo ngôn ngữ mục tiêu',
            style: TextStyle(fontSize: 16, color: Colors.white70),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildTabs() {
    return Container(
      color: Colors.white,
      child: TabBar(
        labelColor: const Color(0xFF4ECDC4),
        unselectedLabelColor: const Color(0xFF9CA3AF),
        indicatorColor: const Color(0xFF4ECDC4),
        indicatorWeight: 3,
        tabs: [
          Tab(text: _tabLabel1),
          Tab(text: _tabLabel2),
        ],
      ),
    );
  }

  Widget _buildExamListByType({required int index}) {
    // Determine language and placement type based on profile and tab index
    final language = _targetLanguage ?? LanguageTag.english;
    PlacementType type;
    if (language == LanguageTag.english) {
      type = index == 0 ? PlacementType.ielts : PlacementType.toeic;
    } else {
      type = index == 0 ? PlacementType.jlpt : PlacementType.natTest;
    }

    final items = _placements
        .where((p) => p.language == language && p.placementType == type)
        .toList();

    const color = Color(0xFF4ECDC4);

    return Padding(
      padding: const EdgeInsets.all(20),
      child: items.isEmpty
          ? Center(
              child: Text(
                'Chưa có bài thi',
                style: TextStyle(color: Colors.grey[600]),
              ),
            )
          : ListView.separated(
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final p = items[index];
                return _buildTestItem(
                  title: p.title,
                  description: p.description,
                  durationSeconds: p.duration,
                  level: p.levelTag,
                  color: color,
                  onTap: () => context.push('/exam/${p.id}', extra: p.title),
                );
              },
            ),
    );
  }

  Widget _buildTestItem({
    required String title,
    required String description,
    required int durationSeconds,
    required LevelTag level,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.1)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF2D3748),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.timer, size: 14, color: color),
                      const SizedBox(width: 4),
                      Text(
                        _formatDuration(durationSeconds),
                        style: TextStyle(
                          fontSize: 12,
                          color: color,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Icon(Icons.flag, size: 14, color: color),
                      const SizedBox(width: 4),
                      Text(
                        level.name.toUpperCase(),
                        style: TextStyle(
                          fontSize: 12,
                          color: color,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  if (description.isNotEmpty)
                    Text(
                      description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'Bắt đầu thi',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDuration(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}
