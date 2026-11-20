import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

import '../../models/class_detail_model.dart';
import '../../core/config/api_config.dart';
import 'token_storage_service.dart';

class ClassDetailService {
  final TokenStorageService _tokenStorage = TokenStorageService();

  Future<ClassDetailApiModel> getClassById(String classId) async {
    final token = await _tokenStorage.getAccessToken();

    final response = await http.get(
      Uri.parse('${ApiConfig.classGetById}?id=$classId'),
      headers: {'Authorization': 'Bearer $token'},
    );

    debugPrint('========== CLASS GET BY ID ==========');
    debugPrint('HTTP Status: ${response.statusCode}');
    debugPrint(response.body);

    if (response.statusCode != 200) {
      throw Exception('Failed to load class');
    }

    final json = jsonDecode(response.body);

    return ClassDetailApiModel.fromJson(json['data']['data']);
  }
}
