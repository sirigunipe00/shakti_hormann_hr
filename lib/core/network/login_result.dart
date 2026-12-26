class LoginResult {
  const LoginResult({
    required this.fullName,
    this.apiKey,
    this.apiSecret,
    this.sid,
  });

  final String fullName;
  final String? apiKey;
  final String? apiSecret;
  final String? sid;

  bool get hasKeys =>
      apiKey != null &&
      apiKey!.isNotEmpty &&
      apiSecret != null &&
      apiSecret!.isNotEmpty;
}
