import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/models/pharmacy_model.dart';
import '../../../data/models/medicine_model.dart';
import '../../../data/services/pharmacy_service.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/custom_text_field.dart';
import 'package:intl/intl.dart';
import '../../../data/models/user_model.dart';
// lib/presentation/screens/admin/admin_overview_tab.dart


class AdminOverviewTab extends StatelessWidget {
  const AdminOverviewTab({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'System Overview',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: Color(AppColors.textPrimary),
            ),
          ),
          const Text(
            'Wah Cantt Medicine Availability Platform',
            style: TextStyle(color: Color(AppColors.textSecondary), fontSize: 14),
          ),
          const SizedBox(height: 28),

          // Stats grid — 4-in-a-row on wide screens, 2×2 on mobile
          LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 580;
              if (wide) {
                return Row(
                  children: [
                    Expanded(
                      child: _AsyncStatCard(
                        title: 'Total Pharmacies',
                        collection: AppConstants.colPharmacies,
                        icon: Icons.local_pharmacy_rounded,
                        color: const Color(AppColors.primaryBlue),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _AsyncStatCard(
                        title: 'Pending Approvals',
                        collection: AppConstants.colPharmacies,
                        filterField: 'status',
                        filterValue: AppConstants.pharmacyPending,
                        icon: Icons.hourglass_top_rounded,
                        color: const Color(0xFFF57F17),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _AsyncStatCard(
                        title: 'Registered Users',
                        collection: AppConstants.colUsers,
                        filterField: 'role',
                        filterValue: AppConstants.roleUser,
                        icon: Icons.people_rounded,
                        color: const Color(AppColors.success),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _AsyncStatCard(
                        title: 'Active Medicines',
                        collection: AppConstants.colMedicines,
                        filterField: 'isAvailable',
                        filterValue: true,
                        icon: Icons.medication_rounded,
                        color: const Color(AppColors.accent),
                      ),
                    ),
                  ],
                );
              }
              // Mobile: 2×2 grid
              return Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _AsyncStatCard(
                          title: 'Total Pharmacies',
                          collection: AppConstants.colPharmacies,
                          icon: Icons.local_pharmacy_rounded,
                          color: const Color(AppColors.primaryBlue),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: _AsyncStatCard(
                          title: 'Pending Approvals',
                          collection: AppConstants.colPharmacies,
                          filterField: 'status',
                          filterValue: AppConstants.pharmacyPending,
                          icon: Icons.hourglass_top_rounded,
                          color: const Color(0xFFF57F17),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _AsyncStatCard(
                          title: 'Registered Users',
                          collection: AppConstants.colUsers,
                          filterField: 'role',
                          filterValue: AppConstants.roleUser,
                          icon: Icons.people_rounded,
                          color: const Color(AppColors.success),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: _AsyncStatCard(
                          title: 'Active Medicines',
                          collection: AppConstants.colMedicines,
                          filterField: 'isAvailable',
                          filterValue: true,
                          icon: Icons.medication_rounded,
                          color: const Color(AppColors.accent),
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 28),

          // Pending pharmacies quick view
          const Text(
            'Pending Pharmacy Approvals',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(AppColors.textPrimary),
            ),
          ),
          const SizedBox(height: 14),
          StreamBuilder<List<PharmacyModel>>(
            stream: context.read<PharmacyService>().streamPendingPharmacies(),
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final pending = snap.data ?? [];
              if (pending.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFECEFF1)),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.check_circle_rounded,
                          color: Color(AppColors.success), size: 24),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text('No pending approvals. All pharmacies are reviewed.'),
                      ),
                    ],
                  ),
                );
              }
              return Column(
                children: pending
                    .take(5)
                    .map((p) => _PendingPharmacyRow(pharmacy: p))
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _AsyncStatCard extends StatelessWidget {
  final String title;
  final String collection;
  final String? filterField;
  final dynamic filterValue;
  final IconData icon;
  final Color color;

  const _AsyncStatCard({
    required this.title,
    required this.collection,
    this.filterField,
    this.filterValue,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    Query query = FirebaseFirestore.instance.collection(collection);
    if (filterField != null) {
      query = query.where(filterField!, isEqualTo: filterValue);
    }

    return StreamBuilder<QuerySnapshot>(
      stream: query.snapshots(),
      builder: (context, snap) {
        final count = snap.data?.size ?? 0;
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFECEFF1)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Flexible(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(AppColors.textSecondary),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(icon, color: color, size: 16),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                snap.connectionState == ConnectionState.waiting
                    ? '—'
                    : '$count',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PendingPharmacyRow extends StatelessWidget {
  final PharmacyModel pharmacy;
  const _PendingPharmacyRow({required this.pharmacy});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFFFECB3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.local_pharmacy_outlined,
              color: Color(0xFFF57F17), size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(pharmacy.name,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                Text(pharmacy.ownerName,
                    style: const TextStyle(
                        color: Color(AppColors.textSecondary), fontSize: 12)),
              ],
            ),
          ),
          Flexible(
            child: Text(
              pharmacy.phone,
              style: const TextStyle(
                  fontSize: 12, color: Color(AppColors.textSecondary)),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// ADMIN PHARMACIES TAB
// lib/presentation/screens/admin/admin_pharmacies_tab.dart
// ══════════════════════════════════════════════════════════════════════════════


class AdminPharmaciesTab extends StatefulWidget {
  const AdminPharmaciesTab({super.key});

  @override
  State<AdminPharmaciesTab> createState() => _AdminPharmaciesTabState();
}

class _AdminPharmaciesTabState extends State<AdminPharmaciesTab>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(AppColors.bgLight),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pharmacy Management',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Color(AppColors.textPrimary),
                  ),
                ),
                const SizedBox(height: 16),
                TabBar(
                  controller: _tabController,
                  labelColor: const Color(AppColors.primaryBlue),
                  unselectedLabelColor: const Color(AppColors.textSecondary),
                  tabs: const [
                    Tab(text: 'Pending'),
                    Tab(text: 'Approved'),
                    Tab(text: 'All'),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _PharmacyList(filterStatus: AppConstants.pharmacyPending),
                _PharmacyList(filterStatus: AppConstants.pharmacyApproved),
                const _PharmacyList(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PharmacyList extends StatelessWidget {
  final String? filterStatus;
  const _PharmacyList({this.filterStatus});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<PharmacyModel>>(
      stream: context.read<PharmacyService>().streamAllPharmacies(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        var pharmacies = snap.data ?? [];
        if (filterStatus != null) {
          pharmacies = pharmacies
              .where((p) => p.status == filterStatus)
              .toList();
        }
        if (pharmacies.isEmpty) {
          return const Center(child: Text('No pharmacies found'));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: pharmacies.length,
          itemBuilder: (ctx, i) => _AdminPharmacyCard(pharmacy: pharmacies[i]),
        );
      },
    );
  }
}

class _AdminPharmacyCard extends StatelessWidget {
  final PharmacyModel pharmacy;
  const _AdminPharmacyCard({required this.pharmacy});

  @override
  Widget build(BuildContext context) {
    final service = context.read<PharmacyService>();
    final adminId = context.read<AuthProvider>().currentUser?.uid ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFECEFF1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFFE3F2FD),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.local_pharmacy_outlined,
                    color: Color(AppColors.primaryBlue), size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(pharmacy.name,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 15)),
                    Text(pharmacy.ownerName,
                        style: const TextStyle(
                            color: Color(AppColors.textSecondary), fontSize: 12)),
                  ],
                ),
              ),
              StatusBadge(status: pharmacy.status),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '${pharmacy.address} • ${pharmacy.phone}',
            style: const TextStyle(
                fontSize: 12, color: Color(AppColors.textSecondary)),
          ),
          Text(
            'License: ${pharmacy.licenseNumber}',
            style: const TextStyle(
                fontSize: 12, color: Color(AppColors.textHint)),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              if (pharmacy.isPending) ...[
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showRejectDialog(context, service, pharmacy.id),
                    icon: const Icon(Icons.close_rounded, size: 16),
                    label: const Text('Reject'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(AppColors.error),
                      side: const BorderSide(color: Color(AppColors.error)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      await service.approvePharmacy(pharmacy.id, adminId);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Pharmacy approved successfully'),
                            backgroundColor: Color(AppColors.success),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.check_rounded, size: 16),
                    label: const Text('Approve'),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(AppColors.success)),
                  ),
                ),
              ],
              if (pharmacy.isApproved) ...[
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      await service.suspendPharmacy(pharmacy.id);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Pharmacy suspended')),
                        );
                      }
                    },
                    icon: const Icon(Icons.pause_circle_outline_rounded, size: 16),
                    label: const Text('Suspend'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFF57F17),
                      side: const BorderSide(color: Color(0xFFF57F17)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _confirmDelete(context, service, pharmacy),
                    icon: const Icon(Icons.delete_outline_rounded, size: 16),
                    label: const Text('Remove'),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(AppColors.error)),
                  ),
                ),
              ],
              if (pharmacy.isSuspended)
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      await service.approvePharmacy(pharmacy.id, adminId);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Pharmacy reinstated')),
                        );
                      }
                    },
                    icon: const Icon(Icons.play_circle_outline_rounded, size: 16),
                    label: const Text('Reinstate'),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  void _showRejectDialog(
      BuildContext context, PharmacyService service, String id) {
    final reasonCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reject Pharmacy'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Please provide a reason for rejection:'),
            const SizedBox(height: 12),
            TextField(
              controller: reasonCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Reason for rejection...',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (reasonCtrl.text.trim().isEmpty) return;
              await service.rejectPharmacy(id, reasonCtrl.text.trim());
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Pharmacy rejected')),
                );
              }
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(AppColors.error)),
            child: const Text('Reject'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(
      BuildContext context, PharmacyService service, PharmacyModel pharmacy) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove Pharmacy'),
        content: Text(
            'This will permanently delete "${pharmacy.name}" and all its medicines. This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await service.deletePharmacy(pharmacy.id);
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Pharmacy removed'),
                    backgroundColor: Color(AppColors.error),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(AppColors.error)),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// ADMIN USERS TAB
// lib/presentation/screens/admin/admin_overview_tab.dart
// ══════════════════════════════════════════════════════════════════════════════


class AdminUsersTab extends StatelessWidget {
  const AdminUsersTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(AppColors.bgLight),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
            child: const Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'User Management',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: Color(AppColors.textPrimary),
                        ),
                      ),
                      Text(
                        'All registered users in the system',
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(AppColors.textSecondary),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection(AppConstants.colUsers)
                  .where('role', isEqualTo: AppConstants.roleUser)
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final docs = snap.data?.docs ?? [];
                if (docs.isEmpty) {
                  return const Center(child: Text('No users registered yet'));
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: docs.length,
                  itemBuilder: (ctx, i) {
                    final user = UserModel.fromFirestore(docs[i]);
                    return _UserCard(user: user);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _UserCard extends StatelessWidget {
  final UserModel user;
  const _UserCard({required this.user});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFECEFF1)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: const Color(AppColors.primaryBlue).withValues(alpha: 0.1),
            child: Text(
              user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
              style: const TextStyle(
                color: Color(AppColors.primaryBlue),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user.name,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 14)),
                Text(user.email,
                    style: const TextStyle(
                        color: Color(AppColors.textSecondary), fontSize: 12)),
                if (user.phone.isNotEmpty)
                  Text(user.phone,
                      style: const TextStyle(
                          color: Color(AppColors.textHint), fontSize: 12)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: user.isActive
                      ? const Color(0xFFE8F5E9)
                      : const Color(0xFFFFEBEE),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  user.isActive ? 'Active' : 'Inactive',
                  style: TextStyle(
                    fontSize: 11,
                    color: user.isActive
                        ? const Color(AppColors.success)
                        : const Color(AppColors.error),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                DateFormat('dd MMM yyyy').format(user.createdAt),
                style: const TextStyle(
                    fontSize: 11, color: Color(AppColors.textHint)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// ADMIN RESERVATIONS TAB
// lib/presentation/screens/admin/admin_overview_tab.dart
// ══════════════════════════════════════════════════════════════════════════════


class AdminReservationsTab extends StatelessWidget {
  const AdminReservationsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(AppColors.bgLight),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'All Reservations',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Color(AppColors.textPrimary),
                  ),
                ),
                Text(
                  'Monitor all system reservations',
                  style: TextStyle(
                      fontSize: 13, color: Color(AppColors.textSecondary)),
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<ReservationModel>>(
              stream:
                  context.read<ReservationService>().streamAllReservations(),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final reservations = snap.data ?? [];

                // Trigger auto-expiry on every stream update
                if (reservations.isNotEmpty) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    context.read<ReservationService>().expireReservations(reservations);
                  });
                }

                if (reservations.isEmpty) {
                  return const Center(child: Text('No reservations yet'));
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: reservations.length,
                  itemBuilder: (ctx, i) =>
                      _AdminReservationRow(reservation: reservations[i]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminReservationRow extends StatelessWidget {
  final ReservationModel reservation;
  const _AdminReservationRow({required this.reservation});

  @override
  Widget build(BuildContext context) {
    final timeLeft = reservation.timeUntilExpiry;
    final isExpired = reservation.isExpired;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isExpired ? const Color(0xFFFCE4EC) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isExpired ? const Color(0xFFEF9A9A) : const Color(0xFFECEFF1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      reservation.medicineName,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 14),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${reservation.userName} → ${reservation.pharmacyName}',
                      style: const TextStyle(
                          color: Color(AppColors.textSecondary), fontSize: 12),
                    ),
                    Text(
                      'Qty: ${reservation.quantity} | Rs. ${reservation.totalPrice.toStringAsFixed(0)}',
                      style: const TextStyle(
                          color: Color(AppColors.textHint), fontSize: 12),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  StatusBadge(status: reservation.status),
                  const SizedBox(height: 4),
                  Text(
                    DateFormat('dd MMM, hh:mm a').format(reservation.createdAt),
                    style: const TextStyle(
                        fontSize: 11, color: Color(AppColors.textHint)),
                  ),
                ],
              ),
            ],
          ),

          // Expiry countdown — only for active reservations
          if (reservation.isActive && reservation.expiresAt != null) ...[
            const SizedBox(height: 8),
            _AdminExpiryBadge(timeLeft: timeLeft, isExpired: isExpired),
          ],
        ],
      ),
    );
  }
}

class _AdminExpiryBadge extends StatelessWidget {
  final Duration? timeLeft;
  final bool isExpired;

  const _AdminExpiryBadge({required this.timeLeft, required this.isExpired});

  @override
  Widget build(BuildContext context) {
    final String label;
    final Color bg;
    final Color fg;
    final IconData icon;

    if (isExpired || timeLeft == Duration.zero) {
      label = 'Expired — auto-cancelling';
      bg = const Color(0xFFFFEBEE);
      fg = const Color(AppColors.error);
      icon = Icons.timer_off_rounded;
    } else {
      final h = timeLeft!.inHours;
      final m = timeLeft!.inMinutes.remainder(60);

      if (h == 0 && m <= 30) {
        label = 'Expires in ${m}m';
        bg = const Color(0xFFFFEBEE);
        fg = const Color(AppColors.error);
        icon = Icons.timer_rounded;
      } else if (h < 2) {
        label = h > 0 ? 'Expires in ${h}h ${m}m' : 'Expires in ${m}m';
        bg = const Color(0xFFFFF8E1);
        fg = const Color(0xFFF57F17);
        icon = Icons.timer_rounded;
      } else {
        label = 'Expires in ${h}h';
        bg = const Color(0xFFF5F7FA);
        fg = const Color(AppColors.textSecondary);
        icon = Icons.access_time_rounded;
      }
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: fg.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}
