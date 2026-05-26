import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/models/pharmacy_model.dart';
import '../../../data/services/pharmacy_service.dart';
import '../../providers/auth_provider.dart';
import 'pharmacy_overview_tab.dart';
import 'pharmacy_inventory_tab.dart';
import 'pharmacy_reservations_tab.dart';
import 'pharmacy_profile_tab.dart';
import '../../widgets/notification_bell.dart';
import '../../widgets/notification_listener_widget.dart';
// lib/presentation/screens/pharmacy/pharmacy_dashboard_screen.dart


class PharmacyDashboardScreen extends StatefulWidget {
  const PharmacyDashboardScreen({super.key});

  @override
  State<PharmacyDashboardScreen> createState() => _PharmacyDashboardScreenState();
}

class _PharmacyDashboardScreenState extends State<PharmacyDashboardScreen> {
  int _selectedIndex = 0;

  final List<_NavItem> _navItems = [
    _NavItem(Icons.dashboard_rounded, Icons.dashboard_outlined, 'Overview'),
    _NavItem(Icons.inventory_2_rounded, Icons.inventory_2_outlined, 'Inventory'),
    _NavItem(Icons.receipt_long_rounded, Icons.receipt_long_outlined, 'Reservations'),
    _NavItem(Icons.store_rounded, Icons.store_outlined, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    final uid = context.read<AuthProvider>().currentUser?.uid ?? '';
    final isWide = MediaQuery.of(context).size.width > 900;

    return StreamBuilder<PharmacyModel?>(
      stream: context.read<PharmacyService>().streamPharmacy(uid),
      builder: (context, snap) {
        final pharmacy = snap.data;

        // Pending approval wall
        if (pharmacy != null && !pharmacy.isApproved) {
          return _buildPendingScreen(pharmacy);
        }

        final tabs = pharmacy != null
            ? [
                PharmacyOverviewTab(pharmacy: pharmacy),
                PharmacyInventoryTab(pharmacy: pharmacy),
                PharmacyReservationsTab(pharmacy: pharmacy),
                PharmacyProfileTab(pharmacy: pharmacy),
              ]
            : List.generate(4, (_) => const Center(child: CircularProgressIndicator()));

        if (isWide) {
          return NotificationListenerWidget(
            recipientId: uid,
            child: _buildWebLayout(tabs, pharmacy),
          );
        }
        return NotificationListenerWidget(
          recipientId: uid,
          child: _buildMobileLayout(tabs),
        );
      },
    );
  }

  Widget _buildWebLayout(List<Widget> tabs, PharmacyModel? pharmacy) {
    return Scaffold(
      body: Row(
        children: [
          // Sidebar
          Container(
            width: 260,
            color: const Color(AppColors.dashboardBg),
            child: Column(
              children: [
                // Logo area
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
                              color: const Color(AppColors.primaryBlue),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.local_pharmacy_rounded,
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
                                'Pharmacy Portal',
                                style: TextStyle(
                                  color: Color(0xFF90A4AE),
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      if (pharmacy != null) ...[
                        const SizedBox(height: 20),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 18,
                                backgroundColor: const Color(AppColors.primaryBlue),
                                child: Text(
                                  pharmacy.name[0].toUpperCase(),
                                  style: const TextStyle(
                                      color: Colors.white, fontWeight: FontWeight.w700),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      pharmacy.name,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      pharmacy.ownerName,
                                      style: const TextStyle(
                                        color: Color(0xFF90A4AE),
                                        fontSize: 11,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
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
                                  ? const Color(AppColors.primaryBlue).withValues(alpha: 0.15)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                              border: isSelected
                                  ? Border.all(
                                      color: const Color(AppColors.primaryBlue)
                                          .withValues(alpha: 0.3))
                                  : null,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  isSelected ? item.activeIcon : item.inactiveIcon,
                                  color: isSelected
                                      ? const Color(AppColors.dashboardAccent)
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

                // Notifications + Logout row
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: NotificationBell(
                          recipientId: context.read<AuthProvider>().currentUser?.uid ?? '',
                          iconColor: const Color(0xFF90A4AE),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () async {
                            await context.read<AuthProvider>().signOut();
                            if (context.mounted) {
                              Navigator.pushReplacementNamed(context, '/login-web');
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.04),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Row(
                              children: [
                                Icon(Icons.logout_rounded, color: Color(0xFF607D8B), size: 20),
                                SizedBox(width: 8),
                                Text(
                                  'Sign Out',
                                  style: TextStyle(color: Color(0xFF90A4AE), fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Main content
          Expanded(
            child: Container(
              color: const Color(AppColors.bgLight),
              child: tabs[_selectedIndex],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileLayout(List<Widget> tabs) {
    final uid = context.read<AuthProvider>().currentUser?.uid ?? '';
    return Scaffold(
      appBar: AppBar(
        title: Text(_navItems[_selectedIndex].label),
        actions: [
          NotificationBell(recipientId: uid),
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
      body: tabs[_selectedIndex],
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
    );
  }

  Widget _buildPendingScreen(PharmacyModel pharmacy) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF8E1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.hourglass_top_rounded,
                  size: 56,
                  color: Color(0xFFF57F17),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                pharmacy.isRejected ? 'Registration Rejected' : 'Awaiting Approval',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Color(AppColors.textPrimary),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                pharmacy.isRejected
                    ? 'Your pharmacy registration was rejected. Please contact support.'
                    : 'Your pharmacy registration is under review. '
                        'An admin will approve it within 24-48 hours.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(AppColors.textSecondary),
                  fontSize: 15,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: () async {
                  await context.read<AuthProvider>().signOut();
                  if (context.mounted) {
                    Navigator.pushReplacementNamed(context, '/login-web');
                  }
                },
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Sign Out'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData activeIcon;
  final IconData inactiveIcon;
  final String label;
  const _NavItem(this.activeIcon, this.inactiveIcon, this.label);
}
