class TokenModel {
  final String token;
  final String expiresAt;

  TokenModel({
    required this.token,
    required this.expiresAt,
  });

  factory TokenModel.fromJson(Map<String, dynamic> json) {
    return TokenModel(
      token: json['token'] as String,
      expiresAt: json['expires_at'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'token': token,
      'expires_at': expiresAt,
    };
  }
}
