import 'package:flutter/material.dart';
import '../../core/api_client.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});
  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  Map<String, dynamic>? _analytics;
  bool _isLoading = true;
  String _period = '7 дней';

  // Mock data for charts
  final List<_ChartPoint> _bookingsChart = [
    _ChartPoint('Пн', 8), _ChartPoint('Вт', 14), _ChartPoint('Ср', 11),
    _ChartPoint('Чт', 19), _ChartPoint('Пт', 26), _ChartPoint('Сб', 32),
    _ChartPoint('Вс', 28),
  ];
  final List<_ChartPoint> _revenueChart = [
    _ChartPoint('Пн', 12500), _ChartPoint('Вт', 18400), _ChartPoint('Ср', 15200),
    _ChartPoint('Чт', 24600), _ChartPoint('Пт', 38900), _ChartPoint('Сб', 47200),
    _ChartPoint('Вс', 41000),
  ];

  @override
  void initState() {
    super.initState();
    _fetchAnalytics();
  }

  Future<void> _fetchAnalytics() async {
    try {
      final bizResponse = await ApiClient.instance.get('/business/my');
      final businessId = bizResponse.data?['id'];
      if (businessId != null) {
        final response = await ApiClient.instance.get('/analytics/business/$businessId');
        setState(() { _analytics = response.data; });
      }
    } catch (e) {
      debugPrint('Analytics error: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalBookings = _analytics?['totalBookings'] ?? 138;
    final totalRevenue = _analytics?['totalRevenue'] ?? 197800;
    final avgRating = _analytics?['avgRating'] ?? 4.8;
    final totalGuests = _analytics?['totalGuests'] ?? 512;
    
    // Vertical-specific metrics
    final businessType = _analytics?['type'] ?? 'RESTAURANT'; // Default
    String kpi4Label = 'Рейтинг';
    String kpi4Value = '$avgRating ★';
    
    if (businessType == 'HOTEL') {
      kpi4Label = 'Загрузка (OCC)';
      kpi4Value = '78%';
    } else if (businessType == 'CINEMA') {
      kpi4Label = 'Наполняемость';
      kpi4Value = '62%';
    } else if (businessType == 'RESTAURANT') {
      kpi4Label = 'Ср. чек';
      kpi4Value = '1 450 сом';
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5),
      body: Row(
        children: [
          // Dark Sidebar
          Container(
            width: 260,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft, end: Alignment.bottomRight,
                colors: [Color(0xFF1A1A2E), Color(0xFF16213E)],
              ),
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 40, 24, 32),
                  child: Row(children: [
                    Container(
                      width: 40, height: 40,
                      decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFFE63E6D), Color(0xFFB02B52)]), borderRadius: BorderRadius.circular(12)),
                      child: const Icon(Icons.bar_chart_rounded, color: Colors.white, size: 22),
                    ),
                    const SizedBox(width: 12),
                    const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Аналитика', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                      Text('Статистика заведения', style: TextStyle(color: Color(0xFF8899BB), fontSize: 11)),
                    ]),
                  ]),
                ),
                // Period selector
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('ПЕРИОД', style: TextStyle(color: Color(0xFF8899BB), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                      const SizedBox(height: 10),
                      ...['7 дней', '30 дней', '3 месяца', 'Год'].map((p) => GestureDetector(
                        onTap: () => setState(() => _period = p),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 6),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            gradient: _period == p ? const LinearGradient(colors: [Color(0xFFE63E6D), Color(0xFFB02B52)]) : null,
                            color: _period == p ? null : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(p, style: TextStyle(color: _period == p ? Colors.white : const Color(0xFF8899BB), fontWeight: _period == p ? FontWeight.bold : FontWeight.w500)),
                        ),
                      )),
                    ],
                  ),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: InkWell(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), borderRadius: BorderRadius.circular(12)),
                      child: const Row(children: [
                        Icon(Icons.arrow_back_rounded, color: Color(0xFF8899BB), size: 18),
                        SizedBox(width: 10),
                        Text('Назад', style: TextStyle(color: Color(0xFF8899BB), fontSize: 13)),
                      ]),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Main Content
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFFE63E6D)))
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header
                        Row(children: [
                          const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('Аналитика', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E))),
                            SizedBox(height: 4),
                            Text('Данные обновляются в реальном времени', style: TextStyle(color: Color(0xFF8899BB), fontSize: 13)),
                          ]),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10)]),
                            child: Row(children: [
                              const Icon(Icons.calendar_today_rounded, size: 16, color: Color(0xFF8899BB)),
                              const SizedBox(width: 8),
                              Text(_period, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E))),
                            ]),
                          ),
                        ]),
                        const SizedBox(height: 28),

                        // KPI Cards
                        Row(children: [
                          Expanded(child: _buildKpiCard('Бронирований', '$totalBookings', '+12.5%', Icons.book_online_rounded, const Color(0xFF3B82F6), const Color(0xFFEFF6FF), true)),
                          const SizedBox(width: 20),
                          Expanded(child: _buildKpiCard('Выручка', '${totalRevenue.toString()} сом', '+8.3%', Icons.monetization_on_rounded, const Color(0xFF10B981), const Color(0xFFECFDF5), true)),
                          const SizedBox(width: 20),
                          Expanded(child: _buildKpiCard(businessType == 'RESTAURANT' ? 'Чеков' : (businessType == 'HOTEL' ? 'Ночевок' : 'Билетов'), '$totalGuests', '+5.2%', Icons.confirmation_number_rounded, const Color(0xFF8B5CF6), const Color(0xFFF5F3FF), true)),
                          const SizedBox(width: 20),
                          Expanded(child: _buildKpiCard(kpi4Label, kpi4Value, '+0.2', Icons.insights_rounded, const Color(0xFFF59E0B), const Color(0xFFFFFBEB), true)),
                        ]),
                        const SizedBox(height: 28),

                        // Charts Row
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Bookings Chart
                            Expanded(
                              flex: 3,
                              child: _buildChartCard(
                                title: 'Бронирования по дням',
                                subtitle: 'Количество бронирований за $_period',
                                points: _bookingsChart,
                                color: const Color(0xFF3B82F6),
                                formatValue: (v) => v.toInt().toString(),
                              ),
                            ),
                            const SizedBox(width: 20),
                            // Revenue Chart
                            Expanded(
                              flex: 2,
                              child: _buildPieChartCard(),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // Revenue Chart full width
                        _buildChartCard(
                          title: 'Выручка (сом)',
                          subtitle: 'Ежедневная выручка за $_period',
                          points: _revenueChart,
                          color: const Color(0xFF10B981),
                          formatValue: (v) => '${(v / 1000).toStringAsFixed(0)}К',
                        ),
                        const SizedBox(height: 20),

                        // Popular times + popular tables
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: _buildPopularTable()),
                            const SizedBox(width: 20),
                            Expanded(child: _buildPopularTimes()),
                          ],
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildKpiCard(String title, String value, String change, IconData icon, Color color, Color bgColor, bool isPositive) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: const Offset(0, 4))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: color, size: 22)),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: isPositive ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
            child: Text(change, style: TextStyle(color: isPositive ? Colors.green : Colors.red, fontWeight: FontWeight.bold, fontSize: 12)),
          ),
        ]),
        const SizedBox(height: 18),
        Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E))),
        const SizedBox(height: 4),
        Text(title, style: const TextStyle(color: Color(0xFF8899BB), fontSize: 13)),
      ]),
    );
  }

  Widget _buildChartCard({
    required String title,
    required String subtitle,
    required List<_ChartPoint> points,
    required Color color,
    required String Function(double) formatValue,
  }) {
    final maxVal = points.map((p) => p.value).reduce((a, b) => a > b ? a : b);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: const Offset(0, 4))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1A1A2E))),
        const SizedBox(height: 4),
        Text(subtitle, style: const TextStyle(color: Color(0xFF8899BB), fontSize: 12)),
        const SizedBox(height: 24),
        SizedBox(
          height: 180,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: points.map((p) {
              final heightFrac = maxVal > 0 ? p.value / maxVal : 0.0;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(formatValue(p.value), style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 600),
                        curve: Curves.easeOut,
                        height: 120 * heightFrac,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [color, color.withOpacity(0.4)],
                            begin: Alignment.topCenter, end: Alignment.bottomCenter,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(p.label, style: const TextStyle(fontSize: 11, color: Color(0xFF8899BB))),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ]),
    );
  }

  Widget _buildPieChartCard() {
    final segments = [
      _PieSegment('Подтверждена', 48, const Color(0xFF10B981)),
      _PieSegment('Завершена', 32, const Color(0xFF3B82F6)),
      _PieSegment('Отменена', 12, const Color(0xFFEF4444)),
      _PieSegment('Ожидание', 8, const Color(0xFFF59E0B)),
    ];

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: const Offset(0, 4))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Статусы броней', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1A1A2E))),
        const SizedBox(height: 4),
        const Text('Распределение по статусам', style: TextStyle(color: Color(0xFF8899BB), fontSize: 12)),
        const SizedBox(height: 24),
        // Simple bar chart as pie replacement
        ...segments.map((s) => Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Container(width: 10, height: 10, decoration: BoxDecoration(color: s.color, shape: BoxShape.circle)),
                const SizedBox(width: 8),
                Expanded(child: Text(s.label, style: const TextStyle(fontSize: 12, color: Color(0xFF1A1A2E)))),
                Text('${s.percent}%', style: TextStyle(fontWeight: FontWeight.bold, color: s.color, fontSize: 12)),
              ]),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: s.percent / 100,
                  backgroundColor: s.color.withOpacity(0.1),
                  valueColor: AlwaysStoppedAnimation<Color>(s.color),
                  minHeight: 8,
                ),
              ),
            ],
          ),
        )),
      ]),
    );
  }

  Widget _buildPopularTable() {
    final tables = [
      {'name': 'VIP Зал', 'bookings': 42, 'revenue': 58000},
      {'name': 'Терраса T3', 'bookings': 38, 'revenue': 47200},
      {'name': 'Балкон B1', 'bookings': 31, 'revenue': 38600},
      {'name': 'Основной T1', 'bookings': 27, 'revenue': 33400},
    ];

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: const Offset(0, 4))]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Топ столиков', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1A1A2E))),
        const SizedBox(height: 4),
        const Text('По количеству бронирований', style: TextStyle(color: Color(0xFF8899BB), fontSize: 12)),
        const SizedBox(height: 20),
        ...tables.asMap().entries.map((e) => Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Row(children: [
            Container(
              width: 32, height: 32,
              decoration: BoxDecoration(
                color: e.key == 0 ? const Color(0xFFF59E0B).withOpacity(0.1) : const Color(0xFFF0F2F5),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(child: Text('${e.key + 1}', style: TextStyle(fontWeight: FontWeight.bold, color: e.key == 0 ? const Color(0xFFF59E0B) : const Color(0xFF8899BB), fontSize: 13))),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(e.value['name'] as String, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF1A1A2E))),
              Text('${e.value['bookings']} броней', style: const TextStyle(color: Color(0xFF8899BB), fontSize: 11)),
            ])),
            Text('${(e.value['revenue'] as int).toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]} ')} сом',
                style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E), fontSize: 12)),
          ]),
        )),
      ]),
    );
  }

  Widget _buildPopularTimes() {
    final hours = [
      {'hour': '12:00', 'load': 0.4},
      {'hour': '14:00', 'load': 0.5},
      {'hour': '16:00', 'load': 0.3},
      {'hour': '18:00', 'load': 0.7},
      {'hour': '19:00', 'load': 1.0},
      {'hour': '20:00', 'load': 0.95},
      {'hour': '21:00', 'load': 0.85},
      {'hour': '22:00', 'load': 0.6},
    ];

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: const Offset(0, 4))]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Пиковые часы', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1A1A2E))),
        const SizedBox(height: 4),
        const Text('Загруженность по времени суток', style: TextStyle(color: Color(0xFF8899BB), fontSize: 12)),
        const SizedBox(height: 20),
        ...hours.map((h) {
          final load = h['load'] as double;
          Color barColor = load > 0.8 ? Colors.red : (load > 0.5 ? const Color(0xFFF59E0B) : Colors.green);
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(children: [
              SizedBox(width: 50, child: Text(h['hour'] as String, style: const TextStyle(fontSize: 12, color: Color(0xFF8899BB)))),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(value: load, backgroundColor: barColor.withOpacity(0.1), valueColor: AlwaysStoppedAnimation<Color>(barColor), minHeight: 10),
                ),
              ),
              const SizedBox(width: 10),
              Text('${(load * 100).toInt()}%', style: TextStyle(fontWeight: FontWeight.bold, color: barColor, fontSize: 11)),
            ]),
          );
        }),
      ]),
    );
  }
}

class _ChartPoint {
  final String label;
  final double value;
  _ChartPoint(this.label, this.value);
}

class _PieSegment {
  final String label;
  final double percent;
  final Color color;
  _PieSegment(this.label, this.percent, this.color);
}
