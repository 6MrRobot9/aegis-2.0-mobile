import 'dart:io';
import 'package:flutter/foundation.dart';
import '../data/models/emergency_report_model.dart';
import '../data/repositories/report_repository.dart';

class ReportViewModel extends ChangeNotifier {
  final ReportRepository _reportRepository;

  ReportViewModel({ReportRepository? reportRepository})
      : _reportRepository = reportRepository ?? ReportRepository();

  List<EmergencyReportModel> _reports = [];
  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;
  String? _successMessage;

  List<EmergencyReportModel> get reports => List.unmodifiable(_reports);
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  /// Submit a new emergency report.
  Future<bool> submitReport(
    EmergencyReportModel report,
    File? image,
  ) async {
    _isSubmitting = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
    try {
      await _reportRepository.submitReport(report, image);
      _successMessage = 'Emergency report submitted successfully.';
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  /// Load reports for a specific user (citizen view).
  void loadUserReports(String uid) {
    _isLoading = true;
    notifyListeners();
    _reportRepository.getUserReports(uid).listen(
      (reports) {
        _reports = reports;
        _isLoading = false;
        notifyListeners();
      },
      onError: (e) {
        _errorMessage = 'Failed to load reports: ${e.toString()}';
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  /// Load all reports (admin/responder view).
  void loadAllReports() {
    _isLoading = true;
    notifyListeners();
    _reportRepository.getAllReports().listen(
      (reports) {
        _reports = reports;
        _isLoading = false;
        notifyListeners();
      },
      onError: (e) {
        _errorMessage = 'Failed to load reports: ${e.toString()}';
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  /// Update a report's status (admin/responder action).
  Future<bool> updateStatus(
    String reportId,
    String status, {
    String? adminNote,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _reportRepository.updateReportStatus(
        reportId,
        status,
        adminNote: adminNote,
      );
      _successMessage = 'Report status updated to $status.';
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Stats helpers used in admin dashboard.
  int get totalCount => _reports.length;
  int get pendingCount =>
      _reports.where((r) => r.status == 'Pending').length;
  int get respondingCount =>
      _reports.where((r) => r.status == 'Responding').length;
  int get resolvedCount =>
      _reports.where((r) => r.status == 'Resolved').length;
  int get verifiedCount =>
      _reports.where((r) => r.status == 'Verified').length;
}
