// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'placement_attempt_update_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlacementAttemptUpdateRequest _$PlacementAttemptUpdateRequestFromJson(
  Map<String, dynamic> json,
) => PlacementAttemptUpdateRequest(
  status: attemptStatusFromString(json['status'] as String?),
  score: (json['score'] as num?)?.toInt(),
  estimatedLevel: levelTagFromString(json['estimatedLevel'] as String?),
  totalQuestions: (json['totalQuestions'] as num?)?.toInt(),
  answered: (json['answered'] as num?)?.toInt(),
  correct: (json['correct'] as num?)?.toInt(),
  finishedAt: json['finishedAt'] as String?,
  grammarScore: (json['grammarScore'] as num?)?.toInt(),
  vocabScore: (json['vocabScore'] as num?)?.toInt(),
  readingScore: (json['readingScore'] as num?)?.toInt(),
  listeningScore: (json['listeningScore'] as num?)?.toInt(),
);

Map<String, dynamic> _$PlacementAttemptUpdateRequestToJson(
  PlacementAttemptUpdateRequest instance,
) => <String, dynamic>{
  'status': PlacementEnumConverters.attemptStatusToString(instance.status),
  'score': instance.score,
  'estimatedLevel': PlacementEnumConverters.levelTagToString(
    instance.estimatedLevel,
  ),
  'totalQuestions': instance.totalQuestions,
  'answered': instance.answered,
  'correct': instance.correct,
  'finishedAt': instance.finishedAt,
  'grammarScore': instance.grammarScore,
  'vocabScore': instance.vocabScore,
  'readingScore': instance.readingScore,
  'listeningScore': instance.listeningScore,
};
