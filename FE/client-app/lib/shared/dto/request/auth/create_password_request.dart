class CreatePasswordRequest {
  final String email;
  final String password;
  final String serverAuthCode;

  CreatePasswordRequest({
    required this.email,
    required this.password,
    required this.serverAuthCode,
  });

  factory CreatePasswordRequest.fromJson(Map<String, dynamic> json) {
    return CreatePasswordRequest(
      email: json['email'] ?? '',
      password: json['password'] ?? '',
      serverAuthCode: json['serverAuthCode'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'password': password,
      'serverAuthCode': serverAuthCode,
    };
  }
}

