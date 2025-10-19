// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'placement_attempt_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlacementAttemptResponse _$PlacementAttemptResponseFromJson(
  Map<String, dynamic> json,
) => PlacementAttemptResponse(
  id: json['id'] as String,
  userId: json['userId'] as String?,
  placementId: json['placementId'] as String?,
  status: attemptStatusFromString(json['status'] as String?),
  score: (json['score'] as num?)?.toInt(),
  estimatedLevel: levelTagFromString(json['estimatedLevel'] as String?),
  totalQuestions: (json['totalQuestions'] as num?)?.toInt(),
  answered: (json['answered'] as num?)?.toInt(),
  correct: (json['correct'] as num?)?.toInt(),
  startedAt: json['startedAt'] as String?,
  finishedAt: json['finishedAt'] as String?,
  grammarScore: (json['grammarScore'] as num?)?.toInt(),
  vocabScore: (json['vocabScore'] as num?)?.toInt(),
  readingScore: (json['readingScore'] as num?)?.toInt(),
  listeningScore: (json['listeningScore'] as num?)?.toInt(),
  createdAt: json['createdAt'] as String?,
  updatedAt: json['updatedAt'] as String?,
);

Map<String, dynamic> _$PlacementAttemptResponseToJson(
  PlacementAttemptResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'userId': instance.userId,
  'placementId': instance.placementId,
  'status': PlacementEnumConverters.attemptStatusToString(instance.status),
  'score': instance.score,
  'estimatedLevel': PlacementEnumConverters.levelTagToString(
    instance.estimatedLevel,
  ),
  'totalQuestions': instance.totalQuestions,
  'answered': instance.answered,
  'correct': instance.correct,
  'startedAt': instance.startedAt,
  'finishedAt': instance.finishedAt,
  'grammarScore': instance.grammarScore,
  'vocabScore': instance.vocabScore,
  'readingScore': instance.readingScore,
  'listeningScore': instance.listeningScore,
  'createdAt': instance.createdAt,
  'updatedAt': instance.updatedAt,
};
