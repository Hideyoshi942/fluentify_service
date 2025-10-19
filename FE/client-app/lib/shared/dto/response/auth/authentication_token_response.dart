class AuthenticationTokenResponse {
  String token;
  DateTime expiryTime;
  String? refreshToken;

  AuthenticationTokenResponse({
    required this.token,
    required this.expiryTime,
    this.refreshToken,
  });

  Map<String, dynamic> toJson() => {
    'token': token,
    'expiryTime': expiryTime,
    if (refreshToken != null) 'refreshToken': refreshToken,
  };

  factory AuthenticationTokenResponse.fromJson(Map<String, dynamic> json) {
    // Handle nested response structure from backend
    Map<String, dynamic> resultData;
    if (json.containsKey('result')) {
      resultData = json['result'];
    } else {
      resultData = json;
    }

    return AuthenticationTokenResponse(
      token: resultData['token'],
      expiryTime: DateTime.parse(resultData['expiryTime']),
      refreshToken: resultData['refreshToken'],
    );
  }
}
