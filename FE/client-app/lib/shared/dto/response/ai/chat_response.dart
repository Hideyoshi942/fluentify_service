import 'package:json_annotation/json_annotation.dart';

part 'chat_response.g.dart';

@JsonSerializable()
class ChatResponse {
  final int code;
  final ChatResult result;

  const ChatResponse({required this.code, required this.result});

  factory ChatResponse.fromJson(Map<String, dynamic> json) =>
      _$ChatResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ChatResponseToJson(this);
}

@JsonSerializable()
class ChatResult {
  final String message;

  const ChatResult({required this.message});

  factory ChatResult.fromJson(Map<String, dynamic> json) =>
      _$ChatResultFromJson(json);

  Map<String, dynamic> toJson() => _$ChatResultToJson(this);
}
