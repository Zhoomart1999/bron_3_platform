import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../auth/auth_provider.dart';
import '../../../core/api_client.dart';

/// 🍽 Dashboard for Restaurant / Cafe businesses
class RestaurantDashboard extends StatefulWidget {
  const RestaurantDashboard({super.key});
  @override
  State<RestaurantDashboard> createState() => _RestaurantDashboardState();
}

class _RestaurantDashboardState extends State<RestaurantDashboard> {
  String _businessName = 'Мой Ресторан';
  int _todayBookings = 0;
  int _totalTables = 0;
  double _todayRevenue = 0;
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
        setState(() {
          _businessName = res.data['name'] ?? 'Мой Ресторан';
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final isMobile = w < 700;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      body: Row(
        children: [
          if (!isMobile) _buildSidebar(),
          Expanded(
            child: Column(
              children: [
                _buildTopBar(isMobile),
                Expanded(
                  child: _loading
                    ? const Center(child: CircularProgressIndicator(color: Color(0xFFE63E6D)))
                    : SingleChildScrollView(
                        padding: EdgeInsets.all(isMobile ? 16 : 32),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Добро пожаловать! 👋', style: TextStyle(fontSize: isMobile ? 20 : 28, fontWeight: FontWeight.bold, color: const Color(0xFF1A1A2E))),
                            const SizedBox(height: 4),
                            Text(_businessName, style: const TextStyle(fontSize: 14, color: Color(0xFF8899BB))),
                            const SizedBox(height: 24),
                            _buildStatsRow(isMobile),
                            const SizedBox(height: 24),
                            _buildQuickActionsGrid(isMobile),
                          ],
                        ),
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: isMobile ? _buildBottomNav() : null,
    );
  }

  Widget _buildStatsRow(bool isMobile) {
    final stats = [
      {'icon': Icons.calendar_today_rounded, 'label': 'Брони сегодня', 'value': '$_todayBookings', 'color': const Color(0xFFE63E6D)},
      {'icon': Icons.table_bar_rounded, 'label': 'Занято столов', 'value': '8/24', 'color': const Color(0xFF6366F1)},
      {'icon': Icons.attach_money_rounded, 'label': 'Выручка (день)', 'value': '${_todayRevenue.toStringAsFixed(0)} с', 'color': const Color(0xFF10B981)},
      {'icon': Icons.timer_rounded, 'label': 'Сред. чек', 'value': '1,200 с', 'color': const Color(0xFFF59E0B)},
    ];

    return Wrap(
      spacing: 16, runSpacing: 16,
      children: stats.map((s) => SizedBox(
        width: isMobile ? (MediaQuery.of(context).size.width - 48) / 2 : 200,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10)],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: (s['color'] as Color).withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                child: Icon(s['icon'] as IconData, color: s['color'] as Color, size: 20),
              ),
              const SizedBox(height: 12),
              Text(s['value'] as String, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E))),
              const SizedBox(height: 4),
              Text(s['label'] as String, style: const TextStyle(fontSize: 12, color: Color(0xFF8899BB))),
            ],
          ),
        ),
      )).toList(),
    );
  }

  Widget _buildQuickActionsGrid(bool isMobile) {
    final actions = [
      {'icon': Icons.table_bar_rounded, 'label': 'Схема зала', 'route': '/dashboard/layout', 'color': const Color(0xFFE63E6D)},
      {'icon': Icons.restaurant_menu_rounded, 'label': 'Меню', 'route': '/dashboard/menu', 'color': const Color(0xFF6366F1)},
      {'icon': Icons.book_online_rounded, 'label': 'Бронирования', 'route': '/dashboard/bookings', 'color': const Color(0xFF0EA5E9)},
      {'icon': Icons.settings_rounded, 'label': 'Настройки', 'route': '/dashboard/profile', 'color': const Color(0xFFF59E0B)},
      {'icon': Icons.analytics_rounded, 'label': 'Аналитика', 'route': '/dashboard/analytics', 'color': const Color(0xFF10B981)},
      {'icon': Icons.people_rounded, 'label': 'Персонал', 'route': '/dashboard/staff', 'color': const Color(0xFF8B5CF6)},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Быстрые действия', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E))),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12, runSpacing: 12,
          children: actions.map((a) => GestureDetector(
            onTap: () => context.go(a['route'] as String),
            child: Container(
              width: isMobile ? (MediaQuery.of(context).size.width - 44) / 2 : 170,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade100),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: (a['color'] as Color).withOpacity(0.1), borderRadius: BorderRadius.circular(14)),
                    child: Icon(a['icon'] as IconData, color: a['color'] as Color, size: 28),
                  ),
                  const SizedBox(height: 10),
                  Text(a['label'] as String, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF1A1A2E))),
                ],
              ),
            ),
          )).toList(),
        ),
      ],
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: 240,
      color: const Color(0xFF0F0A1A),
      child: Column(
        children: [
          const SizedBox(height: 32),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: const Color(0xFFE63E6D), borderRadius: BorderRadius.circular(8)),
              child: const Icon(Icons.restaurant_rounded, color: Colors.white, size: 18)),
            const SizedBox(width: 8),
            const Text('РЕСТОРАН', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14, letterSpacing: 2)),
          ]),
          const SizedBox(height: 40),
          _sideItem(Icons.dashboard_rounded, 'ОБЗОР', '/dashboard/restaurant', true),
          const Padding(padding: EdgeInsets.symmetric(horizontal: 24, vertical: 10), child: Text('УПРАВЛЕНИЕ', style: TextStyle(color: Colors.white24, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.2))),
          _sideItem(Icons.table_bar_rounded, 'Схема залов', '/dashboard/layout', false),
          _sideItem(Icons.restaurant_menu_rounded, 'Цифровое меню', '/dashboard/menu', false),
          _sideItem(Icons.history_rounded, 'Журнал броней', '/dashboard/bookings', false),
          
          const Padding(padding: EdgeInsets.symmetric(horizontal: 24, vertical: 10), child: Text('КЛИЕНТЫ', style: TextStyle(color: Colors.white24, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.2))),
          _sideItem(Icons.people_rounded, 'База гостей', '/dashboard/staff', false),
          _sideItem(Icons.reviews_rounded, 'Отзывы', '/dashboard/analytics', false),

          const Padding(padding: EdgeInsets.symmetric(horizontal: 24, vertical: 10), child: Text('БИЗНЕС', style: TextStyle(color: Colors.white24, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.2))),
          _sideItem(Icons.analytics_rounded, 'Аналитика', '/dashboard/analytics', false),
          _sideItem(Icons.schedule_rounded, 'График смен', '/dashboard/staff', false),
          _sideItem(Icons.settings_rounded, 'Настройки', '/dashboard/profile', false),
          const Spacer(),
          _sideItem(Icons.logout_rounded, 'Выйти', '/login', false),
          const SizedBox(height: 20),
        ],
      ),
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
        decoration: BoxDecoration(
          color: active ? const Color(0xFFE63E6D).withOpacity(0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(children: [
          Icon(icon, size: 18, color: active ? const Color(0xFFE63E6D) : Colors.white38),
          const SizedBox(width: 12),
          Text(label, style: TextStyle(color: active ? Colors.white : Colors.white54, fontSize: 13, fontWeight: active ? FontWeight.bold : FontWeight.normal)),
        ]),
      ),
    );
  }

  Widget _buildTopBar(bool isMobile) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 32, vertical: 16),
      color: Colors.white,
      child: Row(children: [
        if (isMobile) IconButton(icon: const Icon(Icons.menu_rounded), onPressed: () {}),
        const Icon(Icons.restaurant_rounded, color: Color(0xFFE63E6D), size: 22),
        const SizedBox(width: 8),
        Text(_businessName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1A1A2E))),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(color: const Color(0xFF10B981).withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
          child: const Row(children: [
            Icon(Icons.circle, size: 8, color: Color(0xFF10B981)),
            SizedBox(width: 6),
            Text('Онлайн', style: TextStyle(color: Color(0xFF10B981), fontSize: 12, fontWeight: FontWeight.bold)),
          ]),
        ),
        const SizedBox(width: 16),
        IconButton(
          onPressed: () => context.go('/dashboard/notifications'),
          icon: const Icon(Icons.notifications_none_rounded, color: Color(0xFF8899BB)),
        ),
      ]),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      height: 60,
      decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 10)]),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
        IconButton(onPressed: () {}, icon: const Icon(Icons.dashboard_rounded, color: Color(0xFFE63E6D)), tooltip: 'Дашборд'),
        IconButton(onPressed: () => context.go('/dashboard/bookings'), icon: const Icon(Icons.book_online_rounded, color: Color(0xFF8899BB)), tooltip: 'Брони'),
        IconButton(onPressed: () => context.go('/dashboard/menu'), icon: const Icon(Icons.restaurant_menu_rounded, color: Color(0xFF8899BB)), tooltip: 'Меню'),
        IconButton(onPressed: () => context.go('/dashboard/layout'), icon: const Icon(Icons.table_bar_rounded, color: Color(0xFF8899BB)), tooltip: 'Зал'),
        IconButton(onPressed: () => context.go('/dashboard/profile'), icon: const Icon(Icons.settings_rounded, color: Color(0xFF8899BB)), tooltip: 'Настройки'),
      ]),
    );
  }
}
