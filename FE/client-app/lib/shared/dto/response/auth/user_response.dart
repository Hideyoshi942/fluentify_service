class UserResponse {
  final String id;
  final String username;
  final String email;
  final bool emailVerified;
  final bool noPassword;
  final String role;

  UserResponse({
    required this.id,
    required this.username,
    required this.email,
    required this.emailVerified,
    required this.noPassword,
    required this.role,
  });

  factory UserResponse.fromJson(Map<String, dynamic> json) {
    // Handle nested response structure from backend
    Map<String, dynamic> resultData;
    if (json.containsKey('result')) {
      resultData = json['result'];
    } else {
      resultData = json;
    }

    return UserResponse(
      id: (resultData['id'] ?? '').toString(),
      username: (resultData['username'] ?? '').toString(),
      email: (resultData['email'] ?? '').toString(),
      emailVerified: (resultData['emailVerified'] as bool?) ?? false,
      noPassword: (resultData['noPassword'] as bool?) ?? false,
      role: (resultData['role'] ?? 'user').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'emailVerified': emailVerified,
      'noPassword': noPassword,
      'role': role,
    };
  }
}
