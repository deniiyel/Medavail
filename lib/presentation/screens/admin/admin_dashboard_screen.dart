import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/notification_listener_widget.dart';
import 'admin_overview_tab.dart';
// lib/presentation/screens/admin/admin_dashboard_screen.dart


class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _selectedIndex = 0;

  final List<_AdminNavItem> _navItems = [
    _AdminNavItem(Icons.dashboard_rounded, Icons.dashboard_outlined, 'Overview'),
    _AdminNavItem(Icons.local_pharmacy_rounded, Icons.local_pharmacy_outlined, 'Pharmacies'),
    _AdminNavItem(Icons.people_rounded, Icons.people_outlined, 'Users'),
    _AdminNavItem(Icons.receipt_long_rounded, Icons.receipt_long_outlined, 'Reservations'),
  ];

  late final List<Widget> _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = [
      const AdminOverviewTab(),
      const AdminPharmaciesTab(),
      const AdminUsersTab(),
      const AdminReservationsTab(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 900;
    final auth = context.read<AuthProvider>();
    final uid = auth.currentUser?.uid ?? '';

    if (isWide) {
      return NotificationListenerWidget(
        recipientId: uid,
        child: Scaffold(
        body: Row(
          children: [
            // Admin Sidebar
            Container(
              width: 260,
              color: const Color(0xFF0A1628),
              child: Column(
                children: [
                  // Logo
                  Container(
                    padding: const EdgeInsets.fromLTRB(24, 40, 24, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFC62828),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.admin_panel_settings_rounded,
                                  color: Colors.white, size: 22),
                            ),
                            const SizedBox(width: 12),
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'MedAvail',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  'Admin Console',
                                  style: TextStyle(
                                    color: Color(0xFF90A4AE),
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFC62828).withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: const Color(0xFFC62828).withValues(alpha: 0.2),
                            ),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 16,
                                backgroundColor: const Color(0xFFC62828),
                                child: Text(
                                  auth.currentUser?.name.isNotEmpty == true
                                      ? auth.currentUser!.name[0].toUpperCase()
                                      : 'A',
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      auth.currentUser?.name ?? 'Admin',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const Text(
                                      'Super Admin',
                                      style: TextStyle(
                                          color: Color(0xFF90A4AE), fontSize: 11),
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

                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24),
                    child: Divider(color: Color(0xFF1E2D3D), height: 1),
                  ),
                  const SizedBox(height: 12),

                  // Nav items
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Column(
                        children: List.generate(_navItems.length, (i) {
                          final item = _navItems[i];
                          final isSelected = _selectedIndex == i;
                          return GestureDetector(
                            onTap: () => setState(() => _selectedIndex = i),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              margin: const EdgeInsets.only(bottom: 4),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 12),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? const Color(0xFFC62828).withValues(alpha: 0.15)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(10),
                                border: isSelected
                                    ? Border.all(
                                        color: const Color(0xFFC62828)
                                            .withValues(alpha: 0.3))
                                    : null,
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    isSelected
                                        ? item.activeIcon
                                        : item.inactiveIcon,
                                    color: isSelected
                                        ? const Color(0xFFEF9A9A)
                                        : const Color(0xFF607D8B),
                                    size: 20,
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    item.label,
                                    style: TextStyle(
                                      color: isSelected
                                          ? Colors.white
                                          : const Color(0xFF90A4AE),
                                      fontWeight: isSelected
                                          ? FontWeight.w600
                                          : FontWeight.w400,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                  ),

                  // Wah Cantt label
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.04),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.location_city_rounded,
                              size: 14, color: Color(0xFF607D8B)),
                          SizedBox(width: 6),
                          Text(
                            'Wah Cantt Region',
                            style: TextStyle(
                                color: Color(0xFF607D8B), fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Logout
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: GestureDetector(
                      onTap: () async {
                        await context.read<AuthProvider>().signOut();
                        if (context.mounted) {
                          Navigator.pushReplacementNamed(context, '/login-web');
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.04),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.logout_rounded,
                                color: Color(0xFF607D8B), size: 20),
                            SizedBox(width: 12),
                            Text(
                              'Sign Out',
                              style: TextStyle(
                                  color: Color(0xFF90A4AE), fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Content
            Expanded(
              child: Container(
                color: const Color(AppColors.bgLight),
                child: _tabs[_selectedIndex],
              ),
            ),
          ],
        ),
      ),   // closes NotificationListenerWidget child (Scaffold)
    );     // closes NotificationListenerWidget
    }

    // Mobile admin layout
    return NotificationListenerWidget(
      recipientId: uid,
      child: Scaffold(
        appBar: AppBar(
          title: Text(_navItems[_selectedIndex].label),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout_rounded),
              tooltip: 'Sign Out',
              onPressed: () async {
                await context.read<AuthProvider>().signOut();
                if (context.mounted) {
                  Navigator.pushReplacementNamed(context, '/login');
                }
              },
            ),
          ],
        ),
        body: _tabs[_selectedIndex],
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (i) => setState(() => _selectedIndex = i),
          destinations: _navItems
              .map((item) => NavigationDestination(
                    icon: Icon(item.inactiveIcon),
                    selectedIcon: Icon(item.activeIcon),
                    label: item.label,
                  ))
              .toList(),
        ),
      ),
    );
  }
}

class _AdminNavItem {
  final IconData activeIcon;
  final IconData inactiveIcon;
  final String label;
  const _AdminNavItem(this.activeIcon, this.inactiveIcon, this.label);
}
