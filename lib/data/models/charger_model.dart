import 'package:google_maps_flutter/google_maps_flutter.dart';

enum ChargerType { ac, dc }

class Charger {
  final String id;
  final String brand; // e.g., GLIDA, EESL
  final String name;
  final String address;
  final double distanceMeters;
  final double rating;
  final bool available;
  final ChargerType type;
  final LatLng position;
  
  const Charger({
    required this.id,
    required this.brand,
    required this.name,
    required this.address,
    required this.distanceMeters,
    required this.rating,
    required this.available,
    required this.type,
    required this.position,
  });
}
