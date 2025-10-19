// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'question_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

QuestionResponse _$QuestionResponseFromJson(Map<String, dynamic> json) =>
    QuestionResponse(
      id: json['id'] as String,
      orderIndex: (json['orderIndex'] as num).toInt(),
      type: json['type'] as String,
      exerciseId: json['exerciseId'] as String?,
      questionText: json['questionText'] as String,
      metadataJson: json['metadataJson'] as String?,
      scoreWeight: (json['scoreWeight'] as num?)?.toInt(),
      answers: (json['answers'] as List<dynamic>)
          .map((e) => AnswerResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$QuestionResponseToJson(QuestionResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'orderIndex': instance.orderIndex,
      'type': instance.type,
      'exerciseId': instance.exerciseId,
      'questionText': instance.questionText,
      'metadataJson': instance.metadataJson,
      'scoreWeight': instance.scoreWeight,
      'answers': instance.answers,
    };
