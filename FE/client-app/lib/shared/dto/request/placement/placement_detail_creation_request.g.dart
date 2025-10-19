// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'placement_detail_creation_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlacementDetailCreationRequest _$PlacementDetailCreationRequestFromJson(
  Map<String, dynamic> json,
) => PlacementDetailCreationRequest(
  attemptId: json['attemptId'] as String,
  userId: json['userId'] as String,
  placementQuestionId: json['placementQuestionId'] as String,
  question: json['question'] as String,
  placementAnswerId: json['placementAnswerId'] as String,
  answered: json['answered'] as String,
  answerCorrect: json['answerCorrect'] as String,
  correctAnswer: json['correctAnswer'] as bool,
  skill: skillFromString(json['skill'] as String?),
);

Map<String, dynamic> _$PlacementDetailCreationRequestToJson(
  PlacementDetailCreationRequest instance,
) => <String, dynamic>{
  'attemptId': instance.attemptId,
  'userId': instance.userId,
  'placementQuestionId': instance.placementQuestionId,
  'question': instance.question,
  'placementAnswerId': instance.placementAnswerId,
  'answered': instance.answered,
  'answerCorrect': instance.answerCorrect,
  'correctAnswer': instance.correctAnswer,
  'skill': PlacementEnumConverters.skillToString(instance.skill),
};
