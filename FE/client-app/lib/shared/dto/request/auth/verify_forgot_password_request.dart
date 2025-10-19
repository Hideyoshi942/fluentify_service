class VerifyForgotPasswordRequest {
  final String email;
  final String code;

  VerifyForgotPasswordRequest({
    required this.email,
    required this.code,
  });

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'code': code,
    };
  }

  factory VerifyForgotPasswordRequest.fromJson(Map<String, dynamic> json) {
    return VerifyForgotPasswordRequest(
      email: json['email'],
      code: json['code'],
    );
  }
}
