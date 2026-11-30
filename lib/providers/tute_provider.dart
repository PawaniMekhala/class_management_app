import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../core/services/tute_service.dart';
import '../models/tute_model.dart';
import '../models/tute_distribution_model.dart';

class TuteProvider extends ChangeNotifier {
  final TuteService _service = TuteService();

  List<TuteModel> _tutes = [];
  List<TuteDistributionModel> _distributions = [];
  List<Map<String, dynamic>> _pendingMaterials = [];

  Map<String, dynamic>? _currentRoster;
  Map<String, dynamic>? _lastBulkDistribution;

  bool isLoading = false;
  bool isSubmitting = false;
  bool isRosterLoading = false;
  bool isDistributionLoading = false;
  bool isPendingLoading = false;

  // Error for the main Tutes/materials list.
  String? errorMessage;

  // Errors belonging to other API sections.
  String? operationErrorMessage;
  String? rosterErrorMessage;
  String? distributionErrorMessage;
  String? pendingErrorMessage;

  List<TuteModel> get tutes => List.unmodifiable(_tutes);

  List<TuteDistributionModel> get distributions =>
      List.unmodifiable(_distributions);

  List<Map<String, dynamic>> get pendingMaterials =>
      List.unmodifiable(_pendingMaterials);

  Map<String, dynamic>? get currentRoster => _currentRoster;

  Map<String, dynamic>? get lastBulkDistribution => _lastBulkDistribution;

  List<Map<String, dynamic>> get rosterStudents {
    final students = _currentRoster?['students'];

    if (students is! List) return [];

    return students
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  // MATERIALS
  Future<void> loadTutes(
    int instituteId, {
    String? classId,
    String? status,
    String? type,
    String? search,
  }) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      _tutes = await _service.getTutes(
        instituteId,
        classId: classId,
        status: status,
        type: type,
        search: search,
      );
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<TuteModel> loadTuteById({
    required String materialId,
    int instituteId = 0,
  }) {
    return _service.getTuteById(
      materialId: materialId,
      instituteId: instituteId,
    );
  }

  Future<void> createTute({
    required int instituteId,
    required int classId,
    String? classApiId,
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
    isSubmitting = true;
    operationErrorMessage = null;
    notifyListeners();

    try {
      final newTute = await _service.createTute(
        instituteId: instituteId,
        classId: classId,
        classApiId: classApiId ?? '',
        subjectId: subjectId,
        name: name,
        unitName: unitName,
        releaseDate: releaseDate,
        status: status,
        type: type,
        description: description,
        attachmentName: attachmentName,
        attachmentPath: attachmentPath,
        attachmentSize: attachmentSize,
      );

      _tutes.removeWhere((item) => item.apiId == newTute.apiId);
      _tutes.insert(0, newTute);
    } catch (e) {
      operationErrorMessage = e.toString();
      rethrow;
    } finally {
      isSubmitting = false;
      notifyListeners();
    }
  }

  Future<void> updateTute({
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
    isSubmitting = true;
    operationErrorMessage = null;
    notifyListeners();

    try {
      final updatedTute = await _service.updateTute(
        materialId: materialId,
        instituteId: instituteId,
        name: name,
        unitName: unitName,
        releaseDate: releaseDate,
        status: status,
        type: type,
        classApiId: classApiId,
        subjectId: subjectId,
        description: description,
      );

      final index = _tutes.indexWhere((item) => item.apiId == materialId);

      if (index != -1) {
        _tutes[index] = updatedTute;
      } else {
        _tutes.insert(0, updatedTute);
      }
    } catch (e) {
      operationErrorMessage = e.toString();
      rethrow;
    } finally {
      isSubmitting = false;
      notifyListeners();
    }
  }

  Future<void> deleteTute({required String materialId}) async {
    isSubmitting = true;
    operationErrorMessage = null;
    notifyListeners();

    try {
      await _service.deleteTute(materialId: materialId);
      _tutes.removeWhere((item) => item.apiId == materialId);
      _distributions.removeWhere((item) => item.materialId == materialId);
    } catch (e) {
      operationErrorMessage = e.toString();
      rethrow;
    } finally {
      isSubmitting = false;
      notifyListeners();
    }
  }

  // MATERIAL FILES
  Future<void> uploadFile({
    required String materialId,
    required Uint8List fileBytes,
    required String fileName,
  }) async {
    isSubmitting = true;
    operationErrorMessage = null;
    notifyListeners();

    try {
      await _service.uploadFile(
        materialId: materialId,
        fileBytes: fileBytes,
        fileName: fileName,
      );

      await _refreshMaterial(materialId);
    } catch (e) {
      operationErrorMessage = e.toString();
      rethrow;
    } finally {
      isSubmitting = false;
      notifyListeners();
    }
  }

  Future<void> removeFile({required String materialId}) async {
    isSubmitting = true;
    operationErrorMessage = null;
    notifyListeners();

    try {
      await _service.removeFile(materialId: materialId);
      await _refreshMaterial(materialId);
    } catch (e) {
      operationErrorMessage = e.toString();
      rethrow;
    } finally {
      isSubmitting = false;
      notifyListeners();
    }
  }

  Future<Uint8List> downloadFile({required String materialId}) {
    return _service.downloadFile(materialId: materialId);
  }

  Future<void> _refreshMaterial(String materialId) async {
    final updated = await _service.getTuteById(materialId: materialId);

    final index = _tutes.indexWhere((item) => item.apiId == materialId);

    if (index != -1) {
      _tutes[index] = updated;
    }

    notifyListeners();
  }

  // STUDENT MATERIALS
  Future<Map<String, dynamic>> getStudentMaterials({required String query}) {
    return _service.getStudentMaterials(query: query);
  }

  // INDIVIDUAL DISTRIBUTION
  Future<Map<String, dynamic>> distributeTute({
    required String materialId,
    String? studentId,
    String? qrCode,
  }) async {
    isSubmitting = true;
    operationErrorMessage = null;
    notifyListeners();

    try {
      final result = await _service.distributeTute(
        materialId: materialId,
        studentId: studentId,
        qrCode: qrCode,
      );

      await loadDistributions(materialId: materialId);
      await _refreshMaterial(materialId);

      return result;
    } catch (e) {
      operationErrorMessage = e.toString();
      rethrow;
    } finally {
      isSubmitting = false;
      notifyListeners();
    }
  }

  // ROSTER
  Future<void> loadRoster({
    required String materialId,
    String? classSessionId,
  }) async {
    isRosterLoading = true;
    rosterErrorMessage = null;
    notifyListeners();

    try {
      _currentRoster = await _service.getRoster(
        materialId: materialId,
        classSessionId: classSessionId,
      );
    } catch (e) {
      rosterErrorMessage = e.toString();
      rethrow;
    } finally {
      isRosterLoading = false;
      notifyListeners();
    }
  }

  void clearRoster() {
    _currentRoster = null;
    notifyListeners();
  }

  // BULK DISTRIBUTION
  Future<Map<String, dynamic>> bulkDistribute({
    required String materialId,
    String? classSessionId,
    required List<String> studentIds,
  }) async {
    isSubmitting = true;
    operationErrorMessage = null;
    notifyListeners();

    try {
      final result = await _service.bulkDistribute(
        materialId: materialId,
        classSessionId: classSessionId,
        studentIds: studentIds,
      );

      _lastBulkDistribution = result;

      await loadDistributions(materialId: materialId);
      await _refreshMaterial(materialId);
      await loadRoster(materialId: materialId, classSessionId: classSessionId);

      return result;
    } catch (e) {
      operationErrorMessage = e.toString();
      rethrow;
    } finally {
      isSubmitting = false;
      notifyListeners();
    }
  }

  // DISTRIBUTION HISTORY
  Future<void> loadDistributions({
    String? materialId,
    String? studentId,
    String? classId,
    String? reissueStatus,
    String? from,
    String? to,
  }) async {
    isDistributionLoading = true;
    distributionErrorMessage = null;
    notifyListeners();

    try {
      _distributions = await _service.getDistributions(
        materialId: materialId,
        studentId: studentId,
        classId: classId,
        reissueStatus: reissueStatus,
        from: from,
        to: to,
      );
    } catch (e) {
      distributionErrorMessage = e.toString();
      rethrow;
    } finally {
      isDistributionLoading = false;
      notifyListeners();
    }
  }

  // PENDING MATERIALS
  Future<void> loadPendingMaterials() async {
    isPendingLoading = true;
    pendingErrorMessage = null;
    notifyListeners();

    try {
      _pendingMaterials = await _service.getPendingMaterials();
    } catch (e) {
      pendingErrorMessage = e.toString();
      rethrow;
    } finally {
      isPendingLoading = false;
      notifyListeners();
    }
  }

  // REISSUE REQUESTS

  // REISSUE REQUESTS
  Future<String> requestReissue({
    required String distributionId,
    required String reason,
    String? materialId,
    String? studentId,
  }) async {
    isSubmitting = true;
    operationErrorMessage = null;
    notifyListeners();

    try {
      final message = await _service.requestReissue(
        distributionId: distributionId,
        reason: reason,
      );

      // Refresh the relevant distribution history.
      // Do not treat a refresh failure as a failed reissue request.
      if (materialId != null && materialId.trim().isNotEmpty) {
        try {
          await loadDistributions(materialId: materialId, studentId: studentId);
        } catch (_) {
          // The reissue API may already have succeeded.
        }
      }

      return message;
    } catch (e) {
      operationErrorMessage = e.toString();
      rethrow;
    } finally {
      isSubmitting = false;
      notifyListeners();
    }
  }

  Future<void> reviewReissue({
    required String distributionId,
    required bool approve,
    required String comment,
  }) async {
    isSubmitting = true;
    operationErrorMessage = null;
    notifyListeners();

    try {
      await _service.reviewReissue(
        distributionId: distributionId,
        approve: approve,
        comment: comment,
      );

      await loadDistributions();
    } catch (e) {
      operationErrorMessage = e.toString();
      rethrow;
    } finally {
      isSubmitting = false;
      notifyListeners();
    }
  }
}
