import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/models/medicine_model.dart';
import '../../../data/models/pharmacy_model.dart';
import '../../../data/services/pharmacy_service.dart';
import '../../widgets/custom_text_field.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../providers/auth_provider.dart';
// lib/presentation/screens/pharmacy/pharmacy_reservations_tab.dart


class PharmacyReservationsTab extends StatefulWidget {
  final PharmacyModel pharmacy;
  const PharmacyReservationsTab({super.key, required this.pharmacy});

  @override
  State<PharmacyReservationsTab> createState() => _PharmacyReservationsTabState();
}

class _PharmacyReservationsTabState extends State<PharmacyReservationsTab>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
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
                  'Reservations',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Color(AppColors.textPrimary),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Manage customer medicine reservations',
                  style: TextStyle(
                    fontSize: 13,
                    color: Color(AppColors.textSecondary),
                  ),
                ),
                const SizedBox(height: 16),
                TabBar(
                  controller: _tabController,
                  labelColor: const Color(AppColors.primaryBlue),
                  unselectedLabelColor: const Color(AppColors.textSecondary),
                  indicatorColor: const Color(AppConstants.lowStockThreshold > 0
                      ? AppColors.primaryBlue
                      : AppColors.primaryBlue),
                  tabs: const [
                    Tab(text: 'Pending'),
                    Tab(text: 'Confirmed'),
                    Tab(text: 'Ready'),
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
                _ReservationList(
                    pharmacyId: widget.pharmacy.id,
                    filterStatus: AppConstants.reservationPending),
                _ReservationList(
                    pharmacyId: widget.pharmacy.id,
                    filterStatus: AppConstants.reservationConfirmed),
                _ReservationList(
                    pharmacyId: widget.pharmacy.id,
                    filterStatus: AppConstants.reservationReady),
                _ReservationList(pharmacyId: widget.pharmacy.id),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReservationList extends StatelessWidget {
  final String pharmacyId;
  final String? filterStatus;

  const _ReservationList({required this.pharmacyId, this.filterStatus});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ReservationModel>>(
      stream: context
          .read<ReservationService>()
          .streamPharmacyReservations(pharmacyId),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final all = snap.data ?? [];

        // Trigger auto-expiry as a side-effect whenever new data arrives
        if (all.isNotEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            context.read<ReservationService>().expireReservations(all);
          });
        }

        var reservations = all;
        if (filterStatus != null) {
          reservations =
              reservations.where((r) => r.status == filterStatus).toList();
        }

        if (reservations.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.receipt_long_outlined,
                    size: 56, color: Color(AppColors.textHint)),
                const SizedBox(height: 16),
                Text(
                  filterStatus != null
                      ? 'No ${filterStatus!} reservations'
                      : 'No reservations yet',
                  style: const TextStyle(color: Color(AppColors.textSecondary)),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: reservations.length,
          itemBuilder: (ctx, i) => _PharmacyReservationCard(
            reservation: reservations[i],
          ),
        );
      },
    );
  }
}

class _PharmacyReservationCard extends StatelessWidget {
  final ReservationModel reservation;
  const _PharmacyReservationCard({required this.reservation});

  @override
  Widget build(BuildContext context) {
    final timeLeft = reservation.timeUntilExpiry;
    final isExpired = reservation.isExpired;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isExpired ? const Color(0xFFFCE4EC) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isExpired
              ? const Color(0xFFEF9A9A)
              : const Color(0xFFECEFF1),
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
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Color(AppColors.textPrimary),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'by ${reservation.userName}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(AppColors.textSecondary),
                      ),
                    ),
                  ],
                ),
              ),
              StatusBadge(status: reservation.status),
            ],
          ),

          // Expiry countdown (only for active reservations)
          if (reservation.isActive && reservation.expiresAt != null) ...[
            const SizedBox(height: 8),
            _ExpiryBadge(timeLeft: timeLeft, isExpired: isExpired),
          ],

          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _pill(Icons.phone_outlined, reservation.userPhone),
              _pill(Icons.format_list_numbered_rounded, 'Qty: ${reservation.quantity}'),
              _pill(Icons.attach_money_rounded, 'Rs. ${reservation.totalPrice.toStringAsFixed(0)}'),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            DateFormat('dd MMM yyyy, hh:mm a').format(reservation.createdAt),
            style: const TextStyle(fontSize: 12, color: Color(AppColors.textHint)),
          ),
          if (reservation.notes != null && reservation.notes!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'Note: ${reservation.notes}',
              style: const TextStyle(
                fontSize: 12,
                fontStyle: FontStyle.italic,
                color: Color(AppColors.textSecondary),
              ),
            ),
          ],

          // Action buttons based on status
          if (reservation.status == AppConstants.reservationPending ||
              reservation.status == AppConstants.reservationConfirmed ||
              reservation.status == AppConstants.reservationReady) ...[
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 12),
            _buildActionButtons(context),
          ],
        ],
      ),
    );
  }

  Widget _pill(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F7FA),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: const Color(AppColors.textSecondary)),
          const SizedBox(width: 4),
          Text(text,
              style: const TextStyle(
                  fontSize: 12, color: Color(AppColors.textSecondary))),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    final service = context.read<ReservationService>();

    List<Widget> buttons = [];

    if (reservation.status == AppConstants.reservationPending) {
      buttons = [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () async {
              await service.updateReservationStatus(
                  reservation.id, AppConstants.reservationCancelled,
                  cancellationReason: 'Cancelled by pharmacy');
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Reservation cancelled')));
              }
            },
            icon: const Icon(Icons.cancel_outlined, size: 16),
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
              await service.updateReservationStatus(
                  reservation.id, AppConstants.reservationConfirmed);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Reservation confirmed')));
              }
            },
            icon: const Icon(Icons.check_rounded, size: 16),
            label: const Text('Confirm'),
          ),
        ),
      ];
    } else if (reservation.status == AppConstants.reservationConfirmed) {
      buttons = [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () async {
              await service.updateReservationStatus(
                  reservation.id, AppConstants.reservationReady);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Marked as ready for pickup')));
              }
            },
            icon: const Icon(Icons.done_all_rounded, size: 16),
            label: const Text('Mark Ready'),
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2E7D32)),
          ),
        ),
      ];
    } else if (reservation.status == AppConstants.reservationReady) {
      buttons = [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () async {
              await service.updateReservationStatus(
                  reservation.id, AppConstants.reservationCompleted);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Reservation completed')));
              }
            },
            icon: const Icon(Icons.task_alt_rounded, size: 16),
            label: const Text('Mark Completed'),
          ),
        ),
      ];
    }

    return Row(children: buttons);
  }
}

// ── Expiry Countdown Badge ────────────────────────────────────────────────────

class _ExpiryBadge extends StatelessWidget {
  final Duration? timeLeft;
  final bool isExpired;

  const _ExpiryBadge({required this.timeLeft, required this.isExpired});

  @override
  Widget build(BuildContext context) {
    final String label;
    final Color bg;
    final Color fg;
    final IconData icon;

    if (isExpired || timeLeft == Duration.zero) {
      label = 'Expired — will be auto-cancelled';
      bg = const Color(0xFFFFEBEE);
      fg = const Color(AppColors.error);
      icon = Icons.timer_off_rounded;
    } else {
      final h = timeLeft!.inHours;
      final m = timeLeft!.inMinutes.remainder(60);

      if (h == 0 && m <= 30) {
        // Under 30 minutes — urgent red
        label = 'Expires in ${m}m';
        bg = const Color(0xFFFFEBEE);
        fg = const Color(AppColors.error);
        icon = Icons.timer_rounded;
      } else if (h < 2) {
        // Under 2 hours — warning orange
        label = h > 0 ? 'Expires in ${h}h ${m}m' : 'Expires in ${m}m';
        bg = const Color(0xFFFFF8E1);
        fg = const Color(0xFFF57F17);
        icon = Icons.timer_rounded;
      } else {
        // Plenty of time — neutral grey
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

// ══════════════════════════════════════════════════════════════════════════════
// PHARMACY PROFILE TAB
// lib/presentation/screens/pharmacy/pharmacy_profile_tab.dart
// ══════════════════════════════════════════════════════════════════════════════


class PharmacyProfileTab extends StatefulWidget {
  final PharmacyModel pharmacy;
  const PharmacyProfileTab({super.key, required this.pharmacy});

  @override
  State<PharmacyProfileTab> createState() => _PharmacyProfileTabState();
}

class _PharmacyProfileTabState extends State<PharmacyProfileTab> {
  late TextEditingController _nameCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _addressCtrl;
  late double _lat;
  late double _lng;
  bool _locationUpdated = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.pharmacy.name);
    _phoneCtrl = TextEditingController(text: widget.pharmacy.phone);
    _addressCtrl = TextEditingController(text: widget.pharmacy.address);
    _lat = widget.pharmacy.latitude;
    _lng = widget.pharmacy.longitude;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    setState(() => _isSaving = true);
    try {
      final data = <String, dynamic>{
        'name': _nameCtrl.text.trim(),
        'phone': _phoneCtrl.text.trim(),
        'address': _addressCtrl.text.trim(),
      };
      if (_locationUpdated) {
        data['latitude'] = _lat;
        data['longitude'] = _lng;
      }
      await context.read<PharmacyService>().updatePharmacy(widget.pharmacy.id, data);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile updated successfully'),
            backgroundColor: Color(AppColors.success),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(AppColors.bgLight),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pharmacy Profile',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Color(AppColors.textPrimary),
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Update your pharmacy information',
              style: TextStyle(
                fontSize: 13,
                color: Color(AppColors.textSecondary),
              ),
            ),
            const SizedBox(height: 28),

            // Info card
            Container(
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
                    'Basic Information',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(AppColors.textPrimary),
                    ),
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: _nameCtrl,
                    label: 'Pharmacy Name',
                    hint: 'Pharmacy name',
                    prefixIcon: Icons.local_pharmacy_outlined,
                  ),
                  const SizedBox(height: 14),
                  CustomTextField(
                    controller: _phoneCtrl,
                    label: 'Phone Number',
                    hint: '051-XXXXXXX',
                    prefixIcon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 14),
                  CustomTextField(
                    controller: _addressCtrl,
                    label: 'Street Address',
                    hint: 'Full address in Wah Cantt',
                    prefixIcon: Icons.location_on_outlined,
                  ),
                  const SizedBox(height: 14),
                  // Read-only info
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F7FA),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      children: [
                        _readOnlyRow('Email', widget.pharmacy.email, Icons.email_outlined),
                        const SizedBox(height: 8),
                        _readOnlyRow('License', widget.pharmacy.licenseNumber, Icons.badge_outlined),
                        const SizedBox(height: 8),
                        _readOnlyRow('Owner', widget.pharmacy.ownerName, Icons.person_outline_rounded),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Location updater
            Container(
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
                    'Pharmacy Location',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(AppColors.textPrimary),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Tap on the map to update your pharmacy marker',
                    style: TextStyle(
                      fontSize: 13,
                      color: Color(AppColors.textSecondary),
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 240,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: GoogleMap(
                        initialCameraPosition: CameraPosition(
                          target: LatLng(_lat, _lng),
                          zoom: AppConstants.mapZoomDefault,
                        ),
                        markers: {
                          Marker(
                            markerId: const MarkerId('my_pharmacy'),
                            position: LatLng(_lat, _lng),
                            icon: BitmapDescriptor.defaultMarkerWithHue(
                                BitmapDescriptor.hueRed),
                          ),
                        },
                        onTap: (latLng) {
                          if (latLng.latitude >= AppConstants.wahSouthLat &&
                              latLng.latitude <= AppConstants.wahNorthLat &&
                              latLng.longitude >= AppConstants.wahWestLng &&
                              latLng.longitude <= AppConstants.wahEastLng) {
                            setState(() {
                              _lat = latLng.latitude;
                              _lng = latLng.longitude;
                              _locationUpdated = true;
                            });
                          }
                        },
                        minMaxZoomPreference: const MinMaxZoomPreference(
                            AppConstants.mapZoomMin, AppConstants.mapZoomMax),
                        cameraTargetBounds: CameraTargetBounds(
                          LatLngBounds(
                            southwest: const LatLng(
                                AppConstants.wahSouthLat, AppConstants.wahWestLng),
                            northeast: const LatLng(
                                AppConstants.wahNorthLat, AppConstants.wahEastLng),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (_locationUpdated) ...[
                    const SizedBox(height: 8),
                    Text(
                      'New location: ${_lat.toStringAsFixed(4)}, ${_lng.toStringAsFixed(4)}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(AppColors.success),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      await context.read<AuthProvider>().signOut();
                      if (context.mounted) {
                        Navigator.pushReplacementNamed(context, '/login');
                      }
                    },
                    icon: const Icon(Icons.logout_rounded, size: 18),
                    label: const Text('Sign Out'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(AppColors.error),
                      side: const BorderSide(color: Color(AppColors.error)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    onPressed: _isSaving ? null : _saveProfile,
                    icon: _isSaving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white))
                        : const Icon(Icons.save_rounded, size: 18),
                    label: const Text('Save Changes'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 48),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _readOnlyRow(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 16, color: const Color(AppColors.textHint)),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: const TextStyle(
            fontSize: 13,
            color: Color(AppColors.textHint),
            fontWeight: FontWeight.w500,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              color: Color(AppColors.textSecondary),
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
