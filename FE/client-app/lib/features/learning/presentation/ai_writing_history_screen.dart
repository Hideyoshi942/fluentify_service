import 'package:flutter/material.dart';
import '../data/ai_writing_service.dart';
import '../../../shared/dto/response/ai/writing_turn_response.dart';

class AIWritingHistoryScreen extends StatefulWidget {
  final String conversationId;
  final String? title;

  const AIWritingHistoryScreen({
    super.key,
    required this.conversationId,
    this.title,
  });

  @override
  State<AIWritingHistoryScreen> createState() => _AIWritingHistoryScreenState();
}

class _AIWritingHistoryScreenState extends State<AIWritingHistoryScreen> {
  final AIWritingService _service = AIWritingService();
  List<WritingTurnResponse> _turns = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await _service.getWritingHistory(widget.conversationId);
      if (!mounted) return;
      setState(() {
        _turns = data;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Lỗi tải lịch sử: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(widget.title ?? 'Lịch sử viết'),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF111827),
        elevation: 0.5,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _turns.isEmpty
          ? const Center(
              child: Text(
                'Chưa có lịch sử.',
                style: TextStyle(fontSize: 14, color: Color(0xFF374151)),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _turns.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final t = _turns[index];
                return _buildTurnCard(t);
              },
            ),
    );
  }

  Widget _buildTurnCard(WritingTurnResponse t) {
    return InkWell(
      onTap: () async {
        try {
          final detailed = await _service.getWritingHistoryById(t.id);
          if (!mounted) return;
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
            ),
            builder: (context) {
              return Padding(
                padding: const EdgeInsets.all(16),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.history, color: Color(0xFFFF6B6B)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Lượt: ${detailed.id}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (detailed.createdAt != null) ...[
                        Row(
                          children: [
                            Icon(
                              Icons.access_time,
                              size: 16,
                              color: Colors.grey[600],
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '${detailed.createdAt!.day}/${detailed.createdAt!.month}/${detailed.createdAt!.year}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                      ],
                      if (detailed.imageUrl != null &&
                          detailed.imageUrl!.isNotEmpty) ...[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            detailed.imageUrl!,
                            height: 160,
                            width: double.infinity,
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      if (detailed.question != null &&
                          detailed.question!.isNotEmpty) ...[
                        const Text(
                          'Đề bài:',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF111827),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(detailed.question!),
                        const SizedBox(height: 12),
                      ],
                      if (detailed.userMessage != null &&
                          detailed.userMessage!.isNotEmpty) ...[
                        const Text(
                          'Bài viết của bạn:',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF111827),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(detailed.userMessage!),
                        const SizedBox(height: 12),
                      ],
                      if (detailed.aiMessage != null &&
                          detailed.aiMessage!.isNotEmpty) ...[
                        const Text(
                          'Phản hồi từ AI:',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF111827),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(detailed.aiMessage!),
                        const SizedBox(height: 12),
                      ],
                      if (detailed.score != null || detailed.level != null) ...[
                        Row(
                          children: [
                            if (detailed.score != null) ...[
                              const Icon(
                                Icons.grade,
                                size: 16,
                                color: Color(0xFF16A34A),
                              ),
                              const SizedBox(width: 6),
                              Text('Điểm: ${detailed.score}'),
                            ],
                            if (detailed.level != null) ...[
                              const SizedBox(width: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(
                                    0xFF16A34A,
                                  ).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  'Trình độ: ${detailed.level}',
                                  style: const TextStyle(
                                    color: Color(0xFF16A34A),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                      if (detailed.feedback != null &&
                          detailed.feedback!.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        const Text(
                          'Nhận xét:',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF111827),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(detailed.feedback!),
                      ],
                      if (detailed.corrections != null &&
                          detailed.corrections!.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        const Text(
                          'Điểm cần chỉnh:',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF111827),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(detailed.corrections!),
                      ],
                      if (detailed.rewritten != null &&
                          detailed.rewritten!.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        const Text(
                          'Bản viết lại:',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF111827),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(detailed.rewritten!),
                      ],
                    ],
                  ),
                ),
              );
            },
          );
        } catch (e) {
          if (!mounted) return;
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Lỗi tải chi tiết: $e')));
        }
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE5E7EB)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.history, color: Color(0xFFFF6B6B)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    t.question ?? 'Lượt viết',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF111827),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.chevron_right,
                  size: 18,
                  color: Color(0xFF9CA3AF),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (t.userMessage != null && t.userMessage!.isNotEmpty) ...[
              Text(
                t.userMessage!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13, color: Color(0xFF374151)),
              ),
              const SizedBox(height: 6),
            ],
            Row(
              children: [
                if (t.score != null) ...[
                  const Icon(Icons.grade, size: 14, color: Color(0xFF16A34A)),
                  const SizedBox(width: 6),
                  Text(
                    'Điểm: ${t.score}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF16A34A),
                    ),
                  ),
                ],
                if (t.level != null) ...[
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF16A34A).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Trình độ: ${t.level}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF16A34A),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
