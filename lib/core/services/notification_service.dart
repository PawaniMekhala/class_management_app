// import '../../models/app_notification_model.dart';

// class NotificationService {
//   // Temporary in-memory data for UI testing.
//   final List<AppNotificationModel> _notifications = [
//     AppNotificationModel(
//       id: 1,
//       instituteId: 1,
//       title: 'Leave request — Prasad Wijesinghe',
//       message:
//           'Prasad Wijesinghe asks for leave 21 Oct–21 Oct '
//           '(Exam paper marking panel). 1 class affected.',
//       type: 'leave_request',
//       createdAt: DateTime(2026, 10, 4, 21, 49),
//     ),
//     AppNotificationModel(
//       id: 2,
//       instituteId: 1,
//       title: 'Missing tutes — 2027 A/L Combined Maths (Theory)',
//       message:
//           'Prasad Wijesinghe reports missing tutes in '
//           '2027 A/L Combined Maths (Theory).',
//       type: 'missing_tutes',
//       createdAt: DateTime(2026, 10, 4, 20, 30),
//     ),
//   ];

//   Future<List<AppNotificationModel>> getNotifications(int instituteId) async {
//     // TO DO: API INTEGRATION
//     // GET /api/institutes/{instituteId}/notifications

//     await Future.delayed(const Duration(milliseconds: 300));

//     return _notifications
//         .where((notification) => notification.instituteId == instituteId)
//         .toList();
//   }

//   Future<void> markAllAsRead(int instituteId) async {
//     // TO DO: API INTEGRATION
//     // PATCH /api/institutes/{instituteId}/notifications/read-all
//     //
//     // Only update local data after the API confirms success.

//     await Future.delayed(const Duration(milliseconds: 200));

//     for (final notification in _notifications) {
//       if (notification.instituteId == instituteId) {
//         notification.isRead = true;
//       }
//     }
//   }

//   Future<void> markAsRead(int instituteId, int notificationId) async {
//     // TO DO: API INTEGRATION
//     // PATCH /api/institutes/{instituteId}/notifications/{notificationId}/read

//     await Future.delayed(const Duration(milliseconds: 200));

//     for (final notification in _notifications) {
//       if (notification.instituteId == instituteId &&
//           notification.id == notificationId) {
//         notification.isRead = true;
//       }
//     }
//   }
// }

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import 'token_storage_service.dart';
import '../../models/app_notification_model.dart';

class NotificationService {
  final TokenStorageService _tokenStorage = TokenStorageService();

  Future<Map<String, String>> _getHeaders() async {
    final token = await _tokenStorage.getAccessToken();

    if (token == null || token.isEmpty) {
      throw Exception('Session expired. Please sign in again.');
    }

    return {
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };
  }

  // Get institute notifications
  Future<List<AppNotificationModel>> getNotifications({
    bool unreadOnly = false,
  }) async {
    final uri = Uri.parse(ApiConfig.notifications)
        .replace(queryParameters: {'unreadOnly': unreadOnly.toString()});

    final response = await http.get(uri, headers: await _getHeaders());

    debugPrint('========== GET NOTIFICATIONS ==========');
    debugPrint('HTTP Status: ${response.statusCode}');
    debugPrint('Response Body: ${response.body}');

    if (response.statusCode != 200) {
      throw Exception('Failed to load notifications.');
    }

    final decoded = jsonDecode(response.body);

    List<dynamic> notificationData;

    // API documentation: direct JSON array
    if (decoded is List) {
      notificationData = decoded;
    }
    // Also support wrapped API responses
    else if (decoded is Map<String, dynamic>) {
      if (decoded['isSuccess'] == false) {
        throw Exception(decoded['message'] ?? 'Unable to load notifications.');
      }

      final data = decoded['data'];

      if (data is List) {
        notificationData = data;
      } else if (data is Map && data['data'] is List) {
        notificationData = data['data'] as List;
      } else {
        throw Exception('Invalid notification data.');
      }
    } else {
      throw Exception('Invalid notification response.');
    }

    return notificationData.map((json) {
      if (json is! Map<String, dynamic>) {
        throw Exception('Invalid notification item.');
      }

      return AppNotificationModel.fromJson(json);
    }).toList();
  }

  // Get institute unread notification count
  Future<int> getUnreadCount() async {
    final response = await http.get(
      Uri.parse(ApiConfig.unreadCount),
      headers: await _getHeaders(),
    );

    debugPrint('========== GET UNREAD COUNT ==========');
    debugPrint('HTTP Status: ${response.statusCode}');
    debugPrint('Response Body: ${response.body}');

    if (response.statusCode != 200) {
      throw Exception('Failed to load unread notification count.');
    }

    final decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic>) {
      throw Exception('Invalid unread count response.');
    }

    if (decoded['isSuccess'] == false) {
      throw Exception(
        decoded['message'] ?? 'Unable to load unread notification count.',
      );
    }

    final data = decoded['data'];
    final count = data is Map
        ? data['count']
        : data is num
        ? data
        : decoded['count'];

    return int.tryParse(count?.toString() ?? '') ?? 0;
  }

  // Mark selected institute notifications as read
  Future<int> markAsRead(String notificationId) async {
    return _markRead(ids: [notificationId], all: false);
  }

  // Mark all institute notifications as read
  Future<int> markAllAsRead() async {
    return _markRead(ids: [], all: true);
  }

  Future<int> _markRead({required List<String> ids, required bool all}) async {
    final response = await http.post(
      Uri.parse(ApiConfig.markRead),
      headers: await _getHeaders(),
      body: jsonEncode({'ids': ids, 'all': all}),
    );

    debugPrint('========== MARK NOTIFICATIONS READ ==========');
    debugPrint('HTTP Status: ${response.statusCode}');
    debugPrint('Response Body: ${response.body}');

    if (response.statusCode != 200) {
      throw Exception('Failed to mark notifications as read.');
    }

    final decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic>) {
      throw Exception('Invalid mark-read response.');
    }

    if (decoded['isSuccess'] == false) {
      throw Exception(
        decoded['message'] ?? 'Unable to mark notifications as read.',
      );
    }

    final data = decoded['data'];
    final count = data is Map
        ? data['count']
        : data is num
        ? data
        : decoded['count'];

    return int.tryParse(count?.toString() ?? '') ?? 0;
  }
}
