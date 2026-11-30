import 'dart:convert';
// import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../models/tute_model.dart';
import '../../models/tute_distribution_model.dart';
import '../config/api_config.dart';
import 'token_storage_service.dart';

class TuteService {
  final TokenStorageService _tokenStorage = TokenStorageService();

  Future<String> _getToken() async {
    final token = await _tokenStorage.getAccessToken();

    if (token == null || token.isEmpty) {
      throw Exception('Session expired. Please log in again.');
    }

    return token;
  }

  Map<String, String> _headers(String token, {bool json = false}) {
    return {
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
      if (json) 'Content-Type': 'application/json',
    };
  }

  dynamic _decodeResponse(http.Response response, String fallback) {
    final dynamic body;

    try {
      body = jsonDecode(response.body);
    } catch (_) {
      throw Exception('Invalid server response.');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        body is Map ? body['message']?.toString() ?? fallback : fallback,
      );
    }

    if (body is! Map || body['isSuccess'] != true) {
      throw Exception(
        body is Map ? body['message']?.toString() ?? fallback : fallback,
      );
    }

    return body;
  }

  Map<String, dynamic> _getMaterialData(dynamic body) {
    final result = body['data']?['data'];

    if (result is! Map) {
      throw Exception('Invalid material response.');
    }

    return Map<String, dynamic>.from(result);
  }

  List<dynamic> _getListData(dynamic body, String fallback) {
    final result = body['data']?['data'];

    if (result is! List) {
      throw Exception(fallback);
    }

    return result;
  }

  Map<String, dynamic> _getObjectData(dynamic body, String fallback) {
    final result = body['data']?['data'];

    if (result is! Map) {
      throw Exception(fallback);
    }

    return Map<String, dynamic>.from(result);
  }

  // MATERIAL CRUD
  Future<List<TuteModel>> getTutes(
    int instituteId, {
    String? classId,
    String? status,
    String? type,
    String? search,
  }) async {
    final token = await _getToken();
    final query = <String, String>{};

    if (classId != null && classId.trim().isNotEmpty) {
      query['classId'] = classId.trim();
    }
    if (status != null && status.trim().isNotEmpty) {
      query['status'] = status.trim();
    }
    if (type != null && type.trim().isNotEmpty) {
      query['type'] = type.trim();
    }
    if (search != null && search.trim().isNotEmpty) {
      query['search'] = search.trim();
    }

    final uri = Uri.parse(ApiConfig.materialGetAll)
        .replace(queryParameters: query.isEmpty ? null : query);

    final response = await http.get(uri, headers: _headers(token));
    final body = _decodeResponse(response, 'Unable to load materials.');
    final result = _getListData(body, 'Invalid materials response.');

    return result
        .whereType<Map>()
        .map(
          (json) => TuteModel.fromJson(
            Map<String, dynamic>.from(json),
            instituteId: instituteId,
          ),
        )
        .toList();
  }

  Future<TuteModel> getTuteById({
    required String materialId,
    int instituteId = 0,
  }) async {
    if (materialId.trim().isEmpty) {
      throw Exception('Invalid material ID.');
    }

    final token = await _getToken();
    final uri = Uri.parse(ApiConfig.materialGetById)
        .replace(queryParameters: {'id': materialId});

    final response = await http.get(uri, headers: _headers(token));
    final body = _decodeResponse(response, 'Unable to load material details.');

    return TuteModel.fromJson(_getMaterialData(body), instituteId: instituteId);
  }

  Future<TuteModel> createTute({
    required int instituteId,
    required int classId,
    required String classApiId,
    String? subjectId,
    required String name,
    required String unitName,
    required DateTime releaseDate,
    required TuteStatus status,
    required TuteType type,
    String? description,
    String? attachmentName,
    String? attachmentPath,
    int? attachmentSize,
  }) async {
    if (classApiId.trim().isEmpty &&
        (subjectId == null || subjectId.trim().isEmpty)) {
      throw Exception('Please assign the material to a class or subject.');
    }

    final token = await _getToken();

    final requestBody = {
      'title': name.trim(),
      'materialType': _materialType(type),
      'unitNo': unitName.trim(),
      'description': description?.trim() ?? '',
      'classId': classApiId.trim().isEmpty ? null : classApiId.trim(),
      'subjectId': subjectId?.trim().isEmpty == true ? null : subjectId?.trim(),
      'releaseDate': _formatDate(releaseDate),
      'status': _statusText(status),
    };

    final response = await http.post(
      Uri.parse(ApiConfig.materialCreate),
      headers: _headers(token, json: true),
      body: jsonEncode(requestBody),
    );

    final body = _decodeResponse(response, 'Unable to create material.');

    return TuteModel.fromJson(_getMaterialData(body), instituteId: instituteId);
  }

  Future<TuteModel> updateTute({
    required String materialId,
    required int instituteId,
    required String name,
    required String unitName,
    required DateTime releaseDate,
    required TuteStatus status,
    required TuteType type,
    String? classApiId,
    String? subjectId,
    String? description,
  }) async {
    if (materialId.trim().isEmpty) {
      throw Exception('Invalid material ID.');
    }

    if ((classApiId == null || classApiId.trim().isEmpty) &&
        (subjectId == null || subjectId.trim().isEmpty)) {
      throw Exception('Please assign the material to a class or subject.');
    }

    final token = await _getToken();

    final requestBody = {
      'id': materialId,
      'title': name.trim(),
      'materialType': _materialType(type),
      'unitNo': unitName.trim(),
      'description': description?.trim() ?? '',
      'classId': classApiId?.trim().isEmpty == true ? null : classApiId?.trim(),
      'subjectId': subjectId?.trim().isEmpty == true ? null : subjectId?.trim(),
      'releaseDate': _formatDate(releaseDate),
      'status': _statusText(status),
    };

    final response = await http.post(
      Uri.parse(ApiConfig.materialUpdate),
      headers: _headers(token, json: true),
      body: jsonEncode(requestBody),
    );

    final body = _decodeResponse(response, 'Unable to update material.');

    return TuteModel.fromJson(_getMaterialData(body), instituteId: instituteId);
  }

  Future<void> deleteTute({required String materialId}) async {
    debugPrint('========== DELETE MATERIAL START ==========');
    debugPrint('Material ID: $materialId');

    try {
      if (materialId.trim().isEmpty) {
        throw Exception('Invalid material ID.');
      }

      final token = await _getToken();
      final uri = Uri.parse(ApiConfig.materialDelete)
          .replace(queryParameters: {'id': materialId});

      debugPrint('DELETE URL: $uri');

      final response = await http.get(uri, headers: _headers(token));

      debugPrint('DELETE HTTP STATUS: ${response.statusCode}');
      debugPrint('DELETE RESPONSE BODY: ${response.body}');

      _decodeResponse(response, 'Unable to delete material.');

      debugPrint('DELETE RESULT: SUCCESS');
    } catch (error, stackTrace) {
      debugPrint('DELETE RESULT: FAILED');
      debugPrint('DELETE ERROR: $error');
      debugPrint('DELETE STACK TRACE: $stackTrace');
      rethrow;
    } finally {
      debugPrint('========== DELETE MATERIAL END ==========');
    }
  }

  // MATERIAL FILES
  Future<void> uploadFile({
    required String materialId,
    required Uint8List fileBytes,
    required String fileName,
  }) async {
    if (materialId.trim().isEmpty) {
      throw Exception('Invalid material ID.');
    }

    if (fileBytes.isEmpty) {
      throw Exception('The selected file is empty.');
    }

    final token = await _getToken();

    final uri = Uri.parse(ApiConfig.materialUploadFile)
        .replace(queryParameters: {'id': materialId});

    final request = http.MultipartRequest('POST', uri);
    request.headers.addAll(_headers(token));

    request.files.add(
      http.MultipartFile.fromBytes('file', fileBytes, filename: fileName),
    );

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    _decodeResponse(response, 'Unable to upload material file.');
  }

  Future<void> removeFile({required String materialId}) async {
    if (materialId.trim().isEmpty) {
      throw Exception('Invalid material ID.');
    }

    final token = await _getToken();
    final uri = Uri.parse(ApiConfig.materialRemoveFile)
        .replace(queryParameters: {'id': materialId});

    final response = await http.get(uri, headers: _headers(token));
    _decodeResponse(response, 'Unable to remove material file.');
  }

  Future<Uint8List> downloadFile({required String materialId}) async {
    if (materialId.trim().isEmpty) {
      throw Exception('Invalid material ID.');
    }

    final token = await _getToken();
    final uri = Uri.parse(ApiConfig.materialDownload)
        .replace(queryParameters: {'id': materialId});

    final response = await http.get(
      uri,
      headers: {'Authorization': 'Bearer $token', 'Accept': '*/*'},
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Unable to download material file.');
    }

    return response.bodyBytes;
  }

  // STUDENT MATERIALS
  Future<Map<String, dynamic>> getStudentMaterials({
    required String query,
  }) async {
    if (query.trim().isEmpty) {
      throw Exception('Enter a QR code, student number or student code.');
    }

    final token = await _getToken();
    final uri = Uri.parse(ApiConfig.materialStudentMaterials)
        .replace(queryParameters: {'qr': query.trim()});

    final response = await http.get(uri, headers: _headers(token));
    final body = _decodeResponse(response, 'Unable to load student materials.');

    return _getObjectData(body, 'Invalid student materials response.');
  }

  // INDIVIDUAL DISTRIBUTION
  Future<Map<String, dynamic>> distributeTute({
    required String materialId,
    String? studentId,
    String? qrCode,
  }) async {
    if (materialId.trim().isEmpty) {
      throw Exception('Invalid material ID.');
    }

    if ((studentId == null || studentId.trim().isEmpty) &&
        (qrCode == null || qrCode.trim().isEmpty)) {
      throw Exception('Provide a student ID or QR code.');
    }

    final token = await _getToken();

    final requestBody = {
      'materialId': materialId,
      if (studentId != null && studentId.trim().isNotEmpty)
        'studentId': studentId.trim(),
      if (qrCode != null && qrCode.trim().isNotEmpty) 'qrCode': qrCode.trim(),
    };

    final response = await http.post(
      Uri.parse(ApiConfig.materialDistribute),
      headers: _headers(token, json: true),
      body: jsonEncode(requestBody),
    );

    final body = _decodeResponse(response, 'Unable to distribute material.');

    return _getObjectData(body, 'Invalid distribution response.');
  }

  // ROSTER
  Future<Map<String, dynamic>> getRoster({
    required String materialId,
    String? classSessionId,
  }) async {
    if (materialId.trim().isEmpty) {
      throw Exception('Invalid material ID.');
    }

    final token = await _getToken();
    final query = <String, String>{'materialId': materialId.trim()};

    if (classSessionId != null && classSessionId.trim().isNotEmpty) {
      query['classSessionId'] = classSessionId.trim();
    }

    final uri = Uri.parse(ApiConfig.materialRoster)
        .replace(queryParameters: query);

    final response = await http.get(uri, headers: _headers(token));
    final body = _decodeResponse(response, 'Unable to load material roster.');

    return _getObjectData(body, 'Invalid material roster response.');
  }

  // BULK DISTRIBUTION
  Future<Map<String, dynamic>> bulkDistribute({
    required String materialId,
    String? classSessionId,
    required List<String> studentIds,
  }) async {
    if (materialId.trim().isEmpty) {
      throw Exception('Invalid material ID.');
    }

    if (studentIds.isEmpty) {
      throw Exception('Select at least one student.');
    }

    final token = await _getToken();

    final requestBody = {
      'materialId': materialId,
      if (classSessionId != null && classSessionId.trim().isNotEmpty)
        'classSessionId': classSessionId.trim(),
      'studentIds': studentIds,
    };

    final response = await http.post(
      Uri.parse(ApiConfig.materialBulkDistribute),
      headers: _headers(token, json: true),
      body: jsonEncode(requestBody),
    );

    final body = _decodeResponse(response, 'Unable to distribute materials.');

    return _getObjectData(body, 'Invalid bulk distribution response.');
  }

  // DISTRIBUTION HISTORY
  Future<List<TuteDistributionModel>> getDistributions({
    String? materialId,
    String? studentId,
    String? classId,
    String? reissueStatus,
    String? from,
    String? to,
  }) async {
    final token = await _getToken();
    final query = <String, String>{};

    if (materialId != null && materialId.trim().isNotEmpty) {
      query['materialId'] = materialId.trim();
    }
    if (studentId != null && studentId.trim().isNotEmpty) {
      query['studentId'] = studentId.trim();
    }
    if (classId != null && classId.trim().isNotEmpty) {
      query['classId'] = classId.trim();
    }
    if (reissueStatus != null && reissueStatus.trim().isNotEmpty) {
      query['reissueStatus'] = reissueStatus.trim();
    }
    if (from != null && from.trim().isNotEmpty) {
      query['from'] = from.trim();
    }
    if (to != null && to.trim().isNotEmpty) {
      query['to'] = to.trim();
    }

    final uri = Uri.parse(ApiConfig.materialDistributions)
        .replace(queryParameters: query.isEmpty ? null : query);

    final response = await http.get(uri, headers: _headers(token));
    final body = _decodeResponse(
      response,
      'Unable to load distribution history.',
    );

    final result = _getListData(body, 'Invalid distribution history response.');

    return result
        .whereType<Map>()
        .map(
          (json) =>
              TuteDistributionModel.fromJson(Map<String, dynamic>.from(json)),
        )
        .toList();
  }

  // PENDING MATERIALS
  Future<List<Map<String, dynamic>>> getPendingMaterials() async {
    final token = await _getToken();

    final response = await http.get(
      Uri.parse(ApiConfig.materialPending),
      headers: _headers(token),
    );

    final body = _decodeResponse(response, 'Unable to load pending materials.');

    final result = _getListData(body, 'Invalid pending materials response.');

    return result
        .whereType<Map>()
        .map((json) => Map<String, dynamic>.from(json))
        .toList();
  }

  // REISSUE REQUESTS

  // REISSUE REQUESTS
  Future<String> requestReissue({
    required String distributionId,
    required String reason,
  }) async {
    if (distributionId.trim().isEmpty) {
      throw Exception('Invalid distribution ID.');
    }

    const allowedReasons = {'Lost', 'Damaged', 'PrintingError', 'Other'};

    if (!allowedReasons.contains(reason)) {
      throw Exception('Select a valid reissue reason.');
    }

    final token = await _getToken();

    final response = await http.post(
      Uri.parse(ApiConfig.materialRequestReissue),
      headers: _headers(token, json: true),
      body: jsonEncode({'distributionId': distributionId, 'reason': reason}),
    );

    final body = _decodeResponse(
      response,
      'Unable to request material reissue.',
    );

    return body['message']?.toString() ??
        'Reissue request submitted successfully.';
  }

  Future<void> reviewReissue({
    required String distributionId,
    required bool approve,
    required String comment,
  }) async {
    if (distributionId.trim().isEmpty) {
      throw Exception('Invalid distribution ID.');
    }

    final token = await _getToken();

    final response = await http.post(
      Uri.parse(ApiConfig.materialReviewReissue),
      headers: _headers(token, json: true),
      body: jsonEncode({
        'distributionId': distributionId,
        'approve': approve,
        'comment': comment.trim(),
      }),
    );

    _decodeResponse(response, 'Unable to review material reissue.');
  }

  // HELPERS
  String _materialType(TuteType type) {
    switch (type) {
      case TuteType.tute:
        return 'Tute';
      case TuteType.material:
        return 'Notes';
    }
  }

  String _statusText(TuteStatus status) {
    return status == TuteStatus.active ? 'Active' : 'Archived';
  }

  String _formatDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }
}
