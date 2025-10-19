class SpeakingHistoryResponse {
  final String id;
  final String? speakingId;
  final String? conversationId;
  final String? userText;
  final String? assistantText;
  final String? audioAiUrl;
  final String? audioUserUrl;
  final String? typeSpeaking;
  final DateTime? createdAt;

  const SpeakingHistoryResponse({
    required this.id,
    this.speakingId,
    this.conversationId,
    this.userText,
    this.assistantText,
    this.audioAiUrl,
    this.audioUserUrl,
    this.typeSpeaking,
    this.createdAt,
  });

  factory SpeakingHistoryResponse.fromJson(Map<String, dynamic> json) {
    final String id = (json['id'] ?? json['turnId'] ?? '').toString();
    final String? speakingId = (json['speakingId'] ?? json['taskId'])
        ?.toString();
    final String? conversationId = (json['conversationId'] ?? json['convId'])
        ?.toString();
    final String? userText = (json['userText'] ?? json['userMessage'])
        ?.toString();
    final String? assistantText = (json['assistantText'] ?? json['aiMessage'])
        ?.toString();
    final String? audioAiUrl = (json['audioAiUrl'] ?? json['aiAudio'])
        ?.toString();
    final String? audioUserUrl = (json['audioUserUrl'] ?? json['userAudio'])
        ?.toString();
    final DateTime? createdAt = _parseDate(
      json['createdAt'] ?? json['created_at'] ?? json['created'],
    );
    return SpeakingHistoryResponse(
      id: id,
      speakingId: speakingId,
      conversationId: conversationId,
      userText: userText,
      assistantText: assistantText,
      audioAiUrl: audioAiUrl,
      audioUserUrl: audioUserUrl,
      typeSpeaking: json['typeSpeaking']?.toString(),
      createdAt: createdAt,
    );
  }
}

DateTime? _parseDate(dynamic value) {
  try {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is int) {
      final isSeconds = value < 2000000000;
      return DateTime.fromMillisecondsSinceEpoch(
        isSeconds ? value * 1000 : value,
      );
    }
    if (value is String) {
      final parsed = DateTime.tryParse(value);
      if (parsed != null) return parsed;
      final asInt = int.tryParse(value);
      if (asInt != null) return _parseDate(asInt);
    }
  } catch (_) {}
  return null;
}
