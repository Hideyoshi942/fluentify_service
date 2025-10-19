import 'package:json_annotation/json_annotation.dart';
import 'course_section_response.dart';

part 'course_response.g.dart';

@JsonSerializable()
class CourseResponse {
  final String id;
  final String? imageUrl; // Có thể null theo response
  final String title;
  final String theme;
  final String description;
  final String language;
  final String level;
  final bool published;
  final DateTime createdAt;
  @JsonKey(defaultValue: <CourseSectionResponse>[])
  final List<CourseSectionResponse> courseSections;

  const CourseResponse({
    required this.id,
    this.imageUrl,
    required this.title,
    required this.theme,
    required this.description,
    required this.language,
    required this.level,
    required this.published,
    required this.createdAt,
    this.courseSections = const <CourseSectionResponse>[],
  });

  factory CourseResponse.fromJson(Map<String, dynamic> json) =>
      _$CourseResponseFromJson(json);

  Map<String, dynamic> toJson() => _$CourseResponseToJson(this);
}
