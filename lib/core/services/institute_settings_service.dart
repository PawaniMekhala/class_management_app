import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../services/token_storage_service.dart';
import '../../models/institute_settings_model.dart';

class InstituteSettingsService {
  final TokenStorageService _tokenStorageService = TokenStorageService();

  Future<InstituteSettingsModel> getCurrentInstitute() async {
    final token = await _tokenStorageService.getAccessToken();

    if (token == null || token.isEmpty) {
      throw Exception('User is not authenticated.');
    }

    final response = await http.get(
      Uri.parse(ApiConfig.currentInstitute),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    debugPrint('========== CURRENT INSTITUTE ==========');
    debugPrint('URL: ${ApiConfig.currentInstitute}');
    debugPrint('Status: ${response.statusCode}');
    debugPrint(response.body);
    debugPrint('=======================================');

    final json = jsonDecode(response.body);

    if (response.statusCode != 200 || json['isSuccess'] != true) {
      throw Exception(json['message'] ?? 'Unable to load institute.');
    }

    final data = json['data']['data'];

    return InstituteSettingsModel.fromJson(data);
  }

  Future<void> updateInstitute(InstituteSettingsModel institute) async {
    final token = await _tokenStorageService.getAccessToken();

    if (token == null || token.isEmpty) {
      throw Exception('User is not authenticated.');
    }

    final response = await http.post(
      Uri.parse(ApiConfig.instituteUpdateCurrent),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        "name": institute.name,
        "email": institute.email,
        "contactNo": institute.contactNo,
        "address": institute.address,
        "postalCode": institute.postalCode,
        "districtId": institute.districtId,
        "cityId": institute.cityId,
        "latitude": null,
        "longitude": null,
        "logoPath": null,
        "establishedDate": institute.establishedDate
            ?.toIso8601String()
            .substring(0, 10),
      }),
    );

    debugPrint('========== UPDATE INSTITUTE ==========');
    debugPrint(response.body);
    debugPrint('======================================');

    final json = jsonDecode(response.body);

    if (response.statusCode != 200 || json['isSuccess'] != true) {
      throw Exception(json['message'] ?? 'Unable to update institute');
    }
  }

  Future<Map<String, dynamic>> getSettings() async {
    final token = await _tokenStorageService.getAccessToken();

    if (token == null || token.isEmpty) {
      throw Exception('User is not authenticated.');
    }

    final response = await http.get(
      Uri.parse(ApiConfig.instituteSettings),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    final json = jsonDecode(response.body);

    if (response.statusCode != 200 || json['isSuccess'] != true) {
      throw Exception(json['message'] ?? 'Unable to load institute settings.');
    }

    return Map<String, dynamic>.from(json['data']['data']);
  }

  Future<void> updateSettings({
    required num registrationFee,
    required int lateGraceMinutes,
    required int checkInWindowMinutes,
    required int maxUnpaidEntries,
    required int paymentReminderDaysBefore,
    required bool notifyParentOnCheckIn,
    required bool requireConsentToLinkStudent,
    required num expenseApprovalLimit,
    required num advanceApprovalLimit,
  }) async {
    final token = await _tokenStorageService.getAccessToken();

    if (token == null || token.isEmpty) {
      throw Exception('User is not authenticated.');
    }

    final response = await http.post(
      Uri.parse(ApiConfig.instituteUpdateSettings),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'registrationFee': registrationFee,
        'lateGraceMinutes': lateGraceMinutes,
        'checkInWindowMinutes': checkInWindowMinutes,
        'maxUnpaidEntries': maxUnpaidEntries,
        'paymentReminderDaysBefore': paymentReminderDaysBefore,
        'notifyParentOnCheckIn': notifyParentOnCheckIn,
        'requireConsentToLinkStudent': requireConsentToLinkStudent,
        'expenseApprovalLimit': expenseApprovalLimit,
        'advanceApprovalLimit': advanceApprovalLimit,
      }),
    );

    final json = jsonDecode(response.body);

    if (response.statusCode != 200 || json['isSuccess'] != true) {
      throw Exception(
        json['message'] ?? 'Unable to update institute settings.',
      );
    }
  }
}
