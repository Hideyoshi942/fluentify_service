class WritingTurnResponse {
  final String id;
  final String? writingId;
  final String? conversationId;
  final String? question;
  final String? userMessage;
  final String? aiMessage;
  final String? imageUrl;
  final DateTime? createdAt;
  final String? score; // supports formats like "8/10"
  final String? level;
  final String? feedback;
  final String? corrections;
  final String? rewritten;

  const WritingTurnResponse({
    required this.id,
    this.writingId,
    this.conversationId,
    this.question,
    this.userMessage,
    this.aiMessage,
    this.imageUrl,
    this.createdAt,
    this.score,
    this.level,
    this.feedback,
    this.corrections,
    this.rewritten,
  });

  factory WritingTurnResponse.fromJson(Map<String, dynamic> json) {
    String id = (json['id'] ?? json['turnId'] ?? '').toString();
    String? writingId = (json['writingId'] ?? json['writing_id'])?.toString();
    String? conversationId = (json['conversationId'] ?? json['conversation_id'])
        ?.toString();
    String? question = (json['question'] ?? json['context'])?.toString();
    String? userMessage =
        (json['userMessage'] ?? json['message'] ?? json['input'])?.toString();
    String? aiMessage = (json['aiMessage'] ?? json['response'] ?? json['reply'])
        ?.toString();
    String? imageUrl = (json['imageUrl'] ?? json['image'])?.toString();
    DateTime? createdAt = _parseDate(
      json['createdAt'] ?? json['created_at'] ?? json['created'],
    );
    String? score = json['score']?.toString();
    String? level = (json['level'] ?? json['grade'])?.toString();
    String? feedback = json['feedback']?.toString();
    String? corrections = json['corrections']?.toString();
    String? rewritten = json['rewritten']?.toString();

    return WritingTurnResponse(
      id: id,
      writingId: writingId,
      conversationId: conversationId,
      question: question,
      userMessage: userMessage,
      aiMessage: aiMessage,
      imageUrl: imageUrl,
      createdAt: createdAt,
      score: score,
      level: level,
      feedback: feedback,
      corrections: corrections,
      rewritten: rewritten,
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
