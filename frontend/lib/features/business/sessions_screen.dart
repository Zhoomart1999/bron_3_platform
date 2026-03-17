import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../core/api_client.dart';

class SessionsScreen extends StatefulWidget {
  const SessionsScreen({super.key});

  @override
  State<SessionsScreen> createState() => _SessionsScreenState();
}

class _SessionsScreenState extends State<SessionsScreen> {
  bool _isLoading = true;
  List<dynamic> _sessions = [];
  List<dynamic> _halls = [];

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() => _isLoading = true);
    try {
      final businessId = await ApiClient.getBusinessId();
      final hallsRes = await ApiClient.instance.get('/hall/my-business');
      final sessionsRes = await ApiClient.instance.get('/events?businessId=$businessId');
      
      setState(() {
        _halls = hallsRes.data;
        _sessions = sessionsRes.data;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error fetching sessions: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showAddSessionDialog() {
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final qtyCtrl = TextEditingController(text: '100');
    final trailerCtrl = TextEditingController(); // Added for the user request
    DateTime selectedDate = DateTime.now().add(const Duration(days: 1));
    String? selectedHallId = _halls.isNotEmpty ? _halls[0]['id'] : null;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => Container(
          decoration: const BoxDecoration(color: Color(0xFF1E1E24), borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom + 32, top: 20, left: 24, right: 24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(10)))),
                const SizedBox(height: 32),
                const Text('Новый сеанс', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                const SizedBox(height: 32),
                _buildPremiumField('Название мероприятия', nameCtrl, Icons.movie_filter_rounded),
                const SizedBox(height: 20),
                _buildPremiumField('Описание', descCtrl, Icons.description_rounded),
                const SizedBox(height: 20),
                Row(children: [
                   Expanded(child: _buildPremiumField('Цена билета', priceCtrl, Icons.payments_rounded, isNumber: true)),
                   const SizedBox(width: 20),
                   Expanded(child: _buildPremiumField('Кол-во мест', qtyCtrl, Icons.chair_rounded, isNumber: true)),
                ]),
                const SizedBox(height: 20),
                _buildPremiumField('Ссылка на трейлер (YouTube)', trailerCtrl, Icons.play_circle_fill_rounded),
                const SizedBox(height: 32),
                const Text('ВЫБЕРИТЕ ЗАЛ', style: TextStyle(color: Colors.white38, fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 2)),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedHallId,
                  dropdownColor: const Color(0xFF1E1E24),
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                     filled: true, fillColor: Colors.white.withOpacity(0.03),
                     border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.white.withOpacity(0.1))),
                  ),
                  items: _halls.map((h) => DropdownMenuItem(value: h['id'].toString(), child: Text(h['name']))).toList(),
                  onChanged: (v) => setDialogState(() => selectedHallId = v),
                ),
                const SizedBox(height: 32),
                const Text('ВРЕМЯ И ДАТА', style: TextStyle(color: Colors.white38, fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 2)),
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                      builder: (context, child) => Theme(data: ThemeData.dark().copyWith(colorScheme: const ColorScheme.dark(primary: Color(0xFFE63E6D))), child: child!),
                    );
                    if (date != null) {
                      final time = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay.fromDateTime(selectedDate),
                        builder: (context, child) => Theme(data: ThemeData.dark().copyWith(colorScheme: const ColorScheme.dark(primary: Color(0xFFE63E6D))), child: child!),
                      );
                      if (time != null) {
                        setDialogState(() {
                          selectedDate = DateTime(date.year, date.month, date.day, time.hour, time.minute);
                        });
                      }
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(color: Colors.white.withOpacity(0.03), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white.withOpacity(0.1))),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_month_rounded, color: Color(0xFFE63E6D)),
                        const SizedBox(width: 16),
                        Text(DateFormat('dd MMMM yyyy, HH:mm').format(selectedDate), style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 48),
                SizedBox(
                  width: double.infinity,
                  height: 64,
                  child: ElevatedButton(
                    onPressed: () async {
                      try {
                        final businessId = await ApiClient.getBusinessId();
                        await ApiClient.instance.post('/events', data: {
                          'name': nameCtrl.text,
                          'description': descCtrl.text,
                          'price': double.tryParse(priceCtrl.text) ?? 0.0,
                          'quantity': int.tryParse(qtyCtrl.text) ?? 0,
                          'date': selectedDate.toIso8601String(),
                          'hallId': selectedHallId,
                          'businessId': businessId,
                          'trailerUrl': trailerCtrl.text,
                        });
                        if (mounted) Navigator.pop(ctx);
                        _fetchData();
                      } catch (e) {
                        debugPrint('Create session error: $e');
                      }
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE63E6D), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
                    child: const Text('ОПУБЛИКОВАТЬ', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 1.2)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPremiumField(String label, TextEditingController ctrl, IconData icon, {bool isNumber = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white60, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
        const SizedBox(height: 10),
        TextField(
          controller: ctrl,
          keyboardType: isNumber ? TextInputType.number : TextInputType.text,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: Colors.white30, size: 20),
            filled: true, fillColor: Colors.white.withOpacity(0.03),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.white.withOpacity(0.1))),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFFE63E6D))),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121217),
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(),
          if (_isLoading)
            const SliverFillRemaining(child: Center(child: CircularProgressIndicator(color: Color(0xFFE63E6D))))
          else if (_sessions.isEmpty)
            _buildEmptyState()
          else
            _buildSessionsList(),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 200,
      pinned: true,
      backgroundColor: const Color(0xFF121217),
      flexibleSpace: FlexibleSpaceBar(
        background: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 40),
              const Text('Управление', style: TextStyle(color: Colors.white38, fontSize: 14, letterSpacing: 4, fontWeight: FontWeight.bold)),
              const Text('Сеансами', style: TextStyle(color: Colors.white, fontSize: 48, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: IconButton(
            icon: const Icon(Icons.add_circle_rounded, color: Color(0xFFE63E6D), size: 36),
            onPressed: _showAddSessionDialog,
          ),
        )
      ],
    );
  }

  Widget _buildEmptyState() {
    return SliverFillRemaining(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.movie_filter_rounded, size: 100, color: Colors.white.withOpacity(0.05)),
            const SizedBox(height: 24),
            Text('Нет активных сеансов', style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 18)),
          ],
        ),
      ),
    );
  }

  Widget _buildSessionsList() {
    return SliverPadding(
      padding: const EdgeInsets.all(24),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final s = _sessions[index];
            final hall = _halls.firstWhere((h) => h['id'] == s['hallId'], orElse: () => null);
            return Container(
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.04),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white.withOpacity(0.06)),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.all(20),
                leading: Container(
                  width: 60, height: 60,
                  decoration: BoxDecoration(color: const Color(0xFFE63E6D).withOpacity(0.1), borderRadius: BorderRadius.circular(16)),
                  child: const Icon(Icons.movie_rounded, color: Color(0xFFE63E6D), size: 30),
                ),
                title: Text(s['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.white)),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),
                    _buildInfoRow(Icons.calendar_today_rounded, DateFormat('dd MMM, HH:mm').format(DateTime.parse(s['date']))),
                    const SizedBox(height: 6),
                    _buildInfoRow(Icons.meeting_room_rounded, hall != null ? hall['name'] : 'Зал не указан'),
                  ],
                ),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('${s['price']} сом', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF10B981), fontSize: 18)),
                    const SizedBox(height: 4),
                    Text('Мест: ${s['quantity']}', style: const TextStyle(fontSize: 12, color: Colors.white38)),
                  ],
                ),
              ),
            ).animate().fadeIn(delay: (index * 100).ms).slideX(begin: 0.1);
          },
          childCount: _sessions.length,
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 14, color: Colors.white30),
        const SizedBox(width: 8),
        Text(text, style: const TextStyle(color: Colors.white54, fontSize: 14)),
      ],
    );
  }
}
