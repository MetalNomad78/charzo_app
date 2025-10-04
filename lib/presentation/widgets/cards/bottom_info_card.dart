import 'package:flutter/material.dart';
import '../../../data/models/charger_model.dart';

class BottomInfoCard extends StatelessWidget {
  final Charger charger;
  const BottomInfoCard({super.key, required this.charger});

  @override
  Widget build(BuildContext context) {
    return Container(
      key: ValueKey(charger.id),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(blurRadius: 12, color: Colors.black12)],
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 22,
            child: Icon(Icons.ev_station),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  charger.name,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  charger.address,
                  style: TextStyle(color: Colors.grey.shade700),
                ),
                const SizedBox(height: 4),
                Text(
                  '${charger.distanceMeters.toStringAsFixed(0)} m away',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
              ],
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _Rating(rating: charger.rating),
              const SizedBox(height: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    charger.available ? 'Available' : 'Busy',
                    style: TextStyle(
                      color: charger.available ? Colors.green : Colors.red,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(Icons.verified, size: 18, color: Colors.green),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    charger.type == ChargerType.dc ? Icons.bolt : Icons.power,
                    size: 18,
                  ),
                  const SizedBox(width: 4),
                  Text(charger.type == ChargerType.dc ? 'DC' : 'AC'),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Rating extends StatelessWidget {
  final double rating;
  const _Rating({required this.rating});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F7FF),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star, size: 16, color: Color(0xFFFFB300)),
          const SizedBox(width: 4),
          Text(rating.toStringAsFixed(1), style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
