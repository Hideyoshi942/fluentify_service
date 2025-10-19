// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'answer_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AnswerResponse _$AnswerResponseFromJson(Map<String, dynamic> json) =>
    AnswerResponse(
      id: json['id'] as String,
      orderIndex: (json['orderIndex'] as num).toInt(),
      content: json['content'] as String,
      correct: json['correct'] as bool,
      questionId: json['questionId'] as String?,
    );

Map<String, dynamic> _$AnswerResponseToJson(AnswerResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'orderIndex': instance.orderIndex,
      'content': instance.content,
      'correct': instance.correct,
      'questionId': instance.questionId,
    };
