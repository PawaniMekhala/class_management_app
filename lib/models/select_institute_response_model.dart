class SelectInstituteResponseModel {
  final String accessToken;
  final String refreshToken;
  final String expiresAt;
  final bool mustChangePassword;

  SelectInstituteResponseModel({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresAt,
    required this.mustChangePassword,
  });

  factory SelectInstituteResponseModel.fromJson(Map<String, dynamic> json) {
    return SelectInstituteResponseModel(
      accessToken: json['accessToken'] as String,
      refreshToken: json['refreshToken'] as String,
      expiresAt: json['expiresAt'] as String,
      mustChangePassword: json['mustChangePassword'] == true,
    );
  }
}
