import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants/app_constants.dart';
// lib/data/models/medicine_model.dart


class MedicineModel {
  final String id;
  final String medicineName;
  final String genericName;
  final String category;
  final String manufacturer;
  final int stock;
  final double price;
  final String pharmacyId;
  final String pharmacyName;
  final double pharmacyLat;
  final double pharmacyLng;
  final String pharmacyAddress;
  final String pharmacyPhone;
  final String? imageUrl;
  final String? description;
  final String? dosage;
  final bool requiresPrescription;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isAvailable;

  const MedicineModel({
    required this.id,
    required this.medicineName,
    this.genericName = '',
    required this.category,
    this.manufacturer = '',
    required this.stock,
    required this.price,
    required this.pharmacyId,
    required this.pharmacyName,
    required this.pharmacyLat,
    required this.pharmacyLng,
    this.pharmacyAddress = '',
    this.pharmacyPhone = '',
    this.imageUrl,
    this.description,
    this.dosage,
    this.requiresPrescription = false,
    required this.createdAt,
    required this.updatedAt,
    this.isAvailable = true,
  });

  factory MedicineModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MedicineModel(
      id: doc.id,
      medicineName: data['medicineName'] ?? '',
      genericName: data['genericName'] ?? '',
      category: data['category'] ?? 'Other',
      manufacturer: data['manufacturer'] ?? '',
      stock: data['stock'] ?? 0,
      price: (data['price'] ?? 0.0).toDouble(),
      pharmacyId: data['pharmacyId'] ?? '',
      pharmacyName: data['pharmacyName'] ?? '',
      pharmacyLat: (data['pharmacyLat'] ?? 33.7665).toDouble(),
      pharmacyLng: (data['pharmacyLng'] ?? 72.7097).toDouble(),
      pharmacyAddress: data['pharmacyAddress'] ?? '',
      pharmacyPhone: data['pharmacyPhone'] ?? '',
      imageUrl: data['imageUrl'],
      description: data['description'],
      dosage: data['dosage'],
      requiresPrescription: data['requiresPrescription'] ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isAvailable: data['isAvailable'] ?? true,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'medicineName': medicineName,
      'medicineNameLower': medicineName.toLowerCase(),
      'genericName': genericName,
      'genericNameLower': genericName.toLowerCase(),
      'category': category,
      'manufacturer': manufacturer,
      'stock': stock,
      'price': price,
      'pharmacyId': pharmacyId,
      'pharmacyName': pharmacyName,
      'pharmacyLat': pharmacyLat,
      'pharmacyLng': pharmacyLng,
      'pharmacyAddress': pharmacyAddress,
      'pharmacyPhone': pharmacyPhone,
      'imageUrl': imageUrl,
      'description': description,
      'dosage': dosage,
      'requiresPrescription': requiresPrescription,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'isAvailable': isAvailable,
      'isLowStock': stock <= AppConstants.lowStockThreshold,
    };
  }

  bool get isLowStock => stock <= AppConstants.lowStockThreshold && stock > 0;
  bool get isOutOfStock => stock <= 0;
  bool get inStock => stock > 0;

  MedicineModel copyWith({
    String? medicineName,
    String? genericName,
    String? category,
    int? stock,
    double? price,
    String? description,
    bool? isAvailable,
    DateTime? updatedAt,
  }) {
    return MedicineModel(
      id: id,
      medicineName: medicineName ?? this.medicineName,
      genericName: genericName ?? this.genericName,
      category: category ?? this.category,
      manufacturer: manufacturer,
      stock: stock ?? this.stock,
      price: price ?? this.price,
      pharmacyId: pharmacyId,
      pharmacyName: pharmacyName,
      pharmacyLat: pharmacyLat,
      pharmacyLng: pharmacyLng,
      pharmacyAddress: pharmacyAddress,
      pharmacyPhone: pharmacyPhone,
      imageUrl: imageUrl,
      description: description ?? this.description,
      dosage: dosage,
      requiresPrescription: requiresPrescription,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      isAvailable: isAvailable ?? this.isAvailable,
    );
  }
}

// ─── Reservation Model ─────────────────────────────────────────────────────

class ReservationModel {
  final String id;
  final String userId;
  final String userName;
  final String userPhone;
  final String pharmacyId;
  final String pharmacyName;
  final String pharmacyPhone;
  final String medicineId;
  final String medicineName;
  final String medicineCategory;
  final int quantity;
  final double totalPrice;
  final String status;
  final String? notes;
  final DateTime createdAt;
  final DateTime? confirmedAt;
  final DateTime? completedAt;
  final DateTime? cancelledAt;
  final String? cancellationReason;
  final DateTime? expiresAt;

  const ReservationModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userPhone,
    required this.pharmacyId,
    required this.pharmacyName,
    required this.pharmacyPhone,
    required this.medicineId,
    required this.medicineName,
    required this.medicineCategory,
    required this.quantity,
    required this.totalPrice,
    required this.status,
    this.notes,
    required this.createdAt,
    this.confirmedAt,
    this.completedAt,
    this.cancelledAt,
    this.cancellationReason,
    this.expiresAt,
  });

  // ── Expiry helpers ──────────────────────────────────────────────────────────

  /// True if this reservation is still active and has passed its expiry time.
  bool get isExpired =>
      expiresAt != null &&
      DateTime.now().isAfter(expiresAt!) &&
      (status == 'pending' || status == 'confirmed' || status == 'ready');

  /// Time remaining until expiry. Returns [Duration.zero] if already expired.
  Duration? get timeUntilExpiry {
    if (expiresAt == null) return null;
    final diff = expiresAt!.difference(DateTime.now());
    return diff.isNegative ? Duration.zero : diff;
  }

  /// True if the reservation is still in a modifiable/active state.
  bool get isActive =>
      status == 'pending' || status == 'confirmed' || status == 'ready';

  factory ReservationModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ReservationModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? '',
      userPhone: data['userPhone'] ?? '',
      pharmacyId: data['pharmacyId'] ?? '',
      pharmacyName: data['pharmacyName'] ?? '',
      pharmacyPhone: data['pharmacyPhone'] ?? '',
      medicineId: data['medicineId'] ?? '',
      medicineName: data['medicineName'] ?? '',
      medicineCategory: data['medicineCategory'] ?? '',
      quantity: data['quantity'] ?? 1,
      totalPrice: (data['totalPrice'] ?? 0.0).toDouble(),
      status: data['status'] ?? 'pending',
      notes: data['notes'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      confirmedAt: (data['confirmedAt'] as Timestamp?)?.toDate(),
      completedAt: (data['completedAt'] as Timestamp?)?.toDate(),
      cancelledAt: (data['cancelledAt'] as Timestamp?)?.toDate(),
      cancellationReason: data['cancellationReason'],
      expiresAt: (data['expiresAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'userName': userName,
      'userPhone': userPhone,
      'pharmacyId': pharmacyId,
      'pharmacyName': pharmacyName,
      'pharmacyPhone': pharmacyPhone,
      'medicineId': medicineId,
      'medicineName': medicineName,
      'medicineCategory': medicineCategory,
      'quantity': quantity,
      'totalPrice': totalPrice,
      'status': status,
      'notes': notes,
      'createdAt': Timestamp.fromDate(createdAt),
      'confirmedAt': confirmedAt != null ? Timestamp.fromDate(confirmedAt!) : null,
      'completedAt': completedAt != null ? Timestamp.fromDate(completedAt!) : null,
      'cancelledAt': cancelledAt != null ? Timestamp.fromDate(cancelledAt!) : null,
      'cancellationReason': cancellationReason,
      'expiresAt': expiresAt != null ? Timestamp.fromDate(expiresAt!) : null,
    };
  }

  ReservationModel copyWith({
    String? status,
    DateTime? confirmedAt,
    DateTime? completedAt,
    DateTime? cancelledAt,
    String? cancellationReason,
    DateTime? expiresAt,
  }) {
    return ReservationModel(
      id: id,
      userId: userId,
      userName: userName,
      userPhone: userPhone,
      pharmacyId: pharmacyId,
      pharmacyName: pharmacyName,
      pharmacyPhone: pharmacyPhone,
      medicineId: medicineId,
      medicineName: medicineName,
      medicineCategory: medicineCategory,
      quantity: quantity,
      totalPrice: totalPrice,
      status: status ?? this.status,
      notes: notes,
      createdAt: createdAt,
      confirmedAt: confirmedAt ?? this.confirmedAt,
      completedAt: completedAt ?? this.completedAt,
      cancelledAt: cancelledAt ?? this.cancelledAt,
      cancellationReason: cancellationReason ?? this.cancellationReason,
      expiresAt: expiresAt ?? this.expiresAt,
    );
  }
}
