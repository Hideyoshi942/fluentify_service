class ChatWithImageRequest {
  final String question;
  final String message;
  final String? imagePath;
  final String conversationId;

  ChatWithImageRequest({
    required this.question,
    required this.message,
    this.imagePath,
    required this.conversationId,
  });

  Map<String, dynamic> toJson() {
    return {
      'question': question,
      'message': message,
      'conversationId': conversationId,
    };
  }
}
