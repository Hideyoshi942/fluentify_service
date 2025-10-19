// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lesson_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LessonResponse _$LessonResponseFromJson(Map<String, dynamic> json) =>
    LessonResponse(
      id: json['id'] as String,
      title: json['title'] as String,
      content: json['content'] as String,
      mediaUrl: json['mediaUrl'] as String?,
      orderIndex: json['orderIndex'] as String,
      durationSec: (json['durationSec'] as num).toInt(),
      courseSectionId: json['courseSectionId'] as String?,
      exercises: (json['exercises'] as List<dynamic>)
          .map((e) => ExerciseResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$LessonResponseToJson(LessonResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'content': instance.content,
      'mediaUrl': instance.mediaUrl,
      'orderIndex': instance.orderIndex,
      'durationSec': instance.durationSec,
      'courseSectionId': instance.courseSectionId,
      'exercises': instance.exercises,
    };
