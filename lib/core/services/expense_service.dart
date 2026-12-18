import 'dart:convert';

import 'package:http/http.dart' as http;

import 'token_storage_service.dart';
import '../../models/expense_category_model.dart';
import '../../models/expense_model.dart';

class ExpenseService {
  static const String _baseUrl = 'https://mcleapi.dtl.lk/api/IMS/Finance';

  Future<Map<String, String>> _getApiHeaders() async {
    final token = await TokenStorageService().getAccessToken();

    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please log in again.');
    }

    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
  }

  dynamic _decodeApiResponse(http.Response response) {
    final decoded = jsonDecode(response.body);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        decoded['message'] ?? 'API request failed (${response.statusCode})',
      );
    }

    if (decoded is Map<String, dynamic> && decoded['isSuccess'] == false) {
      throw Exception(decoded['message'] ?? 'API request failed');
    }

    return decoded;
  }

  dynamic _getApiData(dynamic response) {
    if (response is Map<String, dynamic>) {
      final data = response['data'];

      if (data is Map<String, dynamic> && data.containsKey('data')) {
        return data['data'];
      }

      return data;
    }

    return response;
  }

  // GET Expense Categories
  Future<List<ExpenseCategoryModel>> getExpenseCategories() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/ExpenseCategories'),
      headers: await _getApiHeaders(),
    );

    final decoded = _decodeApiResponse(response);
    final data = _getApiData(decoded);

    if (data is List) {
      return data
          .map(
            (item) =>
                ExpenseCategoryModel.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList();
    }
    return [];
  }

  // GET Expenses
  Future<List<ExpenseModel>> getExpenses() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/Expenses'),
      headers: await _getApiHeaders(),
    );

    final decoded = _decodeApiResponse(response);
    final data = _getApiData(decoded);

    if (data is List) {
      return data
          .map((item) => ExpenseModel.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    }
    return [];
  }

  // GET Expense Details
  Future<ExpenseModel> getExpenseById(String id) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/Expense').replace(queryParameters: {'id': id}),
      headers: await _getApiHeaders(),
    );

    final decoded = _decodeApiResponse(response);
    final data = _getApiData(decoded);

    if (data is Map<String, dynamic>) {
      return ExpenseModel.fromJson(data);
    }

    throw Exception('Expense details not found');
  }

  // POST Create Expense
  Future<Map<String, dynamic>> createExpense({
    required String expenseCategoryId,
    required double amount,
    required String description,
    required String expenseDate,
    required String method,
    String? reference,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/CreateExpense'),
      headers: await _getApiHeaders(),
      body: jsonEncode({
        'expenseCategoryId': expenseCategoryId,
        'amount': amount,
        'description': description,
        'expenseDate': expenseDate,
        'method': method,
        'reference': reference,
      }),
    );

    final decoded = _decodeApiResponse(response);
    final data = _getApiData(decoded);

    if (data is Map<String, dynamic>) {
      return data;
    }

    throw Exception('Expense creation failed');
  }

  // POST Update Expense
  Future<Map<String, dynamic>> updateExpense({
    required String id,
    required String expenseCategoryId,
    required double amount,
    required String description,
    required String expenseDate,
    required String method,
    String? reference,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/UpdateExpense'),
      headers: await _getApiHeaders(),
      body: jsonEncode({
        'id': id,
        'expenseCategoryId': expenseCategoryId,
        'amount': amount,
        'description': description,
        'expenseDate': expenseDate,
        'method': method,
        'reference': reference,
      }),
    );

    final decoded = _decodeApiResponse(response);
    final data = _getApiData(decoded);

    if (data is Map<String, dynamic>) {
      return data;
    }

    throw Exception('Expense update failed');
  }

  // POST Delete Expense
  Future<void> deleteExpense(String id) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/DeleteExpense').replace(queryParameters: {'id': id}),
      headers: await _getApiHeaders(),
    );

    _decodeApiResponse(response);
  }

  // GET Expense Report
  Future<Map<String, dynamic>> getExpenseReport() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/ExpenseReport'),
      headers: await _getApiHeaders(),
    );

    final decoded = _decodeApiResponse(response);
    final data = _getApiData(decoded);

    if (data is Map<String, dynamic>) {
      return data;
    }

    throw Exception('Expense report not found');
  }
}
