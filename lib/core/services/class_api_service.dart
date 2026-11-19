import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

import '../../models/class_api_model.dart';

import '../../models/class_model.dart';
import '../mappers/class_mapper.dart';
import '../config/api_config.dart';
import 'token_storage_service.dart';

class ClassApiService {
  final TokenStorageService _tokenStorage = TokenStorageService();

  Future<List<InstituteClass>> getClasses({
    String? search,
    String? status,
    String? category,
    String? subjectId,
    String? teacherId,
  }) async {
    final token = await _tokenStorage.getAccessToken();

    final uri = Uri.parse(ApiConfig.classGetAll).replace(
      queryParameters: {
        if (search != null && search.isNotEmpty) 'search': search,
        if (status != null && status.isNotEmpty) 'status': status,
        if (category != null && category.isNotEmpty) 'category': category,
        if (subjectId != null && subjectId.isNotEmpty) 'subjectId': subjectId,
        if (teacherId != null && teacherId.isNotEmpty) 'teacherId': teacherId,
      },
    );

    final response = await http.get(
      uri,
      headers: {'Authorization': 'Bearer $token'},
    );

    debugPrint('========== CLASS GET ALL ==========');
    debugPrint('HTTP Status: ${response.statusCode}');
    debugPrint(response.body);

    if (response.statusCode != 200) {
      throw Exception('Unable to load classes');
    }

    final body = jsonDecode(response.body);

    final List list = body['data']['data'];

    return list.map((json) {
      final apiModel = ClassApiModel.fromJson(json);

      return ClassMapper.fromApi(apiModel);
    }).toList();
  }
}
