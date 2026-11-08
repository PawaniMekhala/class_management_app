import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

class ReferenceDataService {
  static const String _baseUrl = 'https://mcleapi.dtl.lk/api/IMS/ReferenceData';

  Future<List<Map<String, dynamic>>> getGrades(String category) async {
    final uri = Uri.parse('$_baseUrl/Grades')
        .replace(queryParameters: {'category': category});

    try {
      final response = await http
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 30));

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Invalid grades response.');
      }

      if (response.statusCode != 200 || decoded['isSuccess'] != true) {
        throw Exception(
          decoded['message']?.toString() ?? 'Unable to load grades.',
        );
      }

      final wrapper = decoded['data'];

      if (wrapper is! Map<String, dynamic> || wrapper['data'] is! List) {
        throw Exception('Invalid grades data.');
      }

      return (wrapper['data'] as List)
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList();
    } on TimeoutException {
      throw Exception('Loading grades timed out.');
    } on FormatException {
      throw Exception('Invalid response from server.');
    }
  }
}
