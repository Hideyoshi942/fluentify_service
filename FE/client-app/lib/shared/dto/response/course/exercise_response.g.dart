// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'exercise_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExerciseResponse _$ExerciseResponseFromJson(Map<String, dynamic> json) =>
    ExerciseResponse(
      id: json['id'] as String,
      lessonId: json['lessonId'] as String?,
      title: json['title'] as String,
      description: json['description'] as String,
      difficulty: json['difficulty'] as String,
      maxScore: (json['maxScore'] as num).toInt(),
      timeLimitSec: (json['timeLimitSec'] as num?)?.toInt(),
      orderIndex: (json['orderIndex'] as num).toInt(),
      questions: (json['questions'] as List<dynamic>)
          .map((e) => QuestionResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$ExerciseResponseToJson(ExerciseResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'lessonId': instance.lessonId,
      'title': instance.title,
      'description': instance.description,
      'difficulty': instance.difficulty,
      'maxScore': instance.maxScore,
      'timeLimitSec': instance.timeLimitSec,
      'orderIndex': instance.orderIndex,
      'questions': instance.questions,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt?.toIso8601String(),
    };
