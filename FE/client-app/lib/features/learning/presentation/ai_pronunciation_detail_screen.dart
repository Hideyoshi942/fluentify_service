import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:go_router/go_router.dart';
import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;
import '../data/ai_pronunciation_service.dart';
import '../data/user_profile_service.dart';
import '../../../shared/dto/request/ai/pronounce_turn_request.dart';

class AIPronunciationDetailScreen extends StatefulWidget {
  final Map<String, dynamic> item;

  const AIPronunciationDetailScreen({super.key, required this.item});

  @override
  State<AIPronunciationDetailScreen> createState() =>
      _AIPronunciationDetailScreenState();
}

class _AIPronunciationDetailScreenState
    extends State<AIPronunciationDetailScreen> {
  bool _isLoading = false;
  bool _isRecording = false;
  String? _recordFilePath;
  bool _isPlayingUserAudio = false;
  bool _isPlayingAiAudio = false;
  List<Map<String, dynamic>> _chatMessages = [];
  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _audioPlayer = AudioPlayer();
  final AIPronunciationService _pronunciationService = AIPronunciationService();
  final UserProfileService _userProfileService = UserProfileService();
  String? _userAvatarUrl;

  @override
  void initState() {
    super.initState();
    _initializeConversation();
    _loadUserAvatar();
  }

  @override
  void dispose() {
    _recorder.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  void _initializeConversation() {
    // Thêm tin nhắn chào mừng từ AI
    _chatMessages.add({
      'isUser': false,
      'text':
          'Xin chào! Hãy thực hành phát âm "${widget.item['text']}" nhé. Bạn có thể ghi âm để tôi kiểm tra phát âm của bạn.',
      'timestamp': DateTime.now(),
    });
  }

  Future<void> _loadUserAvatar() async {
    try {
      final avatarUrl = await _userProfileService.getUserAvatarUrl();
      if (mounted) {
        setState(() {
          _userAvatarUrl = avatarUrl;
        });
      }
    } catch (e) {
      // Silently fail - avatar is optional
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('Bài tập phát âm'),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF111827),
        elevation: 0.5,
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => context.push(
              '/ai-pronunciation-history',
              extra: {
                'title':
                    (widget.item['title'] ??
                            widget.item['text'] ??
                            'Lịch sử phát âm')
                        .toString(),
                'speakingId':
                    widget.item['id']?.toString() ??
                    DateTime.now().millisecondsSinceEpoch.toString(),
              },
            ),
            tooltip: 'Lịch sử',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeaderCard(),
            const SizedBox(height: 20),
            _buildContentCard(),
            const SizedBox(height: 20),
            _buildInputSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCard() {
    return Container(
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
                color: Color(0xFF45B7D1),
                size: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  (widget.item['text'] ?? widget.item['title'] ?? '')
                      .toString(),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF111827),
                  ),
                ),
              ),
              // Hiển thị language nếu có
              if (widget.item['language'] != null) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEF2FF),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    widget.item['language'].toString(),
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF4F46E5),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          // Hiển thị level nếu có
          if (widget.item['level'] != null) ...[
            Row(
              children: [
                const Icon(Icons.school, size: 16, color: Color(0xFF10B981)),
                const SizedBox(width: 6),
                Text(
                  'Trình độ: ${widget.item['level']}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF10B981),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
          Row(
            children: [
              Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
              const SizedBox(width: 6),
              Text(
                _safeFormatDate(widget.item['createdAt']),
                style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildContentCard() {
    return Container(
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
          const Text(
            'Chi tiết bài tập:',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 16),

          // Hiển thị text chính
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.text_fields, size: 16, color: Color(0xFF475569)),
                    SizedBox(width: 8),
                    Text(
                      'Từ/Câu cần phát âm:',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF475569),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  widget.item['text']?.toString() ?? 'Không có nội dung',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Hiển thị transcription nếu có
          if (widget.item['transcription'] != null &&
              widget.item['transcription'].toString().isNotEmpty) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFFDE68A)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.record_voice_over,
                        size: 16,
                        color: Color(0xFF92400E),
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Phiên âm:',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF92400E),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.item['transcription'].toString(),
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF92400E),
                      fontStyle: FontStyle.italic,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],

          // Hiển thị nghĩa nếu có
          if (widget.item['mean'] != null &&
              widget.item['mean'].toString().isNotEmpty) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF0FDF4),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFBBF7D0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.translate, size: 16, color: Color(0xFF16A34A)),
                      SizedBox(width: 8),
                      Text(
                        'Nghĩa:',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF16A34A),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.item['mean'].toString(),
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF16A34A),
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInputSection() {
    return Container(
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
          const Text(
            'Thực hành phát âm:',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 12),

          // Chat messages area
          Container(
            height: 300,
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: _buildChatMessages(),
          ),

          const SizedBox(height: 12),

          // Recording controls
          _buildRecordingControls(),
        ],
      ),
    );
  }

  Widget _buildChatMessages() {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: _chatMessages.length,
      itemBuilder: (context, index) {
        final message = _chatMessages[index];
        return _buildChatMessage(message);
      },
    );
  }

  Widget _buildChatMessage(Map<String, dynamic> message) {
    final isUser = message['isUser'] as bool;
    final text = message['text'] as String?;
    final audioUrl = message['audioUrl'] as String?;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: isUser
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) ...[
            Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                color: Color(0xFF45B7D1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.psychology,
                color: Colors.white,
                size: 18,
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isUser ? const Color(0xFF45B7D1) : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isUser
                      ? const Color(0xFF45B7D1)
                      : const Color(0xFFE5E7EB),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (text != null) ...[
                    Text(
                      text,
                      style: TextStyle(
                        fontSize: 14,
                        color: isUser ? Colors.white : const Color(0xFF374151),
                        height: 1.4,
                      ),
                    ),
                  ],
                  if (audioUrl != null) ...[
                    if (text != null) const SizedBox(height: 8),
                    _buildAudioPlayer(audioUrl, isUser),
                  ],
                ],
              ),
            ),
          ),
          if (isUser) ...[
            const SizedBox(width: 8),
            Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                color: Color(0xFF6B7280),
                shape: BoxShape.circle,
              ),
              child: _userAvatarUrl != null && _userAvatarUrl!.isNotEmpty
                  ? ClipOval(
                      child: Image.network(
                        _userAvatarUrl!,
                        width: 32,
                        height: 32,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(
                            Icons.person,
                            color: Colors.white,
                            size: 18,
                          );
                        },
                      ),
                    )
                  : const Icon(Icons.person, color: Colors.white, size: 18),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAudioPlayer(String audioUrl, bool isUser) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isUser ? Colors.white.withOpacity(0.2) : const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: Icon(
              _isPlayingAiAudio ? Icons.pause : Icons.play_arrow,
              size: 20,
              color: isUser ? Colors.white : const Color(0xFF45B7D1),
            ),
            onPressed: () => _togglePlayAiAudio(audioUrl),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          const SizedBox(width: 4),
          Text(
            'Phát âm thanh',
            style: TextStyle(
              fontSize: 12,
              color: isUser ? Colors.white : const Color(0xFF6B7280),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecordingControls() {
    return Column(
      children: [
        // Recording button
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: _toggleRecording,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isRecording
                        ? const Color(0xFFEF4444)
                        : Colors.white,
                    foregroundColor: _isRecording
                        ? Colors.white
                        : const Color(0xFF6B7280),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  icon: Icon(_isRecording ? Icons.stop : Icons.mic, size: 24),
                  label: Text(
                    _isRecording ? 'Đang ghi âm...' : 'Ghi âm phát âm',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),

        // Audio preview section
        if (_recordFilePath != null) ...[
          const SizedBox(height: 12),
          _buildAudioPreview(),
        ],

        // Submit button
        if (_recordFilePath != null) ...[
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _submitResponse,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF45B7D1),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Text('Gửi để kiểm tra phát âm'),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildAudioPreview() {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: _isPlayingUserAudio ? 'Tạm dừng' : 'Phát lại',
            onPressed: _togglePlayUserAudio,
            icon: Icon(
              _isPlayingUserAudio
                  ? Icons.pause_circle_filled
                  : Icons.play_circle_fill,
              color: const Color(0xFF45B7D1),
              size: 28,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Bản ghi của bạn',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF6B7280),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _isPlayingUserAudio ? 'Đang phát...' : 'Nhấn để phát lại',
                  style: const TextStyle(
                    fontSize: 10,
                    color: Color(0xFF9CA3AF),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Xóa bản ghi',
            onPressed: () {
              setState(() {
                _recordFilePath = null;
                _isPlayingUserAudio = false;
              });
            },
            icon: const Icon(
              Icons.delete_outline,
              color: Color(0xFFEF4444),
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  void _toggleRecording() {
    if (_isRecording) {
      _stopRecording();
    } else {
      _startRecording();
    }
  }

  Future<void> _togglePlayAiAudio(String audioUrl) async {
    try {
      if (_isPlayingAiAudio) {
        await _audioPlayer.pause();
        setState(() => _isPlayingAiAudio = false);
        return;
      }

      await _audioPlayer.play(UrlSource(audioUrl));
      setState(() => _isPlayingAiAudio = true);

      _audioPlayer.onPlayerComplete.listen((_) {
        if (mounted) setState(() => _isPlayingAiAudio = false);
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Không thể phát âm thanh: $e')));
    }
  }

  Future<void> _playAudioFromUrl(String audioUrl) async {
    try {
      setState(() {
        _isPlayingAiAudio = true;
      });

      await _audioPlayer.play(UrlSource(audioUrl));
      _audioPlayer.onPlayerComplete.listen((_) {
        if (mounted) setState(() => _isPlayingAiAudio = false);
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isPlayingAiAudio = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Không thể phát âm thanh AI: $e')));
    }
  }

  Future<void> _togglePlayUserAudio() async {
    if (_recordFilePath == null) return;

    try {
      if (_isPlayingUserAudio) {
        await _audioPlayer.pause();
        setState(() => _isPlayingUserAudio = false);
        return;
      }

      final String src = _recordFilePath!;
      final Source source = (src.startsWith('http') || src.startsWith('blob:'))
          ? UrlSource(src)
          : DeviceFileSource(src);

      await _audioPlayer.play(source);
      setState(() => _isPlayingUserAudio = true);

      _audioPlayer.onPlayerComplete.listen((_) {
        if (mounted) setState(() => _isPlayingUserAudio = false);
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Không thể phát bản ghi: $e')));
    }
  }

  Future<void> _startRecording() async {
    try {
      // Request permission and start
      final hasPermission = await _recorder.hasPermission();
      if (!hasPermission) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ứng dụng chưa có quyền ghi âm')),
        );
        return;
      }

      // Cấu hình encoder phù hợp từng nền tảng
      final cfg = kIsWeb
          ? const RecordConfig(
              encoder: AudioEncoder.opus,
              bitRate: 128000,
              sampleRate: 48000,
            )
          : const RecordConfig(
              encoder: AudioEncoder.aacLc,
              bitRate: 128000,
              sampleRate: 44100,
            );

      // Trên Web: truyền một tên file tượng trưng; Native: truyền đường dẫn tạm
      final String targetPath = kIsWeb
          ? 'web_record_${DateTime.now().millisecondsSinceEpoch}.webm'
          : await _genTempRecordPath();

      await _recorder.start(cfg, path: targetPath);
      setState(() {
        _isRecording = true;
        _recordFilePath = null;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Không thể bắt đầu ghi âm: $e')));
    }
  }

  Future<String> _genTempRecordPath() async {
    final dir = await getTemporaryDirectory();
    return '${dir.path}/pronunciation_${DateTime.now().millisecondsSinceEpoch}.m4a';
  }

  Future<void> _stopRecording() async {
    try {
      final path = await _recorder.stop();
      setState(() {
        _isRecording = false;
        _recordFilePath = path;
        _isPlayingUserAudio = false;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Không thể dừng ghi âm: $e')));
    }
  }

  void _submitResponse() async {
    if (_recordFilePath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng ghi âm để kiểm tra phát âm')),
      );
      return;
    }

    // Add user message to chat
    _chatMessages.add({
      'isUser': true,
      'text': 'Bản ghi âm thanh',
      'audioUrl': _recordFilePath,
      'timestamp': DateTime.now(),
    });

    setState(() {
      _isLoading = true;
    });

    try {
      // Create request for pronunciation API
      final request = PronounceTurnRequest(
        conversationId:
            widget.item['id']?.toString() ??
            DateTime.now().millisecondsSinceEpoch.toString(),
        context: widget.item['text']?.toString(),
        expectedLanguage: widget.item['language']?.toString(),
      );

      // Get audio bytes from recorded file
      Uint8List? audioBytes;
      if (_recordFilePath != null && _recordFilePath!.isNotEmpty) {
        if (_recordFilePath!.startsWith('blob:')) {
          // For web blob URLs, fetch the blob as bytes
          try {
            final response = await http.get(Uri.parse(_recordFilePath!));
            if (response.statusCode == 200) {
              audioBytes = response.bodyBytes;
            }
          } catch (e) {
            // Handle error silently
          }
        } else {
          // Read file as bytes for non-web platforms
          try {
            final file = File(_recordFilePath!);
            if (await file.exists()) {
              audioBytes = await file.readAsBytes();
            }
          } catch (e) {
            // Handle error silently
          }
        }
      }

      // Call pronunciation API with audio bytes
      final response = await _pronunciationService.pronounceWithAi(
        request,
        '', // Empty path since we're sending bytes
        audioBytes: audioBytes,
      );

      // Update user message with recognized text from API
      if (_chatMessages.isNotEmpty && _chatMessages.last['isUser'] == true) {
        _chatMessages.last['text'] = response.userText ?? 'Bản ghi âm thanh';
      }

      // Add AI response to chat
      _chatMessages.add({
        'isUser': false,
        'text': response.assistantText ?? 'Không có phản hồi từ AI',
        'audioUrl': response.audioAiUrl,
        'timestamp': DateTime.now(),
      });

      setState(() {
        _isLoading = false;
        _recordFilePath = null;
      });

      // Auto-play AI audio if available
      if (response.audioAiUrl != null && response.audioAiUrl!.isNotEmpty) {
        _playAudioFromUrl(response.audioAiUrl!);
      }

      // Auto-scroll to bottom
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          // Scroll to bottom of chat
        }
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Lỗi khi gửi: $e')));
      }
    }
  }

  String _safeFormatDate(dynamic date) {
    if (date == null) return 'Không có ngày';
    try {
      if (date is String) {
        final parsed = DateTime.parse(date);
        return '${parsed.day.toString().padLeft(2, '0')}/${parsed.month.toString().padLeft(2, '0')}/${parsed.year}';
      }
      return date.toString();
    } catch (e) {
      return 'Ngày không hợp lệ';
    }
  }
}
