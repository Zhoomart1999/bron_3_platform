import 'package:flutter/material.dart';
import '../../core/api_client.dart';

enum _BookingStatus { pending, confirmed, cancelled, occupied }

extension _StatusExt on _BookingStatus {
  String get label => ['Ожидание', 'Подтверждена', 'Отменена', 'Занят'][index];
  Color get color => [
    const Color(0xFFF59E0B),
    const Color(0xFF10B981),
    const Color(0xFFEF4444),
    const Color(0xFF3B82F6),
  ][index];
  IconData get icon => [
    Icons.hourglass_empty_rounded,
    Icons.check_circle_rounded,
    Icons.cancel_rounded,
    Icons.table_restaurant_rounded,
  ][index];
  String get apiValue => ['PENDING', 'CONFIRMED', 'CANCELLED', 'OCCUPIED'][index];
}

class _Booking {
  final String id;
  final String clientName;
  final String clientEmail;
  final String tableName;
  final String date;
  final String time;
  final int guests;
  _BookingStatus status;
  final String? note;

  _Booking({
    required this.id,
    required this.clientName,
    required this.clientEmail,
    required this.tableName,
    required this.date,
    required this.time,
    required this.guests,
    required this.status,
    this.note,
  });

  factory _Booking.fromJson(Map<String, dynamic> json) {
    final statusStr = json['status'] as String? ?? 'PENDING';
    _BookingStatus status;
    switch (statusStr) {
      case 'CONFIRMED': status = _BookingStatus.confirmed; break;
      case 'CANCELLED': status = _BookingStatus.cancelled; break;
      case 'OCCUPIED': status = _BookingStatus.occupied; break;
      default: status = _BookingStatus.pending;
    }
    final user = json['user'] as Map<String, dynamic>? ?? {};
    return _Booking(
      id: json['id'] ?? '',
      clientName: user['name'] ?? 'Гость',
      clientEmail: user['email'] ?? '',
      tableName: json['tableName'] ?? 'Стол',
      date: json['date'] != null ? _formatDate(json['date'] as String) : '',
      time: json['time'] ?? '',
      guests: json['guests'] ?? 1,
      status: status,
    );
  }

  static String _formatDate(String iso) {
    try {
      final dt = DateTime.parse(iso);
      return '${dt.day.toString().padLeft(2, '0')}.${dt.month.toString().padLeft(2, '0')}.${dt.year}';
    } catch (_) { return iso; }
  }
}

class BookingBoardScreen extends StatefulWidget {
  const BookingBoardScreen({super.key});
  @override
  State<BookingBoardScreen> createState() => _BookingBoardScreenState();
}

class _BookingBoardScreenState extends State<BookingBoardScreen> {
  List<_Booking> _bookings = [];
  bool _isLoading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _fetchBookings();
  }

  Future<void> _fetchBookings() async {
    try {
      final response = await ApiClient.instance.get('/bookings/my-business');
      if (response.data is List) {
        setState(() {
          _bookings = (response.data as List).map((j) => _Booking.fromJson(j as Map<String, dynamic>)).toList();
        });
      }
    } catch (e) {
      debugPrint('Fetch bookings error: $e');
      // Use mock data for demonstration
      setState(() {
        _bookings = [
          _Booking(id: '1', clientName: 'Айбек Маматов', clientEmail: 'aibek@gmail.com', tableName: 'VIP-1', date: '12.03.2026', time: '19:00', guests: 4, status: _BookingStatus.pending),
          _Booking(id: '2', clientName: 'Зарина Асанова', clientEmail: 'zarina@gmail.com', tableName: 'T3', date: '12.03.2026', time: '20:00', guests: 2, status: _BookingStatus.confirmed),
          _Booking(id: '3', clientName: 'Бакыт Жумабеков', clientEmail: 'bakyt@gmail.com', tableName: 'Балкон B1', date: '13.03.2026', time: '18:30', guests: 6, status: _BookingStatus.confirmed),
          _Booking(id: '4', clientName: 'Нурайым Токтосунова', clientEmail: 'nuray@gmail.com', tableName: 'Терраса T1', date: '13.03.2026', time: '21:00', guests: 3, status: _BookingStatus.pending),
          _Booking(id: '5', clientName: 'Эрлан Сатыбеков', clientEmail: 'erlan@gmail.com', tableName: 'T2', date: '11.03.2026', time: '19:30', guests: 5, status: _BookingStatus.occupied),
          _Booking(id: '6', clientName: 'Гүлзат Эркебаева', clientEmail: 'gulzat@gmail.com', tableName: 'T4', date: '10.03.2026', time: '20:30', guests: 2, status: _BookingStatus.cancelled),
          _Booking(id: '7', clientName: 'Тилек Кожобеков', clientEmail: 'tilek@gmail.com', tableName: 'VIP-2', date: '14.03.2026', time: '19:00', guests: 8, status: _BookingStatus.pending),
        ];
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _updateStatus(String bookingId, _BookingStatus newStatus) async {
    try {
      await ApiClient.instance.patch('/bookings/$bookingId/status', data: {'status': newStatus.apiValue});
    } catch (e) {
      debugPrint('Update status error: $e');
    }
  }

  List<_Booking> _getByStatus(_BookingStatus status) {
    final q = _searchQuery.toLowerCase();
    return _bookings.where((b) {
      if (b.status != status) return false;
      if (_searchQuery.isEmpty) return true;
      return b.clientName.toLowerCase().contains(q) ||
          b.tableName.toLowerCase().contains(q) ||
          b.clientEmail.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5),
      body: Row(
        children: [
          // Dark Sidebar
          Container(
            width: 260,
            decoration: const BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF1A1A2E), Color(0xFF16213E)]),
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 40, 24, 32),
                  child: Row(children: [
                    Container(
                      width: 40, height: 40,
                      decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFFE63E6D), Color(0xFFB02B52)]), borderRadius: BorderRadius.circular(12)),
                      child: const Icon(Icons.view_kanban_rounded, color: Colors.white, size: 22),
                    ),
                    const SizedBox(width: 12),
                    const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Бронирования', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                      Text('Управление заявками', style: TextStyle(color: Color(0xFF8899BB), fontSize: 11)),
                    ]),
                  ]),
                ),
                // Summary
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('СВОДКА', style: TextStyle(color: Color(0xFF8899BB), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                      const SizedBox(height: 12),
                      ..._BookingStatus.values.map((s) {
                        final count = _bookings.where((b) => b.status == s).length;
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            color: s.color.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: s.color.withOpacity(0.2)),
                          ),
                          child: Row(children: [
                            Icon(s.icon, color: s.color, size: 16),
                            const SizedBox(width: 10),
                            Expanded(child: Text(s.label, style: TextStyle(color: s.color, fontWeight: FontWeight.w500, fontSize: 12))),
                            Container(
                              width: 24, height: 24,
                              decoration: BoxDecoration(color: s.color, shape: BoxShape.circle),
                              child: Center(child: Text('$count', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11))),
                            ),
                          ]),
                        );
                      }),
                    ],
                  ),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      // Quick Actions
                      InkWell(
                        onTap: _fetchBookings,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                          decoration: BoxDecoration(color: Colors.white.withOpacity(0.08), borderRadius: BorderRadius.circular(12)),
                          child: const Row(children: [
                            Icon(Icons.refresh_rounded, color: Color(0xFFE63E6D), size: 18),
                            SizedBox(width: 10),
                            Text('Обновить', style: TextStyle(color: Colors.white, fontSize: 13)),
                          ]),
                        ),
                      ),
                      InkWell(
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), borderRadius: BorderRadius.circular(12)),
                          child: const Row(children: [
                            Icon(Icons.arrow_back_rounded, color: Color(0xFF8899BB), size: 18),
                            SizedBox(width: 10),
                            Text('Назад в дашборд', style: TextStyle(color: Color(0xFF8899BB), fontSize: 13)),
                          ]),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Main Kanban Board
          Expanded(
            child: Column(
              children: [
                // Top Bar with search
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                  color: Colors.white,
                  child: Row(
                    children: [
                      const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Канбан-доска бронирований', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E))),
                        Text('Перетащите карточку для смены статуса', style: TextStyle(color: Color(0xFF8899BB), fontSize: 13)),
                      ]),
                      const SizedBox(width: 24),
                      Expanded(
                        child: TextField(
                          onChanged: (v) => setState(() => _searchQuery = v),
                          decoration: InputDecoration(
                            hintText: 'Поиск по клиенту или столику...',
                            prefixIcon: const Icon(Icons.search_rounded, size: 18, color: Color(0xFF8899BB)),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
                            filled: true, fillColor: const Color(0xFFF0F2F5),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Text('Итого: ${_bookings.length}', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E))),
                    ],
                  ),
                ),

                // Kanban Columns
                Expanded(
                  child: _isLoading
                      ? const Center(child: CircularProgressIndicator(color: Color(0xFFE63E6D)))
                      : Padding(
                          padding: const EdgeInsets.all(20),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: _BookingStatus.values.map((status) => Expanded(
                              child: _buildColumn(status),
                            )).toList(),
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

  Widget _buildColumn(_BookingStatus status) {
    final items = _getByStatus(status);

    return DragTarget<_Booking>(
      onAcceptWithDetails: (details) {
        final booking = details.data;
        if (booking.status != status) {
          setState(() => booking.status = status);
          _updateStatus(booking.id, status);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Row(children: [
              Icon(status.icon, color: Colors.white, size: 16),
              const SizedBox(width: 8),
              Text('${booking.clientName} → ${status.label}'),
            ]),
            backgroundColor: status.color,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            duration: const Duration(seconds: 2),
          ));
        }
      },
      builder: (context, candidateData, rejectedData) {
        final isHovering = candidateData.isNotEmpty;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: isHovering ? status.color.withOpacity(0.08) : const Color(0xFFEAECF0),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isHovering ? status.color.withOpacity(0.5) : Colors.transparent,
              width: 2,
            ),
          ),
          child: Column(
            children: [
              // Column Header
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                child: Row(children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: status.color.withOpacity(0.12), borderRadius: BorderRadius.circular(10)),
                    child: Icon(status.icon, color: status.color, size: 16),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(status.label, style: TextStyle(fontWeight: FontWeight.bold, color: status.color, fontSize: 14))),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: status.color.withOpacity(0.12), borderRadius: BorderRadius.circular(20)),
                    child: Text('${items.length}', style: TextStyle(fontWeight: FontWeight.bold, color: status.color, fontSize: 12)),
                  ),
                ]),
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),

              // Cards
              Expanded(
                child: items.isEmpty
                    ? Center(
                        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Icon(status.icon, color: Colors.grey.shade300, size: 36),
                          const SizedBox(height: 10),
                          Text('Нет броней', style: TextStyle(color: Colors.grey.shade400, fontSize: 13)),
                          const SizedBox(height: 6),
                          Text('Сюда войдут \n«${status.label}»', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.shade300, fontSize: 11)),
                        ]),
                      )
                    : ListView(
                        padding: const EdgeInsets.all(12),
                        children: items.map((b) => _buildCard(b, status)).toList(),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCard(_Booking booking, _BookingStatus status) {
    return Draggable<_Booking>(
      data: booking,
      feedback: Material(
        elevation: 8,
        borderRadius: BorderRadius.circular(16),
        color: Colors.white,
        child: SizedBox(width: 220, child: _buildCardContent(booking, status, feedback: true)),
      ),
      childWhenDragging: Opacity(opacity: 0.3, child: _buildCardContent(booking, status)),
      child: _buildCardContent(booking, status),
    );
  }

  Widget _buildCardContent(_Booking booking, _BookingStatus status, {bool feedback = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: feedback
            ? [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 20, offset: const Offset(0, 8))]
            : [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))],
        border: Border.all(color: status.color.withOpacity(0.15), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [status.color, status.color.withOpacity(0.7)]),
                shape: BoxShape.circle,
              ),
              child: Center(child: Text(booking.clientName[0].toUpperCase(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14))),
            ),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(booking.clientName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF1A1A2E))),
              Text(booking.clientEmail, style: const TextStyle(color: Color(0xFF8899BB), fontSize: 10), overflow: TextOverflow.ellipsis),
            ])),
            // Drag handle
            Icon(Icons.drag_indicator_rounded, color: Colors.grey.shade300, size: 20),
          ]),
          const SizedBox(height: 12),
          const Divider(height: 1, color: Color(0xFFF0F2F5)),
          const SizedBox(height: 12),
          Row(children: [
            _buildInfoChip(Icons.table_restaurant_rounded, booking.tableName, const Color(0xFF3B82F6)),
            const SizedBox(width: 8),
            _buildInfoChip(Icons.people_rounded, '${booking.guests} гост.', const Color(0xFF8B5CF6)),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            _buildInfoChip(Icons.calendar_today_rounded, booking.date, const Color(0xFF8899BB)),
            const SizedBox(width: 8),
            _buildInfoChip(Icons.access_time_rounded, booking.time, const Color(0xFF8899BB)),
          ]),
          if (!feedback) ...[
            const SizedBox(height: 12),
            // Quick action buttons
            Row(children: [
              if (status != _BookingStatus.confirmed)
                Expanded(child: GestureDetector(
                  onTap: () {
                    setState(() => booking.status = _BookingStatus.confirmed);
                    _updateStatus(booking.id, _BookingStatus.confirmed);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(color: Colors.green.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                    child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(Icons.check_rounded, color: Colors.green, size: 14),
                      SizedBox(width: 4),
                      Text('Принять', style: TextStyle(color: Colors.green, fontSize: 11, fontWeight: FontWeight.bold)),
                    ]),
                  ),
                )),
              if (status != _BookingStatus.confirmed) const SizedBox(width: 8),
              if (status != _BookingStatus.cancelled)
                Expanded(child: GestureDetector(
                  onTap: () {
                    setState(() => booking.status = _BookingStatus.cancelled);
                    _updateStatus(booking.id, _BookingStatus.cancelled);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(color: Colors.red.withOpacity(0.08), borderRadius: BorderRadius.circular(10)),
                    child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(Icons.close_rounded, color: Colors.red, size: 14),
                      SizedBox(width: 4),
                      Text('Отменить', style: TextStyle(color: Colors.red, fontSize: 11, fontWeight: FontWeight.bold)),
                    ]),
                  ),
                )),
            ]),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(color: color.withOpacity(0.07), borderRadius: BorderRadius.circular(8)),
        child: Row(children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Expanded(child: Text(label, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis)),
        ]),
      ),
    );
  }
}
