class OutboundAuthenticationMobileRequest {
  final String name;
  final String email;
  final String photoUrl;

  OutboundAuthenticationMobileRequest({
    required this.name,
    required this.email,
    required this.photoUrl,
  });
  
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'photoUrl': photoUrl,
    };
  }
  
  factory OutboundAuthenticationMobileRequest.fromJson(Map<String, dynamic> json) {
    return OutboundAuthenticationMobileRequest(
      name: json['name'],
      email: json['email'],
      photoUrl: json['photoUrl'],
    );
  }
}
