import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
// lib/data/models/notification_model.dart


class NotificationModel {
  final String id;
  final String recipientId;   // userId or pharmacyId
  final String recipientType; // 'user' | 'pharmacy'
  final String title;
  final String body;
  final String type;          // see type constants below
  final String reservationId;
  final String medicineName;
  final bool isRead;
  final DateTime createdAt;

  // ── Notification type constants ─────────────────────────────────────────────
  static const String typeReservationPlaced      = 'reservation_placed';
  static const String typeReservationAutoConfirmed = 'reservation_auto_confirmed';
  static const String typeReservationConfirmed   = 'reservation_confirmed';
  static const String typeReservationReady       = 'reservation_ready';
  static const String typeReservationCancelled   = 'reservation_cancelled';
  static const String typeReservationExpired     = 'reservation_expired';

  const NotificationModel({
    required this.id,
    required this.recipientId,
    required this.recipientType,
    required this.title,
    required this.body,
    required this.type,
    required this.reservationId,
    required this.medicineName,
    this.isRead = false,
    required this.createdAt,
  });

  factory NotificationModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return NotificationModel(
      id: doc.id,
      recipientId: d['recipientId'] ?? '',
      recipientType: d['recipientType'] ?? '',
      title: d['title'] ?? '',
      body: d['body'] ?? '',
      type: d['type'] ?? '',
      reservationId: d['reservationId'] ?? '',
      medicineName: d['medicineName'] ?? '',
      isRead: d['isRead'] ?? false,
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'recipientId': recipientId,
        'recipientType': recipientType,
        'title': title,
        'body': body,
        'type': type,
        'reservationId': reservationId,
        'medicineName': medicineName,
        'isRead': isRead,
        'createdAt': Timestamp.fromDate(createdAt),
      };

  NotificationModel copyWith({bool? isRead}) => NotificationModel(
        id: id,
        recipientId: recipientId,
        recipientType: recipientType,
        title: title,
        body: body,
        type: type,
        reservationId: reservationId,
        medicineName: medicineName,
        isRead: isRead ?? this.isRead,
        createdAt: createdAt,
      );

  IconData get icon {
    switch (type) {
      case typeReservationPlaced:
        return Icons.bookmark_add_rounded;
      case typeReservationAutoConfirmed:
        return Icons.flash_on_rounded;
      case typeReservationConfirmed:
        return Icons.check_circle_rounded;
      case typeReservationReady:
        return Icons.storefront_rounded;
      case typeReservationCancelled:
        return Icons.cancel_rounded;
      case typeReservationExpired:
        return Icons.timer_off_rounded;
      default:
        return Icons.notifications_rounded;
    }
  }
}
