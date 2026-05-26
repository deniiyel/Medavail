import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/models/pharmacy_model.dart';
import '../../../data/models/medicine_model.dart';
import '../../providers/auth_provider.dart';
// lib/presentation/screens/pharmacy/pharmacy_overview_tab.dart


class PharmacyOverviewTab extends StatelessWidget {
  final PharmacyModel pharmacy;
  const PharmacyOverviewTab({super.key, required this.pharmacy});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Welcome back,',
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(AppColors.textSecondary),
                      ),
                    ),
                    Text(
                      pharmacy.name,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: Color(AppColors.textPrimary),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFA5D6A7)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.verified_rounded, color: Color(AppColors.success), size: 16),
                    SizedBox(width: 6),
                    Text(
                      'Approved',
                      style: TextStyle(
                        color: Color(AppColors.success),
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),

          // Stats cards
          StreamBuilder<List<MedicineModel>>(
            stream: context
                .read<MedicineProvider>()
                .streamPharmacyMedicines(pharmacy.id),
            builder: (context, snap) {
              final medicines = snap.data ?? [];
              final totalStock = medicines.fold<int>(0, (s, m) => s + m.stock);
              final lowStockCount = medicines.where((m) => m.isLowStock).length;
              final outOfStock = medicines.where((m) => m.isOutOfStock).length;
              final available = medicines.where((m) => m.inStock).length;

              return Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          title: 'Total Medicines',
                          value: '${medicines.length}',
                          icon: Icons.medication_rounded,
                          color: const Color(AppColors.primaryBlue),
                          subtitle: '$available in stock',
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _StatCard(
                          title: 'Total Stock',
                          value: '$totalStock',
                          icon: Icons.inventory_2_rounded,
                          color: const Color(AppColors.accent),
                          subtitle: 'units available',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          title: 'Low Stock',
                          value: '$lowStockCount',
                          icon: Icons.warning_amber_rounded,
                          color: const Color(0xFFF57F17),
                          subtitle: '≤ ${AppConstants.lowStockThreshold} units',
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _StatCard(
                          title: 'Out of Stock',
                          value: '$outOfStock',
                          icon: Icons.do_not_disturb_alt_rounded,
                          color: const Color(AppColors.error),
                          subtitle: 'need restocking',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),

                  // Category breakdown chart
                  if (medicines.isNotEmpty) _CategoryChart(medicines: medicines),
                ],
              );
            },
          ),

          const SizedBox(height: 28),

          // Low stock alerts
          StreamBuilder<List<MedicineModel>>(
            stream: context
                .read<MedicineProvider>()
                .streamLowStockMedicines(pharmacy.id),
            builder: (context, snap) {
              final lowStock = snap.data ?? [];
              if (lowStock.isEmpty) return const SizedBox.shrink();

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.warning_amber_rounded,
                          color: Color(0xFFF57F17), size: 20),
                      const SizedBox(width: 8),
                      const Text(
                        'Low Stock Alerts',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Color(AppColors.textPrimary),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF57F17),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${lowStock.length}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  ...lowStock.map((m) => _LowStockAlert(medicine: m)),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final String subtitle;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFECEFF1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(AppColors.textSecondary),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 12,
              color: Color(AppColors.textHint),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryChart extends StatelessWidget {
  final List<MedicineModel> medicines;
  const _CategoryChart({required this.medicines});

  @override
  Widget build(BuildContext context) {
    // Build category counts
    final Map<String, int> catCount = {};
    for (final m in medicines) {
      catCount[m.category] = (catCount[m.category] ?? 0) + 1;
    }
    final sorted = catCount.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final top = sorted.take(5).toList();

    const colors = [
      Color(0xFF1565C0),
      Color(0xFF00ACC1),
      Color(0xFF2E7D32),
      Color(0xFFF57F17),
      Color(0xFFC62828),
    ];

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
          const Text(
            'Inventory by Category',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(AppColors.textPrimary),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 180,
            child: Row(
              children: [
                Expanded(
                  child: PieChart(
                    PieChartData(
                      sections: List.generate(top.length, (i) {
                        return PieChartSectionData(
                          value: top[i].value.toDouble(),
                          color: colors[i % colors.length],
                          radius: 60,
                          title: '${top[i].value}',
                          titleStyle: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        );
                      }),
                      sectionsSpace: 2,
                      centerSpaceRadius: 40,
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: List.generate(top.length, (i) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: colors[i % colors.length],
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            width: 120,
                            child: Text(
                              top[i].key,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(AppColors.textSecondary),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LowStockAlert extends StatelessWidget {
  final MedicineModel medicine;
  const _LowStockAlert({required this.medicine});

  @override
  Widget build(BuildContext context) {
    final isOut = medicine.isOutOfStock;
    return Container(
      padding: const EdgeInsets.all(14),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isOut ? const Color(0xFFFFEBEE) : const Color(0xFFFFF8E1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isOut ? const Color(0xFFFFCDD2) : const Color(0xFFFFECB3),
        ),
      ),
      child: Row(
        children: [
          Icon(
            isOut ? Icons.do_not_disturb_alt_rounded : Icons.warning_amber_rounded,
            color: isOut ? const Color(AppColors.error) : const Color(0xFFF57F17),
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  medicine.medicineName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: Color(AppColors.textPrimary),
                  ),
                ),
                Text(
                  medicine.category,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(AppColors.textSecondary),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: isOut ? const Color(AppColors.error) : const Color(0xFFF57F17),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              isOut ? 'Out of Stock' : '${medicine.stock} left',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
