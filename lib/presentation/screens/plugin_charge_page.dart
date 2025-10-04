import 'package:flutter/material.dart';

class PluginChargePage extends StatefulWidget {
  final String stationName;
  final String chargerType; // AC / DC

  const PluginChargePage({
    super.key,
    required this.stationName,
    required this.chargerType,
  });

  @override
  State<PluginChargePage> createState() => _PluginChargePageState();
}

class _PluginChargePageState extends State<PluginChargePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // ------- Mock numbers to drive the estimates -------
  // Battery capacity like the screenshots (max 30.2 kWh shown).
  final double _batteryCapacityKwh = 30.2;
  // Power of charger (kW) – used to convert time<->units
  final double _chargerPowerKw = 22.0;
  // Price per kWh (₹)
  final double _pricePerKwh = 12.0;

  // ------- Shared state across tabs (kept in sync) -------
  double _units = 0.0; // kWh
  double _amount = 0.0; // ₹
  double _minutes = 0.0; // mins
  double _percentage = 0.0; // %

  bool _gstInvoice = false;

  // Amount input controller
  final TextEditingController _amountCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this, initialIndex: 1);
    _recalculateFromUnits(0.0); // init all values coherent
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _tabController.dispose();
    super.dispose();
  }

  // ---------- Conversions (simple, consistent) ----------
  // From units (kWh) to others
  void _recalculateFromUnits(double kwh) {
    _units = kwh.clamp(0, _batteryCapacityKwh);
    _amount = _units * _pricePerKwh;
    _minutes = (_units / _chargerPowerKw * 60.0);
    _percentage = (_units / _batteryCapacityKwh) * 100.0;
    _amountCtrl.text = _amount == 0 ? '' : _amount.toStringAsFixed(0);
    setState(() {});
  }

  // From amount (₹)
  void _recalculateFromAmount(double amount) {
    _amount = amount < 0 ? 0 : amount;
    _units = _amount / _pricePerKwh;
    _recalculateFromUnits(_units);
  }

  // From time (mins)
  void _recalculateFromMinutes(double mins) {
    _minutes = mins < 0 ? 0 : mins;
    _units = _chargerPowerKw * (_minutes / 60.0);
    _recalculateFromUnits(_units);
  }

  // From percentage (%)
  void _recalculateFromPercentage(double pct) {
    _percentage = pct.clamp(0, 100);
    _units = _batteryCapacityKwh * (_percentage / 100.0);
    _recalculateFromUnits(_units);
  }

  // -------- Readable helpers --------
  String get _minsPretty {
    final int m = _minutes.round();
    final int h = m ~/ 60;
    final int r = m % 60;
    if (h == 0) return '$m mins';
    if (r == 0) return '${h}hr';
    return '${h}hr ${r}min';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        title: const Text(
          'Plugin and Charge',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              children: [
                _TipBanner(),

                const SizedBox(height: 16),
                const Text('SELECT CHARGING TYPE',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),

                _TypeTabs(controller: _tabController),
                const SizedBox(height: 12),

                // ---- Tab cards ----
                _Card(
                  child: SizedBox(
                    height: 230,
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        // AMOUNT
                        _AmountTab(
                          controller: _amountCtrl,
                          onChanged: (txt) {
                            final v = double.tryParse(txt.trim()) ?? 0.0;
                            _recalculateFromAmount(v);
                          },
                          time: _minsPretty,
                          units: _units,
                          percentage: _percentage,
                        ),

                        // UNITS
                        _SliderTab(
                          title: 'How many units do you need?',
                          minLabel: '0',
                          maxLabel: _batteryCapacityKwh.toStringAsFixed(1),
                          value: _units,
                          max: _batteryCapacityKwh,
                          onChanged: (v) => _recalculateFromUnits(v),
                          estimates: [
                            _Estimate(label: 'Time', value: _minsPretty),
                            _Estimate(
                                label: 'Percentage',
                                value: '${_percentage.toStringAsFixed(0)}%'),
                            _Estimate(
                                label: 'Amount',
                                value: '₹ ${_amount.toStringAsFixed(0)}'),
                          ],
                        ),

                        // TIME
                        _SliderTab(
                          title: 'How much time do you want to charge?',
                          minLabel: '0',
                          maxLabel: '1hr 20min',
                          value: _minutes,
                          max: 80, // 1h20m like screenshot
                          onChanged: (v) => _recalculateFromMinutes(v),
                          estimates: [
                            _Estimate(
                                label: 'Units',
                                value: _units.toStringAsFixed(0)),
                            _Estimate(
                                label: 'Percentage',
                                value: '${_percentage.toStringAsFixed(0)}%'),
                            _Estimate(
                                label: 'Amount',
                                value: '₹ ${_amount.toStringAsFixed(0)}'),
                          ],
                        ),

                        // PERCENTAGE
                        _SliderTab(
                          title:
                          'How much percentage do you want to add?',
                          minLabel: '0',
                          maxLabel: '100%',
                          value: _percentage,
                          max: 100,
                          onChanged: (v) => _recalculateFromPercentage(v),
                          estimates: [
                            _Estimate(label: 'Time', value: _minsPretty),
                            _Estimate(
                                label: 'Units',
                                value: _units.toStringAsFixed(0)),
                            _Estimate(
                                label: 'Amount',
                                value: '₹ ${_amount.toStringAsFixed(0)}'),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                _ActionRow(
                  icon: Icons.local_offer_outlined,
                  title: 'Apply Coupon',
                  trailing: TextButton(
                    onPressed: () {},
                    child: const Text(
                      'View Coupons',
                      style: TextStyle(
                        decoration: TextDecoration.underline,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                _ActionRow(
                  title: 'GST Invoice required',
                  trailing: Switch.adaptive(
                    value: _gstInvoice,
                    onChanged: (v) => setState(() => _gstInvoice = v),
                  ),
                ),
                const SizedBox(height: 12),

                _Card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Estimated Invoice Summary',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      const Text('(Inclusive of Taxes and Charges)',
                          style: TextStyle(color: Colors.black54)),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Spacer(),
                          Text(
                            '₹ ${_amount.toStringAsFixed(0)}',
                            style: const TextStyle(
                                fontSize: 18,
                                color: Colors.red,
                                fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),

          // ---- Bottom wallet + CTA ----
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8)],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _WalletRow(),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: null, // disabled until plugged in
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFFE0E0),
                      disabledBackgroundColor: const Color(0xFFFFE0E0),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Start Charging',
                        style: TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 16)),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: const [
                    Icon(Icons.info_outline, color: Colors.red, size: 18),
                    SizedBox(width: 6),
                    Text('Gun not plugged in properly',
                        style:
                        TextStyle(color: Colors.red, fontWeight: FontWeight.w700)),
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

/* ------------------ Pieces ------------------ */

class _TipBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return _Card(
      color: const Color(0xFFE9F0FF),
      border: Border.all(color: const Color(0xFFB9CEFF)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Icon(Icons.bolt_outlined, color: Colors.indigo),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Please ensure the gun is plugged in successfully for a smooth charging experience!',
              style: TextStyle(
                color: Colors.indigo,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TypeTabs extends StatelessWidget {
  final TabController controller;
  const _TypeTabs({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TabBar(
          controller: controller,
          labelColor: const Color(0xFFFF6A2D), // orange like screenshot
          unselectedLabelColor: Colors.black54,
          indicatorColor: const Color(0xFFFF6A2D),
          indicatorWeight: 3,
          labelStyle: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 16,
          ),
          tabs: const [
            Tab(text: 'Amount'),
            Tab(text: 'Units'),
            Tab(text: 'Time'),
            Tab(text: 'Percentage'),
          ],
        ),
      ],
    );
  }
}

/// Generic white card container
class _Card extends StatelessWidget {
  final Widget child;
  final Color? color;
  final Border? border;

  const _Card({required this.child, this.color, this.border});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color ?? Colors.white,
        border: border,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8)],
      ),
      child: child,
    );
  }
}

class _ActionRow extends StatelessWidget {
  final IconData? icon;
  final String title;
  final Widget? trailing;

  const _ActionRow({
    this.icon,
    required this.title,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6)],
      ),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 20, color: Colors.deepOrange),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                  fontWeight: FontWeight.w700, fontSize: 14),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/* --------------- Tab Bodies --------------- */

class _AmountTab extends StatelessWidget {
  final TextEditingController controller;
  final void Function(String) onChanged;

  final String time;
  final double units;
  final double percentage;

  const _AmountTab({
    required this.controller,
    required this.onChanged,
    required this.time,
    required this.units,
    required this.percentage,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: const [
            Expanded(
              child: Text(
                'How much amount do you want to charge for ',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            Text('(Excl. of Taxes)',
                style: TextStyle(color: Colors.black54, fontSize: 12)),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFCFD8E3)),
          ),
          child: Row(
            children: [
              const Text('₹',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: controller,
                  keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    hintText: '',
                    border: InputBorder.none,
                  ),
                  onChanged: onChanged,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        const Text('Estimated Values',
            style: TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _Estimate(label: 'Time', value: time),
            _Estimate(label: 'Units', value: units.toStringAsFixed(0)),
            _Estimate(
                label: 'Percentage', value: '${percentage.toStringAsFixed(0)}%'),
          ],
        ),
      ],
    );
  }
}

class _SliderTab extends StatelessWidget {
  final String title;
  final double value;
  final double max;
  final void Function(double) onChanged;
  final String minLabel;
  final String maxLabel;
  final List<_Estimate> estimates;

  const _SliderTab({
    required this.title,
    required this.value,
    required this.max,
    required this.onChanged,
    required this.minLabel,
    required this.maxLabel,
    required this.estimates,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        SliderTheme(
          data: const SliderThemeData(
            trackHeight: 6,
            thumbShape: RoundSliderThumbShape(enabledThumbRadius: 10),
          ),
          child: Slider(
            value: value.clamp(0, max),
            min: 0,
            max: max,
            onChanged: onChanged,
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(minLabel, style: TextStyle(color: Colors.grey.shade700)),
            Text(maxLabel, style: TextStyle(color: Colors.grey.shade700)),
          ],
        ),
        const SizedBox(height: 12),
        const Text('Estimated Values',
            style: TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: estimates,
        ),
      ],
    );
  }
}

class _Estimate extends StatelessWidget {
  final String label;
  final String value;
  const _Estimate({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.black54)),
        const SizedBox(height: 4),
        Text(value,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
      ],
    );
  }
}

/* ---------------- Bottom Wallet Row ---------------- */

class _WalletRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: const [
        Text('Available Wallet Balance',
            style: TextStyle(fontWeight: FontWeight.w700)),
        Spacer(),
        Text('0 Credits', style: TextStyle(fontWeight: FontWeight.w700)),
      ],
    );
  }
}
