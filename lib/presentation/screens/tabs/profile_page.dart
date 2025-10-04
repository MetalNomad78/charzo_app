import 'package:flutter/material.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        title: const Text('Profile', style: TextStyle(fontWeight: FontWeight.w800)),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          // Header card
          _HeaderCard(
            name: 'Siddhant singh',
            email: 'singhsiddhant9760@gmail.com',
            phone: '+91 95713 48357',
          ),
          const SizedBox(height: 16),

          // Quick actions
          Row(
            children: const [
              Expanded(child: _QuickTile(icon: Icons.receipt_long, title: 'Sessions')),
              SizedBox(width: 12),
              Expanded(child: _QuickTile(icon: Icons.local_offer_outlined, title: 'Offers')),
              SizedBox(width: 12),
              Expanded(child: _QuickTile(icon: Icons.headset_mic_outlined, title: 'Help')),
            ],
          ),
          const SizedBox(height: 16),

          // Wallet card
          _WalletCard(
            balanceText: '₹ 0.00',
            onAddCredits: () {},
          ),
          const SizedBox(height: 20),

          Text('Manage',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: Colors.black87,
              )),
          const SizedBox(height: 10),
          const _SectionCard(
            items: [
              _RowItem(icon: Icons.devices_other, title: 'Devices', trailingBadge: 'New'),
              _RowItem(icon: Icons.directions_car_outlined, title: 'Vehicle'),
              _RowItem(icon: Icons.nfc_outlined, title: 'RFID'),
              _RowItem(icon: Icons.flash_on_outlined, title: 'Flux'),
            ],
          ),
          const SizedBox(height: 20),

          Text('Stations',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: Colors.black87,
              )),
          const SizedBox(height: 10),
          const _SectionCard(
            items: [
              _RowItem(icon: Icons.playlist_add_outlined, title: 'List a Charger'),
              _RowItem(icon: Icons.lock_outline, title: 'Restricted Stations'),
              _RowItem(icon: Icons.bookmark_border, title: 'Saved Stations'),
            ],
          ),

          const SizedBox(height: 80), // space above bottom nav
        ],
      ),
    );
  }
}

/* ======================= pieces ======================= */

class _HeaderCard extends StatelessWidget {
  final String name, email, phone;
  const _HeaderCard({required this.name, required this.email, required this.phone});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFE7F6ED), Color(0xFFDFF6E6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Avatar with initials
              CircleAvatar(
                radius: 24,
                backgroundColor: const Color(0xFF26435B),
                child: const Text('SS',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name,
                        style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1D2B39))),
                    const SizedBox(height: 2),
                    Text(email, style: const TextStyle(color: Colors.black87)),
                    Text(phone, style: const TextStyle(color: Colors.black87)),
                  ],
                ),
              ),
              // Edit
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6)],
                ),
                child: IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () {},
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Green message row
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.65),
              borderRadius: BorderRadius.circular(14),
            ),
            padding: const EdgeInsets.all(12),
            child: Row(
              children: const [
                Icon(Icons.eco_outlined, color: Colors.green),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Your GREEN journey starts today 🌿\nEvery charge counts for a greener Earth',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1D2B39),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  final IconData icon;
  final String title;
  const _QuickTile({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      elevation: 1.5,
      shadowColor: Colors.black12,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {},
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 18),
          child: Column(
            children: [
              Icon(icon, size: 28, color: const Color(0xFF0F1C2E)),
              const SizedBox(height: 8),
              Text(title,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, color: Color(0xFF0F1C2E))),
            ],
          ),
        ),
      ),
    );
  }
}

class _WalletCard extends StatelessWidget {
  final String balanceText;
  final VoidCallback onAddCredits;
  const _WalletCard({required this.balanceText, required this.onAddCredits});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8)],
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(balanceText,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 2),
              const Text('Total Balance',
                  style: TextStyle(color: Colors.black54)),
            ],
          ),
          const Spacer(),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Color(0xFFFF6A2D)),
              foregroundColor: const Color(0xFFFF6A2D),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: onAddCredits,
            child: const Text('Add Credits',
                style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final List<_RowItem> items;
  const _SectionCard({required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8)],
      ),
      child: Column(
        children: [
          for (int i = 0; i < items.length; i++) ...[
            _SettingsRow(item: items[i]),
            if (i != items.length - 1)
              const Divider(height: 1, thickness: 0.6, indent: 16, endIndent: 16),
          ],
        ],
      ),
    );
  }
}

class _RowItem {
  final IconData icon;
  final String title;
  final String? trailingBadge;
  const _RowItem({required this.icon, required this.title, this.trailingBadge});
}

class _SettingsRow extends StatelessWidget {
  final _RowItem item;
  const _SettingsRow({required this.item});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(item.icon, color: const Color(0xFF0F1C2E)),
      title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.w700)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (item.trailingBadge != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFFFE5DD),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(item.trailingBadge!,
                  style: const TextStyle(
                      color: Color(0xFFFF6A2D), fontWeight: FontWeight.w800)),
            ),
          const SizedBox(width: 8),
          const Icon(Icons.chevron_right),
        ],
      ),
      onTap: () {},
    );
  }
}
