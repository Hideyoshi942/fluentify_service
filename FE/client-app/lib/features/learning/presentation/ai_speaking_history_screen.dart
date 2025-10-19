import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../data/ai_speaking_service.dart';
import '../../../shared/dto/response/ai/speaking_history_response.dart';
import '../../../core/utils/url_utils.dart';

class AISpeakingHistoryScreen extends StatefulWidget {
  final String speakingId;
  final String? title;

  const AISpeakingHistoryScreen({
    super.key,
    required this.speakingId,
    this.title,
  });

  @override
  State<AISpeakingHistoryScreen> createState() =>
      _AISpeakingHistoryScreenState();
}

class _AISpeakingHistoryScreenState extends State<AISpeakingHistoryScreen> {
  final AISpeakingService _service = AISpeakingService();
  List<SpeakingHistoryResponse> _items = [];
  bool _loading = true;
  final AudioPlayer _audioPlayer = AudioPlayer();
  String? _playingUrl;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final list = await _service.speakingHistory(widget.speakingId);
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
        title: Text(widget.title ?? 'Lịch sử nói'),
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
              itemBuilder: (context, index) => _buildCard(_items[index]),
            ),
    );
  }

  Widget _buildCard(SpeakingHistoryResponse item) {
    return InkWell(
      onTap: () async {
        try {
          final detail = await _service.speakingHistoryGetById(item.id);
          if (!mounted) return;
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
            ),
            builder: (_) => _buildDetail(detail),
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
                const Icon(Icons.history, color: Color(0xFF4ECDC4)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    item.userText ?? 'Lượt luyện nói',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF111827),
                    ),
                  ),
                ),
                if (item.typeSpeaking != null) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDCFCE7),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      item.typeSpeaking!,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF065F46),
                      ),
                    ),
                  ),
                ],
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
                  _buildAudioButton(
                    label: 'Nghe người dùng',
                    icon: Icons.person,
                    color: const Color(0xFF6B7280),
                    url: item.audioUserUrl!,
                  ),
                if (item.audioAiUrl != null && item.audioAiUrl!.isNotEmpty)
                  _buildAudioButton(
                    label: 'Nghe AI',
                    icon: Icons.volume_up,
                    color: const Color(0xFF4ECDC4),
                    url: item.audioAiUrl!,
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
                const Icon(Icons.mic, color: Color(0xFF4ECDC4)),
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
              _buildAudioButton(
                label: 'Phát audio người dùng',
                icon: Icons.person,
                color: const Color(0xFF6B7280),
                url: d.audioUserUrl!,
              ),
              const SizedBox(height: 8),
            ],
            if (d.audioAiUrl != null && d.audioAiUrl!.isNotEmpty) ...[
              _buildAudioButton(
                label: 'Phát audio AI',
                icon: Icons.volume_up,
                color: const Color(0xFF4ECDC4),
                url: d.audioAiUrl!,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAudioButton({
    required String label,
    required IconData icon,
    required Color color,
    required String url,
  }) {
    final String lanUrl = UrlUtils.convertToLanUrl(url);
    final bool isThisPlaying = _isPlaying && _playingUrl == lanUrl;
    return SizedBox(
      height: 36,
      child: OutlinedButton.icon(
        onPressed: () => _togglePlay(lanUrl),
        icon: Icon(
          isThisPlaying ? Icons.pause_circle_filled : icon,
          size: 18,
          color: color,
        ),
        label: Text(
          isThisPlaying ? 'Đang phát...' : label,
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
      if (_isPlaying && _playingUrl == url) {
        await _audioPlayer.pause();
        setState(() {
          _isPlaying = false;
        });
        return;
      }

      if (_isPlaying && _playingUrl != url) {
        await _audioPlayer.stop();
      }

      setState(() {
        _playingUrl = url;
        _isPlaying = true;
      });

      await _audioPlayer.play(UrlSource(url));
      _audioPlayer.onPlayerComplete.listen((_) {
        if (!mounted) return;
        setState(() {
          _isPlaying = false;
        });
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isPlaying = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Không thể phát audio: $e')));
    }
  }
}
