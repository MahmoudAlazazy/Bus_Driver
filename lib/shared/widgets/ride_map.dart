import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../core/constants/app_colors.dart';

/// The map the driver sees: where the bus actually is, the route it runs and
/// the stations on it. Nothing is drawn when the server has no position yet.
class RideMap extends StatelessWidget {
  const RideMap({
    super.key,
    required this.isActive,
    this.driver,
    this.route = const [],
    this.stations = const [],
  });

  final bool isActive;

  /// Widget tests turn the tiles off: a test has no network, and the markers
  /// and the route line are what the layout check needs to see.
  static bool loadTiles = true;
  final LatLng? driver;
  final List<LatLng> route;
  final List<LatLng> stations;

  @override
  Widget build(BuildContext context) {
    final here = driver;
    if (here == null) {
      return Container(
        color: AppColors.background,
        alignment: Alignment.center,
        child: const Text(
          'بنحدد موقع الأتوبيس',
          style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.mutedText),
        ),
      );
    }
    return FlutterMap(
      options: MapOptions(initialCenter: here, initialZoom: 14),
      children: [
        if (loadTiles)
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'busdriver',
          ),
        if (route.length > 1)
          PolylineLayer(
            polylines: [
              Polyline(points: route, strokeWidth: 4, color: AppColors.primary),
            ],
          ),
        MarkerLayer(
          markers: [
            for (final station in stations)
              Marker(
                point: station,
                width: 16,
                height: 16,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.primary, width: 3),
                  ),
                ),
              ),
            Marker(
              point: here,
              width: 44,
              height: 44,
              child: const Icon(
                Icons.directions_bus_rounded,
                color: AppColors.primary,
                size: 36,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
