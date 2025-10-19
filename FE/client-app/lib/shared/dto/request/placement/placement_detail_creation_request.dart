import 'package:json_annotation/json_annotation.dart';
import '../../response/placement/placement_enums.dart';
import 'placement_enum_converters.dart';

part 'placement_detail_creation_request.g.dart';

@JsonSerializable()
class PlacementDetailCreationRequest {
  final String attemptId;
  final String userId;
  final String placementQuestionId;
  final String question;
  final String placementAnswerId;
  final String answered;
  final String answerCorrect;
  final bool correctAnswer;
  @JsonKey(
    fromJson: skillFromString,
    toJson: PlacementEnumConverters.skillToString,
  )
  final Skill skill;

  PlacementDetailCreationRequest({
    required this.attemptId,
    required this.userId,
    required this.placementQuestionId,
    required this.question,
    required this.placementAnswerId,
    required this.answered,
    required this.answerCorrect,
    required this.correctAnswer,
    required this.skill,
  });

  factory PlacementDetailCreationRequest.fromJson(Map<String, dynamic> json) =>
      _$PlacementDetailCreationRequestFromJson(json);
  Map<String, dynamic> toJson() => _$PlacementDetailCreationRequestToJson(this);
}
