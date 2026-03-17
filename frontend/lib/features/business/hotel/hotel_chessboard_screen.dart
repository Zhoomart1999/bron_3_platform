import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class HotelChessboardScreen extends StatefulWidget {
  const HotelChessboardScreen({super.key});

  @override
  State<HotelChessboardScreen> createState() => _HotelChessboardScreenState();
}

class _HotelChessboardScreenState extends State<HotelChessboardScreen> {
  final DateTime _viewDate = DateTime.now();
  final ScrollController _horizontalScroll = ScrollController();
  final ScrollController _verticalScroll = ScrollController();

  final List<String> _roomTypes = ['Standard', 'Deluxe', 'Suites'];
  final List<Map<String, dynamic>> _rooms = [
    {'id': '101', 'type': 'Standard', 'status': 'Occupied'},
    {'id': '102', 'type': 'Standard', 'status': 'Cleaning'},
    {'id': '103', 'type': 'Standard', 'status': 'Free'},
    {'id': '201', 'type': 'Deluxe', 'status': 'Occupied'},
    {'id': '202', 'type': 'Deluxe', 'status': 'Free'},
    {'id': '301', 'type': 'Suites', 'status': 'Occupied'},
  ];

  final List<Map<String, dynamic>> _bookings = [
    {'roomId': '101', 'start': 0, 'days': 3, 'guest': 'Сергей И.', 'color': Colors.blue},
    {'roomId': '201', 'start': 1, 'days': 5, 'guest': 'Марина Ш.', 'color': Colors.purple},
    {'roomId': '301', 'start': 3, 'days': 2, 'guest': 'VIP Гость', 'color': Colors.amber},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121217),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E24),
        title: const Text('Шахматка (Календарь броней)', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.refresh_rounded)),
          IconButton(onPressed: () {}, icon: const Icon(Icons.filter_list_rounded)),
          const SizedBox(width: 8),
          ElevatedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('Новая бронь'),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE63E6D), foregroundColor: Colors.white),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Column(
        children: [
          _buildTimelineHeader(),
          Expanded(
            child: Row(
              children: [
                _buildRoomSidebar(),
                Expanded(child: _buildMainGrid()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineHeader() {
    return Container(
      height: 64,
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E24),
        border: Border(bottom: BorderSide(color: Colors.white.withOpacity(0.05))),
      ),
      child: Row(
        children: [
          Container(width: 120, alignment: Alignment.center, child: const Text('НОМЕРА', style: TextStyle(color: Colors.white24, fontWeight: FontWeight.bold, fontSize: 10))),
          Expanded(
            child: ListView.builder(
              controller: _horizontalScroll,
              scrollDirection: Axis.horizontal,
              itemCount: 30,
              itemBuilder: (context, i) {
                final date = _viewDate.add(Duration(days: i));
                final isToday = i == 0;
                return Container(
                  width: 80,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    border: Border(left: BorderSide(color: Colors.white.withOpacity(0.05))),
                    color: isToday ? const Color(0xFFE63E6D).withOpacity(0.1) : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(DateFormat('EEE').format(date).toUpperCase(), style: TextStyle(color: isToday ? const Color(0xFFE63E6D) : Colors.white24, fontSize: 10, fontWeight: FontWeight.bold)),
                      Text('${date.day}', style: TextStyle(color: isToday ? const Color(0xFFE63E6D) : Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoomSidebar() {
    return SizedBox(
      width: 120,
      child: ListView.builder(
        controller: _verticalScroll,
        itemCount: _rooms.length,
        itemBuilder: (context, i) {
          final room = _rooms[i];
          return Container(
            height: 70,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: Colors.white.withOpacity(0.05)), right: BorderSide(color: Colors.white.withOpacity(0.05))),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(room['id'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                Text(room['type'], style: const TextStyle(color: Colors.white24, fontSize: 10)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildMainGrid() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      controller: _horizontalScroll,
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: 30 * 80.0),
        child: Stack(
          children: [
            // Grid background
            Row(
              children: List.generate(30, (index) => const GridLine()),
            ),
            // Bookings overlay
            ..._bookings.map((b) => _buildBookingBar(b)),
            // Interactive layer (Click to book)
            ...List.generate(_rooms.length, (row) => 
                Positioned(
                  top: row * 70.0,
                  left: 0,
                  right: 0,
                  height: 70,
                  child: Row(
                    children: List.generate(30, (col) => 
                      GestureDetector(
                        onTap: () => _handleCellTap(row, col),
                        child: Container(
                          width: 80,
                          height: 70,
                          color: Colors.transparent,
                        ),
                      )
                    ),
                  ),
                )
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookingBar(Map<String, dynamic> b) {
    final roomIndex = _rooms.indexWhere((r) => r['id'] == b['roomId']);
    if (roomIndex == -1) return const SizedBox.shrink();

    return Positioned(
      left: b['start'] * 80.0 + 4,
      top: roomIndex * 70.0 + 8,
      width: b['days'] * 80.0 - 8,
      height: 54,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [(b['color'] as Color), (b['color'] as Color).withOpacity(0.7)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: (b['color'] as Color).withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(b['guest'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13, overflow: TextOverflow.ellipsis)),
            Text('${b['days']} ночи', style: const TextStyle(color: Colors.white70, fontSize: 10)),
          ],
        ),
      ),
    );
  }

  void _handleCellTap(int row, int col) {
    setState(() {
      _bookings.add({
        'roomId': _rooms[row]['id'],
        'start': col,
        'days': 2,
        'guest': 'Новая бронь',
        'color': const Color(0xFFE63E6D),
      });
    });
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Бронь добавлена на Шахматку')));
  }
}

class GridLine extends StatelessWidget {
  const GridLine({super.key});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 80,
      decoration: BoxDecoration(
        border: Border(left: BorderSide(color: Colors.white.withOpacity(0.05))),
      ),
    );
  }
}
