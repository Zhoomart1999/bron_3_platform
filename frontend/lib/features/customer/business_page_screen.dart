import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/api_client.dart';
import 'widgets/payment_selection_widget.dart';

class BusinessPageScreen extends StatefulWidget {
  final String slug;
  const BusinessPageScreen({super.key, required this.slug});

  @override
  State<BusinessPageScreen> createState() => _BusinessPageScreenState();
}

class _BusinessPageScreenState extends State<BusinessPageScreen> with SingleTickerProviderStateMixin {
  Map<String, dynamic>? _business;
  bool _isLoading = true;
  late TabController _tabController;
  int? _hoveredTableIndex;
  bool _isFavorite = false;
  List<dynamic> _sessions = [];
  Map<String, dynamic>? _selectedSession;
  Map<String, dynamic>? _selectedHall;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this); // Initial, will update when data arrives
    _fetchBusiness();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _fetchBusiness() async {
    try {
      final response = await ApiClient.instance.get('/business/${widget.slug}');
      final biz = response.data as Map<String, dynamic>;
      
      final String businessType = biz['type'] ?? 'RESTAURANT';
      
      if (businessType == 'CINEMA' || businessType == 'EVENT') {
        final sessionsRes = await ApiClient.instance.get('/events/business/${biz['id']}');
        final hallsRes = await ApiClient.instance.get('/hall/business/${biz['id']}');
        
        setState(() {
          _business = biz;
          _sessions = sessionsRes.data;
          _tabController = TabController(length: 4, vsync: this);
          if (_sessions.isNotEmpty) {
             _selectedSession = _sessions.first;
             final hallId = _selectedSession?['hallId'];
             _selectedHall = (hallsRes.data as List).firstWhere((h) => h['id'] == hallId, orElse: () => null);
          }
        });
      } else if (businessType == 'HOTEL') {
        // Fetch room types for hotels
        // final roomTypesRes = await ApiClient.instance.get('/hotel/room-types/${biz['id']}');
        setState(() {
          _business = biz;
          _tabController = TabController(length: 3, vsync: this); // Rooms, About, map?
        });
      } else {
        setState(() { 
          _business = biz; 
          _tabController = TabController(length: 3, vsync: this);
        });
      }

      if (_business != null && _business!['id'] != null) {
        _checkFavoriteStatus(_business!['id']);
      }
    } catch (e) {
      debugPrint('Error fetching business: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _checkFavoriteStatus(String businessId) async {
    try {
      final response = await ApiClient.instance.get('/favorite/check/$businessId');
      if (mounted && response.data['isFavorited'] != null) {
        setState(() {
          _isFavorite = response.data['isFavorited'];
        });
      }
    } catch (e) {
      debugPrint('Error checking favorite status: $e');
    }
  }

  Future<void> _toggleFavorite() async {
    if (_business == null || _business!['id'] == null) return;
    final businessId = _business!['id'];

    setState(() {
      _isFavorite = !_isFavorite;
    });

    try {
      await ApiClient.instance.post('/favorite', data: {'businessId': businessId});
    } catch (e) {
      if (mounted) {
        setState(() {
          _isFavorite = !_isFavorite; // Revert
        });
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFF121217),
        body: Center(child: CircularProgressIndicator(color: Color(0xFFE63E6D))),
      );
    }

    final name = _business?['name'] ?? 'Бизнес';
    final description = _business?['description'] ?? 'Премиальное заведение.';
    final image = _business?['image'] ?? 'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?auto=format&fit=crop&q=80&w=1600';
    final type = _business?['type'] ?? 'RESTAURANT';
    final categories = (_business?['categories'] as List?) ?? [];

    return Scaffold(
      backgroundColor: const Color(0xFF121217),
      body: CustomScrollView(
        slivers: [
          // ===== HERO SECTION =====
          SliverToBoxAdapter(
            child: Stack(
              children: [
                // Background image
                Hero(
                  tag: 'biz_image_${widget.slug}',
                  child: Container(
                    height: 520,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: NetworkImage(image),
                        fit: BoxFit.cover,
                      ),
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.black.withOpacity(0.1), const Color(0xFF121217)],
                        ),
                      ),
                    ),
                  ),
                ),
                // Nav bar
                Positioned(
                  top: 0, left: 0, right: 0,
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE63E6D),
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: const Text('Reserve Seat', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                          ),
                          const Spacer(),
                          _buildActionCircle(
                            onTap: _toggleFavorite,
                            icon: _isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                            color: _isFavorite ? const Color(0xFFE63E6D) : Colors.white,
                          ),
                          const SizedBox(width: 8),
                          _buildActionCircle(
                            onTap: () {},
                            icon: Icons.share_rounded,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                // Hero Content
                Positioned(
                  bottom: 0, left: 0, right: 0,
                  child: Padding(
                    padding: const EdgeInsets.all(48),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE63E6D).withOpacity(0.8),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(type, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1)),
                        ),
                        const SizedBox(height: 16),
                        Text(name, style: Theme.of(context).textTheme.displayLarge),
                        const SizedBox(height: 16),
                        Text(description, style: Theme.of(context).textTheme.bodyLarge, maxLines: 2, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 32),
                        Row(
                          children: [
                            ElevatedButton.icon(
                              onPressed: () => _handleMainAction(type),
                              icon: Icon(_getActionIcon(type), size: 20),
                              label: Text(_getActionLabel(type), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            ),
                            const SizedBox(width: 16),
                            _buildInfoBadge(Icons.star_rounded, '4.8', color: const Color(0xFFF59E0B)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ===== STICKY TAB BAR =====
          SliverPersistentHeader(
            pinned: true,
            delegate: _TabBarDelegate(
              TabBar(
                controller: _tabController,
                isScrollable: true,
                tabs: _getTabs(type),
                labelColor: const Color(0xFFE63E6D),
                unselectedLabelColor: const Color(0xFF8899BB),
                indicatorColor: const Color(0xFFE63E6D),
                indicatorWeight: 3,
                dividerColor: Colors.white10,
              ),
            ),
          ),

          // ===== TAB CONTENT =====
          SliverFillRemaining(
            child: TabBarView(
              controller: _tabController,
              children: _getTabViews(type, categories, name, description),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionCircle({required VoidCallback onTap, required IconData icon, Color color = Colors.white}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withOpacity(0.15)),
        ),
        child: Icon(icon, color: color, size: 22),
      ),
    );
  }

  Widget _buildInfoBadge(IconData icon, String label, {Color color = Colors.white70}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  String _getActionLabel(String type) {
    switch (type) {
      case 'CINEMA': return 'Выбрать сеанс';
      case 'HOTEL': return 'Забронировать номер';
      default: return 'Забронировать стол';
    }
  }

  IconData _getActionIcon(String type) {
    switch (type) {
      case 'CINEMA': return Icons.movie_rounded;
      case 'HOTEL': return Icons.calendar_month_rounded;
      default: return Icons.table_bar_rounded;
    }
  }

  void _handleMainAction(String type) {
    if (type == 'CINEMA' || type == 'EVENT') {
      _tabController.animateTo(1);
    } else {
      _showBookingDialog(context, null);
    }
  }

  List<Tab> _getTabs(String type) {
    if (type == 'CINEMA' || type == 'EVENT') {
      return [
        const Tab(text: 'Афиша'),
        const Tab(text: 'Сеансы'),
        const Tab(text: 'Выбор мест'),
        const Tab(text: 'Инфо'),
      ];
    } else if (type == 'HOTEL') {
      return [
        const Tab(text: 'Номера'),
        const Tab(text: 'Услуги'),
        const Tab(text: 'Контакты'),
      ];
    }
    return [
      const Tab(text: 'Меню'),
      const Tab(text: 'Схема зала'),
      const Tab(text: 'О заведении'),
    ];
  }

  List<Widget> _getTabViews(String type, List categories, String name, String description) {
    if (type == 'CINEMA' || type == 'EVENT') {
      return [
        _buildCinemaInfoTab(),
        _buildSessionsTab(),
        _buildHallTab(),
        _buildAboutTab(name, description, type),
      ];
    }
    // Default Restaurtant
    return [
      _buildMenuTab(categories),
      _buildHallTab(),
      _buildAboutTab(name, description, type),
    ];
  }

  Widget _buildCinemaInfoTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Трейлер', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 20),
          Container(
            height: 400,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(24),
              image: const DecorationImage(
                image: NetworkImage('https://images.unsplash.com/photo-1485846234645-a62644f84728?w=800'),
                fit: BoxFit.cover,
                opacity: 0.6,
              ),
            ),
            child: const Center(
              child: Icon(Icons.play_circle_fill_rounded, size: 80, color: Color(0xFFE63E6D)),
            ),
          ),
          const SizedBox(height: 40),
          const Text('В ролях', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 20),
          SizedBox(
            height: 120,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: 5,
              itemBuilder: (context, i) => Container(
                width: 80,
                margin: const EdgeInsets.only(right: 16),
                child: Column(
                  children: [
                    CircleAvatar(radius: 35, backgroundImage: NetworkImage('https://i.pravatar.cc/150?u=$i')),
                    const SizedBox(height: 8),
                    const Text('Актер', style: TextStyle(color: Colors.white70, fontSize: 12), overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===== MENU TAB =====
  Widget _buildMenuTab(List<dynamic> categories) {
    if (categories.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.restaurant_menu_rounded, size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text('Меню пока пусто', style: TextStyle(color: Colors.grey.shade500, fontSize: 16)),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(40),
      child: Column(
        children: categories.map<Widget>((cat) {
          final items = (cat['items'] as List?) ?? [];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 4,
                    height: 28,
                    decoration: BoxDecoration(color: const Color(0xFFE63E6D), borderRadius: BorderRadius.circular(4)),
                  ),
                  const SizedBox(width: 12),
                  Text(cat['name'], style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E))),
                ],
              ),
              const SizedBox(height: 20),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 380,
                  childAspectRatio: 1.15,
                  crossAxisSpacing: 20,
                  mainAxisSpacing: 20,
                ),
                itemCount: items.length,
                itemBuilder: (context, i) {
                  final item = items[i];
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 4))],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 3,
                          child: ClipRRect(
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                            child: Image.network(item['image'] ?? 'https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=400', fit: BoxFit.cover, width: double.infinity),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(child: Text(item['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF1A1A2E)), overflow: TextOverflow.ellipsis)),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(color: const Color(0xFFE63E6D).withOpacity(0.1), borderRadius: BorderRadius.circular(16)),
                                      child: Text('${item['price']} сом', style: const TextStyle(color: Color(0xFFE63E6D), fontWeight: FontWeight.bold, fontSize: 13)),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(item['description'] ?? '', style: TextStyle(color: Colors.grey.shade500, fontSize: 12, height: 1.4), maxLines: 2, overflow: TextOverflow.ellipsis),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 40),
            ],
          );
        }).toList(),
      ),
    );
  }

  // ===== SESSIONS TAB =====
  Widget _buildSessionsTab() {
     return ListView.builder(
       padding: const EdgeInsets.all(40),
       itemCount: _sessions.length,
       itemBuilder: (ctx, i) {
         final s = _sessions[i];
         final date = DateTime.parse(s['date']);
         final isSelected = _selectedSession?['id'] == s['id'];
         
         return GestureDetector(
           onTap: () async {
             setState(() => _selectedSession = s);
             // Load hall layout for this session
             try {
                final hallRes = await ApiClient.instance.get('/hall/${s['hallId']}');
                setState(() => _selectedHall = hallRes.data);
                _tabController.animateTo(_sessions.isNotEmpty ? 2 : 1); // Switch to Hall Map
             } catch(e) { debugPrint('Hall load error: $e'); }
           },
           child: Container(
             margin: const EdgeInsets.only(bottom: 20),
             padding: const EdgeInsets.all(20),
             decoration: BoxDecoration(
               color: isSelected ? const Color(0xFFE63E6D).withOpacity(0.05) : Colors.white,
               borderRadius: BorderRadius.circular(20),
               border: Border.all(color: isSelected ? const Color(0xFFE63E6D) : Colors.grey.shade200, width: isSelected ? 2 : 1),
               boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10)],
             ),
             child: Row(
               children: [
                 Container(
                   width: 64, height: 64,
                   decoration: BoxDecoration(color: const Color(0xFFF8F9FA), borderRadius: BorderRadius.circular(16)),
                   child: Column(
                     mainAxisAlignment: MainAxisAlignment.center,
                     children: [
                        Text(DateFormat('dd').format(date), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF1A1A2E))),
                        Text(DateFormat('MMM').format(date).toUpperCase(), style: const TextStyle(fontSize: 10, color: Color(0xFFE63E6D), fontWeight: FontWeight.bold)),
                     ],
                   ),
                 ),
                 const SizedBox(width: 20),
                 Expanded(
                   child: Column(
                     crossAxisAlignment: CrossAxisAlignment.start,
                     children: [
                       Text(s['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF1A1A2E))),
                       const SizedBox(height: 4),
                       Row(
                         children: [
                            const Icon(Icons.access_time_rounded, size: 14, color: Color(0xFF8899BB)),
                            const SizedBox(width: 6),
                            Text(DateFormat('HH:mm').format(date), style: const TextStyle(color: Color(0xFF8899BB), fontSize: 13)),
                            const SizedBox(width: 16),
                            const Icon(Icons.chair_rounded, size: 14, color: Color(0xFF8899BB)),
                            const SizedBox(width: 6),
                            Text('Свободно: ${s['quantity']}', style: const TextStyle(color: Color(0xFF8899BB), fontSize: 13)),
                         ],
                       ),
                     ],
                   ),
                 ),
                 Column(
                   crossAxisAlignment: CrossAxisAlignment.end,
                   children: [
                     Text('${s['price']} сом', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF10B981))),
                     const SizedBox(height: 8),
                     ElevatedButton(
                       onPressed: () {
                          setState(() => _selectedSession = s);
                          _tabController.animateTo(2); 
                       },
                       style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE63E6D), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                       child: const Text('Выбрать места', style: TextStyle(fontSize: 12)),
                     ),
                   ],
                 ),
               ],
             ),
           ),
         );
       },
     );
  }

  // ===== HALL SCHEME TAB =====
  Widget _buildHallTab() {
    // Determine which layout to show: from business or from selected hall
    final dynamic rawLayout = (_selectedHall != null) ? _selectedHall!['layoutJson'] : _business?['layoutJson'];
    final layoutJsonStr = rawLayout?.toString() ?? '';
    
    List<Map<String, dynamic>> objects = [];
    if (layoutJsonStr.isNotEmpty && layoutJsonStr != 'null') {
      try {
         final decoded = (rawLayout is String) ? jsonDecode(rawLayout) : rawLayout;
         // Handle both formats: old business {objects:[]} and new multi-hall {id: []}
         if (decoded is Map) {
            if (decoded.containsKey('objects')) {
               for (var obj in decoded['objects']) {
                  objects.add(_mapToGridObj(obj));
               }
            } else {
               // New multi-hall format: { zoneId: [objs] }
               decoded.values.forEach((val) {
                  if (val is List) {
                    for(var item in val) {
                       objects.add(_mapToGridObj(item));
                    }
                  }
               });
            }
         }
      } catch (e) {
         debugPrint('Error parsing layoutJson: $e');
      }
    }

    if (objects.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 80),
            Icon(Icons.map_outlined, size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text(_sessions.isNotEmpty && _selectedSession == null ? 'Выберите сеанс' : 'Схема зала не настроена', style: TextStyle(color: Colors.grey.shade500, fontSize: 16)),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_selectedSession != null)
            Container(
              margin: const EdgeInsets.only(bottom: 24),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: const Color(0xFF1A1A2E), borderRadius: BorderRadius.circular(16)),
              child: Row(
                children: [
                  const Icon(Icons.movie_rounded, color: Color(0xFFE63E6D)),
                  const SizedBox(width: 12),
                  Text(_selectedSession!['name'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  const Spacer(),
                  Text(DateFormat('HH:mm').format(DateTime.parse(_selectedSession!['date'])), style: const TextStyle(color: Color(0xFFE63E6D), fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          Row(
            children: [
              Text((_selectedHall != null) ? _selectedHall!['name'] : 'Схема зала', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E))),
              const Spacer(),
              _buildLegendBadge(Colors.green, 'Свободен'),
              const SizedBox(width: 12),
              _buildLegendBadge(Colors.red, 'Занят'),
            ],
          ),
          const SizedBox(height: 8),
          const Text('Нажмите на столик или кресло, чтобы выбрать', style: TextStyle(color: Color(0xFF8899BB), fontSize: 13)),
          const SizedBox(height: 24),
          Container(
            width: double.infinity,
            height: 600,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 20, offset: const Offset(0, 4))],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Stack(
                children: [
                  // Grid background
                  Positioned.fill(
                    child: CustomPaint(painter: _GridPainter()),
                  ),
                  // Objects
                  ...objects.asMap().entries.map((e) {
                    final idx = e.key;
                    final t = e.value;
                    final isAvailable = t['available'] as bool;
                    final isHovered = _hoveredTableIndex == idx;
                    final type = t['type'] as String;

                    Color tableColor = isAvailable ? Colors.green : Colors.red;
                    Color bgColor = isAvailable ? Colors.green.withOpacity(isHovered ? 0.25 : 0.1) : Colors.red.withOpacity(isHovered ? 0.25 : 0.1);

                    Widget shape = MouseRegion(
                      onEnter: (_) => setState(() => _hoveredTableIndex = idx),
                      onExit: (_) => setState(() => _hoveredTableIndex = null),
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        onTap: isAvailable ? () => _showBookingDialog(context, t) : null,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          width: (t['w'] as double),
                          height: (t['h'] as double),
                          decoration: type == 'round' || type == 'bar' || type == 'cinemaSeat'
                              ? BoxDecoration(
                                  color: bgColor,
                                  shape: type == 'round' ? BoxShape.circle : BoxShape.rectangle,
                                  borderRadius: (type == 'bar' || type == 'cinemaSeat') ? BorderRadius.circular(type == 'cinemaSeat' ? 6 : 8) : null,
                                  border: Border.all(color: tableColor, width: isHovered ? 2.5 : 1.5),
                                  boxShadow: isHovered ? [BoxShadow(color: tableColor.withOpacity(0.35), blurRadius: 16)] : [],
                                )
                              : BoxDecoration(
                                  color: bgColor,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: tableColor, width: isHovered ? 2.5 : 1.5),
                                  boxShadow: isHovered ? [BoxShadow(color: tableColor.withOpacity(0.35), blurRadius: 16)] : [],
                                ),
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                if (type == 'cinemaSeat') const Icon(Icons.chair_rounded, size: 10, color: Colors.green),
                                Text(t['label'] as String, style: TextStyle(fontWeight: FontWeight.bold, color: tableColor, fontSize: (t['label'] as String).length > 2 ? 10 : 13)),
                                if ((t['seats'] as int) > 0)
                                  Text('${t['seats']} мест', style: TextStyle(fontSize: 9, color: tableColor.withOpacity(0.8))),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );

                    return Positioned(left: t['x'] as double, top: t['y'] as double, child: shape);
                  }),
                  // Available count badge
                  Positioned(
                    bottom: 20, right: 20,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10)],
                      ),
                      child: Text(
                        '${objects.where((t) => t['available'] == true && t['type'] != 'wall').length} мест свободно',
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E), fontSize: 13),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),
          // Book CTA
          Center(
            child: ElevatedButton.icon(
              onPressed: () => _showBookingDialog(context, null),
              icon: Icon(_sessions.isNotEmpty ? Icons.check_circle_rounded : Icons.calendar_month_rounded, size: 20),
              label: Text(_sessions.isNotEmpty ? 'Оформить билеты' : 'Выбрать дату и забронировать', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE63E6D),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 18),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===== ROOMS TAB (Hotel) =====
  Widget _buildRoomsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Доступные номера', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 24),
          // Date selection for hotels
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E24),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white10),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today_rounded, color: Color(0xFFE63E6D)),
                const SizedBox(width: 16),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Даты заезда', style: TextStyle(color: Color(0xFF8899BB), fontSize: 12)),
                    Text('15 Июл - 20 Июл', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ],
                ),
                const Spacer(),
                OutlinedButton(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8)),
                  child: const Text('Изменить', style: TextStyle(fontSize: 12)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 450,
              mainAxisExtent: 200,
              crossAxisSpacing: 20,
              mainAxisSpacing: 20,
            ),
            itemCount: 3,
            itemBuilder: (context, i) {
               final titles = ['Standard Double', 'Junior Suite', 'Presidential Suite'];
               final prices = ['4500', '7800', '15000'];
               return Container(
                 decoration: BoxDecoration(
                   color: const Color(0xFF1E1E24),
                   borderRadius: BorderRadius.circular(24),
                   border: Border.all(color: Colors.white.withOpacity(0.05)),
                 ),
                 child: Row(
                   children: [
                     ClipRRect(
                       borderRadius: const BorderRadius.horizontal(left: Radius.circular(24)),
                       child: Image.network('https://images.unsplash.com/photo-1611892440504-42a792e24d32?w=300', width: 150, height: double.infinity, fit: BoxFit.cover),
                     ),
                     Expanded(
                       child: Padding(
                         padding: const EdgeInsets.all(20),
                         child: Column(
                           crossAxisAlignment: CrossAxisAlignment.start,
                           children: [
                             Text(titles[i], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white)),
                             const SizedBox(height: 4),
                             const Text('2 гостя • 35 м²', style: TextStyle(color: Color(0xFF8899BB), fontSize: 13)),
                             const Spacer(),
                             Row(
                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
                               children: [
                                 Text('${prices[i]} сом / ночь', style: const TextStyle(color: Color(0xFFE63E6D), fontWeight: FontWeight.bold, fontSize: 16)),
                                 IconButton(
                                   onPressed: () => _showBookingDialog(context, null),
                                   icon: const Icon(Icons.add_circle_outline_rounded, color: Color(0xFFE63E6D)),
                                 ),
                               ],
                             ),
                           ],
                         ),
                       ),
                     ),
                   ],
                 ),
               );
            },
          ),
        ],
      ),
    );
  }

  // ===== ABOUT TAB =====
  Widget _buildAboutTab(String name, String description, String type) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('О заведении', style: Theme.of(context).textTheme.headlineMedium),
                    const SizedBox(height: 16),
                    Text(description, style: Theme.of(context).textTheme.bodyLarge),
                    const SizedBox(height: 32),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        _buildInfoChip(Icons.category_rounded, type),
                        _buildInfoChip(Icons.access_time_rounded, 'Пн–Вс: 10:00 – 23:00'),
                        _buildInfoChip(Icons.location_on_rounded, 'г. Бишкек, ул. Манаса 1'),
                        _buildInfoChip(Icons.phone_rounded, '+996 700 000 000'),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 40),
              Expanded(
                flex: 2,
                child: Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFE63E6D), Color(0xFF8B2252)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [BoxShadow(color: const Color(0xFFE63E6D).withOpacity(0.3), blurRadius: 30, offset: const Offset(0, 10))],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Премиум Бронирование', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 24, height: 1.1)),
                      const SizedBox(height: 12),
                      const Text('Гарантируем лучший сервис и персональный подход.', style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.5)),
                      const SizedBox(height: 32),
                      ElevatedButton(
                        onPressed: () => _handleMainAction(type),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFFE63E6D),
                          minimumSize: const Size(double.infinity, 60),
                        ),
                        child: const Text('Записаться', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E24),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: const Color(0xFFE63E6D)),
          const SizedBox(width: 10),
          Text(label, style: const TextStyle(fontSize: 14, color: Colors.white70, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildLegendBadge(Color color, String label) {
    return Row(
      children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: color.withOpacity(0.2), shape: BoxShape.circle, border: Border.all(color: color, width: 2))),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(fontSize: 13, color: Color(0xFF8899BB))),
      ],
    );
  }

  void _showBookingDialog(BuildContext context, Map<String, dynamic>? table) {
    DateTime selectedDate = DateTime.now().add(const Duration(days: 1));
    String selectedTime = '19:00';
    int guests = table != null ? ((table['seats'] as int) > 0 ? (table['seats'] as int) ~/ 2 : 2) : 2;
    int currentStep = 0; // 0: Details, 1: Payment
    String selectedPaymentMethod = 'mbank';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFF1E1E24),
          surfaceTintColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28), side: const BorderSide(color: Colors.white10)),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                   Icon(currentStep == 0 ? Icons.stars_rounded : Icons.payment_rounded, color: const Color(0xFFFFD700), size: 28),
                  const SizedBox(width: 12),
                  Text(currentStep == 0 ? 'Бронирование' : 'Оплата', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 22)),
                ],
              ),
              if (table != null && currentStep == 0) ...[
                const SizedBox(height: 8),
                Text('${table['label']} • ${table['seats']} мест • Свободно', style: const TextStyle(color: Color(0xFFE63E6D), fontSize: 13, fontWeight: FontWeight.bold)),
              ],
            ],
          ),
          content: SizedBox(
            width: 480,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: currentStep == 0 
                ? Column(
                    key: const ValueKey('step0'),
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildDialogField(
                        icon: Icons.calendar_today_rounded,
                        label: 'Дата',
                        value: '${selectedDate.day}.${selectedDate.month}.${selectedDate.year}',
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: ctx,
                            initialDate: selectedDate,
                            firstDate: DateTime.now(),
                            lastDate: DateTime.now().add(const Duration(days: 90)),
                          );
                          if (picked != null) setDialogState(() => selectedDate = picked);
                        },
                      ),
                      const SizedBox(height: 16),
                      _buildDialogField(
                        icon: Icons.access_time_rounded,
                        label: 'Время',
                        value: selectedTime,
                        trailing: DropdownButton<String>(
                          value: selectedTime,
                          dropdownColor: const Color(0xFF1E1E24),
                          underline: const SizedBox(),
                          items: ['12:00', '14:00', '16:00', '18:00', '19:00', '20:00', '21:00', '22:00']
                              .map((t) => DropdownMenuItem(value: t, child: Text(t, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))))
                              .toList(),
                          onChanged: (v) => setDialogState(() => selectedTime = v!),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildDialogField(
                        icon: Icons.people_outline_rounded,
                        label: 'Гостей',
                        value: '$guests',
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(onPressed: () { if (guests > 1) setDialogState(() => guests--); }, icon: const Icon(Icons.remove_circle_outline, color: Color(0xFF8899BB))),
                            IconButton(onPressed: () { if (guests < 20) setDialogState(() => guests++); }, icon: const Icon(Icons.add_circle_outline, color: Color(0xFFE63E6D))),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(color: const Color(0xFFE63E6D).withOpacity(0.1), borderRadius: BorderRadius.circular(16)),
                        child: const Row(
                          children: [
                            Icon(Icons.info_outline_rounded, color: Color(0xFFE63E6D), size: 18),
                            SizedBox(width: 12),
                            Expanded(child: Text('Депозит составит 500с. Сумма будет зачислена в счет.', style: TextStyle(color: Colors.white70, fontSize: 12))),
                          ],
                        ),
                      ),
                    ],
                  )
                : PaymentSelectionWidget(
                    key: const ValueKey('step1'),
                    onSelected: (method) => setDialogState(() => selectedPaymentMethod = method),
                  ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                if (currentStep == 1) {
                  setDialogState(() => currentStep = 0);
                } else {
                  Navigator.pop(ctx);
                }
              }, 
              child: Text(currentStep == 1 ? 'Назад' : 'Отмена', style: const TextStyle(color: Color(0xFF8899BB))),
            ),
            ElevatedButton(
              onPressed: () async {
                 if (currentStep == 0) {
                   setDialogState(() => currentStep = 1);
                   return;
                 }
                 
                 final businessId = _business?['id'];
                 if (businessId == null) return;
                 
                 try {
                   final payload = {
                     'businessId': businessId,
                     'tableName': table != null ? table['label'] : 'Любой',
                     'guests': guests,
                     'date': selectedDate.toIso8601String(),
                     'time': selectedTime,
                     'paymentMethod': selectedPaymentMethod,
                   };
                   
                   // Show loading 
                   showDialog(context: context, builder: (_) => const Center(child: CircularProgressIndicator(color: Color(0xFFE63E6D))));
                   
                   await ApiClient.instance.post('/bookings', data: payload);
                   
                   // Close loading and dialogs
                   Navigator.pop(context); // Close loading
                   Navigator.pop(ctx); // Close booking dialog
                   
                   ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                     content: Text('✅ Оплата прошла успешно! Ждем вас.'), 
                     backgroundColor: Colors.green,
                     behavior: SnackBarBehavior.floating,
                   ));
                 } catch(e) { 
                   Navigator.pop(context); // Close loading
                   ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Ошибка: $e'), backgroundColor: Colors.red));
                 }
              },
              child: Text(currentStep == 0 ? 'К оплате' : 'Оплатить 500с'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDialogField({required IconData icon, required String label, required String value, Widget? trailing, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF16161D),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
        ),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFFE63E6D), size: 20),
            const SizedBox(width: 14),
            Text(label, style: const TextStyle(color: Color(0xFF8899BB), fontSize: 13)),
            const Spacer(),
            if (trailing != null) trailing else Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
            if (onTap != null) const Padding(padding: EdgeInsets.only(left: 8), child: Icon(Icons.chevron_right_rounded, color: Colors.white24, size: 20)),
          ],
        ),
      ),
    );
  }

  Map<String, dynamic> _mapToGridObj(dynamic obj) {
     return {
       'id': obj['id'] ?? 'obj_${DateTime.now().millisecondsSinceEpoch}',
       'label': obj['label'] ?? '',
       'x': (obj['x'] as num).toDouble(),
       'y': (obj['y'] as num).toDouble(),
       'w': (obj['width'] as num).toDouble(),
       'h': (obj['height'] as num).toDouble(),
       'type': obj['type'], 
       'available': true, // Mock availability for now until booking logic
       'seats': obj['seats'] ?? 0,
     };
  }
}

// Grid Painter
class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), Paint()..color = const Color(0xFF1E1E24));
    final p = Paint()..color = Colors.white.withOpacity(0.03)..strokeWidth = 0.5;
    for (double x = 0; x < size.width; x += 30) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), p);
    }
    for (double y = 0; y < size.height; y += 30) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
    }
  }
  @override
  bool shouldRepaint(CustomPainter _) => false;
}

// Tab Bar Delegate
class _TabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;
  _TabBarDelegate(this.tabBar);

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: const Color(0xFF121217),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: tabBar,
    );
  }
  @override
  double get maxExtent => tabBar.preferredSize.height;
  @override
  double get minExtent => tabBar.preferredSize.height;
  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) => false;
}
