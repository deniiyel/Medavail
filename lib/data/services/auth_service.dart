import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../../core/constants/app_constants.dart';
// lib/data/services/auth_service.dart


class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Current user stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Current user
  User? get currentUser => _auth.currentUser;

  // ─── User Registration ─────────────────────────────────────────────────

  Future<UserModel> registerUser({
    required String name,
    required String email,
    required String password,
    required String phone,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final user = UserModel(
      uid: credential.user!.uid,
      name: name,
      email: email,
      phone: phone,
      role: AppConstants.roleUser,
      createdAt: DateTime.now(),
      isActive: true,
    );

    await _firestore
        .collection(AppConstants.colUsers)
        .doc(credential.user!.uid)
        .set(user.toFirestore());

    await credential.user!.updateDisplayName(name);
    return user;
  }

  // ─── Pharmacy Registration ──────────────────────────────────────────────

  Future<Map<String, dynamic>> registerPharmacy({
    required String name,
    required String ownerName,
    required String email,
    required String password,
    required String phone,
    required String address,
    required String licenseNumber,
    required double latitude,
    required double longitude,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final uid = credential.user!.uid;
    final now = DateTime.now();

    // Create pharmacy document
    final pharmacyData = {
      'id': uid,
      'name': name,
      'ownerName': ownerName,
      'email': email,
      'phone': phone,
      'address': address,
      'licenseNumber': licenseNumber,
      'latitude': latitude,
      'longitude': longitude,
      'status': AppConstants.pharmacyPending,
      'createdAt': Timestamp.fromDate(now),
      'totalMedicines': 0,
      'lowStockCount': 0,
      'rating': 0.0,
      'ratingCount': 0,
    };

    // Create user document with pharmacy role
    final userData = {
      'uid': uid,
      'name': ownerName,
      'email': email,
      'phone': phone,
      'role': AppConstants.rolePharmacy,
      'pharmacyId': uid,
      'createdAt': Timestamp.fromDate(now),
      'isActive': true,
    };

    final batch = _firestore.batch();
    batch.set(_firestore.collection(AppConstants.colPharmacies).doc(uid), pharmacyData);
    batch.set(_firestore.collection(AppConstants.colUsers).doc(uid), userData);
    await batch.commit();

    return pharmacyData;
  }

  // ─── Sign In ────────────────────────────────────────────────────────────

  Future<UserModel?> signIn({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    final uid = credential.user!.uid;
    final doc = await _firestore.collection(AppConstants.colUsers).doc(uid).get();

    if (!doc.exists) {
      await _auth.signOut();
      throw FirebaseAuthException(
        code: 'user-not-found',
        message: 'User data not found. Please contact support.',
      );
    }

    return UserModel.fromFirestore(doc);
  }

  // ─── Admin Sign In ──────────────────────────────────────────────────────
  // FIX: Always read `users/{uid}` first (self-reads are always permitted by
  // Firestore rules). The old code read `admins/{uid}` first, which triggered
  // isAdmin() in the security rules — isAdmin() itself needs the user document
  // to exist first, creating a circular permission-denied error.

  Future<UserModel?> signInAdmin({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    final uid = credential.user!.uid;

    // Step 1: Read own user document (self-read always allowed — no role needed).
    final userDoc = await _firestore.collection(AppConstants.colUsers).doc(uid).get();

    if (!userDoc.exists) {
      await _auth.signOut();
      throw FirebaseAuthException(
        code: 'user-not-found',
        message: 'No account record found. Please contact the administrator.',
      );
    }

    final user = UserModel.fromFirestore(userDoc);

    // Step 2: Gate on role — only admin and pharmacy may use the web portal.
    if (user.role == AppConstants.roleAdmin || user.role == AppConstants.rolePharmacy) {
      return user;
    }

    await _auth.signOut();
    throw FirebaseAuthException(
      code: 'permission-denied',
      message: 'Access denied. Admin or Pharmacy credentials required.',
    );
  }

  // ─── Sign Out ───────────────────────────────────────────────────────────

  Future<void> signOut() async {
    await _auth.signOut();
  }

  // ─── Get Current User Data ──────────────────────────────────────────────

  Future<UserModel?> getCurrentUserData() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return null;

    final doc = await _firestore.collection(AppConstants.colUsers).doc(uid).get();
    if (!doc.exists) return null;
    return UserModel.fromFirestore(doc);
  }

  // ─── Stream Current User ────────────────────────────────────────────────

  Stream<UserModel?> streamCurrentUser() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.value(null);

    return _firestore
        .collection(AppConstants.colUsers)
        .doc(uid)
        .snapshots()
        .map((doc) => doc.exists ? UserModel.fromFirestore(doc) : null);
  }

  // ─── Password Reset ─────────────────────────────────────────────────────

  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  // ─── Update Profile ─────────────────────────────────────────────────────

  Future<void> updateUserProfile({
    required String uid,
    required Map<String, dynamic> data,
  }) async {
    await _firestore.collection(AppConstants.colUsers).doc(uid).update(data);
  }

  // ─── Create Admin ───────────────────────────────────────────────────────

  Future<void> createAdminAccount({
    required String email,
    required String password,
    required String name,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final uid = credential.user!.uid;
    final now = DateTime.now();

    final batch = _firestore.batch();
    batch.set(_firestore.collection(AppConstants.colUsers).doc(uid), {
      'uid': uid,
      'name': name,
      'email': email,
      'phone': '',
      'role': AppConstants.roleAdmin,
      'createdAt': Timestamp.fromDate(now),
      'isActive': true,
    });

    batch.set(_firestore.collection(AppConstants.colAdmins).doc(uid), {
      'uid': uid,
      'name': name,
      'email': email,
      'createdAt': Timestamp.fromDate(now),
    });

    await batch.commit();
  }
}
