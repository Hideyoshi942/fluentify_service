import 'package:json_annotation/json_annotation.dart';
import 'answer_response.dart';

part 'question_response.g.dart';

@JsonSerializable()
class QuestionResponse {
  final String id;
  final int orderIndex;
  final String type;
  final String? exerciseId;
  final String questionText;
  final String? metadataJson;
  final int? scoreWeight;
  final List<AnswerResponse> answers;

  const QuestionResponse({
    required this.id,
    required this.orderIndex,
    required this.type,
    this.exerciseId,
    required this.questionText,
    this.metadataJson,
    this.scoreWeight,
    required this.answers,
  });

  factory QuestionResponse.fromJson(Map<String, dynamic> json) =>
      _$QuestionResponseFromJson(json);

  Map<String, dynamic> toJson() => _$QuestionResponseToJson(this);
}
