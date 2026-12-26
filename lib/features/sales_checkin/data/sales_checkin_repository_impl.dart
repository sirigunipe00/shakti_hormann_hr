import 'dart:convert';

import '../../../core/network/frappe_client.dart';
import '../../auth/domain/entities/session_user.dart';
import '../domain/sales_checkin_repository.dart';

class SalesCheckinRepositoryImpl implements SalesCheckinRepository {
  SalesCheckinRepositoryImpl(this._client);

  final FrappeClient _client;

  @override
  Future<String> createCheckin({
    required SessionUser user,
    required String logType,
    required String time,
    required double latitude,
    required double longitude,
    String? photoPath,
  }) async {
    final doc = await _client.createDoc('Employee Checkin', {
      'employee': user.employeeId,
      'employee_name': user.employeeName,
      'log_type': logType,
      'time': time,
      'latitude': latitude,
      'longitude': longitude,
      'geolocation': jsonEncode({
        'type': 'FeatureCollection',
        'features': [
          {
            'type': 'Feature',
            'properties': <String, dynamic>{},
            'geometry': {
              'type': 'Point',
              'coordinates': [longitude, latitude],
            },
          },
        ],
      }),
    });
    final name = '${doc['name'] ?? ''}';
    if (photoPath != null && photoPath.isNotEmpty && name.isNotEmpty) {
      try {
        await _client.uploadFile(
          path: photoPath,
          doctype: 'Employee Checkin',
          docname: name,
        );
      } catch (_) {
        // Employee Checkin has no photo field; keep the saved check-in.
      }
    }
    return name;
  }
}
