import 'dart:convert';
import 'dart:developer' as developer;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class ApiLogInterceptor extends Interceptor {
  static const _secretKeys = {
    'pwd',
    'password',
    'api_key',
    'api_secret',
    'sid',
    'authorization',
    'cookie',
  };

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    _write('API URL ${options.method} ${options.uri}');
    _write('API BODY ${_format(options.data)}');
    handler.next(options);
  }

  void _write(String message) {
    developer.log(message, name: 'API');
    debugPrint(message);
  }

  String _format(dynamic data) {
    if (data == null) return 'null';
    if (data is List<int>) return '<${data.length} bytes>';
    if (data is FormData) {
      final keys = [
        ...data.fields.map((item) => item.key),
        ...data.files.map((item) => item.key),
      ];
      return 'multipart ${keys.join(', ')}';
    }
    final redacted = _redact(data);
    try {
      return const JsonEncoder.withIndent('  ').convert(redacted);
    } catch (_) {
      return '$redacted';
    }
  }

  dynamic _redact(dynamic value) {
    if (value is Map) {
      return {
        for (final entry in value.entries)
          entry.key: _secretKeys.contains('${entry.key}'.toLowerCase())
              ? '***'
              : _redact(entry.value),
      };
    }
    if (value is List) {
      if (value.length > 32 && value.every((item) => item is int)) {
        return '<${value.length} bytes>';
      }
      return value.map(_redact).toList();
    }
    if (value is String) {
      final trimmed = value.trim();
      if ((trimmed.startsWith('{') && trimmed.endsWith('}')) ||
          (trimmed.startsWith('[') && trimmed.endsWith(']'))) {
        try {
          return _redact(jsonDecode(trimmed));
        } catch (_) {}
      }
    }
    return value;
  }
}
