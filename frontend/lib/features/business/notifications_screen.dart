import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/api_client.dart';

class BusinessNotificationsScreen extends StatefulWidget {
  const BusinessNotificationsScreen({super.key});

  @override
  State<BusinessNotificationsScreen> createState() => _BusinessNotificationsScreenState();
}

class _BusinessNotificationsScreenState extends State<BusinessNotificationsScreen> {
  bool _isLoading = true;
  String _filter = 'Все';
  List<Map<String, dynamic>> _notifications = [
    {
      'id': '1',
      'type': 'booking',
      'title': 'Новое бронирование #482',
      'body': 'VIP Столик на 4 чел. Сегодня 19:30',
      'time': '5 мин назад',
      'isRead': false,
    },
    {
      'id': '2',
      'type': 'payment',
      'title': 'Оплата получена',
      'body': 'Бронь #481 оплачена через MBANK (2500 SOM)',
      'time': '15 мин назад',
      'isRead': true,
    },
    {
      'id': '3',
      'type': 'system',
      'title': 'Обновление системы',
      'body': 'Добавлены новые функции в редактор зала.',
      'time': '2 часа назад',
      'isRead': true,
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    // Mock loading delay
    await Future.delayed(const Duration(seconds: 1));
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121217),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E24),
        title: const Text('Уведомления', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          TextButton(
            onPressed: () => setState(() { for (var n in _notifications) n['isRead'] = true; }),
            child: const Text('Прочитать все', style: TextStyle(color: Color(0xFFE63E6D))),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          _buildFilters(),
          Expanded(
            child: _isLoading 
              ? const Center(child: CircularProgressIndicator(color: Color(0xFFE63E6D)))
              : _notifications.isEmpty 
                  ? _buildEmptyState()
                  : _buildNotificationsList(),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    final filters = ['Все', 'Бронирования', 'Оплаты', 'Система'];
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        itemBuilder: (context, i) {
          final isSelected = _filter == filters[i];
          return Padding(
            padding: const EdgeInsets.all(8.0),
            child: ChoiceChip(
              label: Text(filters[i]),
              selected: isSelected,
              onSelected: (v) => setState(() => _filter = filters[i]),
              selectedColor: const Color(0xFFE63E6D),
              labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.white38, fontWeight: FontWeight.bold, fontSize: 12),
              backgroundColor: Colors.white.withOpacity(0.05),
              side: BorderSide.none,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
          );
        },
      ),
    );
  }

  Widget _buildNotificationsList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _notifications.length,
      itemBuilder: (context, i) {
        final n = _notifications[i];
        final isRead = n['isRead'] as bool;
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Container(
            decoration: BoxDecoration(
              color: isRead ? Colors.white.withOpacity(0.02) : Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: isRead ? Colors.white.withOpacity(0.05) : const Color(0xFFE63E6D).withOpacity(0.3)),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => setState(() => n['isRead'] = true),
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildIcon(n['type']),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(n['title'], style: TextStyle(color: isRead ? Colors.white70 : Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                                Text(n['time'], style: const TextStyle(color: Colors.white24, fontSize: 11)),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(n['body'], style: TextStyle(color: isRead ? Colors.white38 : Colors.white60, fontSize: 13)),
                          ],
                        ),
                      ),
                      if (!isRead)
                        Container(margin: const EdgeInsets.only(left: 10, top: 2), width: 8, height: 8, decoration: const BoxDecoration(color: Color(0xFFE63E6D), shape: BoxShape.circle)),
                    ],
                  ),
                ),
              ),
            ),
          ).animate().fadeIn(delay: (i * 50).ms).slideX(begin: 0.1),
        );
      },
    );
  }

  Widget _buildIcon(String type) {
    IconData icon;
    Color color;
    switch (type) {
      case 'booking': icon = Icons.book_online_rounded; color = const Color(0xFF3B82F6); break;
      case 'payment': icon = Icons.payments_rounded; color = const Color(0xFF10B981); break;
      default: icon = Icons.info_rounded; color = const Color(0xFFF59E0B);
    }
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
      child: Icon(icon, color: color, size: 22),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.notifications_none_rounded, size: 80, color: Colors.white.withOpacity(0.05)),
          const SizedBox(height: 24),
          const Text('Уведомлений пока нет', style: TextStyle(color: Colors.white38, fontSize: 16)),
        ],
      ),
    );
  }
}
