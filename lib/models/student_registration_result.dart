class StudentRegistrationResult {
  final String id;
  final String username;
  final String? temporaryPassword;
  final bool isExistingAccount;
  final bool smsQueued;
  final String message;

  const StudentRegistrationResult({
    required this.id,
    required this.username,
    required this.temporaryPassword,
    required this.isExistingAccount,
    required this.smsQueued,
    required this.message,
  });

  factory StudentRegistrationResult.fromJson(
    Map<String, dynamic> json, {
    required String message,
  }) {
    return StudentRegistrationResult(
      id: json['id']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      temporaryPassword: json['temporaryPassword']?.toString(),
      isExistingAccount: json['isExistingAccount'] == true,
      smsQueued: json['smsQueued'] == true,
      message: message,
    );
  }
}
