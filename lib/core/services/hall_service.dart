import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../models/hall_model.dart';
import 'token_storage_service.dart';

class HallService {
  static const String _baseUrl = 'https://mcleapi.dtl.lk/api/IMS/Hall';

  final TokenStorageService _tokenStorage = TokenStorageService();

  Future<Map<String, String>> _headers() async {
    final token = await _tokenStorage.getAccessToken();

    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please log in again.');
    }

    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Map<String, dynamic> _decodeResponse(http.Response response) {
    final Map<String, dynamic> result =
        jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        result['message']?.toString() ?? 'Hall API request failed.',
      );
    }

    if (result['isSuccess'] == false) {
      throw Exception(
        result['message']?.toString() ?? 'Hall API request failed.',
      );
    }

    return result;
  }

  Map<String, dynamic> _getHallData(Map<String, dynamic> response) {
    final data = response['data'];

    if (data is Map<String, dynamic> && data['data'] is Map<String, dynamic>) {
      return data['data'] as Map<String, dynamic>;
    }

    if (data is Map<String, dynamic>) {
      return data;
    }

    throw Exception('Invalid hall data received from the server.');
  }

  Future<List<HallModel>> getHalls(int instituteId) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/GetAll'),
      headers: await _headers(),
    );

    final result = _decodeResponse(response);
    final data = result['data'] as Map<String, dynamic>;
    final hallsJson = data['data'] as List<dynamic>? ?? [];

    return hallsJson
        .map((item) => HallModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<HallModel> getHallById(String hallId) async {
    final uri = Uri.parse('$_baseUrl/GetById')
        .replace(queryParameters: {'id': hallId});

    final response = await http.get(uri, headers: await _headers());

    final result = _decodeResponse(response);

    return HallModel.fromJson(_getHallData(result));
  }

  Future<HallModel> createHall(HallModel hall) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/Create'),
      headers: await _headers(),
      body: jsonEncode(hall.toJson()),
    );

    final result = _decodeResponse(response);
    final createdId = result['data']?['data'];

    if (createdId is! String || createdId.isEmpty) {
      throw Exception('Hall was created, but its ID was not returned.');
    }

    return getHallById(createdId);
  }

  Future<HallModel> updateHall(HallModel hall) async {
    final body = hall.toJson();
    body['id'] = hall.id;

    final response = await http.post(
      Uri.parse('$_baseUrl/Update'),
      headers: await _headers(),
      body: jsonEncode(body),
    );

    _decodeResponse(response);

    return getHallById(hall.id);
  }

  Future<HallModel> updateHallStatus({
    required int instituteId,
    required String hallId,
    required String status,
  }) async {
    const allowed = {'Active', 'UnderMaintenance', 'Closed'};

    if (!allowed.contains(status)) {
      throw Exception('Invalid hall status.');
    }

    final response = await http.post(
      Uri.parse('$_baseUrl/SetStatus'),
      headers: await _headers(),
      body: jsonEncode({'id': hallId, 'status': status}),
    );

    _decodeResponse(response);

    return getHallById(hallId);
  }

  Future<void> deleteHall(String hallId) async {
    final uri = Uri.parse('$_baseUrl/Delete')
        .replace(queryParameters: {'id': hallId});

    final response = await http.get(uri, headers: await _headers());

    _decodeResponse(response);
  }
}
