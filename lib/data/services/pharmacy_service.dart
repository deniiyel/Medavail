import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/pharmacy_model.dart';
import '../../core/constants/app_constants.dart';
import '../models/medicine_model.dart';
import '../models/notification_model.dart';
import 'notification_service.dart';
// lib/data/services/pharmacy_service.dart


class PharmacyService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference get _pharmacies => _db.collection(AppConstants.colPharmacies);

  // ─── Stream All Approved Pharmacies ──────────────────────────────────────

  Stream<List<PharmacyModel>> streamApprovedPharmacies() {
    return _pharmacies
        .where('status', isEqualTo: AppConstants.pharmacyApproved)
        .snapshots()
        .map((snap) => snap.docs.map((d) => PharmacyModel.fromFirestore(d)).toList());
  }

  // ─── Stream All Pharmacies (Admin) ────────────────────────────────────────

  Stream<List<PharmacyModel>> streamAllPharmacies() {
    return _pharmacies
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => PharmacyModel.fromFirestore(d)).toList());
  }

  // ─── Stream Pending Pharmacies (Admin) ───────────────────────────────────

  Stream<List<PharmacyModel>> streamPendingPharmacies() {
    return _pharmacies
        .where('status', isEqualTo: AppConstants.pharmacyPending)
        .orderBy('createdAt')
        .snapshots()
        .map((snap) => snap.docs.map((d) => PharmacyModel.fromFirestore(d)).toList());
  }

  // ─── Get Pharmacy by ID ───────────────────────────────────────────────────

  Future<PharmacyModel?> getPharmacyById(String id) async {
    final doc = await _pharmacies.doc(id).get();
    if (!doc.exists) return null;
    return PharmacyModel.fromFirestore(doc);
  }

  // ─── Stream Pharmacy ───────────────────────────────────────────────────────

  Stream<PharmacyModel?> streamPharmacy(String id) {
    return _pharmacies
        .doc(id)
        .snapshots()
        .map((doc) => doc.exists ? PharmacyModel.fromFirestore(doc) : null);
  }

  // ─── Update Pharmacy ──────────────────────────────────────────────────────

  Future<void> updatePharmacy(String id, Map<String, dynamic> data) async {
    await _pharmacies.doc(id).update(data);
  }

  // ─── Update Pharmacy Location ─────────────────────────────────────────────

  Future<void> updateLocation(String id, double lat, double lng, String address) async {
    await _pharmacies.doc(id).update({
      'latitude': lat,
      'longitude': lng,
      'address': address,
    });
  }

  // ─── Approve Pharmacy (Admin) ─────────────────────────────────────────────

  Future<void> approvePharmacy(String pharmacyId, String adminId) async {
    await _pharmacies.doc(pharmacyId).update({
      'status': AppConstants.pharmacyApproved,
      'approvedAt': Timestamp.now(),
      'approvedBy': adminId,
    });
  }

  // ─── Reject Pharmacy (Admin) ──────────────────────────────────────────────

  Future<void> rejectPharmacy(String pharmacyId, String reason) async {
    await _pharmacies.doc(pharmacyId).update({
      'status': AppConstants.pharmacyRejected,
      'rejectionReason': reason,
      'rejectedAt': Timestamp.now(),
    });
  }

  // ─── Suspend Pharmacy (Admin) ─────────────────────────────────────────────

  Future<void> suspendPharmacy(String pharmacyId) async {
    await _pharmacies.doc(pharmacyId).update({
      'status': AppConstants.pharmacySuspended,
    });
  }

  // ─── Delete Pharmacy (Admin) ──────────────────────────────────────────────

  Future<void> deletePharmacy(String pharmacyId) async {
    final batch = _db.batch();

    // Delete all medicines for this pharmacy
    final medsSnap = await _db
        .collection(AppConstants.colMedicines)
        .where('pharmacyId', isEqualTo: pharmacyId)
        .get();
    for (final doc in medsSnap.docs) {
      batch.delete(doc.reference);
    }

    // Delete pharmacy document
    batch.delete(_pharmacies.doc(pharmacyId));
    await batch.commit();
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// Reservation Service
// ═══════════════════════════════════════════════════════════════════════════════

// lib/data/services/reservation_service.dart


class ReservationService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final _notifService = NotificationService();

  CollectionReference get _reservations => _db.collection(AppConstants.colReservations);
  CollectionReference get _medicines => _db.collection(AppConstants.colMedicines);

  // ─── Create Reservation ───────────────────────────────────────────────────
  //
  // Auto-confirm logic:
  //   • requiresPrescription = false  →  status 'confirmed', stock decremented
  //                                      immediately, expiresAt = now + 24h
  //   • requiresPrescription = true   →  status 'pending', pharmacy must accept,
  //                                      expiresAt = now + 20 min
  //
  Future<String> createReservation({
    required ReservationModel reservation,
    bool requiresPrescription = false,
  }) async {
    // Check stock availability
    final medDoc = await _medicines.doc(reservation.medicineId).get();
    if (!medDoc.exists) throw Exception('Medicine not found');

    final medicine = MedicineModel.fromFirestore(medDoc);
    if (medicine.stock < reservation.quantity) {
      throw Exception('Insufficient stock. Available: ${medicine.stock}');
    }

    final now = DateTime.now();
    final nowTs = Timestamp.fromDate(now);
    final docRef = _reservations.doc();

    if (!requiresPrescription) {
      // ── AUTO-CONFIRM (no prescription needed) ────────────────────────────
      final newStock = (medicine.stock - reservation.quantity).clamp(0, medicine.stock);

      // Decrement stock immediately
      await _medicines.doc(reservation.medicineId).update({
        'stock': newStock,
        'updatedAt': nowTs,
        'isAvailable': newStock > 0,
        'isLowStock': newStock <= AppConstants.lowStockThreshold,
      });

      final reservationData = ReservationModel(
        id: docRef.id,
        userId: reservation.userId,
        userName: reservation.userName,
        userPhone: reservation.userPhone,
        pharmacyId: reservation.pharmacyId,
        pharmacyName: reservation.pharmacyName,
        pharmacyPhone: reservation.pharmacyPhone,
        medicineId: reservation.medicineId,
        medicineName: reservation.medicineName,
        medicineCategory: reservation.medicineCategory,
        quantity: reservation.quantity,
        totalPrice: reservation.totalPrice,
        status: AppConstants.reservationConfirmed,
        notes: reservation.notes,
        createdAt: now,
        confirmedAt: now,
        expiresAt: now.add(AppConstants.confirmedExpiryDuration),
      );
      await docRef.set(reservationData.toFirestore());

      // Notify pharmacy (FYI — no action required from them)
      _notifService.notifyPharmacyAutoConfirmed(
        pharmacyId: reservation.pharmacyId,
        reservationId: docRef.id,
        medicineName: reservation.medicineName,
        userName: reservation.userName,
        quantity: reservation.quantity,
      ).catchError((e) => debugPrint('[Notif] write failed: $e'));

    } else {
      // ── PENDING (prescription required — pharmacy must approve) ──────────
      final reservationData = ReservationModel(
        id: docRef.id,
        userId: reservation.userId,
        userName: reservation.userName,
        userPhone: reservation.userPhone,
        pharmacyId: reservation.pharmacyId,
        pharmacyName: reservation.pharmacyName,
        pharmacyPhone: reservation.pharmacyPhone,
        medicineId: reservation.medicineId,
        medicineName: reservation.medicineName,
        medicineCategory: reservation.medicineCategory,
        quantity: reservation.quantity,
        totalPrice: reservation.totalPrice,
        status: AppConstants.reservationPending,
        notes: reservation.notes,
        createdAt: now,
        expiresAt: now.add(AppConstants.pendingExpiryDuration),
      );
      await docRef.set(reservationData.toFirestore());

      // Notify pharmacy — action needed
      _notifService.notifyPharmacyNewReservation(
        pharmacyId: reservation.pharmacyId,
        reservationId: docRef.id,
        medicineName: reservation.medicineName,
        userName: reservation.userName,
        quantity: reservation.quantity,
      ).catchError((e) => debugPrint('[Notif] write failed: $e'));
    }

    return docRef.id;
  }

  // ─── Update Reservation Status ────────────────────────────────────────────

  Future<void> updateReservationStatus(
    String id,
    String newStatus, {
    String? cancellationReason,
  }) async {
    final now = Timestamp.now();
    final data = <String, dynamic>{'status': newStatus};

    // Read current reservation state once (needed for notifications + stock)
    final resSnap = await _reservations.doc(id).get();
    if (!resSnap.exists) return;
    final res = ReservationModel.fromFirestore(resSnap);

    switch (newStatus) {
      case AppConstants.reservationConfirmed:
        data['confirmedAt'] = now;
        data['expiresAt'] = Timestamp.fromDate(
          DateTime.now().add(AppConstants.confirmedExpiryDuration),
        );
        // Decrement stock (only if transitioning from pending)
        if (res.status == AppConstants.reservationPending) {
          final medDoc = await _medicines.doc(res.medicineId).get();
          if (medDoc.exists) {
            final med = MedicineModel.fromFirestore(medDoc);
            final newStock = (med.stock - res.quantity).clamp(0, med.stock);
            await _medicines.doc(res.medicineId).update({
              'stock': newStock,
              'updatedAt': now,
              'isAvailable': newStock > 0,
              'isLowStock': newStock <= AppConstants.lowStockThreshold,
            });
          }
        }
        // Notify user
        _notifService.notifyUserConfirmed(
          userId: res.userId,
          reservationId: id,
          medicineName: res.medicineName,
          pharmacyName: res.pharmacyName,
        ).catchError((e) => debugPrint('[Notif] write failed: $e'));
        break;

      case AppConstants.reservationReady:
        data['readyAt'] = now;
        data['expiresAt'] = Timestamp.fromDate(
          DateTime.now().add(AppConstants.readyExpiryDuration),
        );
        // Notify user their medicine is ready
        _notifService.notifyUserReady(
          userId: res.userId,
          reservationId: id,
          medicineName: res.medicineName,
          pharmacyName: res.pharmacyName,
        ).catchError((e) => debugPrint('[Notif] write failed: $e'));
        break;

      case AppConstants.reservationCompleted:
        data['completedAt'] = now;
        data['expiresAt'] = null;
        break;

      case AppConstants.reservationCancelled:
      case AppConstants.reservationExpired:
        data['cancelledAt'] = now;
        data['expiresAt'] = null;
        if (cancellationReason != null) {
          data['cancellationReason'] = cancellationReason;
        }
        // Restore stock (only if stock was already decremented — i.e. was confirmed/ready)
        if (res.status == AppConstants.reservationConfirmed ||
            res.status == AppConstants.reservationReady) {
          await _medicines.doc(res.medicineId).update({
            'stock': FieldValue.increment(res.quantity),
            'updatedAt': now,
            'isAvailable': true,
          });
        }
        // Notify user
        if (newStatus == AppConstants.reservationExpired) {
          _notifService.notifyUserExpired(
            userId: res.userId,
            reservationId: id,
            medicineName: res.medicineName,
          ).catchError((e) => debugPrint('[Notif] write failed: $e'));
        } else {
          _notifService.notifyUserCancelled(
            userId: res.userId,
            reservationId: id,
            medicineName: res.medicineName,
            pharmacyName: res.pharmacyName,
            reason: cancellationReason ?? 'Cancelled by pharmacy',
          ).catchError((e) => debugPrint('[Notif] write failed: $e'));
        }
        break;
    }

    await _reservations.doc(id).update(data);
  }

  // ─── Auto-Expire Reservations ─────────────────────────────────────────────
  /// Checks the provided [reservations] list and marks any expired-but-still-active
  /// ones as 'expired' in Firestore.  Call this from stream builders whenever
  /// a fresh list is received.
  Future<void> expireReservations(List<ReservationModel> reservations) async {
    final expired = reservations.where((r) => r.isExpired).toList();
    if (expired.isEmpty) return;

    for (final r in expired) {
      try {
        await updateReservationStatus(
          r.id,
          AppConstants.reservationExpired,
          cancellationReason: 'Auto-expired: reservation time limit exceeded',
        );
      } catch (_) {
        // Ignore individual failures — will retry on next stream update
      }
    }
  }

  // ─── Stream User Reservations ─────────────────────────────────────────────

  Stream<List<ReservationModel>> streamUserReservations(String userId) {
    return _reservations
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => ReservationModel.fromFirestore(d)).toList());
  }

  // ─── Stream Pharmacy Reservations ─────────────────────────────────────────

  Stream<List<ReservationModel>> streamPharmacyReservations(String pharmacyId) {
    return _reservations
        .where('pharmacyId', isEqualTo: pharmacyId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => ReservationModel.fromFirestore(d)).toList());
  }

  // ─── Stream All Reservations (Admin) ──────────────────────────────────────

  Stream<List<ReservationModel>> streamAllReservations() {
    return _reservations
        .orderBy('createdAt', descending: true)
        .limit(100)
        .snapshots()
        .map((snap) => snap.docs.map((d) => ReservationModel.fromFirestore(d)).toList());
  }

  // ─── Stream Pending Pharmacy Reservations ────────────────────────────────

  Stream<List<ReservationModel>> streamPendingReservations(String pharmacyId) {
    return _reservations
        .where('pharmacyId', isEqualTo: pharmacyId)
        .where('status', isEqualTo: AppConstants.reservationPending)
        .orderBy('createdAt')
        .snapshots()
        .map((snap) => snap.docs.map((d) => ReservationModel.fromFirestore(d)).toList());
  }
}
