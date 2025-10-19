class SpeakingTurnRequest {
  final String conversationId;
  final String? context;
  final String? expectedLanguage;
  final String? role;

  SpeakingTurnRequest({
    required this.conversationId,
    this.context,
    this.expectedLanguage,
    this.role,
  });

  Map<String, dynamic> toJson() {
    return {
      'conversationId': conversationId,
      if (context != null) 'context': context,
      if (expectedLanguage != null) 'expectedLanguage': expectedLanguage,
      if (role != null) 'role': role,
    };
  }
}
