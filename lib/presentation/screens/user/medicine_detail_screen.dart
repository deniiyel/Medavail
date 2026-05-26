// ignore_for_file: unused_local_variable
import 'package:flutter/material.dart';
import '../../../data/models/medicine_model.dart';
import '../../../core/constants/app_constants.dart';
import 'package:provider/provider.dart';
import '../../../data/services/pharmacy_service.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/custom_text_field.dart';
import 'package:intl/intl.dart';
// lib/presentation/screens/user/medicine_detail_screen.dart


class MedicineDetailScreen extends StatelessWidget {
  final MedicineModel medicine;
  final double? distanceKm;

  const MedicineDetailScreen({
    super.key,
    required this.medicine,
    this.distanceKm,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(medicine.medicineName)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Medicine header card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1565C0), Color(0xFF0277BD)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.medication_rounded,
                      size: 32,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          medicine.medicineName,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        if (medicine.genericName.isNotEmpty)
                          Text(
                            medicine.genericName,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.white.withValues(alpha: 0.8),
                            ),
                          ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            medicine.category,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Details grid
            Row(
              children: [
                Expanded(
                  child: _infoCard('Price', 'Rs. ${medicine.price.toStringAsFixed(0)}',
                      Icons.price_change_outlined, const Color(0xFF1565C0)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _infoCard(
                    'Stock',
                    medicine.isOutOfStock
                        ? 'Out of Stock'
                        : '${medicine.stock} units',
                    Icons.inventory_2_outlined,
                    medicine.isOutOfStock
                        ? const Color(AppColors.error)
                        : const Color(AppColors.success),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (medicine.dosage != null && medicine.dosage!.isNotEmpty)
              _detailCard('Dosage / Form', medicine.dosage!, Icons.medical_information_outlined),
            if (medicine.description != null && medicine.description!.isNotEmpty)
              _detailCard('Description', medicine.description!, Icons.info_outline_rounded),
            if (medicine.manufacturer.isNotEmpty)
              _detailCard('Manufacturer', medicine.manufacturer, Icons.factory_outlined),
            if (medicine.requiresPrescription)
              Container(
                padding: const EdgeInsets.all(14),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3E0),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFFCC02)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.warning_amber_rounded, color: Color(0xFFF57F17), size: 22),
                    SizedBox(width: 10),
                    Text(
                      'Prescription Required',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFF57F17),
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 4),
            const Text(
              'Pharmacy Information',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(AppColors.textPrimary),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFECEFF1)),
              ),
              child: Column(
                children: [
                  _pharmacyRow(Icons.local_pharmacy_rounded, medicine.pharmacyName,
                      isName: true),
                  const Divider(height: 16),
                  _pharmacyRow(Icons.location_on_outlined, medicine.pharmacyAddress),
                  const Divider(height: 16),
                  _pharmacyRow(Icons.phone_outlined, medicine.pharmacyPhone),
                  if (distanceKm != null) ...[
                    const Divider(height: 16),
                    _pharmacyRow(
                      Icons.near_me_rounded,
                      '${distanceKm!.toStringAsFixed(2)} km from your location',
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
      bottomNavigationBar: medicine.inStock
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ReserveScreen(medicine: medicine),
                    ),
                  ),
                  icon: const Icon(Icons.bookmark_add_rounded),
                  label: const Text('Reserve This Medicine'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                ),
              ),
            )
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: ElevatedButton.icon(
                  onPressed: null,
                  icon: const Icon(Icons.do_not_disturb_alt_rounded),
                  label: const Text('Out of Stock'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    backgroundColor: Colors.grey.shade300,
                    foregroundColor: Colors.grey.shade600,
                  ),
                ),
              ),
            ),
    );
  }

  Widget _infoCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: color,
            ),
            textAlign: TextAlign.center,
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: Color(AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailCard(String title, String content, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(14),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFECEFF1)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: const Color(AppColors.textHint)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Color(AppColors.textHint),
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  content,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(AppColors.textPrimary),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _pharmacyRow(IconData icon, String text, {bool isName = false}) {
    return Row(
      children: [
        Icon(icon, size: 18, color: const Color(AppColors.primaryBlue)),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: isName ? 15 : 14,
              fontWeight: isName ? FontWeight.w600 : FontWeight.w400,
              color: const Color(AppColors.textPrimary),
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// RESERVE SCREEN
// lib/presentation/screens/user/reserve_screen.dart
// ─────────────────────────────────────────────────────────────────────────────


class ReserveScreen extends StatefulWidget {
  final MedicineModel medicine;
  const ReserveScreen({super.key, required this.medicine});

  @override
  State<ReserveScreen> createState() => _ReserveScreenState();
}

class _ReserveScreenState extends State<ReserveScreen> {
  int _quantity = 1;
  final _notesCtrl = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  double get _totalPrice => widget.medicine.price * _quantity;

  Future<void> _reserve() async {
    final auth = context.read<AuthProvider>();
    if (auth.currentUser == null) return;

    setState(() => _isLoading = true);

    final requiresRx = widget.medicine.requiresPrescription;

    try {
      final reservationService = context.read<ReservationService>();
      await reservationService.createReservation(
        requiresPrescription: requiresRx,
        reservation: ReservationModel(
          id: '',
          userId: auth.currentUser!.uid,
          userName: auth.currentUser!.name,
          userPhone: auth.currentUser!.phone,
          pharmacyId: widget.medicine.pharmacyId,
          pharmacyName: widget.medicine.pharmacyName,
          pharmacyPhone: widget.medicine.pharmacyPhone,
          medicineId: widget.medicine.id,
          medicineName: widget.medicine.medicineName,
          medicineCategory: widget.medicine.category,
          quantity: _quantity,
          totalPrice: _totalPrice,
          status: AppConstants.reservationPending,
          notes: _notesCtrl.text.isNotEmpty ? _notesCtrl.text : null,
          createdAt: DateTime.now(),
        ),
      );

      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(requiresRx
              ? '📋 Reservation sent — awaiting pharmacy confirmation'
              : '✅ Reservation auto-confirmed! Visit the pharmacy to collect.'),
          backgroundColor: const Color(AppColors.success),
          duration: const Duration(seconds: 4),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: const Color(AppColors.error)),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reserve Medicine')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Medicine summary
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFECEFF1)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE3F2FD),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.medication_rounded,
                      color: Color(AppColors.primaryBlue),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.medicine.medicineName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          widget.medicine.pharmacyName,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(AppColors.textSecondary),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    'Rs. ${widget.medicine.price.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(AppColors.primaryBlue),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Quantity picker
            const Text(
              'Quantity',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                IconButton(
                  onPressed: _quantity > 1 ? () => setState(() => _quantity--) : null,
                  icon: const Icon(Icons.remove_circle_outline_rounded),
                  color: const Color(AppColors.primaryBlue),
                  iconSize: 32,
                ),
                Container(
                  width: 60,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFFDDE3ED)),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$_quantity',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: _quantity < widget.medicine.stock
                      ? () => setState(() => _quantity++)
                      : null,
                  icon: const Icon(Icons.add_circle_outline_rounded),
                  color: const Color(AppColors.primaryBlue),
                  iconSize: 32,
                ),
                const SizedBox(width: 12),
                Text(
                  '(Max: ${widget.medicine.stock})',
                  style: const TextStyle(
                    color: Color(AppColors.textSecondary),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Notes
            const Text(
              'Special Notes (Optional)',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _notesCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Any special requests or notes...',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),

            // Total
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFE3F2FD),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total Amount',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'Rs. ${_totalPrice.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Color(AppColors.primaryBlue),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ── Prescription / auto-confirm info banner ──────────────────
            _ReservationInfoBanner(requiresPrescription: widget.medicine.requiresPrescription),
            const SizedBox(height: 16),

            LoadingButton(
              onPressed: _reserve,
              isLoading: _isLoading,
              label: widget.medicine.requiresPrescription
                  ? 'Send Reservation Request'
                  : 'Reserve Now (Auto-Confirmed)',
              icon: widget.medicine.requiresPrescription
                  ? Icons.send_rounded
                  : Icons.flash_on_rounded,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Prescription / Auto-confirm info banner ────────────────────────────────

class _ReservationInfoBanner extends StatelessWidget {
  final bool requiresPrescription;
  const _ReservationInfoBanner({required this.requiresPrescription});

  @override
  Widget build(BuildContext context) {
    if (requiresPrescription) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF8E1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFFFCC02)),
        ),
        child: const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.assignment_rounded, color: Color(0xFFF57F17), size: 20),
            SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Prescription Required',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: Color(0xFFF57F17),
                    ),
                  ),
                  SizedBox(height: 3),
                  Text(
                    'This medicine requires a prescription. Your request will be sent to the pharmacy for review. You will be notified once confirmed or rejected.',
                    style: TextStyle(fontSize: 12, color: Color(0xFF795548)),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F5E9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFA5D6A7)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.flash_on_rounded, color: Color(AppColors.success), size: 20),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Auto-Confirmed Instantly',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: Color(AppColors.success),
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'No prescription needed. Your reservation will be confirmed immediately and the pharmacy will be notified.',
                  style: TextStyle(fontSize: 12, color: Color(0xFF2E7D32)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// RESERVATIONS SCREEN
// lib/presentation/screens/user/reservations_screen.dart
// ─────────────────────────────────────────────────────────────────────────────


class ReservationsScreen extends StatelessWidget {
  const ReservationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = context.read<AuthProvider>().currentUser?.uid;

    return Scaffold(
      appBar: AppBar(title: const Text('My Reservations')),
      body: userId == null
          ? const Center(child: Text('Please log in'))
          : StreamBuilder<List<ReservationModel>>(
              stream: context.read<ReservationService>().streamUserReservations(userId),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snap.hasData || snap.data!.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.bookmark_border_rounded,
                            size: 64, color: Color(AppColors.textHint)),
                        const SizedBox(height: 16),
                        const Text('No reservations yet'),
                        const SizedBox(height: 8),
                        const Text(
                          'Search for medicines and make a reservation',
                          style: TextStyle(color: Color(AppColors.textSecondary)),
                        ),
                      ],
                    ),
                  );
                }
                // Trigger auto-expiry as a side-effect on each stream update
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  context.read<ReservationService>().expireReservations(snap.data!);
                });

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: snap.data!.length,
                  itemBuilder: (ctx, i) {
                    final res = snap.data![i];
                    return _ReservationCard(reservation: res);
                  },
                );
              },
            ),
    );
  }
}

class _ReservationCard extends StatelessWidget {
  final ReservationModel reservation;
  const _ReservationCard({required this.reservation});

  @override
  Widget build(BuildContext context) {
    final timeLeft = reservation.timeUntilExpiry;
    final isExpired = reservation.isExpired;

    // Choose card colour for expired / normal
    final cardColor = isExpired ? const Color(0xFFFCE4EC) : Colors.white;
    final borderColor = isExpired ? const Color(0xFFEF9A9A) : const Color(0xFFECEFF1);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  reservation.medicineName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(AppColors.textPrimary),
                  ),
                ),
              ),
              StatusBadge(status: reservation.status),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            reservation.pharmacyName,
            style: const TextStyle(
              fontSize: 13,
              color: Color(AppColors.textSecondary),
            ),
          ),

          // Expiry countdown (only for active reservations that have an expiry)
          if (reservation.isActive && reservation.expiresAt != null) ...[
            const SizedBox(height: 8),
            _UserExpiryBadge(timeLeft: timeLeft, isExpired: isExpired),
          ],

          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                'Qty: ${reservation.quantity}',
                style: const TextStyle(fontSize: 13),
              ),
              const SizedBox(width: 10),
              Text(
                'Rs. ${reservation.totalPrice.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: Color(AppColors.primaryBlue),
                ),
              ),
              const Spacer(),
              Flexible(
                child: Text(
                  DateFormat('dd MMM, hh:mm a').format(reservation.createdAt),
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(AppColors.textHint),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          if (reservation.status == AppConstants.reservationPending) ...[
            const SizedBox(height: 10),
            const Divider(height: 1),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Cancel Reservation'),
                      content: const Text('Are you sure you want to cancel?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: const Text('No'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          child: const Text('Yes, Cancel',
                              style: TextStyle(color: Color(AppColors.error))),
                        ),
                      ],
                    ),
                  );
                  if (confirm == true && context.mounted) {
                    await context.read<ReservationService>().updateReservationStatus(
                          reservation.id,
                          AppConstants.reservationCancelled,
                          cancellationReason: 'Cancelled by user',
                        );
                  }
                },
                icon: const Icon(Icons.cancel_outlined, size: 18),
                label: const Text('Cancel Reservation'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(AppColors.error),
                  side: const BorderSide(color: Color(AppColors.error)),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ── User Expiry Badge ─────────────────────────────────────────────────────────

class _UserExpiryBadge extends StatelessWidget {
  final Duration? timeLeft;
  final bool isExpired;

  const _UserExpiryBadge({required this.timeLeft, required this.isExpired});

  @override
  Widget build(BuildContext context) {
    final String label;
    final Color bg;
    final Color fg;
    final IconData icon;

    if (isExpired || timeLeft == Duration.zero) {
      label = 'Reservation expired';
      bg = const Color(0xFFFFEBEE);
      fg = const Color(AppColors.error);
      icon = Icons.timer_off_rounded;
    } else {
      final h = timeLeft!.inHours;
      final m = timeLeft!.inMinutes.remainder(60);

      if (h == 0 && m <= 30) {
        label = 'Hurry! Expires in ${m}m';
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
        bg = const Color(0xFFE8F5E9);
        fg = const Color(AppColors.success);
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
          Icon(icon, size: 13, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// PROFILE SCREEN
// lib/presentation/screens/user/profile_screen.dart
// ─────────────────────────────────────────────────────────────────────────────


class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Profile')),
      body: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          final user = auth.currentUser;
          if (user == null) return const Center(child: Text('Not logged in'));

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Avatar
                CircleAvatar(
                  radius: 48,
                  backgroundColor: const Color(AppColors.primaryBlue),
                  child: Text(
                    user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  user.name,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Color(AppColors.textPrimary),
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE3F2FD),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'User Account',
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(AppColors.primaryBlue),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 28),

                _profileTile(Icons.email_outlined, 'Email', user.email),
                _profileTile(Icons.phone_outlined, 'Phone', user.phone.isEmpty ? 'Not set' : user.phone),

                const SizedBox(height: 24),

                // Logout
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      await auth.signOut();
                      if (context.mounted) {
                        Navigator.pushReplacementNamed(context, '/login');
                      }
                    },
                    icon: const Icon(Icons.logout_rounded),
                    label: const Text('Sign Out'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(AppColors.error),
                      minimumSize: const Size.fromHeight(50),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _profileTile(IconData icon, String title, String value) {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFECEFF1)),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(AppColors.primaryBlue), size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(AppColors.textHint),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(AppColors.textPrimary),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
