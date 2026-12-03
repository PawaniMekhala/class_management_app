import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../models/notice_model.dart';
import '../config/api_config.dart';
import 'token_storage_service.dart';
import '../../models/dashboard_session_model.dart';
import '../../models/dashboard_stat_model.dart';

class DashboardService {
  final TokenStorageService _tokenStorage = TokenStorageService();

  Future<
    ({
      Map<String, List<DashboardStatModel>> stats,
      List<NoticeModel> notices,
      List<DashboardSessionModel> sessions,
    })
  >
  getDashboardData(int instituteId) async {
    try {
      final accessToken = await _tokenStorage.getAccessToken();

      if (accessToken == null || accessToken.isEmpty) {
        throw Exception('Session missing. Please sign in again.');
      }

      final response = await http
          .get(
            Uri.parse(ApiConfig.dashboard),
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $accessToken',
            },
          )
          .timeout(const Duration(seconds: 30));

      debugPrint('========== DASHBOARD API ==========');
      debugPrint('HTTP Status: ${response.statusCode}');

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Invalid Dashboard response.');
      }

      if (response.statusCode < 200 ||
          response.statusCode >= 300 ||
          decoded['isSuccess'] != true) {
        throw Exception(
          decoded['message']?.toString() ?? 'Unable to load Dashboard.',
        );
      }

      final wrapper = decoded['data'];

      if (wrapper is! Map<String, dynamic>) {
        throw Exception('Dashboard response data is missing.');
      }

      final data = wrapper['data'];

      if (data is! Map<String, dynamic>) {
        throw Exception('Dashboard information is missing.');
      }

      // Read dashboard cards.
      final cardsJson = data['cards'];

      if (cardsJson is! List) {
        throw Exception('Dashboard cards are missing.');
      }

      final Map<String, List<DashboardStatModel>> groupedStats = {};

      for (final item in cardsJson) {
        if (item is! Map) continue;

        final card = DashboardStatModel.fromJson(
          Map<String, dynamic>.from(item),
        );

        final group = card.group ?? 'Other';

        groupedStats.putIfAbsent(group, () => []);
        groupedStats[group]!.add(card);
      }

      // Read dashboard alerts.
      final alertsJson = data['alerts'];

      final List<NoticeModel> notices = [];

      if (alertsJson is List) {
        for (final item in alertsJson) {
          if (item is Map) {
            notices.add(NoticeModel.fromJson(Map<String, dynamic>.from(item)));
          }
        }
      }

      // Read today's class sessions.
      final todayJson = data['today'];
      final List<DashboardSessionModel> sessions = [];

      if (todayJson is List) {
        for (final item in todayJson) {
          if (item is Map) {
            sessions.add(
              DashboardSessionModel.fromJson(Map<String, dynamic>.from(item)),
            );
          }
        }
      }

      debugPrint('Dashboard API loaded successfully');
      debugPrint('Number of cards: ${cardsJson.length}');
      debugPrint('Number of alerts: ${notices.length}');
      debugPrint('Today\'s sessions: ${sessions.length}');
      debugPrint('Dashboard groups: ${groupedStats.keys.join(', ')}');

      return (stats: groupedStats, notices: notices, sessions: sessions);
    } on SocketException {
      throw Exception('Unable to connect to the server.');
    } on TimeoutException {
      throw Exception('Dashboard request timed out.');
    } on FormatException {
      throw Exception('Invalid Dashboard JSON response.');
    }
  }
}
