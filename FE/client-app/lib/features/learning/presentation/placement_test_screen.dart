import 'package:flutter/material.dart';
import 'dart:async';
import 'package:video_player/video_player.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:go_router/go_router.dart';
import '../../learning/data/placement_repository.dart';
import '../../../shared/dto/response/placement/placement_models.dart';
import '../../../shared/dto/response/placement/placement_enums.dart';
import '../../../core/utils/url_utils.dart';

class PlacementTestScreen extends StatefulWidget {
  const PlacementTestScreen({super.key});

  @override
  State<PlacementTestScreen> createState() => _PlacementTestScreenState();
}

class _PlacementTestScreenState extends State<PlacementTestScreen> {
  final PlacementRepository _repo = PlacementRepository();
  PlacementResponse? _test;
  bool _loading = true;
  String _languageCode = 'en';
  bool _didInitDependencies = false;
  final Map<String, String> _selectedAnswerIdByQuestionId = {};
  final Map<String, Set<String>> _multiSelectedAnswerIdsByQuestionId = {};
  final Map<String, String> _textAnswerByQuestionId = {};
  final Map<String, List<String>> _orderAnswerByQuestionId = {};
  final Map<String, String> _booleanAnswerByQuestionId = {}; // 'true' | 'false'
  int _remainingSeconds = 0; // countdown
  Timer? _timer;

  @override
  void initState() {
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didInitDependencies) return;
    final extra = GoRouterState.of(context).extra as Map<String, dynamic>?;
    _languageCode = (extra?['languageCode'] as String?) ?? 'en';
    _didInitDependencies = true;
    _loadTest();
  }

  Future<void> _loadTest() async {
    try {
      final res = await _repo.getFirstTest(_languageCode);
      setState(() {
        _test = res;
        _loading = false;
        _remainingSeconds = (res.duration).clamp(0, 24 * 60 * 60);
      });
      _startTimer();
    } catch (e) {
      setState(() {
        _loading = false;
      });
    }
  }

  void _startTimer() {
    _timer?.cancel();
    if (_remainingSeconds <= 0) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_remainingSeconds <= 1) {
        t.cancel();
        setState(() {
          _remainingSeconds = 0;
        });
        _submit(showConfirm: false);
        return;
      }
      setState(() {
        _remainingSeconds -= 1;
      });
    });
  }

  String _formatTime(int totalSeconds) {
    final m = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _submit({bool showConfirm = true}) async {
    if (_test == null) return;
    final unanswered = _test!.questions.where((q) => !_isAnswered(q)).length;
    if (showConfirm) {
      final proceed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Nộp bài kiểm tra?'),
          content: Text(
            unanswered > 0
                ? 'Bạn còn $unanswered câu chưa trả lời. Bạn có chắc muốn nộp bài?'
                : 'Bạn đã trả lời tất cả câu hỏi. Xác nhận nộp bài?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Nộp bài'),
            ),
          ],
        ),
      );
      if (proceed != true) return;
    }

    // Build details and compute scores
    int correct = 0;
    int grammarScore = 0, vocabScore = 0, readingScore = 0, listeningScore = 0;
    final List<Map<String, dynamic>> details = [];
    for (final q in _test!.questions) {
      bool isCorrect = false;
      String? pickedAnswerId;
      String answeredText = '';
      switch (q.type) {
        case QuestionType.singleChoice:
        case QuestionType.listening:
        case QuestionType.trueFalse:
          pickedAnswerId = _selectedAnswerIdByQuestionId[q.id];
          final ans = q.answers.firstWhere(
            (a) => a.id == pickedAnswerId,
            orElse: () => q.answers.isNotEmpty
                ? q.answers.first
                : PlacementAnswerResponse(
                    id: '',
                    questionId: q.id,
                    answer: '',
                    correct: false,
                  ),
          );
          answeredText = ans.answer;
          isCorrect = ans.correct;
          break;
        case QuestionType.multiChoice:
          final selected = _multiSelectedAnswerIdsByQuestionId[q.id] ?? {};
          answeredText = selected.join(',');
          final correctIds = q.answers
              .where((a) => a.correct)
              .map((a) => a.id)
              .toSet();
          isCorrect =
              selected.isNotEmpty &&
              selected.length == correctIds.length &&
              selected.difference(correctIds).isEmpty;
          pickedAnswerId = selected.isNotEmpty ? selected.first : null;
          break;
        case QuestionType.fillInBlank:
        case QuestionType.openEnded:
        case QuestionType.speaking:
          answeredText = _textAnswerByQuestionId[q.id] ?? '';
          break;
        case QuestionType.sentenceReorder:
          final order = _orderAnswerByQuestionId[q.id] ?? [];
          answeredText = order.join(' | ');
          break;
      }

      if (isCorrect) {
        correct += 1;
        switch (q.skill) {
          case Skill.grammar:
            grammarScore += 1;
            break;
          case Skill.vocab:
            vocabScore += 1;
            break;
          case Skill.reading:
            readingScore += 1;
            break;
          case Skill.listening:
            listeningScore += 1;
            break;
        }
      }

      details.add({
        'attemptId': '',
        'userId': '',
        'placementQuestionId': q.id,
        'question': q.stem,
        'placementAnswerId': pickedAnswerId ?? '',
        'answered': answeredText,
        'answerCorrect': q.answers
            .where((a) => a.correct)
            .map((a) => a.answer)
            .join(','),
        'correctAnswer': isCorrect,
        'skill': q.skill.name.toUpperCase(),
      });
    }

    final total = _test!.questions.length;
    final now = DateTime.now().toUtc();
    final startedAt = now.subtract(
      Duration(
        seconds: ((_test?.duration ?? 0) - _remainingSeconds).clamp(
          0,
          _test?.duration ?? 0,
        ),
      ),
    );

    try {
      // 1) Create attempt
      final userId = await _repo.getCurrentUserId();
      // compute estimated level by language and score
      final language = _test!.language; // LanguageTag
      String estimatedLevel;
      if (language == LanguageTag.english) {
        final ratio = correct / (total == 0 ? 1 : total);
        if (ratio >= 0.9)
          estimatedLevel = 'C2';
        else if (ratio >= 0.8)
          estimatedLevel = 'C1';
        else if (ratio >= 0.7)
          estimatedLevel = 'B2';
        else if (ratio >= 0.6)
          estimatedLevel = 'B1';
        else if (ratio >= 0.4)
          estimatedLevel = 'A2';
        else if (ratio >= 0.2)
          estimatedLevel = 'A1';
        else
          estimatedLevel = 'BEGINNER';
      } else if (language == LanguageTag.japanese) {
        final ratio = correct / (total == 0 ? 1 : total);
        if (ratio >= 0.9)
          estimatedLevel = 'N1';
        else if (ratio >= 0.8)
          estimatedLevel = 'N2';
        else if (ratio >= 0.6)
          estimatedLevel = 'N3';
        else if (ratio >= 0.4)
          estimatedLevel = 'N4';
        else
          estimatedLevel = 'N5';
      } else {
        estimatedLevel = _test!.levelTag.name.toUpperCase();
      }
      final attemptReq = {
        'userId': userId,
        'status': 'SUBMITTED',
        'score': correct,
        'estimatedLevel': estimatedLevel,
        'totalQuestions': total,
        'answered': total,
        'correct': correct,
        'startedAt': startedAt.toIso8601String(),
        'finishedAt': now.toIso8601String(),
        'grammarScore': grammarScore,
        'vocabScore': vocabScore,
        'readingScore': readingScore,
        'listeningScore': listeningScore,
      };
      final attemptRes = await _repo.createPlacementAttempt(attemptReq);
      final attemptId =
          attemptRes['id']?.toString() ??
          attemptRes['attemptId']?.toString() ??
          '';

      // 2) Create details per question
      for (final d in details) {
        d['attemptId'] = attemptId;
        d['userId'] = userId ?? '';
        await _repo.createPlacementDetail(d);
      }

      // 3) Update profile (merge existing fields)
      final my = await _repo.getMyProfile();
      final profile = (my['profile'] as Map<String, dynamic>?) ?? my;
      final updatePayload = Map<String, dynamic>.from(profile);
      updatePayload['firstPlacementDone'] = true;
      updatePayload['proficiencyLevel'] = estimatedLevel;
      updatePayload['targetLanguage'] = language.name.toUpperCase();
      await _repo.updateMyProfile(updatePayload);

      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Kết quả bài kiểm tra'),
          content: Text(
            'Ngôn ngữ: ${language.name.toUpperCase()}\nCấp độ ước lượng: $estimatedLevel',
          ),
          actions: [
            TextButton(
              onPressed: () {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) {
                    Navigator.of(context).pop();
                  }
                });
              },
              child: const Text('Về trang chủ'),
            ),
          ],
        ),
      );
      if (!mounted) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.go('/home');
        }
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Nộp bài thất bại: $e')));
    }
  }

  bool _isAnswered(PlacementQuestionResponse q) {
    switch (q.type) {
      case QuestionType.singleChoice:
      case QuestionType.listening:
        return _selectedAnswerIdByQuestionId[q.id] != null;
      case QuestionType.trueFalse:
        return _selectedAnswerIdByQuestionId[q.id] != null ||
            _booleanAnswerByQuestionId[q.id] != null;
      case QuestionType.multiChoice:
        final set = _multiSelectedAnswerIdsByQuestionId[q.id];
        return set != null && set.isNotEmpty;
      case QuestionType.fillInBlank:
      case QuestionType.openEnded:
      case QuestionType.speaking:
        final text = _textAnswerByQuestionId[q.id];
        return text != null && text.trim().isNotEmpty;
      case QuestionType.sentenceReorder:
        final order = _orderAnswerByQuestionId[q.id];
        return order != null && order.isNotEmpty;
    }
  }

  int _answeredCount() {
    if (_test == null) return 0;
    int count = 0;
    for (final q in _test!.questions) {
      if (_isAnswered(q)) count += 1;
    }
    return count;
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _loading
          ? null
          : AppBar(
              backgroundColor: Colors.white,
              elevation: 0,
              centerTitle: false,
              title: Text(
                _test?.title ?? 'Bài kiểm tra',
                style: TextStyle(
                  fontSize: screenWidth * 0.05,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1F2937),
                ),
              ),
              actions: [
                Container(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF111827),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _formatTime(_remainingSeconds),
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: screenWidth * 0.038,
                    ),
                  ),
                ),
              ],
            ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: screenWidth * 0.06,
            vertical: screenHeight * 0.02,
          ),
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : (_test == null)
              ? Center(
                  child: Text(
                    'Không thể tải bài kiểm tra. Vui lòng thử lại.',
                    style: TextStyle(
                      fontSize: screenWidth * 0.04,
                      color: const Color(0xFF1F2937),
                    ),
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if ((_test!.description).isNotEmpty) ...[
                      Text(
                        _test!.description,
                        style: TextStyle(
                          fontSize: screenWidth * 0.038,
                          color: const Color(0xFF6B7280),
                        ),
                        textAlign: TextAlign.left,
                      ),
                      SizedBox(height: screenHeight * 0.015),
                    ],
                    Expanded(
                      child: ListView.separated(
                        itemCount: _test!.questions.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, i) {
                          final q = _test!.questions[i];
                          return _buildTypedQuestionCard(
                            context,
                            q,
                            screenWidth,
                          );
                        },
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.012),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Đã trả lời: ${_answeredCount()}/${_test!.questions.length}',
                          style: TextStyle(
                            fontSize: screenWidth * 0.038,
                            color: const Color(0xFF6B7280),
                          ),
                        ),
                        SizedBox(
                          width: screenWidth * 0.36,
                          height: 48,
                          child: ElevatedButton(
                            onPressed:
                                _answeredCount() == _test!.questions.length
                                ? () => _submit(showConfirm: true)
                                : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF20B2AA),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text('Nộp bài'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildTypedQuestionCard(
    BuildContext context,
    PlacementQuestionResponse q,
    double screenWidth,
  ) {
    Widget optionsSection;
    switch (q.type) {
      case QuestionType.singleChoice:
      case QuestionType.listening:
        optionsSection = Column(
          children: q.answers.map((a) {
            final selectedId = _selectedAnswerIdByQuestionId[q.id];
            return RadioListTile<String>(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: Text(
                a.answer,
                style: TextStyle(
                  fontSize: screenWidth * 0.04,
                  color: const Color(0xFF1F2937),
                ),
              ),
              value: a.id,
              groupValue: selectedId,
              onChanged: (val) {
                if (val == null) return;
                setState(() {
                  _selectedAnswerIdByQuestionId[q.id] = val;
                });
              },
            );
          }).toList(),
        );
        break;
      case QuestionType.trueFalse:
        optionsSection = Column(
          children: [
            RadioListTile<String>(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: Text(
                'Đúng',
                style: TextStyle(
                  fontSize: screenWidth * 0.04,
                  color: const Color(0xFF1F2937),
                ),
              ),
              value: 'true',
              groupValue: _booleanAnswerByQuestionId[q.id],
              onChanged: (val) {
                if (val == null) return;
                setState(() {
                  _booleanAnswerByQuestionId[q.id] = val;
                  // Map to selected answers if server expects answerId (if answers provided)
                  final answer = q.answers.firstWhere(
                    (a) => a.answer.toLowerCase() == 'true',
                    orElse: () => q.answers.isNotEmpty
                        ? q.answers.first
                        : PlacementAnswerResponse(
                            id: 'true',
                            questionId: q.id,
                            answer: 'true',
                            correct: false,
                          ),
                  );
                  _selectedAnswerIdByQuestionId[q.id] = answer.id;
                });
              },
            ),
            RadioListTile<String>(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: Text(
                'Sai',
                style: TextStyle(
                  fontSize: screenWidth * 0.04,
                  color: const Color(0xFF1F2937),
                ),
              ),
              value: 'false',
              groupValue: _booleanAnswerByQuestionId[q.id],
              onChanged: (val) {
                if (val == null) return;
                setState(() {
                  _booleanAnswerByQuestionId[q.id] = val;
                  final answer = q.answers.firstWhere(
                    (a) => a.answer.toLowerCase() == 'false',
                    orElse: () => q.answers.isNotEmpty
                        ? q.answers.first
                        : PlacementAnswerResponse(
                            id: 'false',
                            questionId: q.id,
                            answer: 'false',
                            correct: false,
                          ),
                  );
                  _selectedAnswerIdByQuestionId[q.id] = answer.id;
                });
              },
            ),
          ],
        );
        break;
      case QuestionType.multiChoice:
        final selected =
            _multiSelectedAnswerIdsByQuestionId[q.id] ?? <String>{};
        optionsSection = Column(
          children: q.answers.map((a) {
            final isChecked = selected.contains(a.id);
            return CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: Text(
                a.answer,
                style: TextStyle(
                  fontSize: screenWidth * 0.04,
                  color: const Color(0xFF1F2937),
                ),
              ),
              value: isChecked,
              onChanged: (val) {
                setState(() {
                  final set =
                      _multiSelectedAnswerIdsByQuestionId[q.id] ?? <String>{};
                  if (val == true) {
                    set.add(a.id);
                  } else {
                    set.remove(a.id);
                  }
                  _multiSelectedAnswerIdsByQuestionId[q.id] = set;
                });
              },
              controlAffinity: ListTileControlAffinity.leading,
            );
          }).toList(),
        );
        break;
      case QuestionType.fillInBlank:
      case QuestionType.openEnded:
      case QuestionType.speaking:
        optionsSection = TextField(
          minLines: q.type == QuestionType.openEnded ? 3 : 1,
          maxLines: q.type == QuestionType.openEnded ? 6 : 1,
          decoration: const InputDecoration(
            hintText: 'Nhập câu trả lời...',
            border: OutlineInputBorder(),
            isDense: true,
          ),
          onChanged: (val) {
            setState(() {
              _textAnswerByQuestionId[q.id] = val;
            });
          },
        );
        break;
      case QuestionType.sentenceReorder:
        // Simple placeholder: show answers as reorderable chips (static for now)
        final items =
            _orderAnswerByQuestionId[q.id] ??
            q.answers.map((e) => e.answer).toList();
        optionsSection = Wrap(
          spacing: 8,
          runSpacing: 8,
          children: items
              .map(
                (t) => Chip(
                  label: Text(t),
                  backgroundColor: const Color(0xFFF3F4F6),
                ),
              )
              .toList(),
        );
        break;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              q.stem,
              style: TextStyle(
                fontSize: screenWidth * 0.045,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF1F2937),
              ),
            ),
            if (q.mediaUrl.isNotEmpty) ...[
              const SizedBox(height: 8),
              _QuestionMedia(url: q.mediaUrl),
            ],
            const SizedBox(height: 8),
            optionsSection,
            if (q.explanation.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'Giải thích: ${q.explanation}',
                style: TextStyle(
                  fontSize: screenWidth * 0.035,
                  color: const Color(0xFF6B7280),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

class _QuestionMedia extends StatefulWidget {
  final String url;
  const _QuestionMedia({required this.url});

  @override
  State<_QuestionMedia> createState() => _QuestionMediaState();
}

class _QuestionMediaState extends State<_QuestionMedia> {
  VideoPlayerController? _videoController;
  Future<void>? _initializeVideo;
  AudioPlayer? _audioPlayer;
  PlayerState _audioState = PlayerState.stopped;

  String get _resolvedUrl {
    return UrlUtils.convertToLanUrl(widget.url);
  }

  bool get _isImage {
    final lower = widget.url.toLowerCase();
    return lower.endsWith('.png') ||
        lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg') ||
        lower.endsWith('.gif') ||
        lower.endsWith('.webp');
  }

  bool get _isAudio {
    final lower = widget.url.toLowerCase();
    return lower.endsWith('.mp3') ||
        lower.endsWith('.wav') ||
        lower.endsWith('.aac') ||
        lower.endsWith('.m4a') ||
        lower.endsWith('.ogg');
  }

  bool get _isVideo {
    final lower = widget.url.toLowerCase();
    return lower.endsWith('.mp4') ||
        lower.endsWith('.webm') ||
        lower.endsWith('.mov') ||
        lower.endsWith('.mkv');
  }

  @override
  void initState() {
    super.initState();
    if (_isVideo) {
      _videoController = VideoPlayerController.networkUrl(
        Uri.parse(_resolvedUrl),
      );
      _initializeVideo = _videoController!.initialize();
    } else if (_isAudio) {
      _audioPlayer = AudioPlayer();
      _audioPlayer!.onPlayerStateChanged.listen((s) {
        if (!mounted) return;
        setState(() {
          _audioState = s;
        });
      });
    }
  }

  @override
  void dispose() {
    _videoController?.dispose();
    _audioPlayer?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isImage) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          _resolvedUrl,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            height: 120,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text('Không tải được ảnh'),
          ),
        ),
      );
    }
    if (_isVideo) {
      return FutureBuilder<void>(
        future: _initializeVideo,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const SizedBox(
              height: 180,
              child: Center(child: CircularProgressIndicator()),
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: _videoController!.value.aspectRatio,
                child: VideoPlayer(_videoController!),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  IconButton(
                    onPressed: () {
                      if (_videoController!.value.isPlaying) {
                        _videoController!.pause();
                      } else {
                        _videoController!.play();
                      }
                      setState(() {});
                    },
                    icon: Icon(
                      _videoController!.value.isPlaying
                          ? Icons.pause_circle_filled
                          : Icons.play_circle_fill,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: VideoProgressIndicator(
                      _videoController!,
                      allowScrubbing: true,
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      );
    }
    if (_isAudio) {
      final isPlaying = _audioState == PlayerState.playing;
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Row(
          children: [
            IconButton(
              onPressed: () async {
                if (isPlaying) {
                  await _audioPlayer!.pause();
                } else {
                  await _audioPlayer!.play(UrlSource(_resolvedUrl));
                }
              },
              icon: Icon(
                isPlaying ? Icons.pause_circle_filled : Icons.play_circle_fill,
              ),
            ),
            const SizedBox(width: 8),
            const Text('Audio'),
          ],
        ),
      );
    }
    return const SizedBox.shrink();
  }
}
