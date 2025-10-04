import 'package:flutter/material.dart';

/// Returns a CarResult (name + plate) when the flow completes successfully.
/// Otherwise returns null.
class AddVehicleSheet extends StatefulWidget {
  const AddVehicleSheet({super.key, this.savedCars = const []});

  final List<CarResult> savedCars; // your existing saved vehicles

  @override
  State<AddVehicleSheet> createState() => _AddVehicleSheetState();
}

class _AddVehicleSheetState extends State<AddVehicleSheet> {
  // Mock catalog (replace with your real list + brand filter)
  final List<CarCatalogItem> _catalog = const [
    CarCatalogItem(brand: 'Tata', name: 'Tata Nexon EV', imageUrl: null),
    CarCatalogItem(brand: 'Tata', name: 'Tata Xpres-T EV', imageUrl: null),
    CarCatalogItem(brand: 'MG',   name: 'MG ZS EV', imageUrl: null),
    CarCatalogItem(brand: 'Hyundai', name: 'Hyundai Kona Electric', imageUrl: null),
    CarCatalogItem(brand: 'Mahindra', name: 'Mahindra e2oPlus', imageUrl: null),
    CarCatalogItem(brand: 'Mahindra', name: 'Mahindra e-Verito', imageUrl: null),
  ];

  String _brandTab = 'All';
  String _query = '';
  CarCatalogItem? _selected;

  List<String> get _brands =>
      ['All', ..._catalog.map((c) => c.brand).toSet().toList()];

  List<CarCatalogItem> get _filtered {
    final src = _brandTab == 'All'
        ? _catalog
        : _catalog.where((c) => c.brand == _brandTab);
    if (_query.trim().isEmpty) return src.toList();
    return src
        .where((c) => c.name.toLowerCase().contains(_query.toLowerCase()))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;

    return AnimatedPadding(
      duration: const Duration(milliseconds: 150),
      padding: EdgeInsets.only(bottom: bottom),
      child: SafeArea(
        top: false,
        child: FractionallySizedBox(
          heightFactor: 0.95, // near full screen like your screenshot
          child: Scaffold(
            backgroundColor: Colors.white,
            appBar: AppBar(
              elevation: 0,
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
              title: const Text('Add Vehicle',
                  style: TextStyle(fontWeight: FontWeight.w800)),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            body: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    children: [
                      // My Vehicles (saved)
                      Row(
                        children: const [
                          Text('My Vehicles',
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.w800)),
                          Spacer(),
                          Icon(Icons.expand_more, size: 20, color: Colors.black54),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 110,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: widget.savedCars.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 12),
                          itemBuilder: (_, i) {
                            final car = widget.savedCars[i];
                            return _SavedCard(car: car);
                          },
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Tabs: All / brand letters (keep simple)
                      SizedBox(
                        height: 36,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _brands.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 18),
                          itemBuilder: (_, i) {
                            final b = _brands[i];
                            final selected = b == _brandTab;
                            return GestureDetector(
                              onTap: () => setState(() => _brandTab = b),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Text(
                                    b,
                                    style: TextStyle(
                                      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                                      color: selected ? const Color(0xFFFF6A2D) : Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Container(
                                    height: 2.5,
                                    width: selected ? 36 : 0,
                                    color: selected ? const Color(0xFFFF6A2D) : Colors.transparent,
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Search
                      _SearchField(
                        hint: 'Search for vehicle',
                        onChanged: (v) => setState(() => _query = v),
                      ),
                      const SizedBox(height: 16),

                      // Grid of models
                      GridView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        itemCount: _filtered.length,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 14,
                          crossAxisSpacing: 14,
                          childAspectRatio: 0.98,
                        ),
                        itemBuilder: (_, i) {
                          final item = _filtered[i];
                          final isSel = _selected == item;
                          return _VehicleCard(
                            item: item,
                            selected: isSel,
                            onTap: () => setState(() => _selected = item),
                          );
                        },
                      ),
                    ],
                  ),
                ),

                // Sticky "Add Vehicle" button
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8)],
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _selected == null ? null : () async {
                        final plate = await _showVehicleNumberSheet(context, _selected!.name);
                        if (plate == null || plate.trim().isEmpty) return;
                        // Return result to caller
                        if (!mounted) return;
                        Navigator.pop(
                          context,
                          CarResult(name: _selected!.name, plate: plate.trim()),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFFA99A),
                        disabledBackgroundColor: Colors.grey.shade300,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text('Add Vehicle',
                          style: TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 16)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<String?> _showVehicleNumberSheet(BuildContext context, String modelName) {
    final c = TextEditingController();
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        final bottom = MediaQuery.of(ctx).viewInsets.bottom;
        return Padding(
          padding: EdgeInsets.only(bottom: bottom),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 46, height: 4,
                    decoration: BoxDecoration(
                      color: Colors.black26,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('Enter your Vehicle Number',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 14),
                  TextField(
                    controller: c,
                    textCapitalization: TextCapitalization.characters,
                    decoration: InputDecoration(
                      hintText: 'Vehicle Number',
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Enter your $modelName registration number.',
                    style: const TextStyle(color: Colors.black54),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(ctx, c.text),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFFA99A),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Submit',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    '"Just once! Register your vehicle now, and we’ll remember it for you."',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black54),
                  ),
                  const SizedBox(height: 6),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/* ---------------- small UI components ---------------- */

class _SearchField extends StatelessWidget {
  final String hint;
  final ValueChanged<String>? onChanged;
  const _SearchField({required this.hint, this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 2,
      borderRadius: BorderRadius.circular(12),
      child: TextField(
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText: hint,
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

class _VehicleCard extends StatelessWidget {
  final CarCatalogItem item;
  final bool selected;
  final VoidCallback onTap;

  const _VehicleCard({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      elevation: selected ? 4 : 1,
      shadowColor: Colors.black12,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Center(
                  child: item.imageUrl == null
                      ? const Icon(Icons.directions_car_filled, size: 64, color: Colors.black26)
                      : Image.network(item.imageUrl!, fit: BoxFit.contain),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                item.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 2),
              if (selected)
                Container(
                  height: 2.5,
                  width: 28,
                  margin: const EdgeInsets.only(top: 4),
                  color: const Color(0xFF2ECC71),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SavedCard extends StatelessWidget {
  final CarResult car;
  const _SavedCard({required this.car});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 180,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFEFFAEF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF91D7A3)),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Expanded(
            child: Center(
              child: Icon(Icons.directions_car_filled, size: 54, color: Colors.black38),
            ),
          ),
          const SizedBox(height: 6),
          Text(car.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(car.plate,
              style: const TextStyle(
                  color: Colors.black87, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

/* ---------------- models ---------------- */

class CarCatalogItem {
  final String brand;
  final String name;
  final String? imageUrl;
  const CarCatalogItem({
    required this.brand,
    required this.name,
    this.imageUrl,
  });
}

class CarResult {
  final String name;
  final String plate;
  const CarResult({required this.name, required this.plate});
}
