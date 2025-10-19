import 'package:json_annotation/json_annotation.dart';
import '../../response/placement/placement_enums.dart';
import 'placement_enum_converters.dart';

part 'placement_attempt_update_request.g.dart';

@JsonSerializable()
class PlacementAttemptUpdateRequest {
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
  final String? finishedAt;
  final int? grammarScore;
  final int? vocabScore;
  final int? readingScore;
  final int? listeningScore;

  PlacementAttemptUpdateRequest({
    required this.status,
    this.score,
    this.estimatedLevel,
    this.totalQuestions,
    this.answered,
    this.correct,
    this.finishedAt,
    this.grammarScore,
    this.vocabScore,
    this.readingScore,
    this.listeningScore,
  });

  factory PlacementAttemptUpdateRequest.fromJson(Map<String, dynamic> json) =>
      _$PlacementAttemptUpdateRequestFromJson(json);
  Map<String, dynamic> toJson() => _$PlacementAttemptUpdateRequestToJson(this);
}
