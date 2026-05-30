import 'package:flutter/material.dart';

import '../data/models/emergency_report_model.dart';
import '../ui/auth/login_screen.dart';
import '../ui/auth/register_screen.dart';
import '../ui/citizen/citizen_home_screen.dart';
import '../ui/citizen/emergency_report_screen.dart';
import '../ui/citizen/my_reports_screen.dart';
import '../ui/citizen/report_details_screen.dart';
import '../ui/admin/admin_dashboard_screen.dart';
import '../ui/map/map_screen.dart';
import '../ui/splash_screen.dart';

class AppRouter {
  // Route names
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String citizenHome = '/citizen-home';
  static const String emergencyReport = '/emergency-report';
  static const String myReports = '/my-reports';
  static const String reportDetails = '/report-details';
  static const String adminDashboard = '/admin-dashboard';
  static const String mapScreen = '/map';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());

      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());

      case register:
        return MaterialPageRoute(builder: (_) => const RegisterScreen());

      case citizenHome:
        return MaterialPageRoute(builder: (_) => const CitizenHomeScreen());

      case emergencyReport:
        return MaterialPageRoute(
            builder: (_) => const EmergencyReportScreen());

      case myReports:
        return MaterialPageRoute(builder: (_) => const MyReportsScreen());

      case reportDetails:
        final report = settings.arguments as EmergencyReportModel;
        return MaterialPageRoute(
          builder: (_) => ReportDetailsScreen(report: report),
        );

      case adminDashboard:
        return MaterialPageRoute(
            builder: (_) => const AdminDashboardScreen());

      case mapScreen:
        return MaterialPageRoute(builder: (_) => const MapScreen());

      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
        );
    }
  }
}
