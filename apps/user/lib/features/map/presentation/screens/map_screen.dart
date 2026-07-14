import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared/shared.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/models/escort_model.dart';
import '../../../../logic/providers/user_provider.dart';
import '../widgets/map_profile_preview.dart';
import '../widgets/map_controls.dart';
import '../../../escort/presentation/screens/escort_profile_screen.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  Escort? _selectedEscort;
  final SharedAdService _adService = SharedAdService();
  final MapController _mapController = MapController();

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final userModel = userProvider.userModel;
    final userLat = userModel?.latitude ?? 51.5074;
    final userLng = userModel?.longitude ?? -0.1278;
    final center = LatLng(userLat, userLng);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'EXPLORE MAP',
          style: GoogleFonts.cinzel(
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
            color: AppTheme.primaryGold,
          ),
        ),
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _adService.getEscorts(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final List<Escort> escorts = (snapshot.data ?? [])
              .map((data) => Escort.fromFirestore(data['id'], data))
              .where((p) => p.professionalProfile != null && p.professionalProfile!.isNotEmpty)
              .toList();

          return Stack(
            children: [
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: center,
                  initialZoom: 13,
                  onTap: (_, __) => setState(() => _selectedEscort = null),
                ),
                children: [
                  TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.lushysweet.user',
                    tileBuilder: (context, tileWidget, tile) {
                      return ColorFiltered(
                        colorFilter: const ColorFilter.matrix([
                          -0.9, 0, 0, 0, 255,
                          0, -0.9, 0, 0, 255,
                          0, 0, -0.9, 0, 255,
                          0, 0, 0, 1, 0,
                        ]),
                        child: tileWidget,
                      );
                    },
                  ),
                  MarkerLayer(
                    markers: [
                      // User location marker
                      Marker(
                        point: center,
                        width: 40,
                        height: 40,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.2),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.blue, width: 2),
                          ),
                          child: const Center(
                            child: Icon(Icons.my_location, color: Colors.blue, size: 18),
                          ),
                        ),
                      ),
                      // Escort markers
                      ...escorts.where((e) => e.latitude != null && e.longitude != null).map((escort) {
                        final isSelected = _selectedEscort?.id == escort.id;
                        return Marker(
                          point: LatLng(escort.latitude!, escort.longitude!),
                          width: 80,
                          height: 80,
                          alignment: Alignment.topCenter,
                          child: GestureDetector(
                            onTap: () {
                              setState(() => _selectedEscort = escort);
                              _mapController.move(LatLng(escort.latitude!, escort.longitude!), 14);
                            },
                            child: _buildMarkerWidget(escort, isSelected),
                          ),
                        );
                      }),
                    ],
                  ),
                ],
              ),

              // Floating UI Overlay
              Positioned(
                bottom: 30,
                left: 20,
                right: 20,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    MapControls(
                      onGpsPressed: () {
                        _mapController.move(center, 13);
                      },
                    ),
                    const SizedBox(height: 16),
                    if (_selectedEscort != null)
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => EscortProfileScreen(escort: _selectedEscort!),
                            ),
                          );
                        },
                        child: MapProfilePreview(escort: _selectedEscort!),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMarkerWidget(Escort escort, bool isSelected) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Rate bubble
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.primaryGold : Colors.black.withOpacity(0.8),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.primaryGold, width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Text(
            escort.rate,
            style: TextStyle(
              color: isSelected ? Colors.black : AppTheme.primaryGold,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 4),
        // Profile Image
        Container(
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.primaryGold : Colors.white.withOpacity(0.8),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: (isSelected ? AppTheme.primaryGold : Colors.black).withOpacity(0.4),
                blurRadius: 8,
                spreadRadius: 1,
              ),
            ],
          ),
          child: CircleAvatar(
            radius: isSelected ? 22 : 18,
            backgroundColor: Colors.grey[900],
            child: ClipOval(
              child: Image.network(
                escort.imageUrl,
                fit: BoxFit.cover,
                width: (isSelected ? 22 : 18) * 2,
                height: (isSelected ? 22 : 18) * 2,
                errorBuilder: (context, error, stackTrace) => 
                  const Icon(Icons.person, color: Colors.white24, size: 16),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
