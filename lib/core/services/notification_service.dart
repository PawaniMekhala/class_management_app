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

    if (decoded is List) {
      notificationData = decoded;
    } else if (decoded is Map<String, dynamic>) {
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
        ? data['data'] is Map
              ? data['data']['count']
              : data['count']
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
