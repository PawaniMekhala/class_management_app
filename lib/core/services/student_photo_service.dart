import 'dart:async';
// import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import 'token_storage_service.dart';

import 'package:flutter/foundation.dart';

import 'dart:convert';

class StudentPhotoService {
  final TokenStorageService _tokenStorage = TokenStorageService();

  Future<Uint8List> getStudentPhoto(String photoPath) async {
    final token = await _tokenStorage.getAccessToken();

    if (token == null || token.isEmpty) {
      throw Exception('No institute access token found.');
    }

    if (photoPath.trim().isEmpty) {
      throw Exception('Student photo path is empty.');
    }

    final uri = Uri.https('mcleapi.dtl.lk', '/api/IMS/Photo/Get', {
      'path': photoPath,
    });

    try {
      final response = await http
          .get(
            uri,
            headers: {'Authorization': 'Bearer $token', 'Accept': 'image/*'},
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode != 200) {
        throw Exception(
          'Failed to load student photo (${response.statusCode}).',
        );
      }

      final contentType = response.headers['content-type']?.toLowerCase() ?? '';

      if (!contentType.startsWith('image/')) {
        throw Exception('Server did not return a valid image.');
      }

      return response.bodyBytes;
    } on TimeoutException {
      throw Exception('Student photo request timed out.');
    }
  }

  Future<String> uploadStudentPhoto({
    required String studentId,
    required XFile photo,
  }) async {
    final token = await _tokenStorage.getAccessToken();

    if (token == null || token.isEmpty) {
      throw Exception('No institute access token found.');
    }

    if (studentId.trim().isEmpty) {
      throw Exception('Student ID is missing.');
    }

    final bytes = await photo.readAsBytes();

    if (bytes.isEmpty || bytes.length > 5 * 1024 * 1024) {
      throw Exception('Photo must be between 1 byte and 5 MB.');
    }

    final extension = photo.name.split('.').last.toLowerCase();

    if (!['jpg', 'jpeg', 'png', 'webp'].contains(extension)) {
      throw Exception('Select a JPG, PNG, or WebP image.');
    }

    final uri = Uri.https('mcleapi.dtl.lk', '/api/IMS/Photo/Student', {
      'studentId': studentId,
    });

    final request = http.MultipartRequest('POST', uri);

    request.headers['Authorization'] = 'Bearer $token';
    request.headers['Accept'] = 'application/json';

    request.files.add(
      http.MultipartFile.fromBytes('File', bytes, filename: photo.name),
    );

    try {
      final streamedResponse = await request.send().timeout(
        const Duration(seconds: 30),
      );

      final response = await http.Response.fromStream(streamedResponse);

      debugPrint('========== STUDENT PHOTO UPLOAD ==========');
      debugPrint('Upload URL: $uri');
      debugPrint('Student ID: $studentId');
      debugPrint('File name: ${photo.name}');
      debugPrint('File size: ${bytes.length} bytes');
      debugPrint('Status code: ${response.statusCode}');
      // debugPrint('Response body: ${response.body}');
      debugPrint('==========================================');

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic> ||
          response.statusCode != 200 ||
          decoded['isSuccess'] != true) {
        throw Exception(
          decoded is Map
              ? decoded['message']?.toString() ?? 'Photo upload failed.'
              : 'Invalid photo upload response.',
        );
      }

      final wrapper = decoded['data'];

      if (wrapper is! Map || wrapper['data'] is! Map) {
        throw Exception('Photo path was not returned.');
      }

      final photoData = wrapper['data'] as Map;
      final path = photoData['profileImagePath']?.toString();

      if (path == null || path.isEmpty) {
        throw Exception('Photo uploaded but no photo path was returned.');
      }

      return path;
    } on TimeoutException {
      throw Exception(
        'Photo upload timed out. Check whether the photo was saved before retrying.',
      );
    }
  }
}
