class AuthenticationRequest {
    String email;
    String password;
    bool rememberMe;

    AuthenticationRequest({
        required this.email,
        required this.password,
        this.rememberMe = false,
    });

    Map<String, dynamic> toJson() => {
        'email': email,
        'password': password,
        'rememberMe': rememberMe,
    };
}