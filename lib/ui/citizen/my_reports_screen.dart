import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/report_viewmodel.dart';
import '../../navigation/app_router.dart';
import '../widgets/report_card.dart';

class MyReportsScreen extends StatefulWidget {
  const MyReportsScreen({super.key});

  @override
  State<MyReportsScreen> createState() => _MyReportsScreenState();
}

class _MyReportsScreenState extends State<MyReportsScreen> {
  static const _navyColor = Color(0xFF0A1628);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authVM = context.read<AuthViewModel>();
      final reportVM = context.read<ReportViewModel>();
      if (authVM.currentUser != null) {
        reportVM.loadUserReports(authVM.currentUser!.uid);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: _navyColor,
        title: const Text('My Reports'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () {
              final authVM = context.read<AuthViewModel>();
              final reportVM = context.read<ReportViewModel>();
              if (authVM.currentUser != null) {
                reportVM.loadUserReports(authVM.currentUser!.uid);
              }
            },
          ),
        ],
      ),
      body: Consumer<ReportViewModel>(
        builder: (context, reportVM, _) {
          if (reportVM.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (reportVM.errorMessage != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline,
                      color: Colors.red, size: 48),
                  const SizedBox(height: 12),
                  Text(reportVM.errorMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.grey)),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      final authVM = context.read<AuthViewModel>();
                      if (authVM.currentUser != null) {
                        reportVM.loadUserReports(authVM.currentUser!.uid);
                      }
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (reportVM.reports.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.assignment_outlined,
                      size: 80, color: Colors.grey.shade300),
                  const SizedBox(height: 16),
                  const Text(
                    'No Reports Yet',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0A1628),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'You have not submitted any emergency reports.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () => Navigator.pushNamed(
                        context, AppRouter.emergencyReport),
                    icon: const Icon(Icons.add),
                    label: const Text('Report Emergency'),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              final authVM = context.read<AuthViewModel>();
              if (authVM.currentUser != null) {
                reportVM.loadUserReports(authVM.currentUser!.uid);
              }
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: reportVM.reports.length,
              itemBuilder: (_, index) {
                final report = reportVM.reports[index];
                return ReportCard(
                  report: report,
                  onTap: () => Navigator.pushNamed(
                    context,
                    AppRouter.reportDetails,
                    arguments: report,
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () =>
            Navigator.pushNamed(context, AppRouter.emergencyReport),
        backgroundColor: const Color(0xFFD32F2F),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('New Report',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }
}
