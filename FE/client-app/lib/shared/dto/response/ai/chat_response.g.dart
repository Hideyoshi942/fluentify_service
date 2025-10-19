// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChatResponse _$ChatResponseFromJson(Map<String, dynamic> json) => ChatResponse(
  code: (json['code'] as num).toInt(),
  result: ChatResult.fromJson(json['result'] as Map<String, dynamic>),
);

Map<String, dynamic> _$ChatResponseToJson(ChatResponse instance) =>
    <String, dynamic>{'code': instance.code, 'result': instance.result};

ChatResult _$ChatResultFromJson(Map<String, dynamic> json) =>
    ChatResult(message: json['message'] as String);

Map<String, dynamic> _$ChatResultToJson(ChatResult instance) =>
    <String, dynamic>{'message': instance.message};
