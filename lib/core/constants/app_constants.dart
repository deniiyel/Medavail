// lib/core/constants/app_constants.dart

class AppConstants {
  // App Info
  static const String appName = 'MedAvail Wah';
  static const String appVersion = '1.0.0';

  // Wah Cantt Region Bounds (for Google Maps restriction)
  static const double wahCentreLat = 33.7665;
  static const double wahCentreLng = 72.7097;
  static const double mapZoomDefault = 14.0;
  static const double mapZoomMin = 12.0;
  static const double mapZoomMax = 18.0;

  // Wah Cantt Bounds
  static const double wahNorthLat = 33.8200;
  static const double wahSouthLat = 33.7100;
  static const double wahEastLng = 72.7600;
  static const double wahWestLng = 72.6500;

  // Firestore Collections
  static const String colUsers = 'users';
  static const String colPharmacies = 'pharmacies';
  static const String colMedicines = 'medicines';
  static const String colReservations = 'reservations';
  static const String colAdmins = 'admins';
  static const String colNotifications = 'notifications';

  // User Roles
  static const String roleUser = 'user';
  static const String rolePharmacy = 'pharmacy';
  static const String roleAdmin = 'admin';

  // Reservation Statuses
  static const String reservationPending = 'pending';
  static const String reservationConfirmed = 'confirmed';
  static const String reservationReady = 'ready';
  static const String reservationCompleted = 'completed';
  static const String reservationCancelled = 'cancelled';
  static const String reservationExpired = 'expired';

  // Reservation Auto-Expiry Durations
  /// Pharmacy has 20 minutes to confirm a pending reservation before it auto-expires.
  static const Duration pendingExpiryDuration = Duration(minutes: 20);
  /// After confirmation, user has 24 hours to pick up.
  static const Duration confirmedExpiryDuration = Duration(hours: 24);
  /// After marked ready, user has 48 hours to collect before it expires.
  static const Duration readyExpiryDuration = Duration(hours: 48);

  // Pharmacy Statuses
  static const String pharmacyPending = 'pending';
  static const String pharmacyApproved = 'approved';
  static const String pharmacyRejected = 'rejected';
  static const String pharmacySuspended = 'suspended';

  // Medicine Categories
  static const List<String> medicineCategories = [
    'Antibiotics',
    'Analgesics / Pain Relief',
    'Antipyretics / Fever',
    'Antacids / GI',
    'Antihistamines / Allergy',
    'Cardiovascular',
    'Diabetes / Insulin',
    'Vitamins & Supplements',
    'Respiratory',
    'Dermatology',
    'Ophthalmology',
    'Ear & Nose',
    'Psychiatric / Neurological',
    'Surgical / First Aid',
    'Vaccines',
    'Other',
  ];

  // Low Stock Threshold
  static const int lowStockThreshold = 10;

  // Pagination
  static const int pageSize = 20;

  // Google Maps API Key placeholder
  static const String googleMapsApiKey = 'YOUR_GOOGLE_MAPS_API_KEY';

  // SharedPreferences Keys
  static const String prefUserRole = 'user_role';
  static const String prefOnboarded = 'onboarded';
  static const String prefTheme = 'theme_mode';
}

class AppColors {
  // Primary Brand
  static const int primaryBlue = 0xFF1565C0;
  static const int primaryDark = 0xFF0D47A1;
  static const int primaryLight = 0xFF1976D2;
  static const int accent = 0xFF00ACC1;
  static const int accentLight = 0xFF26C6DA;

  // Status Colors
  static const int success = 0xFF2E7D32;
  static const int warning = 0xFFF57F17;
  static const int error = 0xFFC62828;
  static const int info = 0xFF0277BD;

  // Neutrals
  static const int bgLight = 0xFFF5F7FA;
  static const int bgCard = 0xFFFFFFFF;
  static const int textPrimary = 0xFF1A237E;
  static const int textSecondary = 0xFF546E7A;
  static const int textHint = 0xFF90A4AE;
  static const int divider = 0xFFECEFF1;

  // Dashboard specific
  static const int dashboardBg = 0xFF0A1628;
  static const int dashboardCard = 0xFF122044;
  static const int dashboardAccent = 0xFF00E5FF;
}
