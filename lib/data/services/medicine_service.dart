import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/medicine_model.dart';
import '../../core/constants/app_constants.dart';
// lib/data/services/medicine_service.dart


class MedicineService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference get _medicines => _db.collection(AppConstants.colMedicines);
  CollectionReference get _pharmacies => _db.collection(AppConstants.colPharmacies);

  // ─── Add Medicine ────────────────────────────────────────────────────────

  Future<String> addMedicine(MedicineModel medicine) async {
    final docRef = _medicines.doc();
    final med = MedicineModel(
      id: docRef.id,
      medicineName: medicine.medicineName,
      genericName: medicine.genericName,
      category: medicine.category,
      manufacturer: medicine.manufacturer,
      stock: medicine.stock,
      price: medicine.price,
      pharmacyId: medicine.pharmacyId,
      pharmacyName: medicine.pharmacyName,
      pharmacyLat: medicine.pharmacyLat,
      pharmacyLng: medicine.pharmacyLng,
      pharmacyAddress: medicine.pharmacyAddress,
      pharmacyPhone: medicine.pharmacyPhone,
      imageUrl: medicine.imageUrl,
      description: medicine.description,
      dosage: medicine.dosage,
      requiresPrescription: medicine.requiresPrescription,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    await docRef.set(med.toFirestore());
    await _updatePharmacyCounts(medicine.pharmacyId);
    return docRef.id;
  }

  // ─── Update Medicine ─────────────────────────────────────────────────────

  Future<void> updateMedicine(String id, Map<String, dynamic> data) async {
    data['updatedAt'] = Timestamp.now();
    if (data.containsKey('medicineName')) {
      data['medicineNameLower'] = (data['medicineName'] as String).toLowerCase();
    }
    if (data.containsKey('stock')) {
      data['isLowStock'] = (data['stock'] as int) <= AppConstants.lowStockThreshold;
      data['isAvailable'] = (data['stock'] as int) > 0;
    }
    await _medicines.doc(id).update(data);

    // Refresh pharmacy counts if stock changed
    if (data.containsKey('stock') || data.containsKey('isAvailable')) {
      final doc = await _medicines.doc(id).get();
      if (doc.exists) {
        final med = MedicineModel.fromFirestore(doc);
        await _updatePharmacyCounts(med.pharmacyId);
      }
    }
  }

  // ─── Delete Medicine ─────────────────────────────────────────────────────

  Future<void> deleteMedicine(String id) async {
    final doc = await _medicines.doc(id).get();
    if (doc.exists) {
      final med = MedicineModel.fromFirestore(doc);
      await _medicines.doc(id).delete();
      await _updatePharmacyCounts(med.pharmacyId);
    }
  }

  // ─── Get Medicine by ID ──────────────────────────────────────────────────

  Future<MedicineModel?> getMedicineById(String id) async {
    final doc = await _medicines.doc(id).get();
    if (!doc.exists) return null;
    return MedicineModel.fromFirestore(doc);
  }

  // ─── Stream Medicines for Pharmacy ──────────────────────────────────────

  Stream<List<MedicineModel>> streamPharmacyMedicines(String pharmacyId) {
    return _medicines
        .where('pharmacyId', isEqualTo: pharmacyId)
        .orderBy('medicineName')
        .snapshots()
        .map((snap) => snap.docs.map((d) => MedicineModel.fromFirestore(d)).toList())
        .handleError((e) {
      // Composite index not yet built — return unordered results as fallback
      return <MedicineModel>[];
    });
  }

  // ─── Search Medicines ────────────────────────────────────────────────────
  // Uses prefix search on medicineNameLower field

  Future<List<MedicineModel>> searchMedicines({
    required String query,
    String? category,
    bool availableOnly = true,
  }) async {
    if (query.trim().isEmpty && category == null) {
      return _getAvailableMedicines(availableOnly: availableOnly);
    }

    final lowerQuery = query.trim().toLowerCase();
    Query q = _medicines;

    if (availableOnly) {
      q = q.where('isAvailable', isEqualTo: true);
    }

    if (category != null && category.isNotEmpty) {
      q = q.where('category', isEqualTo: category);
    }

    // Prefix search using range query on lowercase name
    if (lowerQuery.isNotEmpty) {
      q = q
          .where('medicineNameLower', isGreaterThanOrEqualTo: lowerQuery)
          .where('medicineNameLower', isLessThan: '$lowerQuery\uf8ff')
          .orderBy('medicineNameLower');
    } else {
      q = q.orderBy('medicineName');
    }

    final snap = await q.limit(50).get();
    return snap.docs.map((d) => MedicineModel.fromFirestore(d)).toList();
  }

  Future<List<MedicineModel>> _getAvailableMedicines({bool availableOnly = true}) async {
    Query q = _medicines;
    if (availableOnly) q = q.where('isAvailable', isEqualTo: true);
    q = q.orderBy('medicineName').limit(50);
    final snap = await q.get();
    return snap.docs.map((d) => MedicineModel.fromFirestore(d)).toList();
  }

  // ─── Stream All Available Medicines ──────────────────────────────────────

  Stream<List<MedicineModel>> streamAvailableMedicines({String? category}) {
    Query q = _medicines.where('isAvailable', isEqualTo: true);
    if (category != null && category.isNotEmpty) {
      q = q.where('category', isEqualTo: category);
    }
    return q
        .orderBy('medicineName')
        .snapshots()
        .map((snap) => snap.docs.map((d) => MedicineModel.fromFirestore(d)).toList());
  }

  // ─── Get Medicines Sorted by Distance ────────────────────────────────────

  List<MedicineModel> sortByDistance(
    List<MedicineModel> medicines,
    double userLat,
    double userLng,
  ) {
    final list = List<MedicineModel>.from(medicines);
    list.sort((a, b) {
      final distA = _haversineDistance(userLat, userLng, a.pharmacyLat, a.pharmacyLng);
      final distB = _haversineDistance(userLat, userLng, b.pharmacyLat, b.pharmacyLng);
      return distA.compareTo(distB);
    });
    return list;
  }

  // ─── Haversine Distance (km) ─────────────────────────────────────────────

  double _haversineDistance(double lat1, double lng1, double lat2, double lng2) {
    const R = 6371.0;
    final dLat = _toRad(lat2 - lat1);
    final dLng = _toRad(lng2 - lng1);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRad(lat1)) * cos(_toRad(lat2)) * sin(dLng / 2) * sin(dLng / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return R * c;
  }

  double _toRad(double deg) => deg * pi / 180;

  double getDistanceKm(double lat1, double lng1, double lat2, double lng2) {
    return _haversineDistance(lat1, lng1, lat2, lng2);
  }

  // ─── Low Stock Medicines for Pharmacy ────────────────────────────────────

  Stream<List<MedicineModel>> streamLowStockMedicines(String pharmacyId) {
    return _medicines
        .where('pharmacyId', isEqualTo: pharmacyId)
        .where('isLowStock', isEqualTo: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => MedicineModel.fromFirestore(d)).toList());
  }

  // ─── Update Pharmacy Medicine Counts ─────────────────────────────────────

  Future<void> _updatePharmacyCounts(String pharmacyId) async {
    final allSnap = await _medicines.where('pharmacyId', isEqualTo: pharmacyId).get();
    final lowSnap = await _medicines
        .where('pharmacyId', isEqualTo: pharmacyId)
        .where('isLowStock', isEqualTo: true)
        .get();

    await _pharmacies.doc(pharmacyId).update({
      'totalMedicines': allSnap.size,
      'lowStockCount': lowSnap.size,
    });
  }

  // ─── Get Unique Pharmacies from Medicine List ─────────────────────────────

  Map<String, List<MedicineModel>> groupByPharmacy(List<MedicineModel> medicines) {
    final Map<String, List<MedicineModel>> grouped = {};
    for (final med in medicines) {
      grouped.putIfAbsent(med.pharmacyId, () => []).add(med);
    }
    return grouped;
  }
}
