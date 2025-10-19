import 'placement_enums.dart';

class PlacementAnswerResponse {
  final String id;
  final String questionId;
  final String answer;
  final bool correct;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  PlacementAnswerResponse({
    required this.id,
    required this.questionId,
    required this.answer,
    required this.correct,
    this.createdAt,
    this.updatedAt,
  });

  factory PlacementAnswerResponse.fromJson(Map<String, dynamic> json) {
    final data = json.containsKey('result') ? json['result'] : json;
    return PlacementAnswerResponse(
      id: (data['id'] ?? '').toString(),
      questionId: (data['questionId'] ?? '').toString(),
      answer: (data['answer'] ?? '').toString(),
      correct: (data['correct'] as bool?) ?? false,
      createdAt: data['createdAt'] != null
          ? DateTime.tryParse(data['createdAt'])
          : null,
      updatedAt: data['updatedAt'] != null
          ? DateTime.tryParse(data['updatedAt'])
          : null,
    );
  }
}

class PlacementQuestionResponse {
  final String id;
  final String placementId;
  final Skill skill;
  final QuestionType type;
  final ExerciseDifficulty difficulty;
  final String stem;
  final String explanation;
  final String mediaUrl;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<PlacementAnswerResponse> answers;

  PlacementQuestionResponse({
    required this.id,
    required this.placementId,
    required this.skill,
    required this.type,
    required this.difficulty,
    required this.stem,
    required this.explanation,
    required this.mediaUrl,
    this.createdAt,
    this.updatedAt,
    required this.answers,
  });

  factory PlacementQuestionResponse.fromJson(Map<String, dynamic> json) {
    final data = json.containsKey('result') ? json['result'] : json;
    final answersJson = (data['answers'] as List?) ?? [];
    return PlacementQuestionResponse(
      id: (data['id'] ?? '').toString(),
      placementId: (data['placementId'] ?? '').toString(),
      skill: skillFromString(data['skill'] as String?),
      type: questionTypeFromString(data['type'] as String?),
      difficulty: difficultyFromString(data['difficulty'] as String?),
      stem: (data['stem'] ?? '').toString(),
      explanation: (data['explanation'] ?? '').toString(),
      mediaUrl: (data['mediaUrl'] ?? '').toString(),
      createdAt: data['createdAt'] != null
          ? DateTime.tryParse(data['createdAt'])
          : null,
      updatedAt: data['updatedAt'] != null
          ? DateTime.tryParse(data['updatedAt'])
          : null,
      answers: answersJson
          .map(
            (e) => PlacementAnswerResponse.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    );
  }
}

class PlacementResponse {
  final String id;
  final String title;
  final String description;
  final int duration;
  final LevelTag levelTag;
  final LanguageTag language;
  final PlacementType placementType;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<PlacementQuestionResponse> questions;

  PlacementResponse({
    required this.id,
    required this.title,
    required this.description,
    required this.duration,
    required this.levelTag,
    required this.language,
    required this.placementType,
    this.createdAt,
    this.updatedAt,
    required this.questions,
  });

  factory PlacementResponse.fromJson(Map<String, dynamic> json) {
    final data = json.containsKey('result') ? json['result'] : json;
    final questionsJson = (data['questions'] as List?) ?? [];
    return PlacementResponse(
      id: (data['id'] ?? '').toString(),
      title: (data['title'] ?? '').toString(),
      description: (data['description'] ?? '').toString(),
      duration: (data['duration'] as int?) ?? 0,
      levelTag: levelTagFromString(data['levelTag'] as String?),
      language: languageFromString(data['language'] as String?),
      placementType: placementTypeFromString(data['placementType'] as String?),
      createdAt: data['createdAt'] != null
          ? DateTime.tryParse(data['createdAt'])
          : null,
      updatedAt: data['updatedAt'] != null
          ? DateTime.tryParse(data['updatedAt'])
          : null,
      questions: questionsJson
          .map(
            (e) =>
                PlacementQuestionResponse.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    );
  }
}
