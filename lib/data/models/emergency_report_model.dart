import 'package:cloud_firestore/cloud_firestore.dart';

class EmergencyReportModel {
  final String reportId;
  final String reporterUid;
  final String reporterName;
  final String reporterPhone;
  final String emergencyType;
  final String description;
  final double latitude;
  final double longitude;
  final String address;
  final String? imageUrl;
  final String status; // Pending, Verified, Responding, Resolved, Rejected
  final String? adminNote;
  final DateTime createdAt;
  final DateTime updatedAt;

  const EmergencyReportModel({
    required this.reportId,
    required this.reporterUid,
    required this.reporterName,
    required this.reporterPhone,
    required this.emergencyType,
    required this.description,
    required this.latitude,
    required this.longitude,
    required this.address,
    this.imageUrl,
    required this.status,
    this.adminNote,
    required this.createdAt,
    required this.updatedAt,
  });

  factory EmergencyReportModel.fromJson(Map<String, dynamic> json) {
    return EmergencyReportModel(
      reportId: json['reportId'] as String? ?? '',
      reporterUid: json['reporterUid'] as String? ?? '',
      reporterName: json['reporterName'] as String? ?? '',
      reporterPhone: json['reporterPhone'] as String? ?? '',
      emergencyType: json['emergencyType'] as String? ?? '',
      description: json['description'] as String? ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      address: json['address'] as String? ?? '',
      imageUrl: json['imageUrl'] as String?,
      status: json['status'] as String? ?? 'Pending',
      adminNote: json['adminNote'] as String?,
      createdAt: json['createdAt'] is Timestamp
          ? (json['createdAt'] as Timestamp).toDate()
          : DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
              DateTime.now(),
      updatedAt: json['updatedAt'] is Timestamp
          ? (json['updatedAt'] as Timestamp).toDate()
          : DateTime.tryParse(json['updatedAt']?.toString() ?? '') ??
              DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'reportId': reportId,
      'reporterUid': reporterUid,
      'reporterName': reporterName,
      'reporterPhone': reporterPhone,
      'emergencyType': emergencyType,
      'description': description,
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
      'imageUrl': imageUrl,
      'status': status,
      'adminNote': adminNote,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  EmergencyReportModel copyWith({
    String? reportId,
    String? reporterUid,
    String? reporterName,
    String? reporterPhone,
    String? emergencyType,
    String? description,
    double? latitude,
    double? longitude,
    String? address,
    String? imageUrl,
    String? status,
    String? adminNote,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return EmergencyReportModel(
      reportId: reportId ?? this.reportId,
      reporterUid: reporterUid ?? this.reporterUid,
      reporterName: reporterName ?? this.reporterName,
      reporterPhone: reporterPhone ?? this.reporterPhone,
      emergencyType: emergencyType ?? this.emergencyType,
      description: description ?? this.description,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      address: address ?? this.address,
      imageUrl: imageUrl ?? this.imageUrl,
      status: status ?? this.status,
      adminNote: adminNote ?? this.adminNote,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() =>
      'EmergencyReportModel(reportId: $reportId, type: $emergencyType, status: $status)';
}
