import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/notification_model.dart';
import '../../core/constants/app_constants.dart';
// lib/data/services/notification_service.dart


class NotificationService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference get _col => _db.collection(AppConstants.colNotifications);

  // ── Create a notification ───────────────────────────────────────────────────

  Future<void> createNotification(NotificationModel notification) async {
    try {
      final ref = _col.doc();
      await ref.set(notification.toFirestore());
      debugPrint('[Notif] ✅ Written → recipientId=${notification.recipientId} '
          'type=${notification.type}');
    } catch (e) {
      debugPrint('[Notif] ❌ Write FAILED: $e');
      // Re-throw so callers that care can handle it
      rethrow;
    }
  }

  // ── Convenience helpers ─────────────────────────────────────────────────────

  /// Notifies the pharmacy that a user placed a reservation (manual — needs confirmation).
  Future<void> notifyPharmacyNewReservation({
    required String pharmacyId,
    required String reservationId,
    required String medicineName,
    required String userName,
    required int quantity,
  }) {
    return createNotification(NotificationModel(
      id: '',
      recipientId: pharmacyId,
      recipientType: 'pharmacy',
      title: 'New Reservation Request',
      body: '$userName has requested $quantity × $medicineName — please confirm or reject.',
      type: NotificationModel.typeReservationPlaced,
      reservationId: reservationId,
      medicineName: medicineName,
      createdAt: DateTime.now(),
    ));
  }

  /// Notifies the pharmacy about an auto-confirmed reservation (no action needed).
  Future<void> notifyPharmacyAutoConfirmed({
    required String pharmacyId,
    required String reservationId,
    required String medicineName,
    required String userName,
    required int quantity,
  }) {
    return createNotification(NotificationModel(
      id: '',
      recipientId: pharmacyId,
      recipientType: 'pharmacy',
      title: 'New Auto-Confirmed Order',
      body: '$userName reserved $quantity × $medicineName (no prescription needed) — auto-confirmed.',
      type: NotificationModel.typeReservationAutoConfirmed,
      reservationId: reservationId,
      medicineName: medicineName,
      createdAt: DateTime.now(),
    ));
  }

  /// Notifies the user that their reservation was confirmed.
  Future<void> notifyUserConfirmed({
    required String userId,
    required String reservationId,
    required String medicineName,
    required String pharmacyName,
  }) {
    return createNotification(NotificationModel(
      id: '',
      recipientId: userId,
      recipientType: 'user',
      title: 'Reservation Confirmed ✅',
      body: 'Your reservation for $medicineName at $pharmacyName has been confirmed.',
      type: NotificationModel.typeReservationConfirmed,
      reservationId: reservationId,
      medicineName: medicineName,
      createdAt: DateTime.now(),
    ));
  }

  /// Notifies the user their medicine is ready for pickup.
  Future<void> notifyUserReady({
    required String userId,
    required String reservationId,
    required String medicineName,
    required String pharmacyName,
  }) {
    return createNotification(NotificationModel(
      id: '',
      recipientId: userId,
      recipientType: 'user',
      title: 'Ready for Pickup',
      body: '$medicineName is ready for pickup at $pharmacyName.',
      type: NotificationModel.typeReservationReady,
      reservationId: reservationId,
      medicineName: medicineName,
      createdAt: DateTime.now(),
    ));
  }

  /// Notifies the user their reservation was rejected / cancelled.
  Future<void> notifyUserCancelled({
    required String userId,
    required String reservationId,
    required String medicineName,
    required String pharmacyName,
    required String reason,
  }) {
    return createNotification(NotificationModel(
      id: '',
      recipientId: userId,
      recipientType: 'user',
      title: 'Reservation Cancelled',
      body: 'Your reservation for $medicineName at $pharmacyName was cancelled. Reason: $reason',
      type: NotificationModel.typeReservationCancelled,
      reservationId: reservationId,
      medicineName: medicineName,
      createdAt: DateTime.now(),
    ));
  }

  /// Notifies the user their reservation expired.
  Future<void> notifyUserExpired({
    required String userId,
    required String reservationId,
    required String medicineName,
  }) {
    return createNotification(NotificationModel(
      id: '',
      recipientId: userId,
      recipientType: 'user',
      title: 'Reservation Expired',
      body: 'Your reservation for $medicineName has expired due to time limit.',
      type: NotificationModel.typeReservationExpired,
      reservationId: reservationId,
      medicineName: medicineName,
      createdAt: DateTime.now(),
    ));
  }

  // ── Stream notifications for a recipient ────────────────────────────────────
  //
  // Uses only a single-field where() so Firestore's auto-created index is
  // sufficient — no composite index deployment needed.
  // Sorting and limit are applied client-side.

  Stream<List<NotificationModel>> streamNotifications(String recipientId) {
    return _col
        .where('recipientId', isEqualTo: recipientId)
        .snapshots()
        .map((snap) {
          final list = snap.docs
              .map((d) => NotificationModel.fromFirestore(d))
              .toList();
          // Sort newest first client-side
          list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return list.take(50).toList();
        });
  }

  // Derived from the same single-field stream — no second composite index needed.
  Stream<int> streamUnreadCount(String recipientId) {
    return streamNotifications(recipientId)
        .map((list) => list.where((n) => !n.isRead).length);
  }

  // ── Mark notifications as read ──────────────────────────────────────────────

  Future<void> markAsRead(String notificationId) async {
    await _col.doc(notificationId).update({'isRead': true});
  }

  Future<void> markAllAsRead(String recipientId) async {
    // Single-field query only — no composite index required.
    final snap = await _col
        .where('recipientId', isEqualTo: recipientId)
        .get();
    final batch = _db.batch();
    for (final doc in snap.docs) {
      final data = doc.data() as Map<String, dynamic>?;
      if (data != null && data['isRead'] == false) {
        batch.update(doc.reference, {'isRead': true});
      }
    }
    await batch.commit();
  }
}
