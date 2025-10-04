import 'package:flutter/material.dart';
import '../../data/models/charger_model.dart';
import '../../data/repositories/charger_repository.dart';

class ChargerProvider extends ChangeNotifier {
  final _repo = ChargerRepository();
  List<Charger> _chargers = [];
  List<Charger> get chargers => _chargers;

  Charger? _selected;
  Charger? get selected => _selected;

  bool _loading = false;
  bool get loading => _loading;

  String selectedCar = 'Tata Nexon EV';
  String selectedFilter = 'All Chargers';
  bool onlyAvailable = true;

  Future<void> loadChargers() async {
    _loading = true;
    notifyListeners();
    _chargers = await _repo.fetchNearbyChargers();
    _loading = false;
    notifyListeners();
  }

  void selectCharger(Charger c) {
    _selected = c;
    notifyListeners();
  }

  void toggleAvailability() {
    onlyAvailable = !onlyAvailable;
    notifyListeners();
  }

  List<Charger> get filtered {
    final base = _chargers;
    if (!onlyAvailable) return base;
    return base.where((e) => e.available).toList();
  }
}
