import 'package:json_annotation/json_annotation.dart';
import 'exercise_response.dart';

part 'lesson_response.g.dart';

@JsonSerializable()
class LessonResponse {
  final String id;
  final String title;
  final String content;
  final String? mediaUrl;
  final String orderIndex;
  final int durationSec;
  final String? courseSectionId;
  final List<ExerciseResponse> exercises;

  const LessonResponse({
    required this.id,
    required this.title,
    required this.content,
    this.mediaUrl,
    required this.orderIndex,
    required this.durationSec,
    this.courseSectionId,
    required this.exercises,
  });

  factory LessonResponse.fromJson(Map<String, dynamic> json) =>
      _$LessonResponseFromJson(json);

  Map<String, dynamic> toJson() => _$LessonResponseToJson(this);
}
