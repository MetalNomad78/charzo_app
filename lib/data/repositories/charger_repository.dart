import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../models/charger_model.dart';

class ChargerRepository {
  // Mock data near South Delhi (you can swap with API later)
  Future<List<Charger>> fetchNearbyChargers() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return const [
      Charger(
        id: '1',
        brand: 'GLIDA',
        name: 'GLIDA HPCL Batra Bros',
        address: 'Ring Rd',
        distanceMeters: 192,
        rating: 4.6,
        available: true,
        type: ChargerType.dc,
        position: LatLng(28.5416, 77.2109),
      ),
      Charger(
        id: '2',
        brand: 'EESL',
        name: 'EESL Sarojini Nagar',
        address: 'Sarojini Nagar Market',
        distanceMeters: 850,
        rating: 4.2,
        available: true,
        type: ChargerType.ac,
        position: LatLng(28.5751, 77.2001),
      ),
      Charger(
        id: '3',
        brand: 'Static',
        name: 'Static Saket',
        address: 'Select Citywalk',
        distanceMeters: 2100,
        rating: 4.4,
        available: false,
        type: ChargerType.dc,
        position: LatLng(28.5286, 77.2193),
      ),
      Charger(
        id: '4',
        brand: 'Tata Power',
        name: 'Tata Power GK-II',
        address: 'Greater Kailash II',
        distanceMeters: 2700,
        rating: 4.1,
        available: true,
        type: ChargerType.ac,
        position: LatLng(28.5343, 77.2400),
      ),
    ];
  }
}
