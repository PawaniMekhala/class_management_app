import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

import '../../core/config/api_config.dart';
import '../../models/academic_payment_plan_model.dart';
import '../../models/payment_plan_model.dart';
import 'token_storage_service.dart';

class PaymentPlanService {
  final TokenStorageService _tokenStorage = TokenStorageService();

  Future<Map<String, String>> _getApiHeaders() async {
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

  Future<List<AcademicPaymentPlanModel>> getAcademicPaymentPlans({
    String? type,
  }) async {
    try {
      final uri = Uri.parse(ApiConfig.paymentPlansGetAll).replace(
        queryParameters: type == null || type.isEmpty ? null : {'type': type},
      );

      final response = await http.get(uri, headers: await _getApiHeaders());

      final Map<String, dynamic> body = jsonDecode(response.body);

      debugPrint("========== PAYMENT PLAN GET ALL ==========");
      debugPrint("HTTP Status: ${response.statusCode}");
      debugPrint(response.body);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(
          body['message']?.toString() ?? 'Unable to load payment plans.',
        );
      }

      if (body['isSuccess'] != true) {
        throw Exception(
          body['message']?.toString() ?? 'Unable to load payment plans.',
        );
      }

      final data = body['data'] as Map<String, dynamic>;
      final List<dynamic> plans = data['data'] as List<dynamic>? ?? [];

      return plans
          .map(
            (item) => AcademicPaymentPlanModel.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList();
    } catch (e) {
      debugPrint('Get academic payment plans error: $e');
      rethrow;
    }
  }

  Future<AcademicPaymentPlanModel> getAcademicPaymentPlanById(String id) async {
    try {
      final uri = Uri.parse(ApiConfig.paymentPlanGetById)
          .replace(queryParameters: {'id': id});

      final response = await http.get(uri, headers: await _getApiHeaders());

      final Map<String, dynamic> body = jsonDecode(response.body);

      debugPrint("========== PAYMENT PLAN GET BY ID ==========");
      debugPrint("HTTP Status: ${response.statusCode}");
      debugPrint(response.body);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(
          body['message']?.toString() ?? 'Unable to load payment plan.',
        );
      }

      if (body['isSuccess'] != true) {
        throw Exception(
          body['message']?.toString() ?? 'Unable to load payment plan.',
        );
      }

      final data = body['data'] as Map<String, dynamic>;
      final planData = data['data'] as Map<String, dynamic>;

      return AcademicPaymentPlanModel.fromJson(planData);
    } catch (e) {
      debugPrint('Get academic payment plan by ID error: $e');
      rethrow;
    }
  }

  // CREATE academic payment plan
  Future<String> createAcademicPaymentPlan(
    Map<String, dynamic> requestBody,
  ) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.paymentPlanCreate),
        headers: await _getApiHeaders(),
        body: jsonEncode(requestBody),
      );

      final Map<String, dynamic> body = jsonDecode(response.body);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(
          body['message']?.toString() ?? 'Unable to create payment plan.',
        );
      }

      if (body['isSuccess'] != true) {
        throw Exception(
          body['message']?.toString() ?? 'Unable to create payment plan.',
        );
      }

      final data = body['data'] as Map<String, dynamic>;
      return data['data'].toString();
    } catch (e) {
      debugPrint('Create academic payment plan error: $e');
      rethrow;
    }
  }

  // UPDATE academic payment plan
  Future<String> updateAcademicPaymentPlan(
    Map<String, dynamic> requestBody,
  ) async {
    try {
      final uri = Uri.parse(ApiConfig.paymentPlanUpdate);

      debugPrint('========== UPDATE PAYMENT PLAN ==========');
      // debugPrint('URL: $uri');
      // debugPrint('REQUEST BODY: ${jsonEncode(requestBody)}');

      final response = await http.post(
        uri,
        headers: await _getApiHeaders(),
        body: jsonEncode(requestBody),
      );

      debugPrint('STATUS CODE: ${response.statusCode}');
      debugPrint('RESPONSE BODY: ${response.body}');

      final Map<String, dynamic> body = jsonDecode(response.body);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(
          body['message']?.toString() ?? 'Unable to update payment plan.',
        );
      }

      if (body['isSuccess'] != true) {
        throw Exception(
          body['message']?.toString() ?? 'Unable to update payment plan.',
        );
      }

      final data = body['data'] as Map<String, dynamic>;
      return data['data'].toString();
    } catch (e, stackTrace) {
      debugPrint('UPDATE PAYMENT PLAN ERROR: $e');
      debugPrint('STACK TRACE: $stackTrace');
      rethrow;
    }
  }

  // DELETE academic payment plan
  Future<void> deleteAcademicPaymentPlan(String id) async {
    try {
      final uri = Uri.parse(ApiConfig.paymentPlanDelete)
          .replace(queryParameters: {'id': id});

      final response = await http.get(uri, headers: await _getApiHeaders());

      final Map<String, dynamic> body = jsonDecode(response.body);

      debugPrint('========== DELETE PAYMENT PLAN ==========');
      // debugPrint('URL: $uri');
      debugPrint('STATUS CODE: ${response.statusCode}');
      // debugPrint('RESPONSE BODY: ${response.body}');

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(
          body['message']?.toString() ?? 'Unable to delete payment plan.',
        );
      }

      if (body['isSuccess'] != true) {
        throw Exception(
          body['message']?.toString() ?? 'Unable to delete payment plan.',
        );
      }
    } catch (e) {
      debugPrint('Delete academic payment plan error: $e');
      rethrow;
    }
  }

  //demo data used functions

  static final List<PaymentPlanModel> _plans = [
    const PaymentPlanModel(
      id: 1,
      instituteId: 1,
      name: 'Seminar — one time',
      type: 'one_time',
      amount: 1500,
      classCount: 1,
    ),
    const PaymentPlanModel(
      id: 2,
      instituteId: 1,
      name: 'A/L monthly fee',
      type: 'time_based',
      amount: 3000,
      period: 'Monthly',
      paymentDue: 'First week of the month',
      classCount: 6,
      discounts: [
        PaymentDiscount(
          name: 'Sibling discount',
          type: 'percentage',
          value: 10,
        ),
        PaymentDiscount(name: 'Early payment', type: 'fixed', value: 200),
      ],
    ),
    const PaymentPlanModel(
      id: 3,
      instituteId: 1,
      name: 'O/L monthly fee',
      type: 'time_based',
      amount: 2000,
      period: 'Monthly',
      classCount: 4,
    ),
    const PaymentPlanModel(
      id: 4,
      instituteId: 1,
      name: '10-session pack',
      type: 'attendance_based',
      amount: 2500,
      sessionCount: 10,
    ),
    const PaymentPlanModel(
      id: 5,
      instituteId: 1,
      name: 'Diploma — 6 installments',
      type: 'installments',
      amount: 60000,
      installmentCount: 6,
      installmentAmounts: [10000, 10000, 10000, 10000, 10000, 10000],
      classCount: 1,
    ),
    const PaymentPlanModel(
      id: 6,
      instituteId: 1,
      name: 'Scholarship free card',
      type: 'free_card',
      amount: 0,
      reason: 'Scholarship',
    ),
  ];

  Future<List<PaymentPlanModel>> getPlans(int instituteId) async {
    await Future.delayed(const Duration(milliseconds: 250));

    return _plans.where((p) => p.instituteId == instituteId).toList();
  }

  Future<PaymentPlanModel> savePlan(PaymentPlanModel plan) async {
    await Future.delayed(const Duration(milliseconds: 300));

    if (plan.id == 0) {
      final nextId = _plans.isEmpty
          ? 1
          : _plans.map((p) => p.id).reduce((a, b) => a > b ? a : b) + 1;

      final created = PaymentPlanModel(
        id: nextId,
        instituteId: plan.instituteId,
        name: plan.name,
        type: plan.type,
        amount: plan.amount,
        period: plan.period,
        paymentDue: plan.paymentDue,
        dueDate: plan.dueDate,
        sessionCount: plan.sessionCount,
        creditExpiry: plan.creditExpiry,
        installmentCount: plan.installmentCount,
        installmentAmounts: plan.installmentAmounts,
        description: plan.description,
        reason: plan.reason,
        discounts: plan.discounts,
        teacherPercentage: plan.teacherPercentage,
        institutePercentage: plan.institutePercentage,
      );

      _plans.add(created);
      return created;
    }

    final index = _plans.indexWhere(
      (p) => p.id == plan.id && p.instituteId == plan.instituteId,
    );

    if (index == -1) throw Exception('Payment plan not found');

    if (_plans[index].classCount > 0 && _plans[index].type != plan.type) {
      throw Exception('Plan type cannot change while in use');
    }

    _plans[index] = plan;
    return plan;
  }

  Future<void> deletePlan(int instituteId, int planId) async {
    final index = _plans.indexWhere(
      (p) => p.id == planId && p.instituteId == instituteId,
    );

    if (index == -1) throw Exception('Payment plan not found');

    if (_plans[index].classCount > 0) {
      throw Exception('Cannot delete a plan assigned to classes');
    }

    _plans.removeAt(index);
  }
}
