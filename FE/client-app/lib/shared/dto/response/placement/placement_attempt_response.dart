import 'package:json_annotation/json_annotation.dart';
import '../placement/placement_enums.dart';
import '../../request/placement/placement_enum_converters.dart';

part 'placement_attempt_response.g.dart';

@JsonSerializable()
class PlacementAttemptResponse {
  final String id;
  final String? userId;
  final String? placementId;
  @JsonKey(
    fromJson: attemptStatusFromString,
    toJson: PlacementEnumConverters.attemptStatusToString,
  )
  final AttemptStatus status;
  final int? score;
  @JsonKey(
    fromJson: levelTagFromString,
    toJson: PlacementEnumConverters.levelTagToString,
  )
  final LevelTag? estimatedLevel;
  final int? totalQuestions;
  final int? answered;
  final int? correct;
  final String? startedAt;
  final String? finishedAt;
  final int? grammarScore;
  final int? vocabScore;
  final int? readingScore;
  final int? listeningScore;
  final String? createdAt;
  final String? updatedAt;

  PlacementAttemptResponse({
    required this.id,
    this.userId,
    this.placementId,
    required this.status,
    this.score,
    this.estimatedLevel,
    this.totalQuestions,
    this.answered,
    this.correct,
    this.startedAt,
    this.finishedAt,
    this.grammarScore,
    this.vocabScore,
    this.readingScore,
    this.listeningScore,
    this.createdAt,
    this.updatedAt,
  });

  factory PlacementAttemptResponse.fromJson(Map<String, dynamic> json) =>
      _$PlacementAttemptResponseFromJson(json);
  Map<String, dynamic> toJson() => _$PlacementAttemptResponseToJson(this);
}
