import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../data/models/emergency_report_model.dart';
import 'status_badge.dart';

class ReportCard extends StatelessWidget {
  final EmergencyReportModel report;
  final VoidCallback? onTap;

  const ReportCard({
    super.key,
    required this.report,
    this.onTap,
  });

  static const _navyColor = Color(0xFF0A1628);

  IconData get _typeIcon {
    switch (report.emergencyType) {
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

  Color get _typeColor {
    switch (report.emergencyType) {
      case 'Medical Emergency':
        return Colors.pink.shade700;
      case 'Fire Incident':
        return Colors.deepOrange;
      case 'Road Accident':
        return Colors.brown;
      case 'Crime / Security':
      case 'Crime / Security Concern':
        return Colors.indigo;
      case 'Natural Disaster':
        return Colors.teal;
      case 'Road Obstruction':
        return Colors.amber.shade800;
      default:
        return _navyColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateStr =
        DateFormat('MMM d, y • h:mm a').format(report.createdAt);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.07),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: _typeColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(_typeIcon, color: _typeColor, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        report.emergencyType,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: _navyColor,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        dateStr,
                        style: TextStyle(
                            fontSize: 11, color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
                StatusBadge(status: report.status, fontSize: 11),
              ],
            ),
            if (report.description.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                report.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13, color: Colors.black87),
              ),
            ],
            if (report.address.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.location_on_outlined,
                      size: 14, color: Colors.grey),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      report.address,
                      style: const TextStyle(
                          fontSize: 12, color: Colors.grey),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  'View Details',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.blue.shade700,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(Icons.arrow_forward_ios,
                    size: 11, color: Colors.blue.shade700),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
