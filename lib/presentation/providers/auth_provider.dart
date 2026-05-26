import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../data/models/user_model.dart';
import '../../data/services/auth_service.dart';
import '../../data/models/medicine_model.dart';
import '../../data/services/medicine_service.dart';
// lib/presentation/providers/auth_provider.dart


enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  AuthStatus _status = AuthStatus.initial;
  UserModel? _currentUser;
  String? _errorMessage;

  AuthStatus get status => _status;
  UserModel? get currentUser => _currentUser;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _status == AuthStatus.authenticated;
  bool get isLoading => _status == AuthStatus.loading;

  AuthProvider() {
    _init();
  }

  void _init() {
    _authService.authStateChanges.listen((User? user) async {
      if (user != null) {
        await _loadUserData(user.uid);
      } else {
        _currentUser = null;
        _status = AuthStatus.unauthenticated;
        notifyListeners();
      }
    });
  }

  Future<void> _loadUserData(String uid) async {
    try {
      final userData = await _authService.getCurrentUserData();
      _currentUser = userData;
      _status = AuthStatus.authenticated;
    } catch (e) {
      _status = AuthStatus.error;
      _errorMessage = e.toString();
    }
    notifyListeners();
  }

  Future<bool> registerUser({
    required String name,
    required String email,
    required String password,
    required String phone,
  }) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = await _authService.registerUser(
        name: name,
        email: email,
        password: password,
        phone: phone,
      );
      _currentUser = user;
      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _status = AuthStatus.error;
      _errorMessage = _mapAuthError(e.code);
      notifyListeners();
      return false;
    } catch (e) {
      _status = AuthStatus.error;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> signIn({
    required String email,
    required String password,
    bool isWebDashboard = false,
  }) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      UserModel? user;
      if (isWebDashboard) {
        user = await _authService.signInAdmin(email: email, password: password);
      } else {
        user = await _authService.signIn(email: email, password: password);
      }
      _currentUser = user;
      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _status = AuthStatus.error;
      _errorMessage = _mapAuthError(e.code);
      notifyListeners();
      return false;
    } catch (e) {
      _status = AuthStatus.error;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> signOut() async {
    await _authService.signOut();
    _currentUser = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  Future<bool> resetPassword(String email) async {
    try {
      await _authService.sendPasswordResetEmail(email);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  String _mapAuthError(String code) {
    switch (code) {
      // Newer Firebase SDK (v4+) merges wrong-password + user-not-found
      // into a single code to prevent user enumeration attacks
      case 'invalid-credential':
      case 'INVALID_LOGIN_CREDENTIALS':
        return 'Incorrect email or password. Please check and try again.';
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'user-disabled':
        return 'This account has been disabled. Contact support.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'permission-denied':
        return 'Access denied. Admin or Pharmacy credentials required.';
      case 'network-request-failed':
        return 'Network error. Check your internet connection.';
      default:
        return 'Sign-in failed ($code). Please try again.';
    }
  }
}

// ─── Medicine Provider ──────────────────────────────────────────────────────

// lib/presentation/providers/medicine_provider.dart


class MedicineProvider extends ChangeNotifier {
  final MedicineService _service = MedicineService();

  List<MedicineModel> _searchResults = [];
  List<MedicineModel> _pharmacyMedicines = [];
  List<MedicineModel> _lowStockMedicines = [];
  bool _isSearching = false;
  String _searchQuery = '';
  String? _selectedCategory;
  String? _errorMessage;

  List<MedicineModel> get searchResults => _searchResults;
  List<MedicineModel> get pharmacyMedicines => _pharmacyMedicines;
  List<MedicineModel> get lowStockMedicines => _lowStockMedicines;
  bool get isSearching => _isSearching;
  String get searchQuery => _searchQuery;
  String? get selectedCategory => _selectedCategory;
  String? get errorMessage => _errorMessage;

  Stream<List<MedicineModel>> streamPharmacyMedicines(String pharmacyId) {
    return _service.streamPharmacyMedicines(pharmacyId);
  }

  Stream<List<MedicineModel>> streamLowStockMedicines(String pharmacyId) {
    return _service.streamLowStockMedicines(pharmacyId);
  }

  Stream<List<MedicineModel>> streamAvailableMedicines({String? category}) {
    return _service.streamAvailableMedicines(category: category);
  }

  Future<void> searchMedicines({
    required String query,
    String? category,
    double? userLat,
    double? userLng,
  }) async {
    _isSearching = true;
    _searchQuery = query;
    _selectedCategory = category;
    _errorMessage = null;
    notifyListeners();

    try {
      var results = await _service.searchMedicines(
        query: query,
        category: category,
        availableOnly: true,
      );

      // Sort by distance if user location available
      if (userLat != null && userLng != null && results.isNotEmpty) {
        results = _service.sortByDistance(results, userLat, userLng);
      }

      _searchResults = results;
    } catch (e) {
      _errorMessage = 'Search failed. Please try again.';
      _searchResults = [];
    }

    _isSearching = false;
    notifyListeners();
  }

  void setCategory(String? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  Future<String> addMedicine(MedicineModel medicine) async {
    return await _service.addMedicine(medicine);
  }

  Future<void> updateMedicine(String id, Map<String, dynamic> data) async {
    await _service.updateMedicine(id, data);
  }

  Future<void> deleteMedicine(String id) async {
    await _service.deleteMedicine(id);
  }

  MedicineService get service => _service;
}
