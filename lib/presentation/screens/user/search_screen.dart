// ignore_for_file: unused_field
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/notification_bell.dart';
import '../../../core/constants/app_constants.dart';
import 'medicine_detail_screen.dart';
// lib/presentation/screens/user/search_screen.dart


class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchCtrl = TextEditingController();
  String? _selectedCategory;
  Position? _userPosition;
  bool _locationFetched = false;

  @override
  void initState() {
    super.initState();
    _fetchLocation();
    // Load all medicines on init
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MedicineProvider>().searchMedicines(query: '');
    });
  }

  Future<void> _fetchLocation() async {
    try {
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) return;

      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
      );
      setState(() {
        _userPosition = pos;
        _locationFetched = true;
      });

      // Re-search with location
      if (_searchCtrl.text.isNotEmpty || _selectedCategory != null) {
        _doSearch();
      }
    } catch (_) {
      setState(() => _locationFetched = true);
    }
  }

  void _doSearch() {
    context.read<MedicineProvider>().searchMedicines(
          query: _searchCtrl.text,
          category: _selectedCategory,
          userLat: _userPosition?.latitude,
          userLng: _userPosition?.longitude,
        );
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(AppColors.bgLight),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              color: const Color(AppColors.bgLight),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Greeting row with notification bell
                  Consumer<AuthProvider>(
                    builder: (_, auth, __) => Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Hello, ${auth.currentUser?.name.split(' ').first ?? 'User'} 👋',
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                  color: Color(AppColors.textPrimary),
                                ),
                              ),
                              const Text(
                                'Find medicines near you in Wah Cantt',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Color(AppColors.textSecondary),
                                ),
                              ),
                            ],
                          ),
                        ),
                        NotificationBell(
                          recipientId: auth.currentUser?.uid ?? '',
                          iconColor: Color(AppColors.primaryBlue),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Search bar
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.06),
                          blurRadius: 15,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: _searchCtrl,
                      onChanged: (_) => _doSearch(),
                      decoration: InputDecoration(
                        hintText: 'Search medicine name...',
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          color: Color(AppColors.primaryBlue),
                        ),
                        suffixIcon: _searchCtrl.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, size: 20),
                                onPressed: () {
                                  _searchCtrl.clear();
                                  _doSearch();
                                },
                              )
                            : null,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Category filter chips
                  SizedBox(
                    height: 36,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        _buildCategoryChip(null, 'All'),
                        ...AppConstants.medicineCategories
                            .map((c) => _buildCategoryChip(c, c)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),

            // Results
            Expanded(
              child: Consumer<MedicineProvider>(
                builder: (context, provider, _) {
                  if (provider.isSearching) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (provider.searchResults.isEmpty) {
                    return _buildEmptyState();
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    itemCount: provider.searchResults.length + 1,
                    itemBuilder: (ctx, i) {
                      if (i == 0) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(
                            '${provider.searchResults.length} medicine${provider.searchResults.length != 1 ? 's' : ''} found',
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(AppColors.textSecondary),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        );
                      }

                      final med = provider.searchResults[i - 1];
                      double? dist;
                      if (_userPosition != null) {
                        dist = context.read<MedicineProvider>().service.getDistanceKm(
                              _userPosition!.latitude,
                              _userPosition!.longitude,
                              med.pharmacyLat,
                              med.pharmacyLng,
                            );
                      }

                      return MedicineCard(
                        medicine: med,
                        distanceKm: dist,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => MedicineDetailScreen(
                              medicine: med,
                              distanceKm: dist,
                            ),
                          ),
                        ),
                        onReserve: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ReserveScreen(medicine: med),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryChip(String? value, String label) {
    final isSelected = _selectedCategory == value;
    return GestureDetector(
      onTap: () {
        setState(() => _selectedCategory = value);
        _doSearch();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(AppColors.primaryBlue) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? const Color(AppColors.primaryBlue)
                : const Color(0xFFDDE3ED),
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(AppColors.primaryBlue).withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [],
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: isSelected ? Colors.white : const Color(AppColors.textSecondary),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFFE3F2FD),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.search_off_rounded,
              size: 48,
              color: Color(AppColors.primaryBlue),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'No medicines found',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(AppColors.textPrimary),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _searchCtrl.text.isEmpty
                ? 'No medicines are currently listed'
                : 'Try searching with a different name',
            style: const TextStyle(
              fontSize: 14,
              color: Color(AppColors.textSecondary),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
