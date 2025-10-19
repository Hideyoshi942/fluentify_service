import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:go_router/go_router.dart';
import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;
import '../data/ai_speaking_service.dart';
import '../data/audio_converter_service.dart';
import '../data/user_profile_service.dart';
import '../../../shared/dto/request/ai/speaking_turn_request.dart';
import '../../../shared/dto/response/ai/speaking_turn_response.dart';

class AISpeakingDetailScreen extends StatefulWidget {
  final Map<String, dynamic> item;

  const AISpeakingDetailScreen({super.key, required this.item});

  @override
  State<AISpeakingDetailScreen> createState() => _AISpeakingDetailScreenState();
}

class _AISpeakingDetailScreenState extends State<AISpeakingDetailScreen> {
  bool _isLoading = false;
  bool _isRecording = false;
  String? _recordFilePath;
  String? _convertedMp3Path;
  bool _isPlayingAiAudio = false;
  bool _isPlayingUserAudio = false;
  String? _selectedRole;
  SpeakingTurnResponse? _speakingResponse;
  List<Map<String, dynamic>> _chatMessages = [];
  final TextEditingController _textController = TextEditingController();
  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _audioPlayer = AudioPlayer();
  final AISpeakingService _aiSpeakingService = AISpeakingService();
  final UserProfileService _userProfileService = UserProfileService();
  String? _userAvatarUrl;

  @override
  void initState() {
    super.initState();
    _loadUserAvatar();
  }

  @override
  void dispose() {
    _textController.dispose();
    _audioPlayer.dispose();

    // Clean up converted MP3 file
    if (_convertedMp3Path != null) {
      AudioConverterService.cleanupFile(_convertedMp3Path!);
    }

    super.dispose();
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

  void _navigateToAIChat() {
    // Prepare lesson data to pass to AI chat
    final lessonData = {
      'id': widget.item['id'],
      'title': widget.item['title'] ?? 'Bài tập nói',
      'context': widget.item['context'],
      'targetLanguage': widget.item['targetLanguage'],
      'level': widget.item['level'],
      'roles': widget.item['roles'],
      'selectedRole': _selectedRole,
      'chatHistory': _chatMessages,
    };

    // Navigate to AI chat with lesson data
    context.push('/ai-chat', extra: lessonData);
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
        title: const Text('Bài tập nói'),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF111827),
        elevation: 0.5,
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => context.push(
              '/ai-speaking-history',
              extra: {
                'title': (widget.item['title'] ?? 'Lịch sử nói').toString(),
                'speakingId':
                    widget.item['id']?.toString() ??
                    DateTime.now().millisecondsSinceEpoch.toString(),
              },
            ),
            tooltip: 'Lịch sử',
          ),
          IconButton(
            icon: const Icon(Icons.chat_bubble_outline),
            onPressed: () => _navigateToAIChat(),
            tooltip: 'Chat với AI',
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
            if (_speakingResponse != null) ...[const SizedBox(height: 20)],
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
              const Icon(Icons.mic, color: Color(0xFF4ECDC4), size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  (widget.item['theme'] ?? widget.item['title'] ?? '')
                      .toString(),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF111827),
                  ),
                ),
              ),
              // Hiển thị status nếu có
              if (widget.item['status'] != null) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    widget.item['status'].toString(),
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF92400E),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
              const SizedBox(width: 6),
              Text(
                _safeFormatDate(widget.item['createdAt']),
                style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
              ),
              const SizedBox(width: 16),
              if (widget.item['level'] != null) ...[
                Icon(Icons.flag, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 6),
                Text(
                  widget.item['level'].toString(),
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ],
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
            'Nội dung bài tập:',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 12),
          // Hiển thị context/topic
          if (widget.item['context'] != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F9FF),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE0F2FE)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.topic, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.item['context'].toString(),
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF374151),
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          // Hiển thị target language và level
          Row(
            children: [
              if (widget.item['targetLanguage'] != null) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDCFCE7),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    widget.item['targetLanguage'].toString(),
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF065F46),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              if (widget.item['level'] != null) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEE2E2),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    widget.item['level'].toString(),
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF991B1B),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          // Hiển thị vai trò (roles) với dropdown chọn
          if (widget.item['roles'] is List &&
              (widget.item['roles'] as List).isNotEmpty) ...[
            const Text(
              'Vai trò luyện tập của AI:',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFE5E7EB)),
                borderRadius: BorderRadius.circular(8),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedRole,
                  hint: const Text(
                    'Chọn vai trò AI',
                    style: TextStyle(color: Color(0xFF6B7280)),
                  ),
                  isExpanded: true,
                  items: (widget.item['roles'] as List)
                      .where((e) => e != null)
                      .map<DropdownMenuItem<String>>(
                        (e) => DropdownMenuItem<String>(
                          value: e.toString(),
                          child: Text(
                            e.toString(),
                            style: const TextStyle(color: Color(0xFF111827)),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (String? newValue) {
                    setState(() {
                      _selectedRole = newValue;
                    });
                  },
                ),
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
            'Cuộc trò chuyện:',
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
                color: Color(0xFF4ECDC4),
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
                color: isUser ? const Color(0xFF4ECDC4) : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isUser
                      ? const Color(0xFF4ECDC4)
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
                    if (audioUrl != null) const SizedBox(height: 8),
                  ],
                  if (audioUrl != null) ...[
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          onPressed: () => _playAudioFromUrl(audioUrl),
                          icon: Icon(
                            _isPlayingAiAudio
                                ? Icons.pause_circle_filled
                                : Icons.volume_up,
                            color: isUser
                                ? Colors.white
                                : const Color(0xFF4ECDC4),
                            size: 24,
                          ),
                        ),
                        Text(
                          'Voice',
                          style: TextStyle(
                            fontSize: 12,
                            color: isUser
                                ? Colors.white70
                                : const Color(0xFF6B7280),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (isUser) ...[const SizedBox(width: 8), _buildUserAvatar()],
        ],
      ),
    );
  }

  Widget _buildUserAvatar() {
    return Container(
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
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return const Icon(
                    Icons.person,
                    color: Colors.white,
                    size: 18,
                  );
                },
              ),
            )
          : const Icon(Icons.person, color: Colors.white, size: 18),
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
                  onPressed: _selectedRole != null ? _toggleRecording : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isRecording
                        ? const Color(0xFFEF4444)
                        : _selectedRole != null
                        ? Colors.white
                        : const Color(0xFFF3F4F6),
                    foregroundColor: _isRecording
                        ? Colors.white
                        : _selectedRole != null
                        ? const Color(0xFF6B7280)
                        : const Color(0xFF9CA3AF),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  icon: Icon(_isRecording ? Icons.stop : Icons.mic, size: 24),
                  label: Text(
                    _isRecording
                        ? 'Đang ghi âm...'
                        : _selectedRole == null
                        ? 'Chọn vai trò AI trước'
                        : 'Ghi âm',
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
        if (_recordFilePath != null && _selectedRole != null) ...[
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _submitSpeakingAudio,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4ECDC4),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              child: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Text(
                      'Gửi audio để AI đánh giá',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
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
              color: const Color(0xFF4ECDC4),
              size: 28,
            ),
          ),
          const SizedBox(width: 8),
          const Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Audio đã ghi âm',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF374151),
                  ),
                ),
                Text(
                  'Nhấn để nghe lại trước khi gửi',
                  style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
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
              _audioPlayer.stop();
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
      // Using default encoder; platform decides best format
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
    return '${dir.path}/speaking_${DateTime.now().millisecondsSinceEpoch}.m4a';
  }

  Future<void> _stopRecording() async {
    try {
      final path = await _recorder.stop();
      setState(() {
        _isRecording = false;
        _recordFilePath = path;
        _isPlayingUserAudio = false; // Reset user audio playing state
      });

      // Convert to MP3 if not on web
      if (!kIsWeb && path != null) {
        setState(() {
          _isLoading = true;
        });

        try {
          final mp3Path = await AudioConverterService.convertToMp3(path);
          if (mp3Path != null) {
            setState(() {
              _convertedMp3Path = mp3Path;
            });
          }
        } catch (e) {
          // If conversion fails, continue with original file
        } finally {
          setState(() {
            _isLoading = false;
          });
        }
      }

      // On web, try to get audio bytes from blob URL
      if (kIsWeb && path != null && path.startsWith('blob:')) {
        try {
          // For web, we'll store the blob URL for now
          // The service will handle converting it to bytes
        } catch (e) {}
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Không thể dừng ghi âm: $e')));
    }
  }

  Future<void> _submitSpeakingAudio() async {
    if (_recordFilePath == null) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final request = SpeakingTurnRequest(
        conversationId: widget.item['id']?.toString() ?? 'default',
        context: widget.item['context']?.toString(),
        expectedLanguage: widget.item['targetLanguage']?.toString(),
        role: _selectedRole,
      );

      // Get audio bytes from recorded file - prioritize MP3 file
      final audioPath = _convertedMp3Path ?? _recordFilePath ?? '';
      Uint8List? audioBytes;

      if (audioPath.isNotEmpty) {
        if (audioPath.startsWith('blob:')) {
          // For web blob URLs, fetch the blob as bytes
          try {
            final response = await http.get(Uri.parse(audioPath));
            if (response.statusCode == 200) {
              audioBytes = response.bodyBytes;
            }
          } catch (e) {
            // Handle error silently
          }
        } else {
          // Read file as bytes for non-web platforms
          try {
            final file = File(audioPath);
            if (await file.exists()) {
              audioBytes = await file.readAsBytes();
            }
          } catch (e) {
            // Handle error silently
          }
        }
      }

      // Send audio file to API - backend will handle processing
      final response = await _aiSpeakingService.speakingWithAi(
        request,
        '', // Empty path since we're sending bytes
        audioBytes: audioBytes,
      );

      setState(() {
        _speakingResponse = response;
        _isLoading = false;
      });

      // Add user message to chat
      _chatMessages.add({
        'isUser': true,
        'text': response.userText,
        'timestamp': DateTime.now(),
      });

      // Add AI response to chat
      _chatMessages.add({
        'isUser': false,
        'text': response.assistantText,
        'audioUrl': response.audioAiUrl,
        'timestamp': DateTime.now(),
      });

      // Auto-play AI voice if available
      if (response.audioAiUrl != null) {
        _playAudioFromUrl(response.audioAiUrl!);
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lỗi khi gửi audio: $e'),
          backgroundColor: Colors.red,
        ),
      );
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
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Không thể phát audio: $e')));
      setState(() {
        _isPlayingAiAudio = false;
      });
    }
  }

  String _safeFormatDate(dynamic date) {
    if (date == null) return 'Không có ngày';
    try {
      if (date is String) {
        final parsed = DateTime.parse(date);
        return '${parsed.day}/${parsed.month}/${parsed.year}';
      }
      return date.toString();
    } catch (e) {
      return 'Ngày không hợp lệ';
    }
  }
}
