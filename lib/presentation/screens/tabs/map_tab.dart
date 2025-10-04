import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:charzo_map/presentation/screens/plugin_charge_page.dart';
import 'package:charzo_map/presentation/screens/add_vehicle_sheet.dart';

class MapTab extends StatefulWidget {
  const MapTab({super.key});

  @override
  State<MapTab> createState() => _MapTabState();
}

class _MapTabState extends State<MapTab> with TickerProviderStateMixin {
  // Mock cars; you can load these from storage/API.
  List<CarItem> cars = [
    CarItem(name: 'Tata Nexon EV', brandEmoji: '🚗'),
    CarItem(name: 'MG ZS EV', brandEmoji: '⚡'),
    CarItem(name: 'Tiago.ev', brandEmoji: '🟦'),
  ];
  CarItem? selectedCar;

  // ---- Mock data for the two tabs ----
  // Stations (public chargers)
  final List<Marker> _stationMarkers = const [
    Marker(
      point: LatLng(28.6139, 77.2090), // Delhi center
      width: 80,
      height: 80,
      child: Icon(Icons.ev_station, color: Colors.green, size: 40),
    ),
    Marker(
      point: LatLng(28.6270, 77.2167),
      width: 80,
      height: 80,
      child: Icon(Icons.ev_station, color: Colors.green, size: 40),
    ),
  ];

  // Home charging vans (mobile service)
  final List<Marker> _vanMarkers = const [
    Marker(
      point: LatLng(28.6100, 77.2000),
      width: 80,
      height: 80,
      child: Icon(Icons.local_shipping, color: Colors.blue, size: 40),
    ),
    Marker(
      point: LatLng(28.6250, 77.2300),
      width: 80,
      height: 80,
      child: Icon(Icons.local_shipping, color: Colors.blue, size: 40),
    ),
  ];

  @override
  void initState() {
    super.initState();
    selectedCar = cars.first;
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          title: SizedBox(
            height: 30,
            child: Image.asset("assets/images/charzo_logo2.jpeg"),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.notifications_outlined, color: Colors.black),
              onPressed: () {},
            )
          ],
          foregroundColor: Colors.black,
          bottom: const TabBar(
            labelColor: Colors.black,
            indicatorColor: Colors.black,
            tabs: [
              Tab(text: 'Nearby Stations'),
              Tab(text: 'Home Charging'),
            ],
          ),
        ),

        body: TabBarView(
          children: [
            // -------- TAB 1: Nearby Stations (public chargers) --------
            _MapPane(
              markers: _stationMarkers,
              selectedCar: selectedCar,
              onSelectCar: _handleSelectCar,
              bottomCards: [
                InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => _openPluginCharge(context,
                      title: 'GLIDA HPCL Batra Bros', chargerType: 'DC'),
                  child: const _ChargerInfoCard(
                    title: 'GLIDA HPCL Batra Bros',
                    subTitle: 'Ring Rd • 192 m away',
                    available: true,
                    rating: 4.6,
                    typeLabel: 'DC',
                  ),
                ),
                InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => _openPluginCharge(context,
                      title: 'EESL Sarojini Nagar', chargerType: 'AC'),
                  child: const _ChargerInfoCard(
                    title: 'EESL Sarojini Nagar',
                    subTitle: 'Market • 850 m away',
                    available: true,
                    rating: 4.2,
                    typeLabel: 'AC',
                  ),
                ),
                InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => _openPluginCharge(context,
                      title: 'Static Saket', chargerType: 'DC'),
                  child: const _ChargerInfoCard(
                    title: 'Static Saket',
                    subTitle: 'Select Citywalk • 2.1 km',
                    available: false,
                    rating: 4.4,
                    typeLabel: 'DC',
                  ),
                ),
              ],
            ),

            // -------- TAB 2: Home Charging (mobile vans) --------
            _MapPane(
              markers: _vanMarkers,
              selectedCar: selectedCar,
              onSelectCar: _handleSelectCar,
              bottomCards: const [
                _VanInfoCard(
                  title: 'Charzo Mobile Van #DL07',
                  subTitle: 'Green Park • 10 mins away',
                  slots: '2 slots today',
                  eta: 'ETA 20-30 min',
                ),
                _VanInfoCard(
                  title: 'Charzo Mobile Van #DL23',
                  subTitle: 'Hauz Khas • 15 mins away',
                  slots: '1 slot today',
                  eta: 'ETA 35-45 min',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleSelectCar() async {
    final saved = cars
        .map((c) => CarResult(name: c.name, plate: c.plate ?? 'MH12C1234'))
        .toList();

    final result = await showModalBottomSheet<CarResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddVehicleSheet(savedCars: saved),
    );

    if (result != null) {
      final newCar = CarItem(name: result.name, brandEmoji: '⚡', plate: result.plate);
      setState(() {
        cars.add(newCar);
        selectedCar = newCar;
      });
    }
  }
}

/* ---------------- Shared map pane for both tabs ---------------- */

class _MapPane extends StatelessWidget {
  final List<Marker> markers;
  final List<Widget> bottomCards;
  final CarItem? selectedCar;
  final VoidCallback onSelectCar;

  const _MapPane({
    required this.markers,
    required this.bottomCards,
    required this.selectedCar,
    required this.onSelectCar,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // MAP
        Positioned.fill(
          child: FlutterMap(
            options: const MapOptions(
              center: LatLng(28.6139, 77.2090),
              zoom: 12,
            ),
            children: [
               TileLayer(
                urlTemplate: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                subdomains: ['a', 'b', 'c'],
              ),
              MarkerLayer(markers: markers),
            ],
          ),
        ),

        // TOP controls (search + car pill)
        Positioned(
          left: 16,
          right: 16,
          top: 8,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SearchField(),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  CarPillSelector(selected: selectedCar, onTap: onSelectCar),
                  // Add more chips if needed (filters)
                  // const _ChipPill(label: 'All Chargers', icon: Icons.ev_station),
                  // const _ChipPill(label: 'Offers', icon: Icons.local_offer_outlined),
                ],
              ),
            ],
          ),
        ),

        // BOTTOM cards
        Positioned(
          bottom: 24,
          left: 0,
          right: 0,
          child: SizedBox(
            height: 170,
            child: PageView(
              controller: PageController(viewportFraction: 0.86),
              children: bottomCards,
            ),
          ),
        ),
      ],
    );
  }
}

/* ---------------- Extra card for Vans ---------------- */

class _VanInfoCard extends StatelessWidget {
  final String title;
  final String subTitle;
  final String slots;
  final String eta;

  const _VanInfoCard({
    required this.title,
    required this.subTitle,
    required this.slots,
    required this.eta,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 14,horizontal: 14),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10)],
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 24,
            child: Icon(Icons.local_shipping),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,   // 👈 prevents extra vertical space
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(subTitle,
                    style: TextStyle(color: Colors.grey.shade700, fontSize: 13)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.event_available, size: 18, color: Colors.green),
                    const SizedBox(width: 6),
                    Text(slots,
                        style: const TextStyle(
                            color: Colors.green, fontWeight: FontWeight.w700)),
                    const SizedBox(width: 12),
                    const Icon(Icons.timer_outlined, size: 18, color: Colors.indigo),
                    const SizedBox(width: 6),
                    Text(eta,
                        style: const TextStyle(
                            color: Colors.indigo, fontWeight: FontWeight.w700)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/* ======================= Existing helpers/models below ======================= */
// (Keep your existing CarPillSelector, _ChipPill, _ChargerInfoCard, CarItem, _SearchField, _openPluginCharge)


/* =======================  UI Pieces  ======================= */

class CarPillSelector extends StatelessWidget {
  final CarItem? selected;
  final VoidCallback onTap;

  const CarPillSelector({
    super.key,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // pill like the screenshot: white, rounded, subtle shadow, logo + name + chevron
    return Material(
      color: Colors.white,
      elevation: 2,
      shadowColor: Colors.black12,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: const Color(0xFFEFF3FF),
                child: Text(
                  selected == null ? '🚘' : selected!.brandEmoji,
                  style: const TextStyle(fontSize: 14),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                selected?.name ?? 'Select car',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.keyboard_arrow_down, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChipPill extends StatelessWidget {
  final String label;
  final IconData icon;
  const _ChipPill({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 2,
      shadowColor: Colors.black12,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: () {},
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 16),
            const SizedBox(width: 6),
            Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
          ]),
        ),
      ),
    );
  }
}

class _ChargerInfoCard extends StatelessWidget {
  final String title;
  final String subTitle;
  final bool available;
  final double rating;
  final String typeLabel;

  const _ChargerInfoCard({
    required this.title,
    required this.subTitle,
    required this.available,
    required this.rating,
    required this.typeLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 14,horizontal: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10)],
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 24,
            child: Icon(Icons.ev_station),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,   // 👈 prevents extra vertical space
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(subTitle,
                    style:
                    TextStyle(color: Colors.grey.shade700, fontSize: 13)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      available ? Icons.verified : Icons.cancel,
                      color: available ? Colors.green : Colors.red,
                      size: 18,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      available ? 'Available' : 'Not available',
                      style: TextStyle(
                          color: available ? Colors.green : Colors.red,
                          fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF4F7FF),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star, size: 16, color: Color(0xFFFFB300)),
                    const SizedBox(width: 4),
                    Text(rating.toStringAsFixed(1),
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(typeLabel,
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, letterSpacing: 0.4)),
            ],
          ),
        ],
      ),
    );
  }
}

/* =======================  Models  ======================= */

class CarItem {
  final String name;
  final String brandEmoji;
  String? plate;                     // 👈 add this if you want to store registration
  CarItem({required this.name, required this.brandEmoji, this.plate});
}

class _PickerResult {
  final CarItem? item;
  final bool isAddNew;
  const _PickerResult({this.item, this.isAddNew = false});
  const _PickerResult.addNew() : item = null, isAddNew = true;
}

class _SearchField extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 2,
      borderRadius: BorderRadius.circular(12),
      child: TextField(
        decoration: InputDecoration(
          hintText: "Search Location...",
          prefixIcon: const Icon(Icons.search),
          border: InputBorder.none,
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }
}

void _openPluginCharge(BuildContext context,
    {required String title, required String chargerType}) {
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => PluginChargePage(
        stationName: title,
        chargerType: chargerType, // 'AC' or 'DC'
      ),
    ),
  );
}