import 'package:flutter/material.dart';
import '../../data/models/charger_model.dart';

class BottomInfoCard extends StatelessWidget {
  final Charger charger;
  const BottomInfoCard({super.key, required this.charger});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(charger.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                Text("${charger.address} - ${charger.distanceMeters}m away"),
                Text(charger.available ? "Available ✅" : "Busy ❌", style: TextStyle(color: charger.available ? Colors.green : Colors.red)),
              ],
            ),
          ),
          Column(
            children: [
              Text("⭐ ${charger.rating}"),
              const SizedBox(height: 4),
              const Icon(Icons.bolt, color: Colors.blue), // DC charger icon
            ],
          )
        ],
      ),
    );
  }
}
