import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import 'token_storage_service.dart';
import '../../models/institute_branch_model.dart';

class InstituteBranchService {
  final TokenStorageService _tokenStorageService = TokenStorageService();

  Future<String> _getToken() async {
    final token = await _tokenStorageService.getAccessToken();

    if (token == null || token.isEmpty) {
      throw Exception('User is not authenticated.');
    }

    return token;
  }

  Future<List<InstituteBranchModel>> getBranches() async {
    final token = await _getToken();

    final response = await http.get(
      Uri.parse(ApiConfig.instituteBranches),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    final json = jsonDecode(response.body);

    if (response.statusCode != 200 || json['isSuccess'] != true) {
      throw Exception(json['message'] ?? 'Unable to load branches.');
    }

    final List<dynamic> data = json['data']['data'];

    return data
        .map(
          (item) =>
              InstituteBranchModel.fromJson(Map<String, dynamic>.from(item)),
        )
        .toList();
  }

  Future<String> addBranch({
    required String name,
    required String email,
    required String contactNo,
    required String address,
    required String districtId,
    required String cityId,
    String postalCode = '',
    String? establishedDate,
  }) async {
    final token = await _getToken();

    final response = await http.post(
      Uri.parse(ApiConfig.instituteAddBranch),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'name': name,
        'email': email,
        'contactNo': contactNo,
        'address': address,
        'postalCode': postalCode,
        'districtId': districtId,
        'cityId': cityId,
        'latitude': null,
        'longitude': null,
        'logoPath': null,
        'establishedDate': establishedDate,
      }),
    );

    final json = jsonDecode(response.body);

    if (response.statusCode != 200 || json['isSuccess'] != true) {
      throw Exception(json['message'] ?? 'Unable to add branch.');
    }

    return json['data']['data'].toString();
  }

  Future<void> updateBranch({
    required String branchId,
    required String name,
    required String email,
    required String contactNo,
    required String address,
    required String districtId,
    required String cityId,
    String postalCode = '',
    String? establishedDate,
  }) async {
    final token = await _getToken();

    final response = await http.post(
      Uri.parse(ApiConfig.instituteUpdateBranch),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'branchId': branchId,
        'name': name,
        'email': email,
        'contactNo': contactNo,
        'address': address,
        'postalCode': postalCode,
        'districtId': districtId,
        'cityId': cityId,
        'latitude': null,
        'longitude': null,
        'logoPath': null,
        'establishedDate': establishedDate,
      }),
    );

    final json = jsonDecode(response.body);

    if (response.statusCode != 200 || json['isSuccess'] != true) {
      throw Exception(json['message'] ?? 'Unable to update branch.');
    }
  }
}
