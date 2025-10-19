class RefreshRequest {
  final String token;

  RefreshRequest({required this.token});

  Map<String, dynamic> toJson() {
    return {
      'token': token,
    };
  }

  factory RefreshRequest.fromJson(Map<String, dynamic> json) {
    return RefreshRequest(
      token: json['token'],
    );
  }
}
