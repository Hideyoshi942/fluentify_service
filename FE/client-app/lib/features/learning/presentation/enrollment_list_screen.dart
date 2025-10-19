import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../../../config/configuration.dart';
import '../../../config/http_client.dart';

class EnrollmentListScreen extends StatefulWidget {
  final String status; // IN_PROGRESS or COMPLETED
  const EnrollmentListScreen({super.key, required this.status});

  @override
  State<EnrollmentListScreen> createState() => _EnrollmentListScreenState();
}

class _EnrollmentListScreenState extends State<EnrollmentListScreen> {
  final Dio _dio = HttpClient(AppConfig.courseApiGateway).dio;
  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _items = [];

  void _safePop() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Navigator.of(context).pop();
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final resp = await _dio.get(ApiConfig.myEnrollCourse);
      if (!mounted) return;
      if (resp.statusCode == 200) {
        final data = resp.data;
        final List<dynamic> list = (data is Map && data['result'] is List)
            ? data['result'] as List
            : (data as List<dynamic>);
        final normalized = list
            .map<Map<String, dynamic>>(
              (e) => Map<String, dynamic>.from(e as Map),
            )
            .toList();
        final String wanted = widget.status.toUpperCase();
        final filtered = normalized
            .where(
              (e) => ((e['status']?.toString() ?? '').toUpperCase()) == wanted,
            )
            .toList();
        filtered.sort((a, b) {
          if (wanted == 'COMPLETED') {
            final ba =
                DateTime.tryParse(b['completedAt']?.toString() ?? '') ??
                DateTime.fromMillisecondsSinceEpoch(0);
            final aa =
                DateTime.tryParse(a['completedAt']?.toString() ?? '') ??
                DateTime.fromMillisecondsSinceEpoch(0);
            return ba.compareTo(aa);
          } else {
            final bb =
                DateTime.tryParse(b['enrolledAt']?.toString() ?? '') ??
                DateTime.fromMillisecondsSinceEpoch(0);
            final ab =
                DateTime.tryParse(a['enrolledAt']?.toString() ?? '') ??
                DateTime.fromMillisecondsSinceEpoch(0);
            return bb.compareTo(ab);
          }
        });
        setState(() {
          _items = filtered;
          _loading = false;
        });
      } else {
        setState(() {
          _error = 'Failed with status ${resp.statusCode}';
          _loading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCompleted = widget.status.toUpperCase() == 'COMPLETED';
    final title = isCompleted ? 'Khóa học đã hoàn thành' : 'Khóa học đang học';
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _safePop,
        ),
        title: Text(title),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF111827),
        elevation: 0.5,
        actions: [
          IconButton(
            onPressed: _load,
            icon: const Icon(Icons.refresh),
            tooltip: 'Làm mới',
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? _buildError()
          : _items.isEmpty
          ? _buildEmpty()
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final item = _items[index];
                final courseTitle = (item['courseTitle'] ?? '').toString();
                final enrolledAt = item['enrolledAt']?.toString();
                final completedAt = item['completedAt']?.toString();
                final subtitle = isCompleted
                    ? (completedAt ?? 'Hoàn thành: -')
                    : (enrolledAt ?? 'Bắt đầu: -');
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFF3F4F6)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: ListTile(
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFF16A34A).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        isCompleted
                            ? Icons.verified_outlined
                            : Icons.play_lesson_outlined,
                        color: const Color(0xFF16A34A),
                      ),
                    ),
                    title: Text(
                      courseTitle.isEmpty ? '(Không có tiêu đề)' : courseTitle,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF111827),
                      ),
                    ),
                    subtitle: Text(
                      subtitle,
                      style: const TextStyle(color: Color(0xFF6B7280)),
                    ),
                    trailing: const Icon(
                      Icons.chevron_right,
                      color: Color(0xFF9CA3AF),
                    ),
                    onTap: () {},
                  ),
                );
              },
            ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.inbox_outlined, size: 64, color: Color(0xFF9CA3AF)),
          SizedBox(height: 12),
          Text('Chưa có dữ liệu', style: TextStyle(color: Color(0xFF6B7280))),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Color(0xFFEF4444)),
          const SizedBox(height: 12),
          Text(
            _error ?? 'Đã xảy ra lỗi',
            style: const TextStyle(color: Color(0xFF6B7280)),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: _load,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF16A34A),
              foregroundColor: Colors.white,
            ),
            child: const Text('Thử lại'),
          ),
        ],
      ),
    );
  }
}
