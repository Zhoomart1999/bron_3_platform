import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../auth/auth_provider.dart';
import '../../../core/api_client.dart';

/// 🎤 Dashboard for Concert / Club / Event businesses
class EventDashboard extends StatefulWidget {
  const EventDashboard({super.key});
  @override
  State<EventDashboard> createState() => _EventDashboardState();
}

class _EventDashboardState extends State<EventDashboard> {
  String _businessName = 'Мой Клуб';
  bool _loading = true;

  @override
  void initState() { super.initState(); _loadData(); }

  Future<void> _loadData() async {
    try {
      final res = await ApiClient.instance.get('/business/my');
      if (res.statusCode == 200 && res.data != null) setState(() { _businessName = res.data['name'] ?? 'Мой Клуб'; _loading = false; });
    } catch (_) { if (mounted) setState(() => _loading = false); }
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final isMobile = w < 700;

    return Scaffold(
      backgroundColor: const Color(0xFF0C0810),
      body: Row(children: [
        if (!isMobile) _buildSidebar(),
        Expanded(
          child: _loading
            ? const Center(child: CircularProgressIndicator(color: Color(0xFFF59E0B)))
            : SingleChildScrollView(
                padding: EdgeInsets.all(isMobile ? 16 : 32),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  // Header
                  Row(children: [
                    Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFFF59E0B), Color(0xFFE63E6D)]),
                      borderRadius: BorderRadius.circular(12)),
                      child: const Icon(Icons.celebration_rounded, color: Colors.white, size: 24)),
                    const SizedBox(width: 14),
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(_businessName, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
                      const Text('Панель управления мероприятиями', style: TextStyle(color: Colors.white38, fontSize: 13)),
                    ]),
                  ]),
                  const SizedBox(height: 28),
                  _buildStatsRow(isMobile),
                  const SizedBox(height: 28),
                  _buildActionCards(isMobile),
                  const SizedBox(height: 28),
                  const Text('Ближайшие мероприятия', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                  const SizedBox(height: 16),
                  _buildEventsList(),
                ]),
              ),
        ),
      ]),
      bottomNavigationBar: isMobile ? _buildBottomNav() : null,
    );
  }

  Widget _buildStatsRow(bool isMobile) {
    final stats = [
      {'icon': Icons.confirmation_number_rounded, 'label': 'Продано билетов', 'value': '1,245', 'color': const Color(0xFFF59E0B)},
      {'icon': Icons.people_rounded, 'label': 'Ожидается гостей', 'value': '890', 'color': const Color(0xFFE63E6D)},
      {'icon': Icons.airplane_ticket_rounded, 'label': 'Активных типов', 'value': '4', 'color': const Color(0xFF6366F1)},
      {'icon': Icons.attach_money_rounded, 'label': 'Выручка (событие)', 'value': '156,000 с', 'color': const Color(0xFF10B981)},
    ];
    return Wrap(spacing: 12, runSpacing: 12, children: stats.map((s) => Container(
      width: isMobile ? (MediaQuery.of(context).size.width - 44) / 2 : 190,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05), borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(s['icon'] as IconData, color: s['color'] as Color, size: 22),
        const SizedBox(height: 12),
        Text(s['value'] as String, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
        const SizedBox(height: 4),
        Text(s['label'] as String, style: const TextStyle(fontSize: 12, color: Colors.white38)),
      ]),
    )).toList());
  }

  Widget _buildActionCards(bool isMobile) {
    final actions = [
      {'icon': Icons.add_circle_rounded, 'label': 'Создать событие', 'desc': 'Название, дата, цена, афиша', 'route': '/dashboard/sessions', 'color': const Color(0xFFF59E0B)},
      {'icon': Icons.event_seat_rounded, 'label': 'Схема зала', 'desc': 'Ряды, стоячие зоны, VIP', 'route': '/dashboard/layout', 'color': const Color(0xFFE63E6D)},
      {'icon': Icons.confirmation_number_rounded, 'label': 'Продажа билетов', 'desc': 'QR-коды и статусы', 'route': '/dashboard/bookings', 'color': const Color(0xFF6366F1)},
      {'icon': Icons.list_alt_rounded, 'label': 'Гостевой список', 'desc': 'Управление входом', 'route': '/dashboard/bookings', 'color': const Color(0xFF0EA5E9)},
      {'icon': Icons.analytics_rounded, 'label': 'Аналитика', 'desc': 'Продажи билетов', 'route': '/dashboard/analytics', 'color': const Color(0xFF10B981)},
      {'icon': Icons.settings_rounded, 'label': 'Настройки', 'desc': 'Профиль клуба', 'route': '/dashboard/profile', 'color': const Color(0xFF8B5CF6)},
    ];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Управление', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
      const SizedBox(height: 16),
      Wrap(spacing: 12, runSpacing: 12, children: actions.map((a) => GestureDetector(
        onTap: () => context.go(a['route'] as String),
        child: Container(
          width: isMobile ? (MediaQuery.of(context).size.width - 44) / 2 : 170,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
              colors: [(a['color'] as Color).withOpacity(0.12), (a['color'] as Color).withOpacity(0.04)]),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: (a['color'] as Color).withOpacity(0.2)),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(a['icon'] as IconData, color: a['color'] as Color, size: 28),
            const SizedBox(height: 12),
            Text(a['label'] as String, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 2),
            Text(a['desc'] as String, style: const TextStyle(color: Colors.white30, fontSize: 11)),
          ]),
        ),
      )).toList()),
    ]);
  }

  Widget _buildEventsList() {
    final events = [
      {'name': 'Neon Night Party', 'date': '15 Мар, 22:00', 'sold': '320/500', 'price': 'от 1,500 с', 'hot': true},
      {'name': 'ANDRO Live Concert', 'date': '22 Мар, 19:00', 'sold': '1,200/2,000', 'price': 'от 2,000 с', 'hot': true},
      {'name': 'DJ Battle Weekend', 'date': '29 Мар, 21:00', 'sold': '85/300', 'price': 'от 800 с', 'hot': false},
    ];
    return Column(children: events.map((e) => Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04), borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Row(children: [
        Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFFF59E0B), Color(0xFFE63E6D)]),
          borderRadius: BorderRadius.circular(12)),
          child: const Icon(Icons.music_note_rounded, color: Colors.white, size: 22)),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text(e['name'] as String, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
            if (e['hot'] == true) ...[
              const SizedBox(width: 8),
              Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: const Color(0xFFE63E6D), borderRadius: BorderRadius.circular(6)),
                child: const Text('🔥 HOT', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold))),
            ],
          ]),
          const SizedBox(height: 4),
          Text('${e['date']} • ${e['price']}', style: const TextStyle(color: Colors.white38, fontSize: 12)),
        ])),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(color: const Color(0xFFF59E0B).withOpacity(0.15), borderRadius: BorderRadius.circular(20)),
          child: Text(e['sold'] as String, style: const TextStyle(color: Color(0xFFF59E0B), fontSize: 12, fontWeight: FontWeight.bold)),
        ),
      ]),
    )).toList());
  }

  Widget _buildSidebar() {
    return Container(width: 240, color: const Color(0xFF0C0810), child: Column(children: [
      const SizedBox(height: 32),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFFF59E0B), Color(0xFFE63E6D)]),
          borderRadius: BorderRadius.circular(8)),
          child: const Icon(Icons.celebration_rounded, color: Colors.white, size: 18)),
        const SizedBox(width: 8),
        const Text('МЕРОПРИЯТИЯ', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14, letterSpacing: 2)),
      ]),
      const SizedBox(height: 40),
      _sideItem(Icons.dashboard_rounded, 'ОБЗОР ПО СОБЫТИЯМ', '/dashboard/event', true),
      
      const Padding(padding: EdgeInsets.symmetric(horizontal: 24, vertical: 10), child: Text('СОЗДАНИЕ', style: TextStyle(color: Colors.white24, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.2))),
      _sideItem(Icons.add_circle_rounded, 'Новое событие', '/dashboard/sessions', false),
      _sideItem(Icons.airplane_ticket_rounded, 'Уровни билетов', '/dashboard/bookings', false),
      _sideItem(Icons.map_rounded, 'Карта площадки', '/dashboard/layout', false),

      const Padding(padding: EdgeInsets.symmetric(horizontal: 24, vertical: 10), child: Text('КОНТРОЛЬ', style: TextStyle(color: Colors.white24, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.2))),
      _sideItem(Icons.list_alt_rounded, 'Списки гостей', '/dashboard/bookings', false),
      _sideItem(Icons.qr_code_scanner_rounded, 'Сканер входа', '/dashboard/bookings', false),
      _sideItem(Icons.people_alt_rounded, 'Промоутеры', '/dashboard/staff', false),

      const Padding(padding: EdgeInsets.symmetric(horizontal: 24, vertical: 10), child: Text('АНАЛИЗ', style: TextStyle(color: Colors.white24, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.2))),
      _sideItem(Icons.analytics_rounded, 'Отчет по продажам', '/dashboard/analytics', false),
      _sideItem(Icons.settings_rounded, 'Настройки профиля', '/dashboard/profile', false),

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
        decoration: BoxDecoration(color: active ? const Color(0xFFF59E0B).withOpacity(0.15) : Colors.transparent, borderRadius: BorderRadius.circular(10)),
        child: Row(children: [
          Icon(icon, size: 18, color: active ? const Color(0xFFF59E0B) : Colors.white38),
          const SizedBox(width: 12),
          Text(label, style: TextStyle(color: active ? Colors.white : Colors.white54, fontSize: 13, fontWeight: active ? FontWeight.bold : FontWeight.normal)),
        ]),
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(height: 60, decoration: BoxDecoration(color: const Color(0xFF12121E), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 10)]),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
        IconButton(onPressed: () {}, icon: const Icon(Icons.dashboard_rounded, color: Color(0xFFF59E0B)), tooltip: 'Дашборд'),
        IconButton(onPressed: () => context.go('/dashboard/sessions'), icon: const Icon(Icons.add_circle_rounded, color: Colors.white38), tooltip: 'Создать'),
        IconButton(onPressed: () => context.go('/dashboard/bookings'), icon: const Icon(Icons.confirmation_number_rounded, color: Colors.white38), tooltip: 'Билеты'),
        IconButton(onPressed: () => context.go('/dashboard/analytics'), icon: const Icon(Icons.analytics_rounded, color: Colors.white38), tooltip: 'Аналитика'),
        IconButton(onPressed: () => context.go('/dashboard/profile'), icon: const Icon(Icons.settings_rounded, color: Colors.white38), tooltip: 'Настройки'),
      ]),
    );
  }
}
