// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'course_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CourseResponse _$CourseResponseFromJson(Map<String, dynamic> json) =>
    CourseResponse(
      id: json['id'] as String,
      imageUrl: json['imageUrl'] as String?,
      title: json['title'] as String,
      theme: json['theme'] as String,
      description: json['description'] as String,
      language: json['language'] as String,
      level: json['level'] as String,
      published: json['published'] as bool,
      createdAt: DateTime.parse(json['createdAt'] as String),
      courseSections:
          (json['courseSections'] as List<dynamic>?)
              ?.map(
                (e) =>
                    CourseSectionResponse.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          [],
    );

Map<String, dynamic> _$CourseResponseToJson(CourseResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'imageUrl': instance.imageUrl,
      'title': instance.title,
      'theme': instance.theme,
      'description': instance.description,
      'language': instance.language,
      'level': instance.level,
      'published': instance.published,
      'createdAt': instance.createdAt.toIso8601String(),
      'courseSections': instance.courseSections,
    };
