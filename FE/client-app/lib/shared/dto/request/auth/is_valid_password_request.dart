class IsValidPasswordRequest {
  final String password;

  IsValidPasswordRequest({required this.password});

  factory IsValidPasswordRequest.fromJson(Map<String, dynamic> json) {
    return IsValidPasswordRequest(
      password: json['password'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'password': password,
    };
  }
}

