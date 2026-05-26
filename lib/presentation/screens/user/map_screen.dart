import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import '../../../data/models/pharmacy_model.dart';
import '../../../data/services/pharmacy_service.dart';
import '../../../core/constants/app_constants.dart';
// lib/presentation/screens/user/map_screen.dart


class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  GoogleMapController? _mapController;
  Set<Marker> _markers = {};
  PharmacyModel? _selectedPharmacy;

  static const _wahCanttCenter = LatLng(
    AppConstants.wahCentreLat,
    AppConstants.wahCentreLng,
  );

  static const _initialCamera = CameraPosition(
    target: _wahCanttCenter,
    zoom: AppConstants.mapZoomDefault,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pharmacies in Wah Cantt'),
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location_rounded),
            tooltip: 'Centre map',
            onPressed: () => _mapController?.animateCamera(
              CameraUpdate.newCameraPosition(_initialCamera),
            ),
          ),
        ],
      ),
      body: StreamBuilder<List<PharmacyModel>>(
        stream: context.read<PharmacyService>().streamApprovedPharmacies(),
        builder: (context, snap) {
          // Build markers directly — never call setState() inside a builder
          final markers = snap.hasData
              ? _markersFromPharmacies(snap.data!)
              : _markers;

          return Stack(
            children: [
              GoogleMap(
                initialCameraPosition: _initialCamera,
                markers: markers,
                onMapCreated: (ctrl) => _mapController = ctrl,
                myLocationButtonEnabled: false,
                zoomControlsEnabled: true,
                mapToolbarEnabled: false,
                minMaxZoomPreference: MinMaxZoomPreference(
                  AppConstants.mapZoomMin,
                  AppConstants.mapZoomMax,
                ),
                cameraTargetBounds: CameraTargetBounds(
                  LatLngBounds(
                    southwest: const LatLng(
                      AppConstants.wahSouthLat,
                      AppConstants.wahWestLng,
                    ),
                    northeast: const LatLng(
                      AppConstants.wahNorthLat,
                      AppConstants.wahEastLng,
                    ),
                  ),
                ),
                onTap: (_) => setState(() => _selectedPharmacy = null),
              ),

              // Loading indicator
              if (snap.connectionState == ConnectionState.waiting)
                const Positioned(
                  top: 16,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Card(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                            SizedBox(width: 10),
                            Text('Loading pharmacies...'),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

              // Pharmacy info panel
              if (_selectedPharmacy != null)
                Positioned(
                  bottom: 16,
                  left: 16,
                  right: 16,
                  child: _PharmacyInfoCard(
                    pharmacy: _selectedPharmacy!,
                    onClose: () => setState(() => _selectedPharmacy = null),
                  ),
                ),

              // Wah Cantt region label
              Positioned(
                top: 16,
                left: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.location_city_rounded,
                        size: 14,
                        color: Color(AppColors.primaryBlue),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Wah Cantt Region',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(AppColors.textPrimary),
                        ),
                      ),
                      if (snap.hasData) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(AppColors.primaryBlue),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${snap.data!.length}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Set<Marker> _markersFromPharmacies(List<PharmacyModel> pharmacies) {
    return pharmacies.map((pharmacy) => Marker(
      markerId: MarkerId(pharmacy.id),
      position: LatLng(pharmacy.latitude, pharmacy.longitude),
      infoWindow: InfoWindow(
        title: pharmacy.name,
        snippet: pharmacy.address,
      ),
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
      onTap: () => setState(() => _selectedPharmacy = pharmacy),
    )).toSet();
  }
}

class _PharmacyInfoCard extends StatelessWidget {
  final PharmacyModel pharmacy;
  final VoidCallback onClose;

  const _PharmacyInfoCard({required this.pharmacy, required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFE3F2FD),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.local_pharmacy_rounded,
                  color: Color(AppColors.primaryBlue),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pharmacy.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(AppColors.textPrimary),
                      ),
                    ),
                    Text(
                      '${pharmacy.totalMedicines} medicines listed',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(AppColors.textSecondary),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onClose,
                icon: const Icon(Icons.close, size: 20),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _infoRow(Icons.location_on_outlined, pharmacy.address),
          const SizedBox(height: 6),
          _infoRow(Icons.phone_outlined, pharmacy.phone),
          const SizedBox(height: 6),
          _infoRow(Icons.person_outline_rounded, pharmacy.ownerName),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 15, color: const Color(AppColors.textHint)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 13,
              color: Color(AppColors.textSecondary),
            ),
          ),
        ),
      ],
    );
  }
}
