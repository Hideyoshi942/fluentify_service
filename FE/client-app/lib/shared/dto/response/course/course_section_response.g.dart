// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'course_section_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CourseSectionResponse _$CourseSectionResponseFromJson(
  Map<String, dynamic> json,
) => CourseSectionResponse(
  id: json['id'] as String,
  courseId: json['courseId'] as String?,
  title: json['title'] as String,
  orderIndex: json['orderIndex'] as String,
  lessons: (json['lessons'] as List<dynamic>)
      .map((e) => LessonResponse.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$CourseSectionResponseToJson(
  CourseSectionResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'courseId': instance.courseId,
  'title': instance.title,
  'orderIndex': instance.orderIndex,
  'lessons': instance.lessons,
};
