class UserProfileModel {
  final String id;
  final String name;
  final String role;
  final String username;
  final String email;
  final String mobile;
  final String instituteName;
  final String? googleEmail;
  final String? photoUrl;
  final String? profileImagePath;

  static String? _resolveProfileImageUrl(String? path) {
    if (path == null || path.trim().isEmpty) {
      return null;
    }

    final imagePath = path.trim();

    // Already a complete URL.
    final uri = Uri.tryParse(imagePath);

    if (uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.hasAuthority) {
      return imagePath;
    }

    // Relative image path.
    // TO DO: Confirm the public image base URL with backend developer.
    return null;
  }

  const UserProfileModel({
    required this.id,
    required this.name,
    required this.role,
    required this.username,
    required this.email,
    required this.mobile,
    required this.instituteName,
    this.googleEmail,
    this.photoUrl,
    this.profileImagePath,
  });

  bool get isStudent => role.toLowerCase() == 'student';

  UserProfileModel copyWith({String? photoUrl}) {
    return UserProfileModel(
      id: id,
      name: name,
      role: role,
      username: username,
      email: email,
      mobile: mobile,
      instituteName: instituteName,
      googleEmail: googleEmail,
      photoUrl: photoUrl,
      profileImagePath: profileImagePath,
    );
  }

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    final account = Map<String, dynamic>.from(json['account'] as Map);

    final access = Map<String, dynamic>.from(json['access'] as Map);

    return UserProfileModel(
      id: account['id']?.toString() ?? '',
      name: account['fullName']?.toString() ?? '',
      username: account['username']?.toString() ?? '',
      email: account['email']?.toString() ?? '',
      mobile: account['mobile']?.toString() ?? '',
      role:
          access['roleName']?.toString() ??
          access['accessType']?.toString() ??
          '',
      instituteName: access['instituteName']?.toString() ?? '',
      googleEmail: null,
      photoUrl: _resolveProfileImageUrl(
        account['profileImagePath']?.toString(),
      ),
      profileImagePath: account['profileImagePath']?.toString(),
    );
  }
}
