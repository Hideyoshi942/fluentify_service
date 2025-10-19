class IntrospectRequest {
  final String token;

  IntrospectRequest({required this.token});

  Map<String, dynamic> toJson() {
    return {
      'token': token,
    };
  }

  factory IntrospectRequest.fromJson(Map<String, dynamic> json) {
    return IntrospectRequest(
      token: json['token'],
    );
  }
}
