// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'exam_detail_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExamDetailResponse _$ExamDetailResponseFromJson(Map<String, dynamic> json) =>
    ExamDetailResponse(
      id: json['id'] as String,
      title: json['title'] as String?,
      description: json['description'] as String?,
      duration: (json['duration'] as num?)?.toInt(),
      levelTag: json['levelTag'] as String?,
      language: json['language'] as String?,
      placementType: json['placementType'] as String?,
      createdAt: json['createdAt'] as String?,
      updatedAt: json['updatedAt'] as String?,
      questions: (json['questions'] as List<dynamic>?)
          ?.map((e) => Question.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$ExamDetailResponseToJson(ExamDetailResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'description': instance.description,
      'duration': instance.duration,
      'levelTag': instance.levelTag,
      'language': instance.language,
      'placementType': instance.placementType,
      'createdAt': instance.createdAt,
      'updatedAt': instance.updatedAt,
      'questions': instance.questions,
    };

Question _$QuestionFromJson(Map<String, dynamic> json) => Question(
  id: json['id'] as String,
  placementId: json['placementId'] as String?,
  skill: json['skill'] as String?,
  type: json['type'] as String?,
  difficulty: json['difficulty'] as String?,
  stem: json['stem'] as String?,
  explanation: json['explanation'] as String?,
  mediaUrl: json['mediaUrl'] as String?,
  createdAt: json['createdAt'] as String?,
  updatedAt: json['updatedAt'] as String?,
  answers: (json['answers'] as List<dynamic>?)
      ?.map((e) => Answer.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$QuestionToJson(Question instance) => <String, dynamic>{
  'id': instance.id,
  'placementId': instance.placementId,
  'skill': instance.skill,
  'type': instance.type,
  'difficulty': instance.difficulty,
  'stem': instance.stem,
  'explanation': instance.explanation,
  'mediaUrl': instance.mediaUrl,
  'createdAt': instance.createdAt,
  'updatedAt': instance.updatedAt,
  'answers': instance.answers,
};

Answer _$AnswerFromJson(Map<String, dynamic> json) => Answer(
  id: json['id'] as String,
  questionId: json['questionId'] as String?,
  answer: json['answer'] as String?,
  correct: json['correct'] as bool?,
  createdAt: json['createdAt'] as String?,
  updatedAt: json['updatedAt'] as String?,
);

Map<String, dynamic> _$AnswerToJson(Answer instance) => <String, dynamic>{
  'id': instance.id,
  'questionId': instance.questionId,
  'answer': instance.answer,
  'correct': instance.correct,
  'createdAt': instance.createdAt,
  'updatedAt': instance.updatedAt,
};
