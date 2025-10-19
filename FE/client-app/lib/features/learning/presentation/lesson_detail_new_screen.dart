import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../data/course_repository.dart';
import '../../../shared/dto/response/course/lesson_response.dart';
import '../../../shared/dto/response/course/exercise_response.dart';
import '../../../shared/dto/response/course/question_response.dart';
import '../../../core/utils/url_utils.dart';

class LessonDetailNewScreen extends StatefulWidget {
  final String lessonId;

  const LessonDetailNewScreen({super.key, required this.lessonId});

  @override
  State<LessonDetailNewScreen> createState() => _LessonDetailNewScreenState();
}

class _LessonDetailNewScreenState extends State<LessonDetailNewScreen> {
  final CourseRepository _repo = CourseRepository();
  LessonResponse? _lesson;
  bool _loading = true;
  String? _error;
  final ScrollController _scrollController = ScrollController();

  // Timer related
  Timer? _timer;
  int _remainingSeconds = 0;
  bool _timerFinished = false;
  bool _canStartExercise = false;

  // Exercise related
  bool _exerciseStarted = false;
  Map<String, String> _selectedAnswers = {};
  bool _allQuestionsAnswered = false;

  @override
  void initState() {
    super.initState();
    _loadLessonDetail();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadLessonDetail() async {
    try {
      setState(() {
        _loading = true;
        _error = null;
      });

      final lesson = await _repo.getLessonById(widget.lessonId);

      setState(() {
        _lesson = lesson;
        _loading = false;
        _remainingSeconds = lesson.durationSec;
      });

      _startTimer();
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() {
          _remainingSeconds--;
        });
      } else if (!_timerFinished) {
        setState(() {
          _timerFinished = true;
          _canStartExercise = true;
        });
        // Notify user and scroll to exercises section
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Hết giờ học. Bài tập đã được mở!'),
              backgroundColor: Color(0xFF4CAF50),
            ),
          );
          if (_scrollController.hasClients) {
            _scrollController.animateTo(
              _scrollController.position.maxScrollExtent,
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOutCubic,
            );
          }
        });
        timer.cancel();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SafeArea(
        child: Column(
          children: [
            // Custom App Bar with Timer and AI Chat
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.arrow_back,
                      color: Color(0xFF1F2937),
                    ),
                    onPressed: () => context.pop(),
                  ),
                  const Expanded(
                    child: Text(
                      'Chi tiết bài học',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                  ),
                  _buildAppBarTimer(),
                  const SizedBox(width: 12),
                  _buildAIChatButton(),
                ],
              ),
            ),

            // Content
            Expanded(child: _buildContent()),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF667EEA)),
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'Có lỗi xảy ra',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _error!,
              style: TextStyle(fontSize: 14, color: Colors.grey[500]),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadLessonDetail,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF667EEA),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Thử lại'),
            ),
          ],
        ),
      );
    }

    if (_lesson == null) {
      return const Center(child: Text('Không tìm thấy bài học'));
    }

    return SingleChildScrollView(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Bài học (Lesson)
          _buildLessonSection(),
          const SizedBox(height: 24),

          // Bài tập (Exercises)
          _buildExercisesSection(),
        ],
      ),
    );
  }

  Widget _buildLessonSection() {
    return Container(
      padding: const EdgeInsets.all(20),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Header
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: const Color(0xFF667EEA).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.school,
                  color: Color(0xFF667EEA),
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Bài học',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // 1. Title
          Text(
            _lesson!.title,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 8),

          // Lesson Info
          Row(
            children: [
              _buildInfoChip(
                Icons.list_alt,
                'Bài ${_lesson!.orderIndex}',
                const Color(0xFF4CAF50),
              ),
              const SizedBox(width: 8),
              _buildInfoChip(
                Icons.access_time,
                _formatDuration(_lesson!.durationSec),
                const Color(0xFF667EEA),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // 2. Media (if available)
          if (_lesson!.mediaUrl != null) ...[
            Container(
              width: double.infinity,
              height: 220,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  UrlUtils.convertToLanUrl(_lesson!.mediaUrl!),
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: const Color(0xFF667EEA).withOpacity(0.1),
                      child: const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.video_library,
                              color: Color(0xFF667EEA),
                              size: 48,
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Không thể tải media',
                              style: TextStyle(
                                color: Color(0xFF667EEA),
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      color: Colors.grey[200],
                      child: const Center(
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Color(0xFF667EEA),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Divider between Media and Content
            Container(
              width: double.infinity,
              height: 1,
              color: Colors.grey[300],
            ),
            const SizedBox(height: 24),
          ],

          // 3. Content
          _buildContentSection(),
        ],
      ),
    );
  }

  Widget _buildContentSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Content Header
        Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: const Color(0xFF4CAF50).withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Icon(
                Icons.article,
                color: Color(0xFF4CAF50),
                size: 14,
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'Nội dung bài học',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1F2937),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Content Text
        _buildLessonContentText(_lesson!.content),
      ],
    );
  }

  Widget _buildAppBarTimer() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _timerFinished
            ? const Color(0xFF4CAF50).withOpacity(0.1)
            : const Color(0xFF667EEA).withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _timerFinished
              ? const Color(0xFF4CAF50).withOpacity(0.3)
              : const Color(0xFF667EEA).withOpacity(0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _timerFinished ? Icons.check_circle : Icons.timer,
            color: _timerFinished
                ? const Color(0xFF4CAF50)
                : const Color(0xFF667EEA),
            size: 16,
          ),
          const SizedBox(width: 4),
          Text(
            _timerFinished ? 'Hoàn thành' : _formatCountdown(_remainingSeconds),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: _timerFinished
                  ? const Color(0xFF4CAF50)
                  : const Color(0xFF667EEA),
            ),
          ),
        ],
      ),
    );
  }

  String _formatCountdown(int totalSeconds) {
    if (totalSeconds < 0) totalSeconds = 0;
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  Widget _buildAIChatButton() {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: const Color(0xFF667EEA),
        borderRadius: BorderRadius.circular(20),
      ),
      child: IconButton(
        onPressed: () {
          if (_lesson != null) {
            _navigateToAIChat();
          }
        },
        icon: const Icon(
          Icons.chat_bubble_outline,
          color: Colors.white,
          size: 20,
        ),
      ),
    );
  }

  void _navigateToAIChat() {
    if (_lesson == null) return;

    // Build lesson context
    final lessonContext = _buildLessonContext();

    // Generate conversation ID
    final conversationId = DateTime.now().millisecondsSinceEpoch.toString();

    // Navigate to AI chat with lesson data
    context.push(
      '/ai-chat',
      extra: {
        'context': lessonContext,
        'conversationId': conversationId,
        'lessonId': _lesson!.id,
        'lessonTitle': _lesson!.title,
      },
    );
  }

  String _buildLessonContext() {
    if (_lesson == null) return '';

    final buffer = StringBuffer();

    // Add lesson title
    buffer.writeln('Tiêu đề bài học: ${_lesson!.title}');
    buffer.writeln();

    // Add lesson content
    buffer.writeln('Nội dung bài học:');
    buffer.writeln(_lesson!.content);
    buffer.writeln();

    // Add exercises and questions
    if (_lesson!.exercises.isNotEmpty) {
      buffer.writeln('Bài tập:');
      for (int i = 0; i < _lesson!.exercises.length; i++) {
        final exercise = _lesson!.exercises[i];
        buffer.writeln('${i + 1}. ${exercise.title}');
        buffer.writeln('   Mô tả: ${exercise.description}');
        buffer.writeln('   Độ khó: ${exercise.difficulty}');
        buffer.writeln('   Điểm tối đa: ${exercise.maxScore}');

        if (exercise.questions.isNotEmpty) {
          buffer.writeln('   Câu hỏi:');
          for (int j = 0; j < exercise.questions.length; j++) {
            final question = exercise.questions[j];
            buffer.writeln('   ${j + 1}. ${question.questionText}');
            buffer.writeln('      Loại: ${question.type}');

            if (question.answers.isNotEmpty) {
              buffer.writeln('      Đáp án:');
              for (int k = 0; k < question.answers.length; k++) {
                final answer = question.answers[k];
                buffer.writeln(
                  '      ${String.fromCharCode(97 + k)}. ${answer.content}',
                );
              }
            }
            buffer.writeln();
          }
        }
        buffer.writeln();
      }
    }

    return buffer.toString();
  }

  Widget _buildExercisesSection() {
    if (_lesson!.exercises.isEmpty) {
      return const SizedBox.shrink();
    }

    // Chỉ hiển thị khi hết thời gian
    if (!_canStartExercise) {
      return Container(
        padding: const EdgeInsets.all(20),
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
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF9800).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.quiz,
                    color: Color(0xFFFF9800),
                    size: 18,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Bài tập',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F2937),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: Column(
                children: [
                  Icon(Icons.lock, color: Colors.grey[400], size: 48),
                  const SizedBox(height: 12),
                  Text(
                    'Hoàn thành bài học để mở khóa bài tập',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey[600],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Thời gian còn lại: ${_formatDuration(_remainingSeconds)}',
                    style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(20),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: const Color(0xFF4CAF50).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.quiz,
                  color: Color(0xFF4CAF50),
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Bài tập',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF4CAF50).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${_lesson!.exercises.length} bài tập',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF4CAF50),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          if (!_exerciseStarted) ...[
            // Hiển thị danh sách bài tập và nút bắt đầu
            ..._lesson!.exercises.map(
              (exercise) => _buildExerciseCard(exercise),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  setState(() {
                    _exerciseStarted = true;
                    _selectedAnswers.clear();
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4CAF50),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Bắt đầu làm bài tập',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ] else ...[
            // Hiển thị bài tập và câu hỏi
            _buildExerciseQuestions(),
            const SizedBox(height: 16),
            if (_allQuestionsAnswered)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submitExercise,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF667EEA),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Nộp bài tập',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildExerciseCard(ExerciseResponse exercise) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[200]!),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: const Color(0xFF667EEA).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    exercise.orderIndex.toString(),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF667EEA),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exercise.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      exercise.description,
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildInfoChip(
                Icons.help_outline,
                '${exercise.questions.length} câu hỏi',
                const Color(0xFF4CAF50),
              ),
              const SizedBox(width: 8),
              _buildInfoChip(
                Icons.star,
                '${exercise.maxScore} điểm',
                const Color(0xFFFF9800),
              ),
              const SizedBox(width: 8),
              _buildInfoChip(
                _getDifficultyIcon(exercise.difficulty),
                exercise.difficulty,
                _getDifficultyColor(exercise.difficulty),
              ),
              if (exercise.timeLimitSec != null) ...[
                const SizedBox(width: 8),
                _buildInfoChip(
                  Icons.access_time,
                  _formatDuration(exercise.timeLimitSec!),
                  const Color(0xFF9C27B0),
                ),
              ],
            ],
          ),
          if (exercise.questions.isNotEmpty) ...[
            const SizedBox(height: 12),
            _buildQuestionsPreview(exercise.questions),
          ],
        ],
      ),
    );
  }

  Widget _buildQuestionsPreview(List<dynamic> questions) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.quiz, size: 16, color: Colors.grey[600]),
              const SizedBox(width: 8),
              Text(
                'Câu hỏi mẫu:',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[700],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...questions.take(2).map((question) => _buildQuestionItem(question)),
          if (questions.length > 2) ...[
            const SizedBox(height: 8),
            Text(
              '... và ${questions.length - 2} câu hỏi khác',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildQuestionItem(dynamic question) {
    // Convert to Map if it's a QuestionResponse object
    Map<String, dynamic> questionMap;
    if (question is Map<String, dynamic>) {
      questionMap = question;
    } else if (question is QuestionResponse) {
      // If it's a QuestionResponse object, convert to Map
      questionMap = {
        'orderIndex': question.orderIndex,
        'questionText': question.questionText,
        'answers': question.answers,
      };
    } else {
      // Fallback for unknown types
      questionMap = {
        'orderIndex': 1,
        'questionText': 'Câu hỏi',
        'answers': <dynamic>[],
      };
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: const Color(0xFF667EEA).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Center(
                  child: Text(
                    questionMap['orderIndex']?.toString() ?? '1',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF667EEA),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  questionMap['questionText'] ?? 'Câu hỏi',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF1F2937),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          if (questionMap['answers'] != null &&
              (questionMap['answers'] as List).isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              '${(questionMap['answers'] as List).length} lựa chọn',
              style: TextStyle(fontSize: 11, color: Colors.grey[600]),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getDifficultyIcon(String difficulty) {
    switch (difficulty.toUpperCase()) {
      case 'EASY':
        return Icons.sentiment_satisfied;
      case 'MEDIUM':
        return Icons.sentiment_neutral;
      case 'HARD':
        return Icons.sentiment_dissatisfied;
      default:
        return Icons.help_outline;
    }
  }

  Color _getDifficultyColor(String difficulty) {
    switch (difficulty.toUpperCase()) {
      case 'EASY':
        return const Color(0xFF4CAF50);
      case 'MEDIUM':
        return const Color(0xFFFF9800);
      case 'HARD':
        return const Color(0xFFF44336);
      default:
        return Colors.grey;
    }
  }

  Widget _buildLessonContentText(String content) {
    // Tách content thành các phần: text và images
    final parts = _parseContent(content);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: parts.map((part) {
        if (part['type'] == 'text') {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              part['content'] as String,
              style: const TextStyle(
                fontSize: 16,
                color: Color(0xFF1F2937),
                height: 1.6,
              ),
            ),
          );
        } else if (part['type'] == 'image') {
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            width: double.infinity,
            constraints: const BoxConstraints(maxHeight: 300),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Colors.grey[200],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.memory(
                part['bytes'] as Uint8List,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 200,
                    color: const Color(0xFF667EEA).withOpacity(0.1),
                    child: const Icon(
                      Icons.image_not_supported,
                      color: Color(0xFF667EEA),
                      size: 64,
                    ),
                  );
                },
              ),
            ),
          );
        }
        return const SizedBox.shrink();
      }).toList(),
    );
  }

  List<Map<String, dynamic>> _parseContent(String content) {
    final List<Map<String, dynamic>> parts = [];
    final RegExp imageRegex = RegExp(
      r'!\[([^\]]*)\]\(data:image/([^;]+);base64,([^)]+)\)',
    );

    int lastIndex = 0;
    final matches = imageRegex.allMatches(content);

    for (final match in matches) {
      // Thêm text trước image
      if (match.start > lastIndex) {
        final textContent = content.substring(lastIndex, match.start).trim();
        if (textContent.isNotEmpty) {
          parts.add({'type': 'text', 'content': textContent});
        }
      }

      // Thêm image
      final base64String = match.group(3)!;
      try {
        final bytes = base64Decode(base64String);
        parts.add({'type': 'image', 'bytes': bytes});
      } catch (e) {
        // Nếu không decode được base64, bỏ qua
        print('Error decoding base64 image: $e');
      }

      lastIndex = match.end;
    }

    // Thêm text cuối cùng
    if (lastIndex < content.length) {
      final textContent = content.substring(lastIndex).trim();
      if (textContent.isNotEmpty) {
        parts.add({'type': 'text', 'content': textContent});
      }
    }

    // Nếu không có image nào, trả về toàn bộ content dưới dạng text
    if (parts.isEmpty) {
      parts.add({'type': 'text', 'content': content});
    }

    return parts;
  }

  Widget _buildExerciseQuestions() {
    return Column(
      children: _lesson!.exercises.expand((exercise) {
        return exercise.questions.map((question) {
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Question Header
                Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: const Color(0xFF667EEA).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Center(
                        child: Text(
                          question.orderIndex.toString(),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF667EEA),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        question.questionText,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1F2937),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _buildQuestionTypeChip(question.type),
                  ],
                ),
                const SizedBox(height: 16),

                // Question Content based on type
                _buildQuestionContent(question),
              ],
            ),
          );
        });
      }).toList(),
    );
  }

  Widget _buildQuestionTypeChip(String type) {
    final typeInfo = _getQuestionTypeInfo(type);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: typeInfo['color'].withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: typeInfo['color'].withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(typeInfo['icon'], size: 12, color: typeInfo['color']),
          const SizedBox(width: 4),
          Text(
            typeInfo['label'],
            style: TextStyle(
              fontSize: 10,
              color: typeInfo['color'],
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Map<String, dynamic> _getQuestionTypeInfo(String type) {
    switch (type.toUpperCase()) {
      case 'SINGLE_CHOICE':
        return {
          'icon': Icons.radio_button_checked,
          'label': 'Trắc nghiệm',
          'color': const Color(0xFF4CAF50),
        };
      case 'MULTI_CHOICE':
        return {
          'icon': Icons.check_box,
          'label': 'Nhiều lựa chọn',
          'color': const Color(0xFF2196F3),
        };
      case 'TRUE_FALSE':
        return {
          'icon': Icons.toggle_on,
          'label': 'Đúng/Sai',
          'color': const Color(0xFFFF9800),
        };
      case 'FILL_IN_BLANK':
        return {
          'icon': Icons.edit,
          'label': 'Điền từ',
          'color': const Color(0xFF9C27B0),
        };
      case 'SENTENCE_REORDER':
        return {
          'icon': Icons.sort,
          'label': 'Sắp xếp',
          'color': const Color(0xFF607D8B),
        };
      case 'OPEN_ENDED':
        return {
          'icon': Icons.article,
          'label': 'Tự luận',
          'color': const Color(0xFF795548),
        };
      case 'LISTENING':
        return {
          'icon': Icons.headphones,
          'label': 'Nghe hiểu',
          'color': const Color(0xFFE91E63),
        };
      case 'SPEAKING':
        return {
          'icon': Icons.mic,
          'label': 'Nói',
          'color': const Color(0xFFFF5722),
        };
      default:
        return {
          'icon': Icons.help_outline,
          'label': 'Khác',
          'color': Colors.grey,
        };
    }
  }

  Widget _buildQuestionContent(QuestionResponse question) {
    switch (question.type.toUpperCase()) {
      case 'SINGLE_CHOICE':
        return _buildSingleChoiceQuestion(question);
      case 'MULTI_CHOICE':
        return _buildMultiChoiceQuestion(question);
      case 'TRUE_FALSE':
        return _buildTrueFalseQuestion(question);
      case 'FILL_IN_BLANK':
        return _buildFillInBlankQuestion(question);
      case 'SENTENCE_REORDER':
        return _buildSentenceReorderQuestion(question);
      case 'OPEN_ENDED':
        return _buildOpenEndedQuestion(question);
      case 'LISTENING':
        return _buildListeningQuestion(question);
      case 'SPEAKING':
        return _buildSpeakingQuestion(question);
      default:
        return _buildDefaultQuestion(question);
    }
  }

  Widget _buildSingleChoiceQuestion(QuestionResponse question) {
    return Column(
      children: question.answers.map((answer) {
        final isSelected = _selectedAnswers[question.id] == answer.id;
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          child: InkWell(
            onTap: () {
              setState(() {
                _selectedAnswers[question.id] = answer.id;
                _checkAllQuestionsAnswered();
              });
            },
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFF4CAF50).withOpacity(0.1)
                    : Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFF4CAF50)
                      : Colors.grey[300]!,
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF4CAF50)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFF4CAF50)
                            : Colors.grey[400]!,
                      ),
                    ),
                    child: isSelected
                        ? const Icon(Icons.check, color: Colors.white, size: 14)
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      answer.content,
                      style: TextStyle(
                        fontSize: 14,
                        color: isSelected
                            ? const Color(0xFF4CAF50)
                            : const Color(0xFF1F2937),
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildMultiChoiceQuestion(QuestionResponse question) {
    // Get selected answers for this question (comma-separated)
    final selectedAnswers =
        _selectedAnswers[question.id]?.split(',') ?? <String>[];

    return Column(
      children: question.answers.map((answer) {
        final isSelected = selectedAnswers.contains(answer.id);
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          child: InkWell(
            onTap: () {
              setState(() {
                if (isSelected) {
                  selectedAnswers.remove(answer.id);
                } else {
                  selectedAnswers.add(answer.id);
                }
                _selectedAnswers[question.id] = selectedAnswers.join(',');
                _checkAllQuestionsAnswered();
              });
            },
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFF2196F3).withOpacity(0.1)
                    : Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFF2196F3)
                      : Colors.grey[300]!,
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF2196F3)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFF2196F3)
                            : Colors.grey[400]!,
                      ),
                    ),
                    child: isSelected
                        ? const Icon(Icons.check, color: Colors.white, size: 14)
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      answer.content,
                      style: TextStyle(
                        fontSize: 14,
                        color: isSelected
                            ? const Color(0xFF2196F3)
                            : const Color(0xFF1F2937),
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTrueFalseQuestion(QuestionResponse question) {
    final selectedAnswer = _selectedAnswers[question.id];

    return Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: () {
              setState(() {
                _selectedAnswers[question.id] = 'true';
                _checkAllQuestionsAnswered();
              });
            },
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: selectedAnswer == 'true'
                    ? const Color(0xFF4CAF50).withOpacity(0.1)
                    : Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: selectedAnswer == 'true'
                      ? const Color(0xFF4CAF50)
                      : Colors.grey[300]!,
                  width: selectedAnswer == 'true' ? 2 : 1,
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.check_circle,
                    color: selectedAnswer == 'true'
                        ? const Color(0xFF4CAF50)
                        : Colors.grey[400],
                    size: 32,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Đúng',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: selectedAnswer == 'true'
                          ? const Color(0xFF4CAF50)
                          : Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: InkWell(
            onTap: () {
              setState(() {
                _selectedAnswers[question.id] = 'false';
                _checkAllQuestionsAnswered();
              });
            },
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: selectedAnswer == 'false'
                    ? const Color(0xFFF44336).withOpacity(0.1)
                    : Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: selectedAnswer == 'false'
                      ? const Color(0xFFF44336)
                      : Colors.grey[300]!,
                  width: selectedAnswer == 'false' ? 2 : 1,
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.cancel,
                    color: selectedAnswer == 'false'
                        ? const Color(0xFFF44336)
                        : Colors.grey[400],
                    size: 32,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Sai',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: selectedAnswer == 'false'
                          ? const Color(0xFFF44336)
                          : Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFillInBlankQuestion(QuestionResponse question) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: TextField(
        onChanged: (value) {
          setState(() {
            _selectedAnswers[question.id] = value;
            _checkAllQuestionsAnswered();
          });
        },
        decoration: const InputDecoration(
          hintText: 'Nhập câu trả lời của bạn...',
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 8),
        ),
        style: const TextStyle(fontSize: 14),
      ),
    );
  }

  Widget _buildSentenceReorderQuestion(QuestionResponse question) {
    // This would need drag and drop functionality
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: const Text(
        'Kéo thả để sắp xếp các câu theo đúng thứ tự',
        style: TextStyle(
          fontSize: 14,
          color: Colors.grey,
          fontStyle: FontStyle.italic,
        ),
      ),
    );
  }

  Widget _buildOpenEndedQuestion(QuestionResponse question) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: TextField(
        onChanged: (value) {
          setState(() {
            _selectedAnswers[question.id] = value;
            _checkAllQuestionsAnswered();
          });
        },
        maxLines: 4,
        decoration: const InputDecoration(
          hintText: 'Viết câu trả lời của bạn...',
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 8),
        ),
        style: const TextStyle(fontSize: 14),
      ),
    );
  }

  Widget _buildListeningQuestion(QuestionResponse question) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFE91E63).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFE91E63).withOpacity(0.3)),
          ),
          child: Column(
            children: [
              Icon(Icons.headphones, color: const Color(0xFFE91E63), size: 32),
              const SizedBox(height: 8),
              const Text(
                'Nhấn để nghe',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFE91E63),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (question.answers.isNotEmpty) _buildSingleChoiceQuestion(question),
      ],
    );
  }

  Widget _buildSpeakingQuestion(QuestionResponse question) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFFF5722).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFFF5722).withOpacity(0.3)),
          ),
          child: Column(
            children: [
              Icon(Icons.mic, color: const Color(0xFFFF5722), size: 32),
              const SizedBox(height: 8),
              const Text(
                'Nhấn để ghi âm',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFFF5722),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: const Text(
            'Câu trả lời của bạn sẽ được ghi âm và đánh giá',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey,
              fontStyle: FontStyle.italic,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }

  Widget _buildDefaultQuestion(QuestionResponse question) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Text(
        'Loại câu hỏi chưa được hỗ trợ',
        style: TextStyle(
          fontSize: 14,
          color: Colors.grey,
          fontStyle: FontStyle.italic,
        ),
      ),
    );
  }

  void _checkAllQuestionsAnswered() {
    final totalQuestions = _lesson!.exercises.fold<int>(
      0,
      (sum, exercise) => sum + exercise.questions.length,
    );

    int answeredQuestions = 0;

    for (final exercise in _lesson!.exercises) {
      for (final question in exercise.questions) {
        final answer = _selectedAnswers[question.id];
        if (answer != null && answer.isNotEmpty) {
          // For multi-choice questions, check if at least one option is selected
          if (question.type.toUpperCase() == 'MULTI_CHOICE') {
            final selectedAnswers = answer.split(',');
            if (selectedAnswers.isNotEmpty &&
                selectedAnswers.first.isNotEmpty) {
              answeredQuestions++;
            }
          } else {
            answeredQuestions++;
          }
        }
      }
    }

    setState(() {
      _allQuestionsAnswered = answeredQuestions == totalQuestions;
    });
  }

  void _submitExercise() {
    // TODO: Implement submit exercise logic
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nộp bài tập'),
        content: const Text('Bạn có chắc chắn muốn nộp bài tập?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // TODO: Submit to server
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Đã nộp bài tập thành công!'),
                  backgroundColor: Color(0xFF4CAF50),
                ),
              );
            },
            child: const Text('Nộp bài'),
          ),
        ],
      ),
    );
  }

  String _formatDuration(int seconds) {
    if (seconds < 60) {
      return '${seconds}s';
    } else if (seconds < 3600) {
      final minutes = seconds ~/ 60;
      return '${minutes}m';
    } else {
      final hours = seconds ~/ 3600;
      final minutes = (seconds % 3600) ~/ 60;
      return '${hours}h ${minutes}m';
    }
  }
}
