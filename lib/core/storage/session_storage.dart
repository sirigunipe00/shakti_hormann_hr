import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SessionCredentials {
  const SessionCredentials({
    this.apiKey,
    this.apiSecret,
    this.sid,
    this.username,
  });

  final String? apiKey;
  final String? apiSecret;
  final String? sid;
  final String? username;

  bool get hasKeys =>
      apiKey != null &&
      apiKey!.isNotEmpty &&
      apiSecret != null &&
      apiSecret!.isNotEmpty;

  bool get hasSession => hasKeys || (sid != null && sid!.isNotEmpty);
}

class SessionStorage {
  SessionStorage({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const _keyName = 'frappe_api_key';
  static const _secretName = 'frappe_api_secret';
  static const _sidName = 'frappe_sid';
  static const _userName = 'frappe_username';
  static const _userJson = 'frappe_user';

  final FlutterSecureStorage _storage;

  Future<void> save(SessionCredentials credentials) async {
    await _write(_keyName, credentials.apiKey);
    await _write(_secretName, credentials.apiSecret);
    await _write(_sidName, credentials.sid);
    await _write(_userName, credentials.username);
  }

  Future<void> saveUserJson(Map<String, dynamic> user) async {
    await _storage.write(key: _userJson, value: jsonEncode(user));
  }

  Future<Map<String, dynamic>?> readUserJson() async {
    try {
      final raw = await _storage
          .read(key: _userJson)
          .timeout(const Duration(seconds: 3));
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<SessionCredentials?> read() async {
    try {
      final apiKey = await _storage
          .read(key: _keyName)
          .timeout(const Duration(seconds: 3));
      final apiSecret = await _storage
          .read(key: _secretName)
          .timeout(const Duration(seconds: 3));
      final sid = await _storage
          .read(key: _sidName)
          .timeout(const Duration(seconds: 3));
      final username = await _storage
          .read(key: _userName)
          .timeout(const Duration(seconds: 3));
      final credentials = SessionCredentials(
        apiKey: apiKey,
        apiSecret: apiSecret,
        sid: sid,
        username: username,
      );
      if (!credentials.hasSession) return null;
      return credentials;
    } catch (_) {
      return null;
    }
  }

  Future<void> clear() async {
    try {
      await _storage.delete(key: _keyName);
      await _storage.delete(key: _secretName);
      await _storage.delete(key: _sidName);
      await _storage.delete(key: _userName);
      await _storage.delete(key: _userJson);
    } catch (_) {}
  }

  Future<void> _write(String key, String? value) async {
    if (value == null || value.isEmpty) {
      await _storage.delete(key: key);
      return;
    }
    await _storage.write(key: key, value: value);
  }
}
