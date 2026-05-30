import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../models/emergency_report_model.dart';
import '../services/firebase_service.dart';

class ReportRepository {
  final FirebaseService _firebase;

  ReportRepository({FirebaseService? firebaseService})
      : _firebase = firebaseService ?? FirebaseService();

  /// Submit a new emergency report, optionally uploading an image.
  Future<EmergencyReportModel> submitReport(
    EmergencyReportModel report,
    File? image,
  ) async {
    try {
      final docRef = _firebase.reportsCollection.doc();
      String? imageUrl;

      if (image != null) {
        imageUrl = await _uploadImage(docRef.id, image);
      }

      final finalReport = report.copyWith(
        reportId: docRef.id,
        imageUrl: imageUrl,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await docRef.set(finalReport.toJson());
      return finalReport;
    } catch (e) {
      throw Exception('Failed to submit report: ${e.toString()}');
    }
  }

  /// Stream of reports for a specific user.
  Stream<List<EmergencyReportModel>> getUserReports(String uid) {
    return _firebase.reportsCollection
        .where('reporterUid', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => EmergencyReportModel.fromJson(doc.data()))
            .toList());
  }

  /// Stream of all reports (for admin/responder).
  Stream<List<EmergencyReportModel>> getAllReports() {
    return _firebase.reportsCollection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => EmergencyReportModel.fromJson(doc.data()))
            .toList());
  }

  /// Update the status and optional admin note of a report.
  Future<void> updateReportStatus(
    String reportId,
    String status, {
    String? adminNote,
  }) async {
    try {
      final data = <String, dynamic>{
        'status': status,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      };
      if (adminNote != null) {
        data['adminNote'] = adminNote;
      }
      await _firebase.reportsCollection.doc(reportId).update(data);
    } catch (e) {
      throw Exception('Failed to update report status: ${e.toString()}');
    }
  }

  /// Fetch a single report by ID.
  Future<EmergencyReportModel?> getReportById(String reportId) async {
    try {
      final doc =
          await _firebase.reportsCollection.doc(reportId).get();
      if (!doc.exists || doc.data() == null) return null;
      return EmergencyReportModel.fromJson(doc.data()!);
    } catch (e) {
      throw Exception('Failed to fetch report: ${e.toString()}');
    }
  }

  Future<String> _uploadImage(String reportId, File image) async {
    final ref = _firebase.reportImagesRef
        .child('$reportId.jpg');
    final uploadTask = await ref.putFile(
      image,
      SettableMetadata(contentType: 'image/jpeg'),
    );
    return await uploadTask.ref.getDownloadURL();
  }
}
