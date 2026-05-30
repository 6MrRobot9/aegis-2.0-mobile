import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/auth_viewmodel.dart';
import '../../navigation/app_router.dart';

class CitizenHomeScreen extends StatelessWidget {
  const CitizenHomeScreen({super.key});

  static const _navyColor = Color(0xFF0A1628);
  static const _cyanColor = Color(0xFF00BCD4);
  static const _redColor = Color(0xFFD32F2F);

  @override
  Widget build(BuildContext context) {
    final authVM = context.watch<AuthViewModel>();
    final user = authVM.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: _navyColor,
        title: Row(
          children: [
            const Icon(Icons.shield, color: _cyanColor, size: 22),
            const SizedBox(width: 8),
            const Text(
              'AEGIS 2.0',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
        actions: [
          Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu, color: Colors.white),
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
          ),
        ],
      ),
      drawer: _buildDrawer(context, authVM),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [_navyColor, Color(0xFF1A2F4B)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: _navyColor.withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: _cyanColor,
                        radius: 24,
                        child: Text(
                          user?.fullName.isNotEmpty == true
                              ? user!.fullName[0].toUpperCase()
                              : 'U',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Welcome back,',
                              style: TextStyle(
                                  color: Colors.white.withOpacity(0.7),
                                  fontSize: 13),
                            ),
                            Text(
                              user?.fullName ?? 'Citizen',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Stay safe. Report emergencies immediately.',
                    style: TextStyle(color: _cyanColor, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Emergency Report CTA button
            SizedBox(
              width: double.infinity,
              height: 64,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.pushNamed(
                    context, AppRouter.emergencyReport),
                icon: const Icon(Icons.warning_rounded, size: 28),
                label: const Text(
                  'REPORT EMERGENCY',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _redColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 4,
                  shadowColor: _redColor.withOpacity(0.5),
                ),
              ),
            ),
            const SizedBox(height: 28),

            const Text(
              'Quick Actions',
              style: TextStyle(
                color: _navyColor,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 14),

            // Grid of quick actions
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              childAspectRatio: 1.1,
              children: [
                _QuickActionCard(
                  title: 'My Reports',
                  subtitle: 'Track your submissions',
                  icon: Icons.list_alt_rounded,
                  color: _navyColor,
                  onTap: () =>
                      Navigator.pushNamed(context, AppRouter.myReports),
                ),
                _QuickActionCard(
                  title: 'Live Map',
                  subtitle: 'View nearby incidents',
                  icon: Icons.map_rounded,
                  color: const Color(0xFF1565C0),
                  onTap: () =>
                      Navigator.pushNamed(context, AppRouter.mapScreen),
                ),
                _QuickActionCard(
                  title: 'Emergency\nHotlines',
                  subtitle: 'Quick contacts',
                  icon: Icons.phone_in_talk_rounded,
                  color: const Color(0xFF2E7D32),
                  onTap: () => _showHotlines(context),
                ),
                _QuickActionCard(
                  title: 'Safety Tips',
                  subtitle: 'Be prepared',
                  icon: Icons.health_and_safety_rounded,
                  color: const Color(0xFFE65100),
                  onTap: () => _showSafetyTips(context),
                ),
              ],
            ),
            const SizedBox(height: 28),

            // Status info
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: _cyanColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.info_outline, color: _cyanColor),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'System Status',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: _navyColor,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'AEGIS 2.0 is operational and monitoring your area.',
                          style: TextStyle(
                              fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context, AuthViewModel authVM) {
    final user = authVM.currentUser;
    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(color: _navyColor),
            currentAccountPicture: CircleAvatar(
              backgroundColor: _cyanColor,
              child: Text(
                user?.fullName.isNotEmpty == true
                    ? user!.fullName[0].toUpperCase()
                    : 'U',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold),
              ),
            ),
            accountName: Text(
              user?.fullName ?? 'Citizen',
              style:
                  const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            accountEmail: Text(user?.email ?? ''),
          ),
          ListTile(
            leading: const Icon(Icons.home_outlined, color: _navyColor),
            title: const Text('Home'),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading:
                const Icon(Icons.list_alt_outlined, color: _navyColor),
            title: const Text('My Reports'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, AppRouter.myReports);
            },
          ),
          ListTile(
            leading: const Icon(Icons.map_outlined, color: _navyColor),
            title: const Text('Live Map'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, AppRouter.mapScreen);
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: _redColor),
            title: const Text('Logout',
                style: TextStyle(color: _redColor)),
            onTap: () async {
              Navigator.pop(context);
              await authVM.logout();
              if (context.mounted) {
                Navigator.pushReplacementNamed(context, AppRouter.login);
              }
            },
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'AEGIS 2.0 v1.0.0',
              style: TextStyle(color: Colors.grey.shade400, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  void _showHotlines(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Emergency Hotlines'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _HotlineItem(label: 'National Emergency', number: '911'),
            _HotlineItem(label: 'Philippine Red Cross', number: '143'),
            _HotlineItem(label: 'PNP Hotline', number: '117'),
            _HotlineItem(
                label: 'Bureau of Fire Protection', number: '(02) 426-0219'),
            _HotlineItem(
                label: 'NDRRMC Operations Center', number: '(02) 8911-5061'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showSafetyTips(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Safety Tips'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('1. Stay calm during emergencies.',
                  style: TextStyle(height: 1.8)),
              Text('2. Call 911 for life-threatening situations.',
                  style: TextStyle(height: 1.8)),
              Text('3. Report incidents accurately with your location.',
                  style: TextStyle(height: 1.8)),
              Text('4. Do not approach fire or crime scenes.',
                  style: TextStyle(height: 1.8)),
              Text('5. Keep a first aid kit at home.',
                  style: TextStyle(height: 1.8)),
              Text('6. Know your evacuation routes.',
                  style: TextStyle(height: 1.8)),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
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
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const Spacer(),
            Text(
              title,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(color: Colors.grey, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}

class _HotlineItem extends StatelessWidget {
  final String label;
  final String number;

  const _HotlineItem({required this.label, required this.number});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(label,
                style: const TextStyle(fontWeight: FontWeight.w500)),
          ),
          Text(number,
              style: const TextStyle(
                  color: Color(0xFF0A1628), fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
