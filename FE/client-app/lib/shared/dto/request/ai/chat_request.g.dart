// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChatRequest _$ChatRequestFromJson(Map<String, dynamic> json) => ChatRequest(
  context: json['context'] as String,
  message: json['message'] as String,
  conversationId: json['conversationId'] as String,
);

Map<String, dynamic> _$ChatRequestToJson(ChatRequest instance) =>
    <String, dynamic>{
      'context': instance.context,
      'message': instance.message,
      'conversationId': instance.conversationId,
    };
