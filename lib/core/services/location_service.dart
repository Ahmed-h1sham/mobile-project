import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

class LocationSnapshot {
  const LocationSnapshot({
    required this.coordinates,
    required this.accuracyMeters,
    required this.isFallback,
  });

  final Offset coordinates;
  final double accuracyMeters;
  final bool isFallback;
}

class LocationService {
  static const demoCoordinates = Offset(41.3851, 2.1734);

  Future<LocationPermission> ensurePermission() async {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return permission;
  }

  Future<LocationSnapshot> getCurrentLocation() async {
    try {
      final permission = await ensurePermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return const LocationSnapshot(
          coordinates: demoCoordinates,
          accuracyMeters: 0,
          isFallback: true,
        );
      }

      final position = await Geolocator.getCurrentPosition();
      return LocationSnapshot(
        coordinates: Offset(position.latitude, position.longitude),
        accuracyMeters: position.accuracy,
        isFallback: false,
      );
    } catch (_) {
      assert(() {
        debugPrint('[LocationService] using fallback coordinates');
        return true;
      }());
      return const LocationSnapshot(
        coordinates: demoCoordinates,
        accuracyMeters: 0,
        isFallback: true,
      );
    }
  }

  double distanceKm({
    required Offset from,
    required Offset to,
  }) {
    final meters = Geolocator.distanceBetween(
      from.dx,
      from.dy,
      to.dx,
      to.dy,
    );
    return meters / 1000;
  }
}
