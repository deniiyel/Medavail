import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'core/theme/app_theme.dart';
import 'core/constants/app_constants.dart';
import 'data/models/medicine_model.dart';
import 'data/services/medicine_service.dart';
import 'data/services/notification_service.dart';
import 'data/services/pharmacy_service.dart';
import 'presentation/providers/auth_provider.dart';
import 'presentation/screens/splash_screen.dart';
import 'presentation/screens/auth/login_screen.dart';
import 'presentation/screens/auth/register_screen.dart';
import 'presentation/screens/auth/pharmacy_register_screen.dart';
import 'presentation/screens/user/user_home_screen.dart';
import 'presentation/screens/pharmacy/pharmacy_dashboard_screen.dart';
import 'presentation/screens/admin/admin_dashboard_screen.dart';
import 'presentation/screens/web_landing_screen.dart';
// lib/main.dart


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MedAvailApp());
}

class MedAvailApp extends StatefulWidget {
  const MedAvailApp({super.key});

  @override
  State<MedAvailApp> createState() => _MedAvailAppState();
}

class _MedAvailAppState extends State<MedAvailApp> {
  Timer? _expiryTimer;

  @override
  void initState() {
    super.initState();
    // Run expiry check every 5 minutes while the app is alive.
    // The stream builders already trigger it on each Firestore push,
    // so this timer is a safety-net for when the app is in the foreground
    // but no stream event has arrived recently.
    _expiryTimer = Timer.periodic(const Duration(minutes: 5), (_) {
      _runBackgroundExpiryCheck();
    });
  }

  @override
  void dispose() {
    _expiryTimer?.cancel();
    super.dispose();
  }

  /// Queries Firestore for active reservations whose expiresAt has passed
  /// and triggers the expiry logic in [ReservationService].
  Future<void> _runBackgroundExpiryCheck() async {
    try {
      final db = FirebaseFirestore.instance;
      final now = Timestamp.now();

      // Query all reservations with expiresAt in the past
      // (no composite index needed — single-field range query)
      final snap = await db
          .collection(AppConstants.colReservations)
          .where('expiresAt', isLessThanOrEqualTo: now)
          .get();

      if (snap.docs.isEmpty) return;

      final service = ReservationService();
      final expired = snap.docs
          .map((d) => ReservationModel.fromFirestore(d))
          .where((r) => r.isActive)   // only pending/confirmed/ready
          .toList();

      if (expired.isNotEmpty) {
        await service.expireReservations(expired);
      }
    } catch (_) {
      // Background job — fail silently
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => MedicineProvider()),
        Provider(create: (_) => PharmacyService()),
        Provider(create: (_) => ReservationService()),
        Provider(create: (_) => MedicineService()),
        Provider(create: (_) => NotificationService()),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        initialRoute: '/',
        routes: {
          '/': (ctx) => const SplashScreen(),
          '/landing': (ctx) => const WebLandingScreen(),
          '/login': (ctx) => const LoginScreen(),
          '/login-web': (ctx) => const LoginScreen(isWebDashboard: true),
          '/register': (ctx) => const RegisterScreen(),
          '/register-pharmacy': (ctx) => const PharmacyRegisterScreen(),
          '/user-home': (ctx) => const UserHomeScreen(),
          '/pharmacy-dashboard': (ctx) => const PharmacyDashboardScreen(),
          '/admin-dashboard': (ctx) => const AdminDashboardScreen(),
        },
        // Responsive layout: web shows dashboard, mobile shows app
        builder: (context, child) {
          return MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
            child: child!,
          );
        },
      ),
    );
  }
}
