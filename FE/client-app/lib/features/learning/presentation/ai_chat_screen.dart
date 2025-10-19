import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:audioplayers/audioplayers.dart';
import '../data/ai_chat_service.dart';
import '../data/user_profile_service.dart';
import '../../../shared/dto/request/ai/chat_request.dart';

class AIChatScreen extends StatefulWidget {
  final Map<String, dynamic>? lessonData;

  const AIChatScreen({super.key, this.lessonData});

  @override
  State<AIChatScreen> createState() => _AIChatScreenState();
}

class _AIChatScreenState extends State<AIChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final AudioPlayer _audioPlayer = AudioPlayer();
  final AIChatService _aiChatService = AIChatService();
  final UserProfileService _userProfileService = UserProfileService();

  List<Map<String, dynamic>> _messages = [];
  bool _isLoading = false;
  bool _isPlayingAiAudio = false;
  String? _userAvatarUrl;

  @override
  void initState() {
    super.initState();
    _initializeChat();
    _loadUserAvatar();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  void _initializeChat() {
    // Add initial AI message with lesson content
    final lessonData = widget.lessonData;
    if (lessonData != null) {
      String initialMessage = 'Chào bạn! Tôi là AI trợ lý học tập.';

      // Handle lesson context from lesson detail screen
      if (lessonData['context'] != null) {
        initialMessage += '\n\n📚 Tôi đã hiểu nội dung bài học của bạn.';
        initialMessage += '\n💬 Bạn có thể hỏi tôi về:';
        initialMessage += '\n• Giải thích nội dung bài học';
        initialMessage += '\n• Hướng dẫn làm bài tập';
        initialMessage += '\n• Giải đáp thắc mắc về câu hỏi';
        initialMessage += '\n• Hoặc bất kỳ câu hỏi nào khác!';
      }
      // Handle speaking practice context
      else if (lessonData['targetLanguage'] != null) {
        initialMessage += '\n\n📚 Chủ đề bài học: "${lessonData['context']}"';
        initialMessage +=
            '\n🌍 Ngôn ngữ mục tiêu: ${lessonData['targetLanguage']}';
        initialMessage += '\n📊 Cấp độ: ${lessonData['level']}';

        if (lessonData['selectedRole'] != null) {
          initialMessage += '\n🎭 Vai trò: ${lessonData['selectedRole']}';
        }

        initialMessage +=
            '\n\n💬 Bạn có thể chat với tôi về bài học này hoặc đặt câu hỏi bất kỳ!';
      }
      // Default message
      else {
        initialMessage +=
            '\n\n💬 Bạn có thể chat với tôi về bất kỳ chủ đề nào!';
      }

      _messages.add({
        'isUser': false,
        'text': initialMessage,
        'timestamp': DateTime.now(),
      });

      // Add existing chat history if available
      if (lessonData['chatHistory'] != null) {
        final chatHistory =
            lessonData['chatHistory'] as List<Map<String, dynamic>>;
        _messages.addAll(chatHistory);
      }
    }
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
        title: Text(widget.lessonData?['title'] ?? 'Chat với AI'),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF111827),
        elevation: 0.5,
      ),
      body: Column(
        children: [
          // Chat messages
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                return _buildChatMessage(message);
              },
            ),
          ),

          // Input area
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Colors.grey.shade200)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      hintText: 'Nhập tin nhắn...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    maxLines: null,
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: _isLoading ? null : _sendMessage,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.send),
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(0xFF4ECDC4),
                    foregroundColor: Colors.white,
                    shape: const CircleBorder(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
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

  void _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty || _isLoading) return;

    // Add user message
    setState(() {
      _messages.add({
        'isUser': true,
        'text': text,
        'timestamp': DateTime.now(),
      });
      _messageController.clear();
      _isLoading = true;
    });

    // Scroll to bottom
    _scrollToBottom();

    try {
      // Create request for AI chat
      final request = ChatRequest(
        conversationId:
            widget.lessonData?['conversationId']?.toString() ??
            widget.lessonData?['id']?.toString() ??
            'chat-${DateTime.now().millisecondsSinceEpoch}',
        context: widget.lessonData?['context']?.toString() ?? '',
        message: text,
      );

      // Call aiAssistantChat API
      final response = await _aiChatService.chatWithAI(request);

      // Add AI response
      setState(() {
        _messages.add({
          'isUser': false,
          'text': response.result.message,
          'timestamp': DateTime.now(),
        });
        _isLoading = false;
      });

      // Scroll to bottom
      _scrollToBottom();
    } catch (e) {
      setState(() {
        _messages.add({
          'isUser': false,
          'text': 'Xin lỗi, có lỗi xảy ra. Vui lòng thử lại.',
          'timestamp': DateTime.now(),
        });
        _isLoading = false;
      });
      _scrollToBottom();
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

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }
}
