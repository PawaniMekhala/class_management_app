import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

class InstituteSettingsModel {
  final String id;
  final String organizationId;

  final String organizationName;

  final String name;
  final String code;

  final String email;
  final String contactNo;
  final String address;

  final String postalCode;

  final String districtId;
  final String districtName;

  final String cityId;
  final String cityName;

  final String status;

  final String? logoPath;

  final double? latitude;
  final double? longitude;

  final DateTime? establishedDate;

  final String createdDate;

  const InstituteSettingsModel({
    required this.id,
    required this.organizationId,
    required this.organizationName,
    required this.name,
    required this.code,
    required this.email,
    required this.contactNo,
    required this.address,
    required this.postalCode,
    required this.districtId,
    required this.districtName,
    required this.cityId,
    required this.cityName,
    required this.status,
    required this.createdDate,
    this.logoPath,
    this.latitude,
    this.longitude,
    this.establishedDate,
  });

  static DateTime? _parseDate(dynamic value) {
    if (value == null || value.toString().isEmpty) {
      return null;
    }

    try {
      return DateTime.parse(value.toString());
    } catch (_) {
      try {
        return DateFormat('d MMM yyyy').parse(value.toString());
      } catch (error) {
        debugPrint('Date parsing failed for value: $value');
        return null;
      }
    }
  }

  factory InstituteSettingsModel.fromJson(Map<String, dynamic> json) {
    debugPrint('========== INSTITUTE MODEL FROM JSON ==========');
    debugPrint(json.toString());

    try {
      final establishedDateValue = json['establishedDate'];

      debugPrint('Established Date API value: $establishedDateValue');

      final model = InstituteSettingsModel(
        id: json['id']?.toString() ?? '',
        organizationId: json['organizationId']?.toString() ?? '',
        organizationName: json['organizationName']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        code: json['code']?.toString() ?? '',
        email: json['email']?.toString() ?? '',
        contactNo: json['contactNo']?.toString() ?? '',
        address: json['address']?.toString() ?? '',
        postalCode: json['postalCode']?.toString() ?? '',
        districtId: json['districtId']?.toString() ?? '',
        districtName: json['districtName']?.toString() ?? '',
        cityId: json['cityId']?.toString() ?? '',
        cityName: json['cityName']?.toString() ?? '',
        status: json['status']?.toString() ?? '',
        createdDate: json['createdDate']?.toString() ?? '',
        logoPath: json['logoPath']?.toString(),
        latitude: json['latitude'] == null
            ? null
            : (json['latitude'] as num).toDouble(),
        longitude: json['longitude'] == null
            ? null
            : (json['longitude'] as num).toDouble(),
        establishedDate: _parseDate(json['establishedDate']),
      );
      debugPrint('Institute model created successfully');
      debugPrint('==============================================');

      return model;
    } catch (error, stackTrace) {
      debugPrint('========== INSTITUTE MODEL ERROR ==========');
      debugPrint(error.toString());
      debugPrint(stackTrace.toString());
      debugPrint('============================================');

      rethrow;
    }
  }

  InstituteSettingsModel copyWith({
    String? organizationName,
    String? name,
    String? email,
    String? contactNo,
    String? address,
    String? postalCode,
    String? districtId,
    String? districtName,
    String? cityId,
    String? cityName,
    double? latitude,
    double? longitude,
    String? logoPath,
    DateTime? establishedDate,
    bool clearEstablishedDate = false,
  }) {
    return InstituteSettingsModel(
      id: id,
      organizationId: organizationId,
      organizationName: organizationName ?? this.organizationName,
      name: name ?? this.name,
      code: code,
      email: email ?? this.email,
      contactNo: contactNo ?? this.contactNo,
      address: address ?? this.address,
      postalCode: postalCode ?? this.postalCode,
      districtId: districtId ?? this.districtId,
      districtName: districtName ?? this.districtName,
      cityId: cityId ?? this.cityId,
      cityName: cityName ?? this.cityName,
      status: status,
      createdDate: createdDate,
      logoPath: logoPath ?? this.logoPath,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      establishedDate: clearEstablishedDate
          ? null
          : (establishedDate ?? this.establishedDate),
    );
  }
}
