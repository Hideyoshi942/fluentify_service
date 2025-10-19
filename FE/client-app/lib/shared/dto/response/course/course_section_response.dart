import 'package:json_annotation/json_annotation.dart';
import 'lesson_response.dart';

part 'course_section_response.g.dart';

@JsonSerializable()
class CourseSectionResponse {
  final String id;
  final String? courseId;
  final String title;
  final String orderIndex;
  final List<LessonResponse> lessons;

  const CourseSectionResponse({
    required this.id,
    this.courseId,
    required this.title,
    required this.orderIndex,
    required this.lessons,
  });

  factory CourseSectionResponse.fromJson(Map<String, dynamic> json) =>
      _$CourseSectionResponseFromJson(json);

  Map<String, dynamic> toJson() => _$CourseSectionResponseToJson(this);
}
