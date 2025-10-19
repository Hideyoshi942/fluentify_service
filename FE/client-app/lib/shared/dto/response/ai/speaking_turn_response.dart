class SpeakingTurnResponse {
  final String? turnId;
  final String? userText;
  final String? assistantText;
  final String? audioAiUrl;
  final String? audioUserUrl;

  SpeakingTurnResponse({
    this.turnId,
    this.userText,
    this.assistantText,
    this.audioAiUrl,
    this.audioUserUrl,
  });

  factory SpeakingTurnResponse.fromJson(Map<String, dynamic> json) {
    return SpeakingTurnResponse(
      turnId: json['turnId'],
      userText: json['userText'],
      assistantText: json['assistantText'],
      audioAiUrl: json['audioAiUrl'],
      audioUserUrl: json['audioUserUrl'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (turnId != null) 'turnId': turnId,
      if (userText != null) 'userText': userText,
      if (assistantText != null) 'assistantText': assistantText,
      if (audioAiUrl != null) 'audioAiUrl': audioAiUrl,
      if (audioUserUrl != null) 'audioUserUrl': audioUserUrl,
    };
  }
}
