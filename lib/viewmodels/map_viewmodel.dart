import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../data/models/emergency_report_model.dart';
import '../data/repositories/report_repository.dart';

class MapViewModel extends ChangeNotifier {
  final ReportRepository _reportRepository;

  MapViewModel({ReportRepository? reportRepository})
      : _reportRepository = reportRepository ?? ReportRepository();

  List<EmergencyReportModel> _mapReports = [];
  Set<Marker> _markers = {};
  bool _isLoading = false;
  EmergencyReportModel? _selectedReport;

  List<EmergencyReportModel> get mapReports =>
      List.unmodifiable(_mapReports);
  Set<Marker> get markers => Set.unmodifiable(_markers);
  bool get isLoading => _isLoading;
  EmergencyReportModel? get selectedReport => _selectedReport;

  void selectReport(EmergencyReportModel? report) {
    _selectedReport = report;
    notifyListeners();
  }

  /// Load all reports and build markers.
  void loadReports(void Function(EmergencyReportModel) onMarkerTap) {
    _isLoading = true;
    notifyListeners();
    _reportRepository.getAllReports().listen(
      (reports) {
        _mapReports = reports;
        buildMarkers(onMarkerTap);
        _isLoading = false;
        notifyListeners();
      },
      onError: (_) {
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  /// Build Google Maps markers from the loaded reports.
  void buildMarkers(void Function(EmergencyReportModel) onMarkerTap) {
    _markers = _mapReports.map((report) {
      return Marker(
        markerId: MarkerId(report.reportId),
        position: LatLng(report.latitude, report.longitude),
        icon: BitmapDescriptor.defaultMarkerWithHue(
          _hueForStatus(report.status),
        ),
        infoWindow: InfoWindow(
          title: report.emergencyType,
          snippet: report.address,
        ),
        onTap: () => onMarkerTap(report),
      );
    }).toSet();
    notifyListeners();
  }

  double _hueForStatus(String status) {
    switch (status) {
      case 'Pending':
        return BitmapDescriptor.hueOrange;
      case 'Verified':
        return BitmapDescriptor.hueBlue;
      case 'Responding':
        return BitmapDescriptor.hueRed;
      case 'Resolved':
        return BitmapDescriptor.hueGreen;
      case 'Rejected':
        return BitmapDescriptor.hueViolet;
      default:
        return BitmapDescriptor.hueYellow;
    }
  }

  Color colorForStatus(String status) {
    switch (status) {
      case 'Pending':
        return Colors.orange;
      case 'Verified':
        return Colors.blue;
      case 'Responding':
        return Colors.red;
      case 'Resolved':
        return Colors.green;
      case 'Rejected':
        return Colors.grey;
      default:
        return Colors.yellow;
    }
  }
}
