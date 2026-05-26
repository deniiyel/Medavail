// ignore_for_file: unused_field, unused_local_variable
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/services/auth_service.dart';
import '../../widgets/custom_text_field.dart';
// lib/presentation/screens/auth/pharmacy_register_screen.dart


class PharmacyRegisterScreen extends StatefulWidget {
  const PharmacyRegisterScreen({super.key});

  @override
  State<PharmacyRegisterScreen> createState() => _PharmacyRegisterScreenState();
}

class _PharmacyRegisterScreenState extends State<PharmacyRegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _pageCtrl = PageController();
  int _currentPage = 0;

  // Controllers
  final _pharmacyNameCtrl = TextEditingController();
  final _ownerNameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _licenseCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();

  bool _obscurePass = true;
  bool _isLoading = false;
  double _lat = AppConstants.wahCentreLat;
  double _lng = AppConstants.wahCentreLng;
  bool _locationSet = false;
  GoogleMapController? _mapController;

  @override
  void dispose() {
    _pharmacyNameCtrl.dispose();
    _ownerNameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _licenseCtrl.dispose();
    _passCtrl.dispose();
    _confirmPassCtrl.dispose();
    _pageCtrl.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage == 0) {
      // Validate page 1 fields
      if (_pharmacyNameCtrl.text.trim().isEmpty ||
          _ownerNameCtrl.text.trim().isEmpty ||
          _emailCtrl.text.trim().isEmpty ||
          _phoneCtrl.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please fill all required fields')),
        );
        return;
      }
    }
    if (_currentPage < 2) {
      _pageCtrl.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      setState(() => _currentPage++);
    }
  }

  void _prevPage() {
    if (_currentPage > 0) {
      _pageCtrl.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      setState(() => _currentPage--);
    }
  }

  Future<void> _register() async {
    if (!_locationSet) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select your pharmacy location on the map'),
          backgroundColor: Color(AppColors.warning),
        ),
      );
      return;
    }
    if (_passCtrl.text != _confirmPassCtrl.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Passwords do not match')),
      );
      return;
    }
    if (_addressCtrl.text.trim().isEmpty || _licenseCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final authService = AuthService();
      await authService.registerPharmacy(
        name: _pharmacyNameCtrl.text.trim(),
        ownerName: _ownerNameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        password: _passCtrl.text,
        phone: _phoneCtrl.text.trim(),
        address: _addressCtrl.text.trim(),
        licenseNumber: _licenseCtrl.text.trim(),
        latitude: _lat,
        longitude: _lng,
      );

      if (!mounted) return;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          icon: const Icon(Icons.check_circle_rounded, color: Color(AppColors.success), size: 48),
          title: const Text('Registration Submitted'),
          content: const Text(
            'Your pharmacy registration has been submitted successfully.\n\n'
            'An admin will review and approve your account within 24-48 hours. '
            'You will be notified once approved.',
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.pushNamedAndRemoveUntil(context, '/login-web', (r) => false);
              },
              child: const Text('Back to Login'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Registration failed: $e'),
            backgroundColor: const Color(AppColors.error),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Register Pharmacy'),
        backgroundColor: Colors.transparent,
        foregroundColor: const Color(AppColors.textPrimary),
        elevation: 0,
      ),
      body: Column(
        children: [
          // Progress indicator
          _buildProgressBar(),

          Expanded(
            child: PageView(
              controller: _pageCtrl,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _buildPage1(),
                _buildPage2(),
                _buildPage3(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Column(
        children: [
          Row(
            children: List.generate(3, (i) {
              final isActive = i <= _currentPage;
              return Expanded(
                child: Container(
                  height: 4,
                  margin: EdgeInsets.only(right: i < 2 ? 8 : 0),
                  decoration: BoxDecoration(
                    color: isActive
                        ? const Color(AppColors.primaryBlue)
                        : const Color(0xFFDDE3ED),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _stepLabel('Basic Info', 0),
              _stepLabel('Location', 1),
              _stepLabel('Security', 2),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stepLabel(String label, int step) {
    final isActive = step <= _currentPage;
    return Text(
      label,
      style: TextStyle(
        fontSize: 11,
        fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
        color: isActive
            ? const Color(AppColors.primaryBlue)
            : const Color(AppColors.textHint),
      ),
    );
  }

  // ─── Page 1: Basic Info ──────────────────────────────────────────────────

  Widget _buildPage1() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Pharmacy Information',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Color(AppColors.textPrimary),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Enter your pharmacy\'s basic details',
            style: TextStyle(color: Color(AppColors.textSecondary)),
          ),
          const SizedBox(height: 24),
          CustomTextField(
            controller: _pharmacyNameCtrl,
            label: 'Pharmacy Name *',
            hint: 'e.g. Al-Shifa Pharmacy',
            prefixIcon: Icons.local_pharmacy_outlined,
            validator: (v) => v!.isEmpty ? 'Required' : null,
          ),
          const SizedBox(height: 16),
          CustomTextField(
            controller: _ownerNameCtrl,
            label: 'Owner / Manager Name *',
            hint: 'Full name',
            prefixIcon: Icons.person_outline_rounded,
            validator: (v) => v!.isEmpty ? 'Required' : null,
          ),
          const SizedBox(height: 16),
          CustomTextField(
            controller: _emailCtrl,
            label: 'Email Address *',
            hint: 'pharmacy@email.com',
            prefixIcon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            validator: (v) =>
                v!.isEmpty || !v.contains('@') ? 'Valid email required' : null,
          ),
          const SizedBox(height: 16),
          CustomTextField(
            controller: _phoneCtrl,
            label: 'Phone Number *',
            hint: '051-XXXXXXX',
            prefixIcon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
            validator: (v) => v!.isEmpty ? 'Required' : null,
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _nextPage,
              icon: const Icon(Icons.arrow_forward_rounded),
              label: const Text('Next: Location'),
              style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Page 2: Location & Address ─────────────────────────────────────────

  Widget _buildPage2() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Pharmacy Location',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Color(AppColors.textPrimary),
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Tap on the map to set your pharmacy location',
                style: TextStyle(color: Color(AppColors.textSecondary), fontSize: 13),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),

        // Map
        Expanded(
          child: Stack(
            children: [
              GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: LatLng(_lat, _lng),
                  zoom: AppConstants.mapZoomDefault,
                ),
                onMapCreated: (ctrl) => _mapController = ctrl,
                markers: _locationSet
                    ? {
                        Marker(
                          markerId: const MarkerId('pharmacy_location'),
                          position: LatLng(_lat, _lng),
                          icon: BitmapDescriptor.defaultMarkerWithHue(
                              BitmapDescriptor.hueRed),
                        ),
                      }
                    : {},
                onTap: (latLng) {
                  // Restrict to Wah Cantt bounds
                  if (latLng.latitude >= AppConstants.wahSouthLat &&
                      latLng.latitude <= AppConstants.wahNorthLat &&
                      latLng.longitude >= AppConstants.wahWestLng &&
                      latLng.longitude <= AppConstants.wahEastLng) {
                    setState(() {
                      _lat = latLng.latitude;
                      _lng = latLng.longitude;
                      _locationSet = true;
                    });
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please select a location within Wah Cantt region'),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  }
                },
                minMaxZoomPreference: const MinMaxZoomPreference(
                  AppConstants.mapZoomMin,
                  AppConstants.mapZoomMax,
                ),
                cameraTargetBounds: CameraTargetBounds(
                  LatLngBounds(
                    southwest: const LatLng(
                        AppConstants.wahSouthLat, AppConstants.wahWestLng),
                    northeast: const LatLng(
                        AppConstants.wahNorthLat, AppConstants.wahEastLng),
                  ),
                ),
              ),
              if (!_locationSet)
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 10,
                            )
                          ],
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.touch_app_rounded,
                                color: Color(AppColors.primaryBlue), size: 18),
                            SizedBox(width: 8),
                            Text('Tap to place marker'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),

        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              if (_locationSet)
                Container(
                  padding: const EdgeInsets.all(10),
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFA5D6A7)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle_rounded,
                          color: Color(AppColors.success), size: 18),
                      const SizedBox(width: 8),
                      Text(
                        'Location: ${_lat.toStringAsFixed(4)}, ${_lng.toStringAsFixed(4)}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(AppColors.success),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              CustomTextField(
                controller: _addressCtrl,
                label: 'Street Address *',
                hint: 'e.g. Main Bazaar, Wah Cantt',
                prefixIcon: Icons.location_on_outlined,
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _prevPage,
                      child: const Text('Back'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: _nextPage,
                      icon: const Icon(Icons.arrow_forward_rounded),
                      label: const Text('Next: Security'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ─── Page 3: License & Password ─────────────────────────────────────────

  Widget _buildPage3() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'License & Security',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Color(AppColors.textPrimary),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Your credentials to access the pharmacy dashboard',
            style: TextStyle(color: Color(AppColors.textSecondary), fontSize: 13),
          ),
          const SizedBox(height: 24),

          CustomTextField(
            controller: _licenseCtrl,
            label: 'Drug License Number *',
            hint: 'e.g. DL-2024-XXXXX',
            prefixIcon: Icons.badge_outlined,
            validator: (v) => v!.isEmpty ? 'License number required' : null,
          ),
          const SizedBox(height: 16),
          CustomTextField(
            controller: _passCtrl,
            label: 'Password *',
            hint: 'At least 6 characters',
            prefixIcon: Icons.lock_outline_rounded,
            obscureText: _obscurePass,
            suffixIcon: IconButton(
              onPressed: () => setState(() => _obscurePass = !_obscurePass),
              icon: Icon(
                _obscurePass ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                color: const Color(AppColors.textHint),
              ),
            ),
            validator: (v) {
              if (v == null || v.isEmpty) return 'Password required';
              if (v.length < 6) return 'Minimum 6 characters';
              return null;
            },
          ),
          const SizedBox(height: 16),
          CustomTextField(
            controller: _confirmPassCtrl,
            label: 'Confirm Password *',
            hint: 'Re-enter password',
            prefixIcon: Icons.lock_outline_rounded,
            obscureText: true,
            textInputAction: TextInputAction.done,
            validator: (v) {
              if (v != _passCtrl.text) return 'Passwords do not match';
              return null;
            },
          ),
          const SizedBox(height: 20),

          // Info notice
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFE3F2FD),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF90CAF9)),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline_rounded,
                    color: Color(AppColors.primaryBlue), size: 18),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Your registration will be reviewed by our admin team. '
                    'You\'ll be able to log in once your account is approved.',
                    style: TextStyle(fontSize: 13, color: Color(0xFF1565C0)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),

          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _prevPage,
                  child: const Text('Back'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: LoadingButton(
                  onPressed: _register,
                  isLoading: _isLoading,
                  label: 'Submit Registration',
                  icon: Icons.check_circle_outline_rounded,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
