import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../auth/auth_provider.dart';
import '../../../core/api_client.dart';

/// 🎬 Dashboard for Cinema businesses
class CinemaDashboard extends StatefulWidget {
  const CinemaDashboard({super.key});
  @override
  State<CinemaDashboard> createState() => _CinemaDashboardState();
}

class _CinemaDashboardState extends State<CinemaDashboard> {
  String _businessName = 'Мой Кинотеатр';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final res = await ApiClient.instance.get('/business/my');
      if (res.statusCode == 200 && res.data != null) {
        setState(() { _businessName = res.data['name'] ?? 'Мой Кинотеатр'; _loading = false; });
      }
    } catch (_) { if (mounted) setState(() => _loading = false); }
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final isMobile = w < 700;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A12),
      body: Row(
        children: [
          if (!isMobile) _buildSidebar(),
          Expanded(
            child: _loading
              ? const Center(child: CircularProgressIndicator(color: Color(0xFF6366F1)))
              : SingleChildScrollView(
                  padding: EdgeInsets.all(isMobile ? 16 : 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header
                      Row(children: [
                        Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: const Color(0xFF6366F1).withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
                          child: const Icon(Icons.movie_rounded, color: Color(0xFF6366F1), size: 24)),
                        const SizedBox(width: 14),
                        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(_businessName, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
                          const Text('Панель управления кинотеатром', style: TextStyle(color: Colors.white38, fontSize: 13)),
                        ]),
                        const Spacer(),
                        IconButton(onPressed: () => context.go('/dashboard/notifications'), icon: const Icon(Icons.notifications_none_rounded, color: Colors.white38)),
                      ]),
                      const SizedBox(height: 28),

                      // Stats
                      _buildStatsRow(isMobile),
                      const SizedBox(height: 28),

                      // Quick Actions
                      const Text('Управление', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                      const SizedBox(height: 16),
                      _buildActionCards(isMobile),
                      const SizedBox(height: 28),

                      // Today's Sessions
                      const Text('Сеансы сегодня', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                      const SizedBox(height: 16),
                      _buildSessionsList(),
                    ],
                  ),
                ),
          ),
        ],
      ),
      bottomNavigationBar: isMobile ? _buildBottomNav() : null,
    );
  }

  Widget _buildStatsRow(bool isMobile) {
    final stats = [
      {'icon': Icons.confirmation_number_rounded, 'label': 'Билетов сегодня', 'value': '347', 'color': const Color(0xFF6366F1)},
      {'icon': Icons.movie_filter_rounded, 'label': 'Активных сеансов', 'value': '8', 'color': const Color(0xFFE63E6D)},
      {'icon': Icons.percent_rounded, 'label': 'Заполняемость', 'value': '68%', 'color': const Color(0xFF10B981)},
      {'icon': Icons.attach_money_rounded, 'label': 'Выручка (день)', 'value': '42,500 с', 'color': const Color(0xFFF59E0B)},
    ];
    return Wrap(spacing: 12, runSpacing: 12, children: stats.map((s) => _statCard(s, isMobile)).toList());
  }

  Widget _statCard(Map<String, dynamic> s, bool isMobile) {
    return Container(
      width: isMobile ? (MediaQuery.of(context).size.width - 44) / 2 : 190,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(s['icon'] as IconData, color: s['color'] as Color, size: 22),
        const SizedBox(height: 12),
        Text(s['value'] as String, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
        const SizedBox(height: 4),
        Text(s['label'] as String, style: const TextStyle(fontSize: 12, color: Colors.white38)),
      ]),
    );
  }

  Widget _buildActionCards(bool isMobile) {
    final actions = [
      {'icon': Icons.local_movies_rounded, 'label': 'Расписание', 'desc': 'Управление сеансами', 'route': '/dashboard/sessions', 'color': const Color(0xFF6366F1)},
      {'icon': Icons.event_seat_rounded, 'label': 'Схема залов', 'desc': 'Ряды и кресла', 'route': '/dashboard/layout', 'color': const Color(0xFFE63E6D)},
      {'icon': Icons.play_circle_rounded, 'label': 'Трейлеры', 'desc': 'YouTube ссылки', 'route': '/dashboard/sessions', 'color': const Color(0xFF0EA5E9)},
      {'icon': Icons.confirmation_number_rounded, 'label': 'Билеты', 'desc': 'Продажи и QR', 'route': '/dashboard/bookings', 'color': const Color(0xFFF59E0B)},
      {'icon': Icons.analytics_rounded, 'label': 'Аналитика', 'desc': 'Посещаемость', 'route': '/dashboard/analytics', 'color': const Color(0xFF10B981)},
      {'icon': Icons.settings_rounded, 'label': 'Настройки', 'desc': 'Профиль', 'route': '/dashboard/profile', 'color': const Color(0xFF8B5CF6)},
    ];

    return Wrap(spacing: 12, runSpacing: 12, children: actions.map((a) => GestureDetector(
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
    )).toList());
  }

  Widget _buildSessionsList() {
    final sessions = [
      {'movie': 'Аватар: Путь воды', 'hall': 'Зал 1 (IMAX)', 'time': '10:00', 'seats': '120/150'},
      {'movie': 'Дюна: Часть 2', 'hall': 'Зал 2', 'time': '13:30', 'seats': '87/100'},
      {'movie': 'Оппенгеймер', 'hall': 'Зал 3 (VIP)', 'time': '16:00', 'seats': '24/30'},
      {'movie': 'Интерстеллар', 'hall': 'Зал 1 (IMAX)', 'time': '19:00', 'seats': '142/150'},
    ];

    return Column(children: sessions.map((s) => Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: const Color(0xFF6366F1).withOpacity(0.15), borderRadius: BorderRadius.circular(10)),
          child: const Icon(Icons.movie_rounded, color: Color(0xFF6366F1), size: 20),
        ),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(s['movie']!, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 2),
          Text('${s['hall']} • ${s['time']}', style: const TextStyle(color: Colors.white38, fontSize: 12)),
        ])),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(color: const Color(0xFF10B981).withOpacity(0.15), borderRadius: BorderRadius.circular(20)),
          child: Text(s['seats']!, style: const TextStyle(color: Color(0xFF10B981), fontSize: 12, fontWeight: FontWeight.bold)),
        ),
      ]),
    )).toList());
  }

  Widget _buildSidebar() {
    return Container(
      width: 240, color: const Color(0xFF0A0A12),
      child: Column(children: [
        const SizedBox(height: 32),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: const Color(0xFF6366F1), borderRadius: BorderRadius.circular(8)),
            child: const Icon(Icons.movie_rounded, color: Colors.white, size: 18)),
          const SizedBox(width: 8),
          const Text('КИНОТЕАТР', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14, letterSpacing: 2)),
        ]),
        const SizedBox(height: 40),
        _sideItem(Icons.dashboard_rounded, 'ОБЗОР', '/dashboard/cinema', true),
        
        const Padding(padding: EdgeInsets.symmetric(horizontal: 24, vertical: 10), child: Text('РЕПЕРТУАР', style: TextStyle(color: Colors.white24, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.2))),
        _sideItem(Icons.movie_filter_rounded, 'Расписание сеансов', '/dashboard/sessions', false),
        _sideItem(Icons.play_circle_rounded, 'Трейлеры и Афиша', '/dashboard/sessions', false),
        _sideItem(Icons.event_seat_rounded, 'Схемы залов', '/dashboard/layout', false),

        const Padding(padding: EdgeInsets.symmetric(horizontal: 24, vertical: 10), child: Text('ПРОДАЖИ', style: TextStyle(color: Colors.white24, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.2))),
        _sideItem(Icons.confirmation_number_rounded, 'Проданные билеты', '/dashboard/bookings', false),
        _sideItem(Icons.analytics_rounded, 'Статистика залов', '/dashboard/analytics', false),
        
        const Padding(padding: EdgeInsets.symmetric(horizontal: 24, vertical: 10), child: Text('СЕРВИС', style: TextStyle(color: Colors.white24, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.2))),
        _sideItem(Icons.fastfood_rounded, 'Бар и Попкорн', '/dashboard/menu', false),
        _sideItem(Icons.settings_rounded, 'Настройки профиля', '/dashboard/profile', false),

        const Spacer(),
        _sideItem(Icons.logout_rounded, 'Выйти', '/login', false),
        const SizedBox(height: 20),
      ]),
    );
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
        decoration: BoxDecoration(color: active ? const Color(0xFF6366F1).withOpacity(0.15) : Colors.transparent, borderRadius: BorderRadius.circular(10)),
        child: Row(children: [
          Icon(icon, size: 18, color: active ? const Color(0xFF6366F1) : Colors.white38),
          const SizedBox(width: 12),
          Text(label, style: TextStyle(color: active ? Colors.white : Colors.white54, fontSize: 13, fontWeight: active ? FontWeight.bold : FontWeight.normal)),
        ]),
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      height: 60, decoration: BoxDecoration(color: const Color(0xFF12121E), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 10)]),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
        IconButton(onPressed: () {}, icon: const Icon(Icons.dashboard_rounded, color: Color(0xFF6366F1)), tooltip: 'Дашборд'),
        IconButton(onPressed: () => context.go('/dashboard/sessions'), icon: const Icon(Icons.local_movies_rounded, color: Colors.white38), tooltip: 'Сеансы'),
        IconButton(onPressed: () => context.go('/dashboard/layout'), icon: const Icon(Icons.event_seat_rounded, color: Colors.white38), tooltip: 'Залы'),
        IconButton(onPressed: () => context.go('/dashboard/bookings'), icon: const Icon(Icons.confirmation_number_rounded, color: Colors.white38), tooltip: 'Билеты'),
        IconButton(onPressed: () => context.go('/dashboard/profile'), icon: const Icon(Icons.settings_rounded, color: Colors.white38), tooltip: 'Настройки'),
      ]),
    );
  }
}
