import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../data/exam_service.dart';
import '../data/placement_repository.dart';
import '../../../shared/dto/response/exam/exam_detail_response.dart';
import '../../../shared/dto/request/placement/placement_attempt_creation_request.dart';
import '../../../shared/dto/request/placement/placement_attempt_update_request.dart';
import '../../../shared/dto/request/placement/placement_detail_creation_request.dart';
import '../../../shared/dto/response/placement/placement_enums.dart';

class ExamDetailScreen extends StatefulWidget {
  final String examId;
  final String examTitle;

  const ExamDetailScreen({
    super.key,
    required this.examId,
    required this.examTitle,
  });

  @override
  State<ExamDetailScreen> createState() => _ExamDetailScreenState();
}

class _ExamDetailScreenState extends State<ExamDetailScreen> {
  final ExamService _examService = ExamService();
  final PlacementRepository _placementRepository = PlacementRepository();
  bool _loading = true;
  ExamDetailResponse? _exam;
  Map<String, String> _userAnswers = {};
  bool _examStarted = false;
  bool _examCompleted = false;
  DateTime? _startTime;
  Duration _remainingTime = Duration.zero;
  String? _currentAttemptId;
  String? _currentUserId;

  @override
  void initState() {
    super.initState();
    _loadExamDetail();
  }

  Future<void> _loadExamDetail() async {
    try {
      setState(() => _loading = true);
      final exam = await _examService.getExamDetail(widget.examId);
      if (!mounted) return;
      setState(() {
        _exam = exam;
        _remainingTime = Duration(seconds: exam.duration ?? 0);
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Không thể tải chi tiết bài thi: $e')),
      );
    }
  }

  void _startExam() async {
    try {
      // Get current user ID (you might need to implement this)
      final userId = await _getCurrentUserId();
      if (userId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Không thể lấy thông tin người dùng')),
        );
        return;
      }

      _currentUserId = userId;

      // Check if exam is loaded
      if (_exam == null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Bài thi chưa được tải')));
        return;
      }

      // Create placement attempt
      final request = PlacementAttemptCreationRequest(
        userId: userId,
        status: AttemptStatus.inProgress,
        score: 0,
        estimatedLevel: LevelTag.beginner,
        totalQuestions: _exam!.questions?.length ?? 0,
        answered: 0,
        correct: 0,
        startedAt: DateTime.now().toUtc().toIso8601String(),
        grammarScore: 0,
        vocabScore: 0,
        readingScore: 0,
        listeningScore: 0,
      );

      final attempt = await _examService.createPlacementAttempt(request);
      _currentAttemptId = attempt.id;

      setState(() {
        _examStarted = true;
        _startTime = DateTime.now();
      });
      _startTimer();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Không thể bắt đầu bài thi: $e')));
    }
  }

  Future<String?> _getCurrentUserId() async {
    try {
      return await _placementRepository.getCurrentUserId();
    } catch (e) {
      return null;
    }
  }

  LevelTag? _estimateLevel(int score, String currentLevel) {
    // Simple level estimation based on score
    if (score >= 90) {
      return LevelTag.c2;
    } else if (score >= 80) {
      return LevelTag.c1;
    } else if (score >= 70) {
      return LevelTag.b2;
    } else if (score >= 60) {
      return LevelTag.b1;
    } else if (score >= 50) {
      return LevelTag.a2;
    } else if (score >= 40) {
      return LevelTag.a1;
    } else {
      return LevelTag.beginner;
    }
  }

  String _levelTagToString(LevelTag level) {
    switch (level) {
      case LevelTag.none:
        return 'NONE';
      case LevelTag.beginner:
        return 'BEGINNER';
      case LevelTag.a1:
        return 'A1';
      case LevelTag.a2:
        return 'A2';
      case LevelTag.b1:
        return 'B1';
      case LevelTag.b2:
        return 'B2';
      case LevelTag.c1:
        return 'C1';
      case LevelTag.c2:
        return 'C2';
      case LevelTag.n5:
        return 'N5';
      case LevelTag.n4:
        return 'N4';
      case LevelTag.n3:
        return 'N3';
      case LevelTag.n2:
        return 'N2';
      case LevelTag.n1:
        return 'N1';
    }
  }

  void _startTimer() {
    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted || _examCompleted) return;

      final elapsed = DateTime.now().difference(_startTime!);
      final totalDuration = Duration(seconds: _exam!.duration ?? 0);
      final remaining = totalDuration - elapsed;

      if (remaining.isNegative) {
        _submitExam();
        return;
      }

      setState(() {
        _remainingTime = remaining;
      });

      _startTimer();
    });
  }

  void _selectAnswer(String questionId, String answerId) {
    setState(() {
      _userAnswers[questionId] = answerId;
    });
  }

  void _submitExam() async {
    setState(() {
      _examCompleted = true;
    });

    try {
      // Calculate score and details
      int correctAnswers = 0;
      int answeredQuestions = 0;
      Map<Skill, int> skillScores = {
        Skill.grammar: 0,
        Skill.vocab: 0,
        Skill.reading: 0,
        Skill.listening: 0,
      };

      // Create placement details for each question
      for (final question in _exam!.questions ?? []) {
        final userAnswerId = _userAnswers[question.id];
        final skill = skillFromString(question.skill ?? '');

        if (userAnswerId != null) {
          answeredQuestions++;

          final correctAnswer = question.answers?.firstWhere(
            (answer) => answer.correct == true,
            orElse: () => Answer(
              id: '',
              questionId: question.id,
              answer: '',
              correct: false,
            ),
          );

          final isCorrect =
              correctAnswer != null && userAnswerId == correctAnswer.id;
          if (isCorrect) {
            correctAnswers++;
            skillScores[skill] = (skillScores[skill] ?? 0) + 1;
          }

          // Create placement detail
          if (_currentAttemptId != null && _currentUserId != null) {
            final detailRequest = PlacementDetailCreationRequest(
              attemptId: _currentAttemptId!,
              userId: _currentUserId!,
              placementQuestionId: question.id,
              question: question.stem ?? '',
              placementAnswerId: userAnswerId,
              answered:
                  question.answers
                      ?.firstWhere((a) => a.id == userAnswerId)
                      ?.answer ??
                  '',
              answerCorrect: correctAnswer?.answer ?? '',
              correctAnswer: isCorrect,
              skill: skill,
            );

            await _examService.createPlacementDetail(detailRequest);
          }
        }
      }

      final score = (correctAnswers / (_exam!.questions?.length ?? 1) * 100)
          .round();
      final estimatedLevel = _estimateLevel(score, _exam!.levelTag ?? '');

      // Update placement attempt
      if (_currentAttemptId != null) {
        final updateRequest = PlacementAttemptUpdateRequest(
          status: AttemptStatus.submitted,
          score: score,
          estimatedLevel: estimatedLevel,
          totalQuestions: _exam!.questions?.length ?? 0,
          answered: answeredQuestions,
          correct: correctAnswers,
          finishedAt: DateTime.now().toUtc().toIso8601String(),
          grammarScore: skillScores[Skill.grammar],
          vocabScore: skillScores[Skill.vocab],
          readingScore: skillScores[Skill.reading],
          listeningScore: skillScores[Skill.listening],
        );

        await _examService.updatePlacementAttempt(
          _currentAttemptId!,
          updateRequest,
        );
      }

      // Show result dialog
      if (!mounted) return;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: const Text('Kết quả bài thi'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Điểm số: $score/100'),
              Text(
                'Số câu đúng: $correctAnswers/${_exam!.questions?.length ?? 0}',
              ),
              if (estimatedLevel != null) ...[
                const SizedBox(height: 8),
                Text('Mức độ ước tính: ${_levelTagToString(estimatedLevel)}'),
              ],
              const SizedBox(height: 16),
              Text(
                score >= 70
                    ? 'Chúc mừng! Bạn đã vượt qua bài thi!'
                    : 'Bạn cần cải thiện thêm!',
                style: TextStyle(
                  color: score >= 70 ? Colors.green : Colors.orange,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                context.pop();
              },
              child: const Text('Đóng'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Không thể nộp bài thi: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_exam == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Bài thi')),
        body: const Center(child: Text('Không thể tải bài thi')),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(_exam?.title ?? widget.examTitle),
        backgroundColor: const Color(0xFF4ECDC4),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _examCompleted
          ? _buildResultView()
          : _examStarted
          ? _buildExamView()
          : _buildStartView(),
    );
  }

  Widget _buildStartView() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  spreadRadius: 1,
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _exam!.title ?? '',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D3748),
                  ),
                ),
                const SizedBox(height: 12),
                if ((_exam!.description ?? '').isNotEmpty) ...[
                  Text(
                    _exam!.description ?? '',
                    style: const TextStyle(
                      fontSize: 16,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    _buildInfoChip(
                      icon: Icons.timer,
                      label: 'Thời gian',
                      value: '${((_exam!.duration ?? 0) / 60).round()} phút',
                    ),
                    _buildInfoChip(
                      icon: Icons.quiz,
                      label: 'Số câu hỏi',
                      value: '${_exam!.questions?.length ?? 0} câu',
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    _buildInfoChip(
                      icon: Icons.flag,
                      label: 'Độ khó',
                      value: _exam!.levelTag ?? '',
                    ),
                    _buildInfoChip(
                      icon: Icons.language,
                      label: 'Ngôn ngữ',
                      value: _exam!.language ?? '',
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          const Text(
            'Hướng dẫn:',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2D3748),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            '• Đọc kỹ câu hỏi trước khi chọn đáp án\n'
            '• Bạn có thể quay lại câu hỏi trước đó\n'
            '• Bài thi sẽ tự động nộp khi hết thời gian\n'
            '• Điểm đạt yêu cầu: 70/100',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF6B7280),
              height: 1.5,
            ),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _startExam,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4ECDC4),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Bắt đầu thi',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF4ECDC4).withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF4ECDC4).withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: const Color(0xFF4ECDC4)),
          const SizedBox(width: 6),
          Text(
            '$label: $value',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Color(0xFF4ECDC4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExamView() {
    return Column(
      children: [
        // Timer and progress
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.white,
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: _remainingTime.inMinutes < 5
                      ? Colors.red.withOpacity(0.1)
                      : const Color(0xFF4ECDC4).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.timer,
                      size: 16,
                      color: _remainingTime.inMinutes < 5
                          ? Colors.red
                          : const Color(0xFF4ECDC4),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${_remainingTime.inMinutes.toString().padLeft(2, '0')}:${(_remainingTime.inSeconds % 60).toString().padLeft(2, '0')}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: _remainingTime.inMinutes < 5
                            ? Colors.red
                            : const Color(0xFF4ECDC4),
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Text(
                'Tổng cộng: ${_exam!.questions?.length ?? 0} câu',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF6B7280),
                ),
              ),
            ],
          ),
        ),
        // Progress bar
        LinearProgressIndicator(
          value: _userAnswers.length / (_exam!.questions?.length ?? 1),
          backgroundColor: Colors.grey[200],
          valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF4ECDC4)),
        ),
        // All questions list
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Danh sách câu hỏi',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D3748),
                  ),
                ),
                const SizedBox(height: 16),
                ...(_exam!.questions ?? []).asMap().entries.map((entry) {
                  final index = entry.key;
                  final question = entry.value;
                  final userAnswerId = _userAnswers[question.id];

                  return Container(
                    margin: const EdgeInsets.only(bottom: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Question header
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.1),
                                spreadRadius: 1,
                                blurRadius: 5,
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
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(
                                        0xFF4ECDC4,
                                      ).withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      'Câu ${index + 1}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: Color(0xFF4ECDC4),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(
                                        0xFF4ECDC4,
                                      ).withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      question.skill ?? '',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: Color(0xFF4ECDC4),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.orange.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      question.difficulty ?? '',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.orange,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                question.stem ?? '',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF2D3748),
                                  height: 1.4,
                                ),
                              ),
                              if (question.mediaUrl != null) ...[
                                const SizedBox(height: 12),
                                Container(
                                  width: double.infinity,
                                  height: 150,
                                  decoration: BoxDecoration(
                                    color: Colors.grey[100],
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Center(
                                    child: Icon(
                                      Icons.image,
                                      size: 48,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Answers
                        ...(question.answers ?? []).map(
                          (answer) => _buildAnswerOption(
                            answer: answer,
                            isSelected: userAnswerId == answer.id,
                            onTap: () => _selectAnswer(question.id, answer.id),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
        // Submit button
        Container(
          padding: const EdgeInsets.all(20),
          color: Colors.white,
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _submitExam,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4ECDC4),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Nộp bài thi',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAnswerOption({
    required Answer answer,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isSelected
                ? const Color(0xFF4ECDC4).withOpacity(0.1)
                : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected
                  ? const Color(0xFF4ECDC4)
                  : Colors.grey.withOpacity(0.3),
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected
                      ? const Color(0xFF4ECDC4)
                      : Colors.transparent,
                  border: Border.all(
                    color: isSelected ? const Color(0xFF4ECDC4) : Colors.grey,
                    width: 2,
                  ),
                ),
                child: isSelected
                    ? const Icon(Icons.check, size: 12, color: Colors.white)
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  answer.answer ?? '',
                  style: TextStyle(
                    fontSize: 16,
                    color: isSelected
                        ? const Color(0xFF4ECDC4)
                        : const Color(0xFF2D3748),
                    fontWeight: isSelected
                        ? FontWeight.w500
                        : FontWeight.normal,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultView() {
    return const Center(child: Text('Kết quả bài thi'));
  }
}