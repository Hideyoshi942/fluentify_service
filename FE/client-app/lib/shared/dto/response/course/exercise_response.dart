import 'package:json_annotation/json_annotation.dart';
import 'question_response.dart';

part 'exercise_response.g.dart';

@JsonSerializable()
class ExerciseResponse {
  final String id;
  final String? lessonId;
  final String title;
  final String description;
  final String difficulty;
  final int maxScore;
  final int? timeLimitSec;
  final int orderIndex;
  final List<QuestionResponse> questions;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const ExerciseResponse({
    required this.id,
    this.lessonId,
    required this.title,
    required this.description,
    required this.difficulty,
    required this.maxScore,
    this.timeLimitSec,
    required this.orderIndex,
    required this.questions,
    required this.createdAt,
    this.updatedAt,
  });

  factory ExerciseResponse.fromJson(Map<String, dynamic> json) =>
      _$ExerciseResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ExerciseResponseToJson(this);
}
