import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../models/master_subject_model.dart';
import '../config/api_config.dart';
import 'token_storage_service.dart';

class MasterSubjectService {
  final TokenStorageService _tokenStorage = TokenStorageService();

  Future<List<MasterSubjectModel>> getMasterSubjects() async {
    final token = await _tokenStorage.getAccessToken();

    if (token == null || token.isEmpty) {
      throw Exception('Session expired.');
    }

    final response = await http.get(
      Uri.parse(ApiConfig.masterSubjects),
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    );

    if (response.statusCode != 200) {
      throw Exception("Failed to load master subjects");
    }

    final decoded = jsonDecode(response.body);

    if (decoded['isSuccess'] != true) {
      throw Exception(decoded['message']);
    }

    final list = decoded['data']['data'] as List;

    return list.map((e) => MasterSubjectModel.fromJson(e)).toList();
  }
}
