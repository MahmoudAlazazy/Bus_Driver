import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../core/constants/app_colors.dart';

class RideMap extends StatelessWidget {
  const RideMap({super.key, required this.isActive});
  final bool isActive;

  static const _driver = LatLng(30.0444, 31.2357);
  static const _route = [
    _driver,
    LatLng(30.0462, 31.2350),
    LatLng(30.0484, 31.2340),
    LatLng(30.0504, 31.2329),
    LatLng(30.0522, 31.2318),
  ];

  static const _passengers = [
    LatLng(30.0462, 31.2350),
    LatLng(30.0484, 31.2340),
    LatLng(30.0504, 31.2329),
    LatLng(30.0522, 31.2318),
  ];

  @override
  Widget build(BuildContext context) => FlutterMap(
    options: const MapOptions(initialCenter: _driver, initialZoom: 13.5),
    children: [
      TileLayer(
        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
        userAgentPackageName: 'com.waselny.busdriver',
      ),
      PolylineLayer(
        polylines: [
          Polyline(points: _route, color: AppColors.primary, strokeWidth: 5),
        ],
      ),
      MarkerLayer(
        markers: [
          Marker(
            point: _driver,
            width: 52,
            height: 52,
            child: _Marker(
              icon: isActive
                  ? Icons.directions_bus_filled_rounded
                  : Icons.person_rounded,
            ),
          ),
          ..._passengers.map(
            (passenger) => Marker(
              point: passenger,
              width: 42,
              height: 42,
              child: const _Marker(icon: Icons.person_rounded),
            ),
          ),
        ],
      ),
      const RichAttributionWidget(
        attributions: [TextSourceAttribution('OpenStreetMap contributors')],
      ),
    ],
  );
}

class _Marker extends StatelessWidget {
  const _Marker({required this.icon});
  final IconData icon;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: AppColors.primary,
      shape: BoxShape.circle,
    ),
    child: Icon(icon, color: Colors.white, size: 28),
  );
}
