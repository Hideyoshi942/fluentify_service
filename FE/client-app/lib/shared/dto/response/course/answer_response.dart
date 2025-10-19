import 'package:json_annotation/json_annotation.dart';

part 'answer_response.g.dart';

@JsonSerializable()
class AnswerResponse {
  final String id;
  final int orderIndex;
  final String content;
  final bool correct;
  final String? questionId;

  const AnswerResponse({
    required this.id,
    required this.orderIndex,
    required this.content,
    required this.correct,
    this.questionId,
  });

  factory AnswerResponse.fromJson(Map<String, dynamic> json) =>
      _$AnswerResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AnswerResponseToJson(this);
}
