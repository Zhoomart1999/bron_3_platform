import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/api_client.dart';
import '../auth/auth_provider.dart';
import 'package:provider/provider.dart';

class BusinessDashboardScreen extends StatefulWidget {
  const BusinessDashboardScreen({super.key});

  @override
  State<BusinessDashboardScreen> createState() => _BusinessDashboardScreenState();
}

class _BusinessDashboardScreenState extends State<BusinessDashboardScreen> {
  int _selectedNavIndex = 0;
  Map<String, dynamic>? _businessData;
  Map<String, dynamic>? _stats;
  bool _isLoading = true;

  final List<_NavItem> _navItems = [
    _NavItem(icon: Icons.dashboard_rounded, label: 'Дашборд'),
    _NavItem(icon: Icons.book_online_rounded, label: 'Бронирования', route: '/dashboard/bookings'),
    _NavItem(icon: Icons.bar_chart_rounded, label: 'Аналитика', route: '/dashboard/analytics'),
    _NavItem(icon: Icons.restaurant_menu_rounded, label: 'Меню', route: '/dashboard/menu'),
    _NavItem(icon: Icons.calendar_today_rounded, label: 'Сеансы', route: '/dashboard/sessions'),
    _NavItem(icon: Icons.table_bar_rounded, label: 'Схема зала', route: '/dashboard/layout'),
    _NavItem(icon: Icons.people_rounded, label: 'Сотрудники', route: '/dashboard/staff'),
    _NavItem(icon: Icons.store_rounded, label: 'Профиль', route: '/dashboard/profile'),
    _NavItem(icon: Icons.diamond_rounded, label: 'Тарифы 💎', route: '/dashboard/plans'),
  ];

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    try {
      final res = await ApiClient.instance.get('/business/my');
      final statRes = await ApiClient.instance.get('/analytics/dashboard-summary');
      if (mounted) {
        setState(() {
          _businessData = res.data;
          _stats = statRes.data;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _handleLogout(BuildContext context) async {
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
    
    if (confirmed == true && mounted) {
      try {
        final auth = Provider.of<AuthProvider>(this.context, listen: false);
        await auth.logout();
        if (mounted) {
           context.go('/login');
        }
      } catch (e) {
        debugPrint('Logout error: $e');
        if (mounted) context.go('/login');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5),
      body: Row(
        children: [
          // ======= DARK SIDEBAR =======
          Container(
            width: 260,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF1A1A2E), Color(0xFF16213E)],
              ),
            ),
            child: Column(
              children: [
                // Logo
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 40, 24, 32),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFE63E6D), Color(0xFFB02B52)],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.bookmark_rounded, color: Colors.white, size: 22),
                      ),
                      const SizedBox(width: 12),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Reserve', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 0.5)),
                          Text('Seat.kg', style: TextStyle(color: Color(0xFFE63E6D), fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 0.5)),
                        ],
                      ),
                    ],
                  ),
                ),
                // Business type badge
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.07),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.restaurant_rounded, color: Color(0xFFE63E6D), size: 18),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_businessData?['name'] ?? 'Загрузка...', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
                              Text('Активный аккаунт', style: TextStyle(color: Color(0xFF8899BB), fontSize: 11)),
                            ],
                          ),
                        ),
                        const Icon(Icons.keyboard_arrow_down, color: Color(0xFF8899BB), size: 18),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                // Nav Section label
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text('УПРАВЛЕНИЕ', style: TextStyle(color: Color(0xFF8899BB), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                  ),
                ),
                const SizedBox(height: 12),
                // Nav items
                ...List.generate(_navItems.length, (i) => _buildNavItem(context, i)),
                const Spacer(),
                // Bottom section
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white.withOpacity(0.08)),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: const Color(0xFFE63E6D).withOpacity(0.2),
                          child: const Text('А', style: TextStyle(color: Color(0xFFE63E6D), fontWeight: FontWeight.bold)),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Алдияр Б.', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                              Text('Владелец', style: TextStyle(color: Color(0xFF8899BB), fontSize: 11)),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => _handleLogout(context),
                          icon: Icon(Icons.logout, color: const Color(0xFF8899BB).withOpacity(0.7), size: 18),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ======= MAIN CONTENT =======
          Expanded(
            child: Column(
              children: [
                // Top Bar
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
                  color: Colors.white,
                  child: Row(
                    children: [
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Добро пожаловать! 👋', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E))),
                          SizedBox(height: 4),
                          Text('Вот что происходит сегодня в вашем заведении', style: TextStyle(color: Color(0xFF8899BB), fontSize: 14)),
                        ],
                      ),
                      const Spacer(),
                      // Date
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0F2F5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_today_rounded, size: 16, color: Color(0xFF8899BB)),
                            const SizedBox(width: 8),
                            Text('10 Марта 2026', style: TextStyle(fontWeight: FontWeight.w600, color: Colors.grey.shade700, fontSize: 13)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Notification bell
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(color: const Color(0xFFF0F2F5), borderRadius: BorderRadius.circular(12)),
                        child: const Icon(Icons.notifications_none_rounded, color: Color(0xFF1A1A2E)),
                      ),
                    ],
                  ),
                ),
                // Body
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Stats Row
                        Row(
                          children: [
                            Expanded(child: _buildStatCard('Бронирований сегодня', _stats?['todayBookings']?.toString() ?? '0', '+12%', Icons.book_online_rounded, const Color(0xFF3B82F6), const Color(0xFFDBEAFE))),
                            const SizedBox(width: 20),
                            Expanded(child: _buildStatCard('Выручка за месяц', '${_stats?['monthlyRevenue'] ?? "0"} сом', '+8.5%', Icons.account_balance_wallet_rounded, const Color(0xFF10B981), const Color(0xFFD1FAE5))),
                            const SizedBox(width: 20),
                            Expanded(child: _buildStatCard('Гостей за неделю', _stats?['weeklyGuests']?.toString() ?? '0', '+5.2%', Icons.people_rounded, const Color(0xFF8B5CF6), const Color(0xFFEDE9FE))),
                            const SizedBox(width: 20),
                            Expanded(child: _buildStatCard('Рейтинг', '${_businessData?['rating'] ?? "0"} ★', '+0.2', Icons.star_rounded, const Color(0xFFF59E0B), const Color(0xFFFEF3C7))),
                          ],
                        ),
                        const SizedBox(height: 28),

                        // Quick Actions
                        const Text('Быстрые действия', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E))),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(child: _buildActionCard(context, 'Добавить бронь', 'Зарезервировать столик вручную', Icons.add_circle_rounded, const Color(0xFFE63E6D), '/dashboard/bookings')),
                            const SizedBox(width: 16),
                            Expanded(child: _buildActionCard(context, 'Редактор зала', 'Настройте расположение столиков', Icons.table_bar_rounded, const Color(0xFF3B82F6), '/dashboard/layout')),
                            const SizedBox(width: 16),
                            Expanded(child: _buildActionCard(context, 'Меню / Услуги', 'Обновите блюда и цены', Icons.restaurant_menu_rounded, const Color(0xFF10B981), '/dashboard/menu')),
                          ],
                        ),
                        const SizedBox(height: 28),

                        // Recent + Today's Plan
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Recent Bookings
                            Expanded(
                              flex: 3,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(24),
                                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 20, offset: const Offset(0, 4))],
                                ),
                                child: Column(
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.all(24),
                                      child: Row(
                                        children: [
                                          const Text('Последние бронирования', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E))),
                                          const Spacer(),
                                          TextButton(
                                            onPressed: () => context.go('/dashboard/bookings'),
                                            child: const Text('Все →', style: TextStyle(color: Color(0xFFE63E6D))),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Divider(height: 1, color: Color(0xFFF0F2F5)),
                                    ..._buildRecentBookings(),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 20),
                            // Today's schedule
                            Expanded(
                              flex: 2,
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [Color(0xFFE63E6D), Color(0xFF8B2252)],
                                  ),
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                padding: const EdgeInsets.all(24),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Сегодня', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 4),
                                    const Text('10 Марта 2026', style: TextStyle(color: Colors.white70, fontSize: 12)),
                                    const SizedBox(height: 24),
                                    ..._buildTodayItems(),
                                    const SizedBox(height: 24),
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.15),
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: const Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text('Пиковые часы', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                          SizedBox(height: 8),
                                          Text('19:00 – 21:00', style: TextStyle(color: Colors.white70, fontSize: 13)),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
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

  Widget _buildNavItem(BuildContext context, int index) {
    final item = _navItems[index];
    final isSelected = _selectedNavIndex == index;
    return GestureDetector(
      onTap: () {
        setState(() => _selectedNavIndex = index);
        if (item.route != null) context.go(item.route!);
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        decoration: BoxDecoration(
          gradient: isSelected
              ? const LinearGradient(colors: [Color(0xFFE63E6D), Color(0xFFB02B52)])
              : null,
          color: isSelected ? null : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(item.icon, color: isSelected ? Colors.white : const Color(0xFF8899BB), size: 20),
            const SizedBox(width: 12),
            Text(
              item.label,
              style: TextStyle(
                color: isSelected ? Colors.white : const Color(0xFF8899BB),
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, String change, IconData icon, Color color, Color bgColor) {
    final isPositive = change.startsWith('+');
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(12)),
                child: Icon(icon, color: color, size: 22),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isPositive ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(change, style: TextStyle(
                  color: isPositive ? Colors.green : Colors.red,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                )),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(value, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E))),
          const SizedBox(height: 6),
          Text(title, style: const TextStyle(color: Color(0xFF8899BB), fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildActionCard(BuildContext context, String title, String subtitle, IconData icon, Color color, String route) {
    return InkWell(
      onTap: () => context.go(route),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: const Offset(0, 4))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 26),
            ),
            const SizedBox(height: 16),
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1A1A2E))),
            const SizedBox(height: 6),
            Text(subtitle, style: const TextStyle(color: Color(0xFF8899BB), fontSize: 12, height: 1.4)),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildRecentBookings() {
    final bookings = [
      {'name': 'Нурлан Асанов', 'table': 'Стол #4', 'time': '19:00', 'status': 'new', 'guests': '4 гостя'},
      {'name': 'Айгуль Бекова', 'table': 'Стол #7', 'time': '19:30', 'status': 'confirmed', 'guests': '2 гостя'},
      {'name': 'Тимур Исаков', 'table': 'VIP зал', 'time': '20:00', 'status': 'new', 'guests': '8 гостей'},
      {'name': 'Зарина Мамытова', 'table': 'Стол #2', 'time': '20:30', 'status': 'cancelled', 'guests': '3 гостя'},
    ];
    return bookings.map((b) {
      Color statusColor;
      String statusLabel;
      switch (b['status']) {
        case 'confirmed': statusColor = Colors.green; statusLabel = 'Подтверждена'; break;
        case 'cancelled': statusColor = Colors.red; statusLabel = 'Отменена'; break;
        default: statusColor = const Color(0xFF3B82F6); statusLabel = 'Новая';
      }
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        child: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: const Color(0xFFE63E6D).withOpacity(0.1),
              child: Text(
                b['name']![0],
                style: const TextStyle(color: Color(0xFFE63E6D), fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(b['name']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF1A1A2E))),
                  const SizedBox(height: 3),
                  Text('${b['table']} • ${b['time']} • ${b['guests']}', style: const TextStyle(color: Color(0xFF8899BB), fontSize: 12)),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
              child: Text(statusLabel, style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 11)),
            ),
          ],
        ),
      );
    }).toList();
  }

  List<Widget> _buildTodayItems() {
    final items = [
      {'time': '18:00', 'count': '3 брони'},
      {'time': '19:00', 'count': '7 броней'},
      {'time': '20:00', 'count': '5 броней'},
    ];
    return items.map((item) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
          ),
          const SizedBox(width: 12),
          Text(item['time']!, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
          const Spacer(),
          Text(item['count']!, style: const TextStyle(color: Colors.white70, fontSize: 13)),
        ],
      ),
    )).toList();
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  final String? route;
  _NavItem({required this.icon, required this.label, this.route});
}
