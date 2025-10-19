// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'placement_attempt_creation_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlacementAttemptCreationRequest _$PlacementAttemptCreationRequestFromJson(
  Map<String, dynamic> json,
) => PlacementAttemptCreationRequest(
  userId: json['userId'] as String,
  status: attemptStatusFromString(json['status'] as String?),
  score: (json['score'] as num).toInt(),
  estimatedLevel: levelTagFromString(json['estimatedLevel'] as String?),
  totalQuestions: (json['totalQuestions'] as num).toInt(),
  answered: (json['answered'] as num).toInt(),
  correct: (json['correct'] as num).toInt(),
  startedAt: json['startedAt'] as String,
  grammarScore: (json['grammarScore'] as num).toInt(),
  vocabScore: (json['vocabScore'] as num).toInt(),
  readingScore: (json['readingScore'] as num).toInt(),
  listeningScore: (json['listeningScore'] as num).toInt(),
);

Map<String, dynamic> _$PlacementAttemptCreationRequestToJson(
  PlacementAttemptCreationRequest instance,
) => <String, dynamic>{
  'userId': instance.userId,
  'status': PlacementEnumConverters.attemptStatusToString(instance.status),
  'score': instance.score,
  'estimatedLevel': PlacementEnumConverters.levelTagToString(
    instance.estimatedLevel,
  ),
  'totalQuestions': instance.totalQuestions,
  'answered': instance.answered,
  'correct': instance.correct,
  'startedAt': instance.startedAt,
  'grammarScore': instance.grammarScore,
  'vocabScore': instance.vocabScore,
  'readingScore': instance.readingScore,
  'listeningScore': instance.listeningScore,
};
