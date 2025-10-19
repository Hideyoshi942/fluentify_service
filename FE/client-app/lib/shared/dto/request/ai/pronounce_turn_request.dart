class PronounceTurnRequest {
  final String conversationId;
  final String? context;
  final String? expectedLanguage;

  PronounceTurnRequest({
    required this.conversationId,
    this.context,
    this.expectedLanguage,
  });

  Map<String, dynamic> toJson() {
    return {
      'conversationId': conversationId,
      if (context != null) 'context': context,
      if (expectedLanguage != null) 'expectedLanguage': expectedLanguage,
    };
  }
}
