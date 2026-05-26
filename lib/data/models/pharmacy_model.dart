import 'package:cloud_firestore/cloud_firestore.dart';
// lib/data/models/pharmacy_model.dart


class PharmacyModel {
  final String id;
  final String name;
  final String ownerName;
  final String email;
  final String phone;
  final String address;
  final String licenseNumber;
  final double latitude;
  final double longitude;
  final String status; // pending, approved, rejected, suspended
  final String? logoUrl;
  final String? licenseImageUrl;
  final DateTime createdAt;
  final DateTime? approvedAt;
  final String? approvedBy;
  final Map<String, dynamic>? openingHours;
  final int totalMedicines;
  final int lowStockCount;
  final double rating;
  final int ratingCount;

  const PharmacyModel({
    required this.id,
    required this.name,
    required this.ownerName,
    required this.email,
    required this.phone,
    required this.address,
    required this.licenseNumber,
    required this.latitude,
    required this.longitude,
    required this.status,
    this.logoUrl,
    this.licenseImageUrl,
    required this.createdAt,
    this.approvedAt,
    this.approvedBy,
    this.openingHours,
    this.totalMedicines = 0,
    this.lowStockCount = 0,
    this.rating = 0.0,
    this.ratingCount = 0,
  });

  factory PharmacyModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return PharmacyModel(
      id: doc.id,
      name: data['name'] ?? '',
      ownerName: data['ownerName'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'] ?? '',
      address: data['address'] ?? '',
      licenseNumber: data['licenseNumber'] ?? '',
      latitude: (data['latitude'] ?? 33.7665).toDouble(),
      longitude: (data['longitude'] ?? 72.7097).toDouble(),
      status: data['status'] ?? 'pending',
      logoUrl: data['logoUrl'],
      licenseImageUrl: data['licenseImageUrl'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      approvedAt: (data['approvedAt'] as Timestamp?)?.toDate(),
      approvedBy: data['approvedBy'],
      openingHours: data['openingHours'] as Map<String, dynamic>?,
      totalMedicines: data['totalMedicines'] ?? 0,
      lowStockCount: data['lowStockCount'] ?? 0,
      rating: (data['rating'] ?? 0.0).toDouble(),
      ratingCount: data['ratingCount'] ?? 0,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'ownerName': ownerName,
      'email': email,
      'phone': phone,
      'address': address,
      'licenseNumber': licenseNumber,
      'latitude': latitude,
      'longitude': longitude,
      'status': status,
      'logoUrl': logoUrl,
      'licenseImageUrl': licenseImageUrl,
      'createdAt': Timestamp.fromDate(createdAt),
      'approvedAt': approvedAt != null ? Timestamp.fromDate(approvedAt!) : null,
      'approvedBy': approvedBy,
      'openingHours': openingHours,
      'totalMedicines': totalMedicines,
      'lowStockCount': lowStockCount,
      'rating': rating,
      'ratingCount': ratingCount,
    };
  }

  PharmacyModel copyWith({
    String? name,
    String? ownerName,
    String? phone,
    String? address,
    String? status,
    String? logoUrl,
    double? latitude,
    double? longitude,
    int? totalMedicines,
    int? lowStockCount,
    DateTime? approvedAt,
    String? approvedBy,
  }) {
    return PharmacyModel(
      id: id,
      name: name ?? this.name,
      ownerName: ownerName ?? this.ownerName,
      email: email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      licenseNumber: licenseNumber,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      status: status ?? this.status,
      logoUrl: logoUrl ?? this.logoUrl,
      licenseImageUrl: licenseImageUrl,
      createdAt: createdAt,
      approvedAt: approvedAt ?? this.approvedAt,
      approvedBy: approvedBy ?? this.approvedBy,
      openingHours: openingHours,
      totalMedicines: totalMedicines ?? this.totalMedicines,
      lowStockCount: lowStockCount ?? this.lowStockCount,
      rating: rating,
      ratingCount: ratingCount,
    );
  }

  bool get isApproved => status == 'approved';
  bool get isPending => status == 'pending';
  bool get isRejected => status == 'rejected';
  bool get isSuspended => status == 'suspended';
}
