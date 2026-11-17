// import 'dart:async';
// import 'dart:convert';
// import 'dart:io';

// import 'package:flutter/foundation.dart';
// import 'package:http/http.dart' as http;

// import '../config/api_config.dart';
// import 'token_storage_service.dart';
// import '../../models/user_profile_model.dart';

// import 'package:image_picker/image_picker.dart';
// import 'package:http_parser/http_parser.dart';

// class ProfileService {
//   Future<UserProfileModel> getProfile() async {
//     final tokenStorage = TokenStorageService();

//     try {
//       final accessToken = await tokenStorage.getAccessToken();

//       if (accessToken == null || accessToken.isEmpty) {
//         throw Exception('Session missing. Please sign in again.');
//       }

//       final response = await http
//           .get(
//             Uri.parse(ApiConfig.session),
//             headers: {
//               'Accept': 'application/json',
//               'Authorization': 'Bearer $accessToken',
//             },
//           )
//           .timeout(const Duration(seconds: 30));

//       debugPrint('========== PROFILE SESSION API ==========');
//       debugPrint('HTTP Status: ${response.statusCode}');

//       final decoded = jsonDecode(response.body);

//       if (decoded is! Map<String, dynamic>) {
//         throw Exception('Invalid server response.');
//       }

//       if (response.statusCode < 200 ||
//           response.statusCode >= 300 ||
//           decoded['isSuccess'] != true) {
//         throw Exception(
//           decoded['message']?.toString() ?? 'Unable to load profile.',
//         );
//       }

//       final wrapper = decoded['data'];

//       if (wrapper is! Map<String, dynamic>) {
//         throw Exception('Profile response data is missing.');
//       }

//       final data = wrapper['data'];

//       if (data is! Map<String, dynamic>) {
//         throw Exception('Profile information is missing.');
//       }

//       final profile = UserProfileModel.fromJson(data);

//       debugPrint('Profile loaded successfully');
//       debugPrint('Profile role: ${profile.role}');

//       return profile;
//     } on SocketException {
//       throw Exception('Unable to connect to the server.');
//     } on TimeoutException {
//       throw Exception('Profile request timed out.');
//     } on FormatException {
//       throw Exception('Invalid profile response.');
//     }
//   }

//   Future<Uint8List> getProfilePhoto(String imagePath) async {
//     final tokenStorage = TokenStorageService();

//     final accessToken = await tokenStorage.getAccessToken();

//     if (accessToken == null || accessToken.isEmpty) {
//       throw Exception('Session missing. Please sign in again.');
//     }

//     final uri = Uri.parse(ApiConfig.getPhoto)
//         .replace(queryParameters: {'path': imagePath});

//     final response = await http
//         .get(
//           uri,
//           headers: {
//             'Authorization': 'Bearer $accessToken',
//             'Accept': 'image/*',
//           },
//         )
//         .timeout(const Duration(seconds: 30));

//     debugPrint('========== GET PROFILE PHOTO ==========');
//     debugPrint('HTTP Status: ${response.statusCode}');

//     if (response.statusCode != 200) {
//       throw Exception('Unable to load profile photo.');
//     }

//     return response.bodyBytes;
//   }

//   Future<UserProfileModel> updatePhoto(XFile image) async {
//     final tokenStorage = TokenStorageService();

//     try {
//       final accessToken = await tokenStorage.getAccessToken();

//       if (accessToken == null || accessToken.isEmpty) {
//         throw Exception('Session missing. Please sign in again.');
//       }

//       // Create multipart request.
//       final request = http.MultipartRequest(
//         'POST',
//         Uri.parse(ApiConfig.uploadMyPhoto),
//       );

//       request.headers['Authorization'] = 'Bearer $accessToken';
//       request.headers['Accept'] = 'application/json';

//       // Read the selected image (Chrome, Android, iOS).
//       // final image = XFile(filePath);
//       final imageBytes = await image.readAsBytes();

//       debugPrint('Selected image: ${image.name}');
//       debugPrint('Image size: ${imageBytes.length} bytes');

//       // Determine the image MIME type.
//       final extension = image.name.split('.').last.toLowerCase();

//       final MediaType imageType;

//       switch (extension) {
//         case 'jpg':
//         case 'jpeg':
//           imageType = MediaType('image', 'jpeg');
//           break;

//         case 'png':
//           imageType = MediaType('image', 'png');
//           break;

//         case 'webp':
//           imageType = MediaType('image', 'webp');
//           break;

//         default:
//           throw Exception(
//             'Unsupported image format. Please select JPG, PNG, or WebP.',
//           );
//       }

//       // Attach the image using the backend's expected field name.
//       request.files.add(
//         http.MultipartFile.fromBytes(
//           'file',
//           imageBytes,
//           filename: image.name,
//           contentType: imageType,
//         ),
//       );

//       debugPrint('========== UPLOAD PROFILE PHOTO ==========');

//       final streamedResponse = await request.send().timeout(
//         const Duration(seconds: 60),
//       );

//       final response = await http.Response.fromStream(streamedResponse);

//       // TEMPORARY DEBUG LOGS
//       debugPrint('HTTP Status: ${response.statusCode}');
//       debugPrint('Upload API response: ${response.body}');

//       final decoded = jsonDecode(response.body);

//       if (decoded is! Map<String, dynamic>) {
//         throw Exception('Invalid server response.');
//       }

//       if (response.statusCode < 200 ||
//           response.statusCode >= 300 ||
//           decoded['isSuccess'] != true) {
//         throw Exception(
//           decoded['message']?.toString() ?? 'Unable to upload profile photo.',
//         );
//       }

//       debugPrint('Profile photo uploaded successfully');

//       // Refresh profile after successful upload.
//       return await getProfile();
//     } on SocketException {
//       throw Exception('Unable to connect to the server.');
//     } on TimeoutException {
//       throw Exception('Photo upload timed out.');
//     } on FormatException {
//       throw Exception('Invalid server response.');
//     }
//   }

//   Future<UserProfileModel> removePhoto() async {
//     final tokenStorage = TokenStorageService();

//     try {
//       final accessToken = await tokenStorage.getAccessToken();

//       if (accessToken == null || accessToken.isEmpty) {
//         throw Exception('Session missing. Please sign in again.');
//       }

//       debugPrint('========== REMOVE PROFILE PHOTO ==========');

//       final response = await http
//           .post(
//             Uri.parse(ApiConfig.removeProfilePhoto),
//             headers: {
//               'Accept': 'application/json',
//               'Authorization': 'Bearer $accessToken',
//             },
//           )
//           .timeout(const Duration(seconds: 30));

//       debugPrint('HTTP Status: ${response.statusCode}');

//       final decoded = jsonDecode(response.body);

//       if (decoded is! Map<String, dynamic>) {
//         throw Exception('Invalid server response.');
//       }

//       if (response.statusCode < 200 ||
//           response.statusCode >= 300 ||
//           decoded['isSuccess'] != true) {
//         throw Exception(
//           decoded['message']?.toString() ?? 'Unable to remove profile photo.',
//         );
//       }

//       debugPrint('Profile photo removed successfully');

//       // Reload the profile to receive the updated image path.
//       return await getProfile();
//     } on SocketException {
//       throw Exception('Unable to connect to the server.');
//     } on TimeoutException {
//       throw Exception('Photo removal timed out.');
//     } on FormatException {
//       throw Exception('Invalid server response.');
//     }
//   }

//   Future<void> requestStudentPhotoChange(String filePath) async {
//     // TO DO: Connect the student photo approval API.
//     // Students must not directly replace their profile photo.
//     throw UnsupportedError('Student photo approval API is not connected yet.');
//   }
// }

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import 'token_storage_service.dart';
import '../../models/user_profile_model.dart';

import 'package:image_picker/image_picker.dart';
import 'package:http_parser/http_parser.dart';

class ProfileService {
  Future<UserProfileModel> getProfile() async {
    final tokenStorage = TokenStorageService();

    try {
      final accessToken = await tokenStorage.getAccessToken();

      if (accessToken == null || accessToken.isEmpty) {
        throw Exception('Session missing. Please sign in again.');
      }

      final response = await http
          .get(
            Uri.parse(ApiConfig.session),
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $accessToken',
            },
          )
          .timeout(const Duration(seconds: 30));

      debugPrint('========== PROFILE SESSION API ==========');
      debugPrint('HTTP Status: ${response.statusCode}');

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Invalid server response.');
      }

      if (response.statusCode < 200 ||
          response.statusCode >= 300 ||
          decoded['isSuccess'] != true) {
        throw Exception(
          decoded['message']?.toString() ?? 'Unable to load profile.',
        );
      }

      final wrapper = decoded['data'];

      if (wrapper is! Map<String, dynamic>) {
        throw Exception('Profile response data is missing.');
      }

      final data = wrapper['data'];

      if (data is! Map<String, dynamic>) {
        throw Exception('Profile information is missing.');
      }

      final profile = UserProfileModel.fromJson(data);

      debugPrint('Profile loaded successfully');
      debugPrint('Profile role: ${profile.role}');

      return profile;
    } on SocketException {
      throw Exception('Unable to connect to the server.');
    } on TimeoutException {
      throw Exception('Profile request timed out.');
    } on FormatException {
      throw Exception('Invalid profile response.');
    }
  }

  Future<Uint8List> getProfilePhoto(String imagePath) {
    return getPhoto(imagePath);
  }

  Future<Uint8List> getPhoto(String imagePath) async {
    final tokenStorage = TokenStorageService();

    final accessToken = await tokenStorage.getAccessToken();

    if (accessToken == null || accessToken.isEmpty) {
      throw Exception('Session missing. Please sign in again.');
    }

    final uri = Uri.parse(ApiConfig.getPhoto)
        .replace(queryParameters: {'path': imagePath});

    final response = await http
        .get(
          uri,
          headers: {
            'Authorization': 'Bearer $accessToken',
            'Accept': 'image/*',
          },
        )
        .timeout(const Duration(seconds: 30));

    debugPrint('========== GET PHOTO ==========');
    debugPrint('HTTP Status: ${response.statusCode}');

    if (response.statusCode != 200) {
      throw Exception('Unable to load photo.');
    }

    return response.bodyBytes;
  }

  Future<String?> _uploadPhoto({required Uri url, required XFile image}) async {
    final tokenStorage = TokenStorageService();

    final accessToken = await tokenStorage.getAccessToken();

    if (accessToken == null || accessToken.isEmpty) {
      throw Exception('Session missing. Please sign in again.');
    }

    final request = http.MultipartRequest('POST', url);

    request.headers['Authorization'] = 'Bearer $accessToken';

    request.headers['Accept'] = 'application/json';

    final imageBytes = await image.readAsBytes();

    final extension = image.name.split('.').last.toLowerCase();

    final MediaType imageType;

    switch (extension) {
      case 'jpg':
      case 'jpeg':
        imageType = MediaType('image', 'jpeg');
        break;

      case 'png':
        imageType = MediaType('image', 'png');
        break;

      case 'webp':
        imageType = MediaType('image', 'webp');
        break;

      default:
        throw Exception('Unsupported image format.');
    }

    request.files.add(
      http.MultipartFile.fromBytes(
        'file',
        imageBytes,
        filename: image.name,
        contentType: imageType,
      ),
    );

    final streamedResponse = await request.send().timeout(
      const Duration(seconds: 60),
    );

    final response = await http.Response.fromStream(streamedResponse);

    debugPrint('========== UPLOAD PHOTO ==========');
    debugPrint('HTTP Status: ${response.statusCode}');
    debugPrint(response.body);

    final decoded = jsonDecode(response.body);

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        decoded['isSuccess'] != true) {
      throw Exception(decoded['message'] ?? 'Unable to upload photo.');
    }

    final data = decoded['data']?['data'];

    return data?['profileImagePath'];
  }

  Future<String?> uploadTeacherPhoto({
    required String teacherId,
    required XFile image,
  }) {
    final url = Uri.parse('${ApiConfig.baseUrl}/Photo/Teacher')
        .replace(queryParameters: {'teacherId': teacherId});

    return _uploadPhoto(url: url, image: image);
  }

  Future<UserProfileModel> updatePhoto(XFile image) async {
    final tokenStorage = TokenStorageService();

    try {
      final accessToken = await tokenStorage.getAccessToken();

      if (accessToken == null || accessToken.isEmpty) {
        throw Exception('Session missing. Please sign in again.');
      }

      // Create multipart request.
      final request = http.MultipartRequest(
        'POST',
        Uri.parse(ApiConfig.uploadMyPhoto),
      );

      request.headers['Authorization'] = 'Bearer $accessToken';
      request.headers['Accept'] = 'application/json';

      // Read the selected image (Chrome, Android, iOS).
      // final image = XFile(filePath);
      final imageBytes = await image.readAsBytes();

      debugPrint('Selected image: ${image.name}');
      debugPrint('Image size: ${imageBytes.length} bytes');

      // Determine the image MIME type.
      final extension = image.name.split('.').last.toLowerCase();

      final MediaType imageType;

      switch (extension) {
        case 'jpg':
        case 'jpeg':
          imageType = MediaType('image', 'jpeg');
          break;

        case 'png':
          imageType = MediaType('image', 'png');
          break;

        case 'webp':
          imageType = MediaType('image', 'webp');
          break;

        default:
          throw Exception(
            'Unsupported image format. Please select JPG, PNG, or WebP.',
          );
      }

      // Attach the image using the backend's expected field name.
      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          imageBytes,
          filename: image.name,
          contentType: imageType,
        ),
      );

      debugPrint('========== UPLOAD PROFILE PHOTO ==========');

      final streamedResponse = await request.send().timeout(
        const Duration(seconds: 60),
      );

      final response = await http.Response.fromStream(streamedResponse);

      // TEMPORARY DEBUG LOGS
      debugPrint('HTTP Status: ${response.statusCode}');
      debugPrint('Upload API response: ${response.body}');

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Invalid server response.');
      }

      if (response.statusCode < 200 ||
          response.statusCode >= 300 ||
          decoded['isSuccess'] != true) {
        throw Exception(
          decoded['message']?.toString() ?? 'Unable to upload profile photo.',
        );
      }

      debugPrint('Profile photo uploaded successfully');

      // Refresh profile after successful upload.
      return await getProfile();
    } on SocketException {
      throw Exception('Unable to connect to the server.');
    } on TimeoutException {
      throw Exception('Photo upload timed out.');
    } on FormatException {
      throw Exception('Invalid server response.');
    }
  }

  Future<UserProfileModel> removePhoto() async {
    final tokenStorage = TokenStorageService();

    try {
      final accessToken = await tokenStorage.getAccessToken();

      if (accessToken == null || accessToken.isEmpty) {
        throw Exception('Session missing. Please sign in again.');
      }

      debugPrint('========== REMOVE PROFILE PHOTO ==========');

      final response = await http
          .post(
            Uri.parse(ApiConfig.removeProfilePhoto),
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $accessToken',
            },
          )
          .timeout(const Duration(seconds: 30));

      debugPrint('HTTP Status: ${response.statusCode}');

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Invalid server response.');
      }

      if (response.statusCode < 200 ||
          response.statusCode >= 300 ||
          decoded['isSuccess'] != true) {
        throw Exception(
          decoded['message']?.toString() ?? 'Unable to remove profile photo.',
        );
      }

      debugPrint('Profile photo removed successfully');

      // Reload the profile to receive the updated image path.
      return await getProfile();
    } on SocketException {
      throw Exception('Unable to connect to the server.');
    } on TimeoutException {
      throw Exception('Photo removal timed out.');
    } on FormatException {
      throw Exception('Invalid server response.');
    }
  }

  Future<void> requestStudentPhotoChange(String filePath) async {
    // TO DO: Connect the student photo approval API.
    // Students must not directly replace their profile photo.
    throw UnsupportedError('Student photo approval API is not connected yet.');
  }
}
