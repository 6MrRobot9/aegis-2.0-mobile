import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../data/models/emergency_report_model.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/report_viewmodel.dart';
import '../widgets/status_badge.dart';

class ReportDetailsScreen extends StatefulWidget {
  final EmergencyReportModel report;

  const ReportDetailsScreen({super.key, required this.report});

  @override
  State<ReportDetailsScreen> createState() => _ReportDetailsScreenState();
}

class _ReportDetailsScreenState extends State<ReportDetailsScreen> {
  String? _selectedStatus;
  final _adminNoteController = TextEditingController();
  bool _isSaving = false;

  static const _navyColor = Color(0xFF0A1628);
  static const _cyanColor = Color(0xFF00BCD4);
  static const _redColor = Color(0xFFD32F2F);

  static const List<String> _statuses = [
    'Pending',
    'Verified',
    'Responding',
    'Resolved',
    'Rejected',
  ];

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.report.status;
    _adminNoteController.text = widget.report.adminNote ?? '';
  }

  @override
  void dispose() {
    _adminNoteController.dispose();
    super.dispose();
  }

  Future<void> _saveStatus() async {
    if (_selectedStatus == null) return;
    setState(() => _isSaving = true);
    final reportVM = context.read<ReportViewModel>();
    final success = await reportVM.updateStatus(
      widget.report.reportId,
      _selectedStatus!,
      adminNote: _adminNoteController.text.trim().isNotEmpty
          ? _adminNoteController.text.trim()
          : null,
    );
    if (!mounted) return;
    setState(() => _isSaving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(success
            ? 'Status updated to $_selectedStatus'
            : reportVM.errorMessage ?? 'Failed to update'),
        backgroundColor: success ? Colors.green : _redColor,
      ),
    );
  }

  IconData get _typeIcon {
    switch (widget.report.emergencyType) {
      case 'Medical Emergency':
        return Icons.local_hospital;
      case 'Fire Incident':
        return Icons.local_fire_department;
      case 'Road Accident':
        return Icons.car_crash;
      case 'Crime / Security':
      case 'Crime / Security Concern':
        return Icons.security;
      case 'Natural Disaster':
        return Icons.storm;
      case 'Road Obstruction':
        return Icons.warning;
      default:
        return Icons.emergency;
    }
  }

  @override
  Widget build(BuildContext context) {
    final authVM = context.watch<AuthViewModel>();
    final user = authVM.currentUser;
    final isAdminOrResponder =
        user != null && (user.isAdmin || user.isResponder);
    final report = widget.report;
    final dateStr =
        DateFormat('MMMM d, yyyy • h:mm a').format(report.createdAt);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: _navyColor,
        title: const Text('Report Details'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.07),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(_typeIcon, color: _redColor, size: 28),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          report.emergencyType,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: _navyColor,
                          ),
                        ),
                      ),
                      StatusBadge(status: report.status),
                    ],
                  ),
                  const Divider(height: 20),
                  _infoRow(Icons.person_outline, 'Reporter',
                      report.reporterName),
                  const SizedBox(height: 8),
                  _infoRow(Icons.phone_outlined, 'Phone',
                      report.reporterPhone),
                  const SizedBox(height: 8),
                  _infoRow(
                      Icons.access_time_outlined, 'Date Reported', dateStr),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Description
            _sectionCard(
              title: 'Description',
              child: Text(
                report.description.isNotEmpty
                    ? report.description
                    : 'No description provided.',
                style: const TextStyle(fontSize: 14, height: 1.5),
              ),
            ),
            const SizedBox(height: 14),

            // Location
            _sectionCard(
              title: 'Location',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.location_on,
                          color: _redColor, size: 18),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          report.address.isNotEmpty
                              ? report.address
                              : 'Address not available',
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Lat: ${report.latitude.toStringAsFixed(6)}, Lng: ${report.longitude.toStringAsFixed(6)}',
                    style:
                        TextStyle(fontSize: 11, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 12),
                  // Mini map
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      height: 180,
                      child: GoogleMap(
                        initialCameraPosition: CameraPosition(
                          target: LatLng(report.latitude, report.longitude),
                          zoom: 15,
                        ),
                        markers: {
                          Marker(
                            markerId: MarkerId(report.reportId),
                            position:
                                LatLng(report.latitude, report.longitude),
                          ),
                        },
                        myLocationButtonEnabled: false,
                        zoomControlsEnabled: false,
                        liteModeEnabled: true,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Image
            if (report.imageUrl != null && report.imageUrl!.isNotEmpty)
              _sectionCard(
                title: 'Photo Evidence',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: CachedNetworkImage(
                    imageUrl: report.imageUrl!,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Container(
                      height: 200,
                      color: Colors.grey.shade200,
                      child: const Center(
                          child: CircularProgressIndicator()),
                    ),
                    errorWidget: (_, __, ___) => Container(
                      height: 150,
                      color: Colors.grey.shade200,
                      child: const Center(
                        child: Icon(Icons.image_not_supported,
                            size: 48, color: Colors.grey),
                      ),
                    ),
                  ),
                ),
              ),

            if (report.imageUrl != null && report.imageUrl!.isNotEmpty)
              const SizedBox(height: 14),

            // Admin note
            if (report.adminNote != null && report.adminNote!.isNotEmpty)
              _sectionCard(
                title: 'Authority Note',
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: _cyanColor.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: _cyanColor.withOpacity(0.3)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.note_outlined,
                          color: _cyanColor, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          report.adminNote!,
                          style:
                              const TextStyle(fontSize: 13, height: 1.5),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            if (report.adminNote != null && report.adminNote!.isNotEmpty)
              const SizedBox(height: 14),

            // Admin/Responder status update panel
            if (isAdminOrResponder) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: _cyanColor.withOpacity(0.3)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.admin_panel_settings,
                            color: _cyanColor, size: 20),
                        const SizedBox(width: 8),
                        const Text(
                          'Update Report Status',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: _navyColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      value: _selectedStatus,
                      decoration: const InputDecoration(
                        labelText: 'Status',
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.all(Radius.circular(10)),
                        ),
                      ),
                      items: _statuses
                          .map((s) => DropdownMenuItem(
                              value: s, child: Text(s)))
                          .toList(),
                      onChanged: (val) =>
                          setState(() => _selectedStatus = val),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _adminNoteController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Authority Note (Optional)',
                        hintText: 'Add a note for the reporter...',
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.all(Radius.circular(10)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _isSaving ? null : _saveStatus,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _navyColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: _isSaving
                            ? const CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2)
                            : const Text('Save Changes',
                                style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: Colors.grey),
        const SizedBox(width: 8),
        Text('$label: ',
            style: const TextStyle(
                fontWeight: FontWeight.w500, fontSize: 13, color: Colors.grey)),
        Expanded(
          child: Text(value,
              style: const TextStyle(fontSize: 13, color: Colors.black87)),
        ),
      ],
    );
  }

  Widget _sectionCard({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: _navyColor,
            ),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}
