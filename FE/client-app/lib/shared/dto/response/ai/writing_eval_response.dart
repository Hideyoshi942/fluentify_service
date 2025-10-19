class WritingEvalResponse {
  final String? score;
  final String? level;
  final String? feedback;
  final String? corrections;
  final String? rewritten;

  WritingEvalResponse({
    this.score,
    this.level,
    this.feedback,
    this.corrections,
    this.rewritten,
  });

  factory WritingEvalResponse.fromJson(Map<String, dynamic> json) {
    return WritingEvalResponse(
      score: json['score'] as String?,
      level: json['level'] as String?,
      feedback: json['feedback'] as String?,
      corrections: json['corrections'] as String?,
      rewritten: json['rewritten'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'score': score,
      'level': level,
      'feedback': feedback,
      'corrections': corrections,
      'rewritten': rewritten,
    };
  }
}
