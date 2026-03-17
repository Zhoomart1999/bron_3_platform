import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../auth/auth_provider.dart';
import '../../../core/api_client.dart';

/// 🏨 Dashboard for Hotel / Guesthouse businesses
class HotelDashboard extends StatefulWidget {
  const HotelDashboard({super.key});
  @override
  State<HotelDashboard> createState() => _HotelDashboardState();
}

class _HotelDashboardState extends State<HotelDashboard> {
  String _businessName = 'Мой Отель';
  bool _loading = true;

  @override
  void initState() { super.initState(); _loadData(); }

  Future<void> _loadData() async {
    try {
      final res = await ApiClient.instance.get('/business/my');
      if (res.statusCode == 200 && res.data != null) setState(() { _businessName = res.data['name'] ?? 'Мой Отель'; _loading = false; });
    } catch (_) { if (mounted) setState(() => _loading = false); }
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final isMobile = w < 700;

    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
      body: Row(children: [
        if (!isMobile) _buildSidebar(),
        Expanded(
          child: _loading
            ? const Center(child: CircularProgressIndicator(color: Color(0xFF0EA5E9)))
            : SingleChildScrollView(
                padding: EdgeInsets.all(isMobile ? 16 : 32),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: const Color(0xFF0EA5E9).withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                      child: const Icon(Icons.hotel_rounded, color: Color(0xFF0EA5E9), size: 24)),
                    const SizedBox(width: 14),
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(_businessName, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E))),
                      const Text('Панель управления отелем', style: TextStyle(color: Color(0xFF8899BB), fontSize: 13)),
                    ]),
                    const Spacer(),
                    IconButton(onPressed: () => context.go('/dashboard/notifications'), icon: const Icon(Icons.notifications_none_rounded, color: Color(0xFF8899BB))),
                  ]),
                  const SizedBox(height: 28),
                  _buildStatsRow(isMobile),
                  const SizedBox(height: 28),
                  _buildActionCards(isMobile),
                  const SizedBox(height: 28),
                  const Text('Занятость на сегодня', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E))),
                  const SizedBox(height: 16),
                  _buildRoomsList(),
                ]),
              ),
        ),
      ]),
      bottomNavigationBar: isMobile ? _buildBottomNav() : null,
    );
  }

  Widget _buildStatsRow(bool isMobile) {
    final stats = [
      {'icon': Icons.king_bed_rounded, 'label': 'Заселено номеров', 'value': '36/48', 'color': const Color(0xFF0EA5E9)},
      {'icon': Icons.login_rounded, 'label': 'Заезды (сегодня)', 'value': '8', 'color': const Color(0xFF10B981)},
      {'icon': Icons.logout_rounded, 'label': 'Выезды (сегодня)', 'value': '12', 'color': const Color(0xFFE63E6D)},
      {'icon': Icons.cleaning_services_rounded, 'label': 'Грязных номеров', 'value': '4', 'color': const Color(0xFFF59E0B)},
    ];
    return Wrap(spacing: 14, runSpacing: 14, children: stats.map((s) => Container(
      width: isMobile ? (MediaQuery.of(context).size.width - 46) / 2 : 195,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10)]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: (s['color'] as Color).withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
          child: Icon(s['icon'] as IconData, color: s['color'] as Color, size: 20)),
        const SizedBox(height: 12),
        Text(s['value'] as String, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E))),
        const SizedBox(height: 4),
        Text(s['label'] as String, style: const TextStyle(fontSize: 12, color: Color(0xFF8899BB))),
      ]),
    )).toList());
  }

  Widget _buildActionCards(bool isMobile) {
    final actions = [
      {'icon': Icons.king_bed_rounded, 'label': 'Типы номеров', 'desc': 'Standard, Deluxe, Suite', 'route': '/dashboard/rooms', 'color': const Color(0xFF0EA5E9)},
      {'icon': Icons.calendar_month_rounded, 'label': 'Календарь', 'desc': 'Занятость номеров', 'route': '/dashboard/hotel/chessboard', 'color': const Color(0xFF6366F1)},
      {'icon': Icons.book_online_rounded, 'label': 'Бронирования', 'desc': 'Check-in / Check-out', 'route': '/dashboard/bookings', 'color': const Color(0xFFE63E6D)},
      {'icon': Icons.cleaning_services_rounded, 'label': 'Уборка', 'desc': 'Статус номеров', 'route': '/dashboard/rooms', 'color': const Color(0xFF10B981)},
      {'icon': Icons.analytics_rounded, 'label': 'Аналитика', 'desc': 'Заполняемость', 'route': '/dashboard/analytics', 'color': const Color(0xFFF59E0B)},
      {'icon': Icons.settings_rounded, 'label': 'Настройки', 'desc': 'Профиль отеля', 'route': '/dashboard/profile', 'color': const Color(0xFF8B5CF6)},
    ];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Управление', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E))),
      const SizedBox(height: 16),
      Wrap(spacing: 12, runSpacing: 12, children: actions.map((a) => GestureDetector(
        onTap: () => context.go(a['route'] as String),
        child: Container(
          width: isMobile ? (MediaQuery.of(context).size.width - 44) / 2 : 170,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade100)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: (a['color'] as Color).withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
              child: Icon(a['icon'] as IconData, color: a['color'] as Color, size: 24)),
            const SizedBox(height: 10),
            Text(a['label'] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF1A1A2E))),
            const SizedBox(height: 2),
            Text(a['desc'] as String, style: const TextStyle(color: Color(0xFF8899BB), fontSize: 11)),
          ]),
        ),
      )).toList()),
    ]);
  }

  Widget _buildRoomsList() {
    final rooms = [
      {'type': 'Standard', 'total': 20, 'booked': 16, 'color': const Color(0xFF0EA5E9)},
      {'type': 'Deluxe', 'total': 15, 'booked': 12, 'color': const Color(0xFF6366F1)},
      {'type': 'Suite', 'total': 8, 'booked': 6, 'color': const Color(0xFFF59E0B)},
      {'type': 'Presidential', 'total': 5, 'booked': 2, 'color': const Color(0xFFE63E6D)},
    ];
    return Column(children: rooms.map((r) {
      final total = r['total'] as int;
      final booked = r['booked'] as int;
      final pct = booked / total;
      return Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 6)]),
        child: Column(children: [
          Row(children: [
            Icon(Icons.king_bed_rounded, color: r['color'] as Color, size: 20),
            const SizedBox(width: 10),
            Text(r['type'] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF1A1A2E))),
            const Spacer(),
            Text('$booked / $total', style: TextStyle(fontWeight: FontWeight.bold, color: r['color'] as Color)),
          ]),
          const SizedBox(height: 10),
          ClipRRect(borderRadius: BorderRadius.circular(6), child: LinearProgressIndicator(value: pct, backgroundColor: Colors.grey.shade100, color: r['color'] as Color, minHeight: 8)),
        ]),
      );
    }).toList());
  }

  Widget _buildSidebar() {
    return Container(width: 240, color: const Color(0xFF0B1929), child: Column(children: [
      const SizedBox(height: 32),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: const Color(0xFF0EA5E9), borderRadius: BorderRadius.circular(8)),
          child: const Icon(Icons.hotel_rounded, color: Colors.white, size: 18)),
        const SizedBox(width: 8),
        const Text('ОТЕЛЬ', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14, letterSpacing: 2)),
      ]),
      const SizedBox(height: 40),
      _sideItem(Icons.dashboard_rounded, 'ОБЗОР', '/dashboard/hotel', true),
      
      const Padding(padding: EdgeInsets.symmetric(horizontal: 24, vertical: 10), child: Text('НОМЕРА', style: TextStyle(color: Colors.white24, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.2))),
      _sideItem(Icons.king_bed_rounded, 'Категории номеров', '/dashboard/rooms', false),
      _sideItem(Icons.cleaning_services_rounded, 'Статус уборки', '/dashboard/rooms', false),
      _sideItem(Icons.inventory_rounded, 'Инвентарь', '/dashboard/rooms', false),

      const Padding(padding: EdgeInsets.symmetric(horizontal: 24, vertical: 10), child: Text('ГОСТИ', style: TextStyle(color: Colors.white24, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.2))),
      _sideItem(Icons.calendar_month_rounded, 'Шахматка (Календарь)', '/dashboard/hotel/chessboard', false),
      _sideItem(Icons.how_to_reg_rounded, 'Заезд / Выезд', '/dashboard/bookings', false),
      _sideItem(Icons.analytics_rounded, 'Аналитика продаж', '/dashboard/analytics', false),
      
      const Padding(padding: EdgeInsets.symmetric(horizontal: 24, vertical: 10), child: Text('ОБЩЕЕ', style: TextStyle(color: Colors.white24, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.2))),
      _sideItem(Icons.settings_rounded, 'Профиль отеля', '/dashboard/profile', false),

      const Spacer(),
      _sideItem(Icons.logout_rounded, 'Выйти', '/login', false),
      const SizedBox(height: 20),
    ]));
  }

  void _handleLogout() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        title: const Text('Выйти?', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: const Text('Вы действительно хотите выйти из системы?', style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('ОТМЕНА', style: TextStyle(color: Colors.white38))),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE63E6D)),
            child: const Text('ВЫЙТИ', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await auth.logout();
      if (mounted) context.go('/login');
    }
  }

  Widget _sideItem(IconData icon, String label, String route, bool active) {
    return InkWell(
      onTap: () {
        if (route == '/login') {
          _handleLogout();
        } else {
          context.go(route);
        }
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(color: active ? const Color(0xFF0EA5E9).withOpacity(0.15) : Colors.transparent, borderRadius: BorderRadius.circular(10)),
        child: Row(children: [
          Icon(icon, size: 18, color: active ? const Color(0xFF0EA5E9) : Colors.white38),
          const SizedBox(width: 12),
          Text(label, style: TextStyle(color: active ? Colors.white : Colors.white54, fontSize: 13, fontWeight: active ? FontWeight.bold : FontWeight.normal)),
        ]),
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(height: 60, decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 10)]),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
        IconButton(onPressed: () {}, icon: const Icon(Icons.dashboard_rounded, color: Color(0xFF0EA5E9)), tooltip: 'Дашборд'),
        IconButton(onPressed: () => context.go('/dashboard/rooms'), icon: const Icon(Icons.king_bed_rounded, color: Color(0xFF8899BB)), tooltip: 'Номера'),
        IconButton(onPressed: () => context.go('/dashboard/bookings'), icon: const Icon(Icons.calendar_month_rounded, color: Color(0xFF8899BB)), tooltip: 'Календарь'),
        IconButton(onPressed: () => context.go('/dashboard/analytics'), icon: const Icon(Icons.analytics_rounded, color: Color(0xFF8899BB)), tooltip: 'Аналитика'),
        IconButton(onPressed: () => context.go('/dashboard/profile'), icon: const Icon(Icons.settings_rounded, color: Color(0xFF8899BB)), tooltip: 'Настройки'),
      ]),
    );
  }
}
