import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:admin_app/core/theme/admin_theme.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();
  
  static const LatLng _initialPosition = LatLng(48.8566, 2.3522); // Paris

  final List<Marker> _markers = [
    const Marker(
      point: LatLng(48.8584, 2.2945),
      width: 80,
      height: 80,
      child: Icon(Icons.location_on, color: Colors.red, size: 40),
    ),
    const Marker(
      point: LatLng(48.8606, 2.3376),
      width: 80,
      height: 80,
      child: Icon(Icons.location_on, color: Colors.blue, size: 40),
    ),
    const Marker(
      point: LatLng(48.8529, 2.3501),
      width: 80,
      height: 80,
      child: Icon(Icons.location_on, color: Colors.green, size: 40),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Live Map Overview (OpenStreetMap)', style: Theme.of(context).textTheme.headlineSmall),
              ElevatedButton.icon(
                onPressed: () {
                  _mapController.move(_initialPosition, 12);
                },
                icon: const Icon(Icons.center_focus_strong),
                label: const Text('Reset View'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AdminTheme.primaryBlue,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: Card(
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  FlutterMap(
                    mapController: _mapController,
                    options: const MapOptions(
                      initialCenter: _initialPosition,
                      initialZoom: 12,
                    ),
                    children: [
                      TileLayer(
                        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.lushysweet.admin',
                      ),
                      MarkerLayer(
                        markers: _markers,
                      ),
                    ],
                  ),
                  Positioned(
                    top: 16,
                    left: 16,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('Legend', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
                          const SizedBox(height: 8),
                          _buildLegendItem(Colors.red, 'High Activity'),
                          _buildLegendItem(Colors.blue, 'Normal Activity'),
                          _buildLegendItem(Colors.green, 'New Ads'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Container(width: 12, height: 12, color: color),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.black87)),
        ],
      ),
    );
  }
}
