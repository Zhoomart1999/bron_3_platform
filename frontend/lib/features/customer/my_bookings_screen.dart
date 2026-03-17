import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/api_client.dart';
import 'package:intl/intl.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<dynamic> _activeBookings = [];
  List<dynamic> _pastBookings = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _fetchBookings();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _fetchBookings() async {
    try {
      final response = await ApiClient.instance.get('/bookings/my');
      if (response.data is List) {
        final allBookings = response.data as List;
        final now = DateTime.now();
        
        setState(() {
          _activeBookings = allBookings.where((b) {
            if (b['status'] == 'CANCELLED') return false;
            try {
              final bookingDate = DateFormat('yyyy-MM-dd').parse(b['date']);
              return bookingDate.isAfter(now.subtract(const Duration(days: 1)));
            } catch (e) {
              return true; // Keep if date is unparseable
            }
          }).toList();
          
          _pastBookings = allBookings.where((b) {
            if (b['status'] == 'CANCELLED') return true;
            try {
                final bookingDate = DateFormat('yyyy-MM-dd').parse(b['date']);
                return bookingDate.isBefore(now.subtract(const Duration(days: 1)));
            } catch (e) {
                return false;
            }
          }).toList();
        });
      }
    } catch (e) {
      debugPrint('Error fetching my bookings: $e');
    } finally {
      if (mounted) {
        setState(() { _isLoading = false; });
      }
    }
  }

  Widget _buildBookingCard(Map<String, dynamic> booking) {
    final statusMap = {
      'PENDING': {'label': 'Ожидание', 'color': Colors.orange},
      'CONFIRMED': {'label': 'Подтверждено', 'color': Colors.green},
      'CANCELLED': {'label': 'Отменено', 'color': Colors.red},
      'OCCUPIED': {'label': 'Завершено', 'color': Colors.blue},
    };

    final statusInfo = statusMap[booking['status']] ?? {'label': 'Неизвестно', 'color': Colors.grey};
    final business = booking['business'] ?? {};
    final businessName = business['name'] ?? 'Заведение';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ]
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  businessName,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: (statusInfo['color'] as Color).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  statusInfo['label'] as String,
                  style: TextStyle(color: statusInfo['color'] as Color, fontWeight: FontWeight.bold, fontSize: 12),
                ),
              )
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildInfoChip(Icons.calendar_today_rounded, booking['date'] ?? ''),
              const SizedBox(width: 12),
              _buildInfoChip(Icons.access_time_rounded, booking['time'] ?? ''),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildInfoChip(Icons.people_rounded, '${booking['guests']} чел.'),
              const SizedBox(width: 12),
              _buildInfoChip(Icons.table_restaurant_rounded, booking['tableName'] ?? 'Стол'),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey.shade600),
        const SizedBox(width: 6),
        Text(text, style: TextStyle(color: Colors.grey.shade800, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _buildList(List<dynamic> bookings) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: Color(0xFFE63E6D)));
    }
    
    if (bookings.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.receipt_long_rounded, size: 80, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            const Text('Список бронирований пуст', style: TextStyle(color: Colors.grey, fontSize: 18)),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go('/search'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE63E6D),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Забронировать стол', style: TextStyle(fontWeight: FontWeight.bold)),
            )
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: bookings.length,
      itemBuilder: (context, index) {
        return _buildBookingCard(bookings[index]);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.black87),
          onPressed: () => context.pop(),
        ),
        title: const Text('Мои бронирования', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
        bottom: TabBar(
          controller: _tabController,
          labelColor: const Color(0xFFE63E6D),
          unselectedLabelColor: Colors.grey,
          indicatorColor: const Color(0xFFE63E6D),
          tabs: const [
            Tab(text: 'Активные'),
            Tab(text: 'История'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildList(_activeBookings),
          _buildList(_pastBookings),
        ],
      ),
    );
  }
}
