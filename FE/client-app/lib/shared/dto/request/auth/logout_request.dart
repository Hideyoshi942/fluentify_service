class LogoutRequest {
  final String token;

  LogoutRequest({required this.token});

  Map<String, dynamic> toJson() {
    return {'token': token};
  }

  factory LogoutRequest.fromJson(Map<String, dynamic> json) {
    return LogoutRequest(token: json['token']);
  }
}
