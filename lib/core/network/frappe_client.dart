import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/foundation.dart';

import '../config/app_config.dart';
import '../error/app_exception.dart';
import 'api_log_interceptor.dart';
import 'login_result.dart';

class FrappeClient {
  FrappeClient({Dio? dio}) : _dio = dio ?? Dio() {
    _dio.options
      ..baseUrl = AppConfig.baseUrl
      ..connectTimeout = const Duration(seconds: 20)
      ..receiveTimeout = const Duration(seconds: 30)
      ..headers.addAll({
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      });

    if (kDebugMode) {
      _dio.interceptors.add(ApiLogInterceptor());
    }

    if (!kIsWeb) {
      _dio.httpClientAdapter = IOHttpClientAdapter(
        createHttpClient: () {
          final client = HttpClient();
          client.badCertificateCallback = (cert, host, port) {
            return host == AppConfig.uatHost;
          };
          return client;
        },
      );
    }
  }

  final Dio _dio;
  String? _authorization;
  String? _sessionCookie;

  void setToken(String apiKey, String apiSecret) {
    _authorization = 'token $apiKey:$apiSecret';
    _sessionCookie = null;
  }

  void setSessionCookie(String sid) {
    _sessionCookie = 'sid=$sid';
    _authorization = null;
  }

  void clearToken() {
    _authorization = null;
    _sessionCookie = null;
  }

  Options get _options => Options(
        headers: {
          if (_authorization != null) 'Authorization': _authorization,
          if (_sessionCookie != null) 'Cookie': _sessionCookie,
        },
      );

  Future<LoginResult> login(String username, String password) async {
    try {
      final response = await _dio.post<dynamic>(
        '/api/method/login',
        data: {'usr': username, 'pwd': password},
        options: Options(
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
        ),
      );
      final data = response.data;
      final payload = data is Map<String, dynamic>
          ? data
          : data is Map
              ? Map<String, dynamic>.from(data)
              : <String, dynamic>{};
      final keys = _extractKeys(payload);
      final sid = _extractSid(response.headers);
      if ((keys.$1 == null || keys.$2 == null) &&
          (sid == null || sid.isEmpty)) {
        throw const AppException(
            'Login succeeded but no session keys were returned.');
      }
      return LoginResult(
        fullName: '${payload['full_name'] ?? ''}',
        apiKey: keys.$1,
        apiSecret: keys.$2,
        sid: sid,
      );
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      if (status == 401 || status == 403) {
        throw const AppException('Invalid username or password.');
      }
      throw _mapError(error);
    }
  }

  Future<void> logoutRemote() async {
    try {
      await _dio.post<dynamic>(
        '/api/method/logout',
        options: _options,
      );
    } catch (_) {}
  }

  (String?, String?) _extractKeys(Map<String, dynamic> payload) {
    String? read(Map<String, dynamic> source, String key) {
      final value = source[key];
      if (value is String && value.isNotEmpty) return value;
      return null;
    }

    final sources = <Map<String, dynamic>>[payload];
    final message = payload['message'];
    if (message is Map) sources.add(Map<String, dynamic>.from(message));
    final data = payload['data'];
    if (data is Map) sources.add(Map<String, dynamic>.from(data));
    if (message is Map && message['data'] is Map) {
      sources.add(Map<String, dynamic>.from(message['data'] as Map));
    }
    if (message is Map &&
        message['data'] is List &&
        (message['data'] as List).isNotEmpty) {
      final first = (message['data'] as List).first;
      if (first is Map) sources.add(Map<String, dynamic>.from(first));
    }

    String? apiKey;
    String? apiSecret;
    for (final source in sources) {
      apiKey ??= read(source, 'api_key');
      apiSecret ??= read(source, 'api_secret');
    }
    return (apiKey, apiSecret);
  }

  String? _extractSid(Headers headers) {
    final cookies = headers.map['set-cookie'] ?? const <String>[];
    for (final cookie in cookies) {
      final parts = cookie.split(';');
      for (final part in parts) {
        final trimmed = part.trim();
        if (trimmed.startsWith('sid=')) {
          final sid = trimmed.substring(4);
          if (sid.isNotEmpty && sid != 'Guest') return sid;
        }
      }
    }
    return null;
  }

  Future<String> getLoggedUser() async {
    final data = await _get('/api/method/frappe.auth.get_logged_user');
    final message = data['message'];
    if (message is! String || message.isEmpty || message == 'Guest') {
      throw const AppException('Unable to verify the API session.');
    }
    return message;
  }

  Future<List<Map<String, dynamic>>> getList(
    String doctype, {
    List<String>? fields,
    List<List<dynamic>>? filters,
    String? orderBy,
    int limit = 200,
    int start = 0,
  }) async {
    final query = <String, dynamic>{
      'limit_page_length': limit,
      'limit_start': start,
      if (fields != null) 'fields': jsonEncode(fields),
      if (filters != null) 'filters': jsonEncode(filters),
      if (orderBy != null) 'order_by': orderBy,
    };
    final data = await _get(
      '/api/resource/${Uri.encodeComponent(doctype)}',
      query: query,
    );
    final rows = data['data'];
    if (rows is! List) return [];
    return rows
        .whereType<Map>()
        .map((row) => Map<String, dynamic>.from(row))
        .toList();
  }

  Future<List<Map<String, dynamic>>> getAll(
    String doctype, {
    List<String>? fields,
    List<List<dynamic>>? filters,
    String? orderBy,
    int pageLength = 200,
  }) async {
    final all = <Map<String, dynamic>>[];
    var start = 0;
    while (true) {
      final rows = await getList(
        doctype,
        fields: fields,
        filters: filters,
        orderBy: orderBy,
        limit: pageLength,
        start: start,
      );
      all.addAll(rows);
      if (rows.length < pageLength) break;
      start += pageLength;
    }
    return all;
  }

  Future<Map<String, dynamic>> getDoc(String doctype, String name) async {
    final data = await _get(
      '/api/resource/${Uri.encodeComponent(doctype)}/${Uri.encodeComponent(name)}',
    );
    final doc = data['data'];
    if (doc is! Map) {
      throw AppException('$doctype $name was not found.');
    }
    return Map<String, dynamic>.from(doc);
  }

  Future<void> uploadFile({
    required String path,
    required String doctype,
    required String docname,
  }) async {
    final form = FormData.fromMap({
      'file': await MultipartFile.fromFile(path),
      'doctype': doctype,
      'docname': docname,
      'is_private': 1,
      'folder': 'Home/Attachments',
    });
    await _send(
      () => _dio.post(
        '/api/method/upload_file',
        data: form,
        options: Options(
          contentType: Headers.multipartFormDataContentType,
          headers: {
            if (_authorization != null) 'Authorization': _authorization,
            if (_sessionCookie != null) 'Cookie': _sessionCookie,
          },
        ),
      ),
    );
  }

  Future<Map<String, dynamic>> createDoc(
    String doctype,
    Map<String, dynamic> body,
  ) async {
    final data = await _send(
      () => _dio.post(
        '/api/resource/${Uri.encodeComponent(doctype)}',
        data: body,
        options: _options,
      ),
    );
    final doc = data['data'];
    if (doc is! Map) {
      throw AppException('Could not create $doctype.');
    }
    return Map<String, dynamic>.from(doc);
  }

  Future<Map<String, dynamic>> updateDoc(
    String doctype,
    String name,
    Map<String, dynamic> body,
  ) async {
    final data = await _send(
      () => _dio.put(
        '/api/resource/${Uri.encodeComponent(doctype)}/${Uri.encodeComponent(name)}',
        data: body,
        options: _options,
      ),
    );
    final doc = data['data'];
    if (doc is! Map) {
      throw AppException('Could not update $doctype.');
    }
    return Map<String, dynamic>.from(doc);
  }

  Future<dynamic> callMethod(
    String method, {
    Map<String, dynamic>? query,
  }) async {
    final data = await _get('/api/method/$method', query: query);
    return data['message'];
  }

  Future<dynamic> postMethod(
    String method, {
    Map<String, dynamic>? data,
  }) async {
    final response = await _send(
      () => _dio.post(
        '/api/method/$method',
        data: data,
        options: _options,
      ),
    );
    return response['message'];
  }

  Future<void> submitDoc(Map<String, dynamic> doc) async {
    await postMethod('frappe.client.submit', data: {'doc': doc});
  }

  Future<void> deleteDoc(String doctype, String name) async {
    await _send(
      () => _dio.delete(
        '/api/resource/${Uri.encodeComponent(doctype)}/${Uri.encodeComponent(name)}',
        options: _options,
      ),
    );
  }

  Future<List<int>> downloadPdf({
    required String doctype,
    required String name,
  }) async {
    try {
      final response = await _dio.get<List<int>>(
        '/api/method/frappe.utils.print_format.download_pdf',
        queryParameters: {
          'doctype': doctype,
          'name': name,
        },
        options: _options.copyWith(responseType: ResponseType.bytes),
      );
      return response.data ?? <int>[];
    } on DioException catch (error) {
      throw _mapError(error);
    }
  }

  Future<Map<String, dynamic>> _get(
    String path, {
    Map<String, dynamic>? query,
  }) {
    return _send(
      () => _dio.get(path, queryParameters: query, options: _options),
    );
  }

  Future<Map<String, dynamic>> _send(
    Future<Response<dynamic>> Function() request,
  ) async {
    try {
      final response = await request();
      final data = response.data;
      if (data == null || data == '') return <String, dynamic>{};
      if (data is Map<String, dynamic>) return data;
      if (data is Map) return Map<String, dynamic>.from(data);
      throw const AppException('Unexpected response from ERPNext.');
    } on DioException catch (error) {
      throw _mapError(error);
    }
  }

  AppException _mapError(DioException error) {
    final status = error.response?.statusCode;
    final data = error.response?.data;
    if (data is Map) {
      final server = data['_server_messages'];
      if (server is String && server.isNotEmpty) {
        try {
          final decoded = jsonDecode(server);
          if (decoded is List && decoded.isNotEmpty) {
            final first = jsonDecode(decoded.first as String);
            final message = first['message'];
            if (message is String && message.isNotEmpty) {
              return AppException(_stripHtml(message), statusCode: status);
            }
          }
        } catch (_) {}
      }
      final exception =
          data['exception'] ?? data['message'] ?? data['exc_type'];
      if (exception is String && exception.isNotEmpty) {
        return AppException(_stripHtml(exception), statusCode: status);
      }
    }
    if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout) {
      return const AppException('Unable to reach the ERPNext server.');
    }
    if (status == 401 || status == 403) {
      return AppException(
        'You are not permitted to perform this action.',
        statusCode: status,
      );
    }
    return AppException(
      error.message ?? 'Something went wrong while contacting ERPNext.',
      statusCode: status,
    );
  }

  String _stripHtml(String value) {
    return value
        .replaceAll(RegExp(r'<[^>]*>'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}
