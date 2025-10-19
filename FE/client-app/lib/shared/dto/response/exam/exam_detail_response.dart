import 'package:json_annotation/json_annotation.dart';

part 'exam_detail_response.g.dart';

@JsonSerializable()
class ExamDetailResponse {
  final String id;
  final String? title;
  final String? description;
  final int? duration;
  final String? levelTag;
  final String? language;
  final String? placementType;
  final String? createdAt;
  final String? updatedAt;
  final List<Question>? questions;

  ExamDetailResponse({
    required this.id,
    this.title,
    this.description,
    this.duration,
    this.levelTag,
    this.language,
    this.placementType,
    this.createdAt,
    this.updatedAt,
    this.questions,
  });

  factory ExamDetailResponse.fromJson(Map<String, dynamic> json) =>
      _$ExamDetailResponseFromJson(json);
  Map<String, dynamic> toJson() => _$ExamDetailResponseToJson(this);
}

@JsonSerializable()
class Question {
  final String id;
  final String? placementId;
  final String? skill;
  final String? type;
  final String? difficulty;
  final String? stem;
  final String? explanation;
  final String? mediaUrl;
  final String? createdAt;
  final String? updatedAt;
  final List<Answer>? answers;

  Question({
    required this.id,
    this.placementId,
    this.skill,
    this.type,
    this.difficulty,
    this.stem,
    this.explanation,
    this.mediaUrl,
    this.createdAt,
    this.updatedAt,
    this.answers,
  });

  factory Question.fromJson(Map<String, dynamic> json) =>
      _$QuestionFromJson(json);
  Map<String, dynamic> toJson() => _$QuestionToJson(this);
}

@JsonSerializable()
class Answer {
  final String id;
  final String? questionId;
  final String? answer;
  final bool? correct;
  final String? createdAt;
  final String? updatedAt;

  Answer({
    required this.id,
    this.questionId,
    this.answer,
    this.correct,
    this.createdAt,
    this.updatedAt,
  });

  factory Answer.fromJson(Map<String, dynamic> json) => _$AnswerFromJson(json);
  Map<String, dynamic> toJson() => _$AnswerToJson(this);
}
