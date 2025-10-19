import 'package:json_annotation/json_annotation.dart';
import '../../response/placement/placement_enums.dart';
import 'placement_enum_converters.dart';

part 'placement_attempt_creation_request.g.dart';

@JsonSerializable()
class PlacementAttemptCreationRequest {
  final String userId;
  @JsonKey(
    fromJson: attemptStatusFromString,
    toJson: PlacementEnumConverters.attemptStatusToString,
  )
  final AttemptStatus status;
  final int score;
  @JsonKey(
    fromJson: levelTagFromString,
    toJson: PlacementEnumConverters.levelTagToString,
  )
  final LevelTag estimatedLevel;
  final int totalQuestions;
  final int answered;
  final int correct;
  @JsonKey(name: 'startedAt')
  final String startedAt;
  final int grammarScore;
  final int vocabScore;
  final int readingScore;
  final int listeningScore;

  PlacementAttemptCreationRequest({
    required this.userId,
    required this.status,
    required this.score,
    required this.estimatedLevel,
    required this.totalQuestions,
    required this.answered,
    required this.correct,
    required this.startedAt,
    required this.grammarScore,
    required this.vocabScore,
    required this.readingScore,
    required this.listeningScore,
  });

  factory PlacementAttemptCreationRequest.fromJson(Map<String, dynamic> json) =>
      _$PlacementAttemptCreationRequestFromJson(json);
  Map<String, dynamic> toJson() =>
      _$PlacementAttemptCreationRequestToJson(this);
}
