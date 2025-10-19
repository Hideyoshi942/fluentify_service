class UserCreationRequest {
  final String username;
  final String email;
  final String password;
  final String country;

  UserCreationRequest({
    required this.username,
    required this.email,
    required this.password,
    required this.country,
  });

  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'email': email,
      'password': password,
      'country': country,
    };
  }

  factory UserCreationRequest.fromJson(Map<String, dynamic> json) {
    return UserCreationRequest(
      username: json['username'],
      email: json['email'],
      password: json['password'],
      country: json['country'],
    );
  }
}
