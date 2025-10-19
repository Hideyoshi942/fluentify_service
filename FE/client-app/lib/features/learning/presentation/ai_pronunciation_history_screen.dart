import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../data/ai_pronunciation_service.dart';
import '../../../shared/dto/response/ai/speaking_history_response.dart';
import '../../../core/utils/url_utils.dart';

class AIPronunciationHistoryScreen extends StatefulWidget {
  final String speakingId;
  final String? title;

  const AIPronunciationHistoryScreen({
    super.key,
    required this.speakingId,
    this.title,
  });

  @override
  State<AIPronunciationHistoryScreen> createState() =>
      _AIPronunciationHistoryScreenState();
}

class _AIPronunciationHistoryScreenState
    extends State<AIPronunciationHistoryScreen> {
  final AIPronunciationService _service = AIPronunciationService();
  final AudioPlayer _player = AudioPlayer();
  List<SpeakingHistoryResponse> _items = [];
  bool _loading = true;
  String? _playing;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final list = await _service.pronounceHistory(widget.speakingId);
      if (!mounted) return;
      setState(() {
        _items = list;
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
        title: Text(widget.title ?? 'Lịch sử phát âm'),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF111827),
        elevation: 0.5,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _items.isEmpty
          ? const Center(
              child: Text(
                'Chưa có lịch sử.',
                style: TextStyle(fontSize: 14, color: Color(0xFF374151)),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, i) => _buildCard(_items[i]),
            ),
    );
  }

  Widget _buildCard(SpeakingHistoryResponse item) {
    return InkWell(
      onTap: () async {
        try {
          final d = await _service.pronounceHistoryGetById(item.id);
          if (!mounted) return;
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
            ),
            builder: (_) => _buildDetail(d),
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
                const Icon(Icons.history, color: Color(0xFF45B7D1)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    item.userText ?? 'Lượt phát âm',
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
            if (item.createdAt != null) ...[
              Row(
                children: [
                  Icon(Icons.access_time, size: 14, color: Colors.grey[600]),
                  const SizedBox(width: 6),
                  Text(
                    '${item.createdAt!.day}/${item.createdAt!.month}/${item.createdAt!.year}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
            ],
            if (item.assistantText != null && item.assistantText!.isNotEmpty)
              Text(
                item.assistantText!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13, color: Color(0xFF374151)),
              ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                if (item.audioUserUrl != null && item.audioUserUrl!.isNotEmpty)
                  _buildAudioBtn(
                    'Nghe người dùng',
                    Icons.person,
                    const Color(0xFF6B7280),
                    item.audioUserUrl!,
                  ),
                if (item.audioAiUrl != null && item.audioAiUrl!.isNotEmpty)
                  _buildAudioBtn(
                    'Nghe AI',
                    Icons.volume_up,
                    const Color(0xFF45B7D1),
                    item.audioAiUrl!,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetail(SpeakingHistoryResponse d) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Icon(Icons.record_voice_over, color: Color(0xFF45B7D1)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Lượt: ${d.id}',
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
            if (d.createdAt != null) ...[
              Row(
                children: [
                  Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 6),
                  Text(
                    '${d.createdAt!.day}/${d.createdAt!.month}/${d.createdAt!.year}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
            if (d.userText != null && d.userText!.isNotEmpty) ...[
              const Text(
                'Bạn nói:',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Text(d.userText!),
              const SizedBox(height: 12),
            ],
            if (d.assistantText != null && d.assistantText!.isNotEmpty) ...[
              const Text(
                'AI phản hồi:',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Text(d.assistantText!),
              const SizedBox(height: 12),
            ],
            if (d.audioUserUrl != null && d.audioUserUrl!.isNotEmpty) ...[
              _buildAudioBtn(
                'Phát audio người dùng',
                Icons.person,
                const Color(0xFF6B7280),
                d.audioUserUrl!,
              ),
              const SizedBox(height: 8),
            ],
            if (d.audioAiUrl != null && d.audioAiUrl!.isNotEmpty) ...[
              _buildAudioBtn(
                'Phát audio AI',
                Icons.volume_up,
                const Color(0xFF45B7D1),
                d.audioAiUrl!,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAudioBtn(String label, IconData icon, Color color, String url) {
    final lanUrl = UrlUtils.convertToLanUrl(url);
    final isThis = _isPlaying && _playing == lanUrl;
    return SizedBox(
      height: 36,
      child: OutlinedButton.icon(
        onPressed: () => _togglePlay(lanUrl),
        icon: Icon(
          isThis ? Icons.pause_circle_filled : icon,
          size: 18,
          color: color,
        ),
        label: Text(
          isThis ? 'Đang phát...' : label,
          style: TextStyle(fontSize: 12, color: color),
        ),
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: color.withOpacity(0.4)),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    );
  }

  Future<void> _togglePlay(String url) async {
    try {
      if (_isPlaying && _playing == url) {
        await _player.pause();
        setState(() => _isPlaying = false);
        return;
      }
      if (_isPlaying && _playing != url) {
        await _player.stop();
      }
      setState(() {
        _playing = url;
        _isPlaying = true;
      });
      await _player.play(UrlSource(url));
      _player.onPlayerComplete.listen((_) {
        if (!mounted) return;
        setState(() => _isPlaying = false);
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isPlaying = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Không thể phát audio: $e')));
    }
  }
}
