class VerifyForgotPasswordCodeRequest {
  final String email;
  final String code;

  VerifyForgotPasswordCodeRequest({
    required this.email,
    required this.code,
  });

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'code': code,
    };
  }

  factory VerifyForgotPasswordCodeRequest.fromJson(Map<String, dynamic> json) {
    return VerifyForgotPasswordCodeRequest(
      email: json['email'],
      code: json['code'],
    );
  }
}
