import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/api_client.dart';
import 'widgets/notification_bell.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchCtrl = TextEditingController();
  List<dynamic> _results = [];
  List<dynamic> _allBusinesses = [];
  bool _isLoading = true;
  String _selectedCategory = 'Все';
  String _selectedCity = 'Бишкек';
  String _sortBy = 'rating';
  List<String> _favoriteIds = [];

  final List<String> _categories = ['Все', 'Ресторан', 'Кафе', 'Бар', 'Кальянная', 'Клуб', 'Отель'];
  final List<String> _cities = ['Бишкек', 'Ош', 'Жалал-Абад', 'Каракол', 'Токмок'];

  @override
  void initState() {
    super.initState();
    _fetchBusinesses();
    _fetchFavorites();
    _searchCtrl.addListener(_applyFilter);
  }

  Future<void> _fetchFavorites() async {
    try {
      final response = await ApiClient.instance.get('/favorite');
      if (response.data is List) {
        if (mounted) {
          setState(() {
            _favoriteIds = (response.data as List).map<String>((f) => f['businessId'].toString()).toList();
          });
        }
      }
    } catch (e) {
      debugPrint('Error fetching favorites: $e');
    }
  }

  Future<void> _toggleFavorite(String businessId) async {
    final isFav = _favoriteIds.contains(businessId);
    setState(() {
      if (isFav) {
        _favoriteIds.remove(businessId);
      } else {
        _favoriteIds.add(businessId);
      }
    });

    try {
      await ApiClient.instance.post('/favorite', data: {'businessId': businessId});
    } catch (e) {
      if (mounted) {
        setState(() {
          if (isFav) {
            _favoriteIds.add(businessId);
          } else {
            _favoriteIds.remove(businessId);
          }
        });
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Ошибка удаления из избранного: $e')));
      }
    }
  }

  @override
  void dispose() {
    _searchCtrl.removeListener(_applyFilter);
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _fetchBusinesses() async {
    try {
      final response = await ApiClient.instance.get('/business');
      if (response.data is List) {
        setState(() {
          _allBusinesses = response.data as List;
          _results = _allBusinesses;
        });
      }
    } catch (e) {
      // Use mock data
      setState(() {
        _allBusinesses = [
          {'id': '1', 'name': 'Sky Lounge', 'category': 'Ресторан', 'city': 'Бишкек', 'rating': 4.8, 'slug': 'sky-lounge', 'image': 'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=600&auto=format', 'description': 'Панорамный ресторан на крыше'},
          {'id': '2', 'name': 'Manas Club', 'category': 'Клуб', 'city': 'Бишкек', 'rating': 4.5, 'slug': 'manas-club', 'image': 'https://images.unsplash.com/photo-1492684223066-81342ee5ff30?w=600&auto=format', 'description': 'Лучший ночной клуб города'},
          {'id': '3', 'name': 'Garden Café', 'category': 'Кафе', 'city': 'Бишкек', 'rating': 4.7, 'slug': 'garden-cafe', 'image': 'https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb?w=600&auto=format', 'description': 'Уютное кафе в саду'},
          {'id': '4', 'name': 'Hookah Bar', 'category': 'Кальянная', 'city': 'Бишкек', 'rating': 4.6, 'slug': 'hookah-bar', 'image': 'https://images.unsplash.com/photo-1556742049-0cfed4f6a45d?w=600&auto=format', 'description': 'Элитная кальянная'},
          {'id': '5', 'name': 'Tokyo Kitchen', 'category': 'Ресторан', 'city': 'Ош', 'rating': 4.9, 'slug': 'tokyo-kitchen', 'image': 'https://images.unsplash.com/photo-1579871494447-9811cf80d66c?w=600&auto=format', 'description': 'Аутентичная японская кухня'},
          {'id': '6', 'name': 'Riverside Bar', 'category': 'Бар', 'city': 'Бишкек', 'rating': 4.4, 'slug': 'riverside-bar', 'image': 'https://images.unsplash.com/photo-1470337458703-46ad1756a187?w=600&auto=format', 'description': 'Бар на берегу реки'},
        ];
        _results = _allBusinesses;
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _applyFilter() {
    final query = _searchCtrl.text.toLowerCase();
    setState(() {
      _results = _allBusinesses.where((b) {
        final name = (b['name'] as String? ?? '').toLowerCase();
        final desc = (b['description'] as String? ?? '').toLowerCase();
        final cat = b['category'] as String? ?? '';
        final city = b['city'] as String? ?? '';

        final matchesQuery = query.isEmpty || name.contains(query) || desc.contains(query);
        final matchesCat = _selectedCategory == 'Все' || cat == _selectedCategory;
        final matchesCity = city == _selectedCity;

        return matchesQuery && matchesCat && matchesCity;
      }).toList();

      if (_sortBy == 'rating') {
        _results.sort((a, b) => ((b['rating'] as num?) ?? 0).compareTo((a['rating'] as num?) ?? 0));
      } else if (_sortBy == 'name') {
        _results.sort((a, b) => (a['name'] as String? ?? '').compareTo(b['name'] as String? ?? ''));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5),
      body: Column(
        children: [
          // ── Search Header ──
          Container(
            color: const Color(0xFF1A1A2E),
            padding: const EdgeInsets.fromLTRB(32, 40, 32, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  GestureDetector(
                    onTap: () => context.go('/'),
                    child: Row(children: [
                      Container(
                        width: 36, height: 36,
                        decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFFE63E6D), Color(0xFFB02B52)]), borderRadius: BorderRadius.circular(10)),
                        child: const Icon(Icons.bookmark_rounded, color: Colors.white, size: 18),
                      ),
                      const SizedBox(width: 10),
                      const Text('ReserveSeat.kg', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                    ]),
                  ),
                  const Spacer(),
                  const NotificationBell(iconColor: Colors.white),
                  const SizedBox(width: 16),
                  GestureDetector(
                    onTap: () => context.go('/my-bookings'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                      child: const Row(children: [Icon(Icons.event_note_rounded, color: Colors.white, size: 16), SizedBox(width: 8), Text('Мои брони', style: TextStyle(color: Colors.white, fontSize: 13))]),
                    ),
                  ),
                ]),
                const SizedBox(height: 28),
                const Text('Найти заведение', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
                const SizedBox(height: 8),
                const Text('Выберите место для незабываемого вечера', style: TextStyle(color: Colors.white60, fontSize: 14)),
                const SizedBox(height: 22),
                // Search bar
                Row(children: [
                  Expanded(
                    flex: 3,
                    child: TextField(
                      controller: _searchCtrl,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Ресторан, кафе, клуб...',
                        hintStyle: TextStyle(color: Colors.white.withOpacity(0.4)),
                        prefixIcon: const Icon(Icons.search_rounded, color: Colors.white60),
                        filled: true,
                        fillColor: Colors.white.withOpacity(0.1),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // City filter
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), borderRadius: BorderRadius.circular(14)),
                    child: DropdownButton<String>(
                      value: _selectedCity,
                      underline: const SizedBox(),
                      dropdownColor: const Color(0xFF1A1A2E),
                      iconEnabledColor: Colors.white60,
                      style: const TextStyle(color: Colors.white),
                      onChanged: (v) { if (v != null) { setState(() => _selectedCity = v); _applyFilter(); } },
                      items: _cities.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    onPressed: _applyFilter,
                    icon: const Icon(Icons.search_rounded, size: 18),
                    label: const Text('Найти', style: TextStyle(fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE63E6D),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      elevation: 0,
                    ),
                  ),
                ]),
                const SizedBox(height: 16),
                // Category pills
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _categories.map((cat) {
                      final isActive = _selectedCategory == cat;
                      return GestureDetector(
                        onTap: () { setState(() => _selectedCategory = cat); _applyFilter(); },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                          decoration: BoxDecoration(
                            color: isActive ? const Color(0xFFE63E6D) : Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: isActive ? const Color(0xFFE63E6D) : Colors.white.withOpacity(0.2)),
                          ),
                          child: Text(cat, style: TextStyle(color: Colors.white, fontWeight: isActive ? FontWeight.bold : FontWeight.normal, fontSize: 13)),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

          // ── Results toolbar ──
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
            child: Row(children: [
              Text('Найдено: ${_results.length} заведений', style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF1A1A2E))),
              const Spacer(),
              const Text('Сортировать: ', style: TextStyle(color: Color(0xFF8899BB), fontSize: 13)),
              GestureDetector(
                onTap: () { setState(() => _sortBy = 'rating'); _applyFilter(); },
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    color: _sortBy == 'rating' ? const Color(0xFFE63E6D).withOpacity(0.1) : const Color(0xFFF0F2F5),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: _sortBy == 'rating' ? const Color(0xFFE63E6D) : Colors.transparent),
                  ),
                  child: Text('По рейтингу', style: TextStyle(color: _sortBy == 'rating' ? const Color(0xFFE63E6D) : const Color(0xFF8899BB), fontSize: 12, fontWeight: FontWeight.w600)),
                ),
              ),
              GestureDetector(
                onTap: () { setState(() => _sortBy = 'name'); _applyFilter(); },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    color: _sortBy == 'name' ? const Color(0xFFE63E6D).withOpacity(0.1) : const Color(0xFFF0F2F5),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: _sortBy == 'name' ? const Color(0xFFE63E6D) : Colors.transparent),
                  ),
                  child: Text('По названию', style: TextStyle(color: _sortBy == 'name' ? const Color(0xFFE63E6D) : const Color(0xFF8899BB), fontSize: 12, fontWeight: FontWeight.w600)),
                ),
              ),
            ]),
          ),

          // ── Results ──
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFFE63E6D)))
                : _results.isEmpty
                    ? Center(
                        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Icon(Icons.search_off_rounded, size: 64, color: Colors.grey.shade300),
                          const SizedBox(height: 16),
                          const Text('Ничего не найдено', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E))),
                          const SizedBox(height: 8),
                          const Text('Попробуйте другой запрос или категорию', style: TextStyle(color: Color(0xFF8899BB))),
                        ]),
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.all(28),
                        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 380,
                          crossAxisSpacing: 20,
                          mainAxisSpacing: 20,
                          childAspectRatio: 0.85,
                        ),
                        itemCount: _results.length,
                        itemBuilder: (ctx, i) => _buildCard(_results[i]),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(Map<String, dynamic> biz) {
    final rating = (biz['rating'] as num?)?.toDouble() ?? 0.0;
    final slug = biz['slug'] as String? ?? biz['id'] as String? ?? '';
    final businessId = biz['id'] as String? ?? '';
    final isFav = _favoriteIds.contains(businessId);

    return GestureDetector(
      onTap: () => context.go('/business/$slug'),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 16, offset: const Offset(0, 4))],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image
              Expanded(
                flex: 3,
                child: Stack(
                  children: [
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                        image: biz['image'] != null
                            ? DecorationImage(image: NetworkImage(biz['image'] as String), fit: BoxFit.cover)
                            : null,
                        color: Colors.grey.shade100,
                      ),
                    ),
                    // Category badge
                    Positioned(
                      top: 12, left: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.55),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(biz['category'] as String? ?? '', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                      ),
                    ),
                    // Favorite button
                    Positioned(
                      top: 8, right: 8,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.85),
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          icon: Icon(
                            isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                            color: isFav ? const Color(0xFFE63E6D) : Colors.grey.shade600,
                            size: 20,
                          ),
                          onPressed: () => _toggleFavorite(businessId),
                        ),
                      ),
                    ),
                    // Book button
                    Positioned(
                      bottom: 12, right: 12,
                      child: ElevatedButton(
                        onPressed: () => context.go('/business/$slug'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE63E6D),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          elevation: 0,
                        ),
                        child: const Text('Забронировать', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      ),
                    ),
                  ],
                ),
              ),
              // Info
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        Expanded(child: Text(biz['name'] as String? ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: Color(0xFF1A1A2E)), overflow: TextOverflow.ellipsis)),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: const Color(0xFFF59E0B).withOpacity(0.12), borderRadius: BorderRadius.circular(8)),
                          child: Row(children: [
                            const Icon(Icons.star_rounded, color: Color(0xFFF59E0B), size: 14),
                            const SizedBox(width: 3),
                            Text(rating.toStringAsFixed(1), style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFF59E0B), fontSize: 12)),
                          ]),
                        ),
                      ]),
                      const SizedBox(height: 6),
                      Row(children: [
                        const Icon(Icons.location_on_rounded, size: 13, color: Color(0xFF8899BB)),
                        const SizedBox(width: 4),
                        Text(biz['city'] as String? ?? '', style: const TextStyle(color: Color(0xFF8899BB), fontSize: 12)),
                      ]),
                      const SizedBox(height: 6),
                      Expanded(
                        child: Text(
                          biz['description'] as String? ?? '',
                          style: const TextStyle(color: Color(0xFF8899BB), fontSize: 12, height: 1.4),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
