import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/app_config_provider.dart';

// ─── Models ──────────────────────────────────────────────────────────────────
class _Category {
  final String id;
  String name;
  List<_MenuItem> items;
  _Category({required this.id, required this.name, required this.items});
}

class _MenuItem {
  final String id;
  String name;
  double price;
  String description;
  String? imageUrl;
  bool isAvailable;

  _MenuItem({
    required this.id,
    required this.name,
    required this.price,
    required this.description,
    this.imageUrl,
    this.isAvailable = true,
  });

  factory _MenuItem.fromJson(Map<String, dynamic> j) => _MenuItem(
    id: j['id'] ?? '',
    name: j['name'] ?? '',
    price: (j['price'] as num?)?.toDouble() ?? 0,
    description: j['description'] ?? '',
    imageUrl: j['image'],
    isAvailable: j['isAvailable'] ?? true,
  );
}

// ─── SCREEN ───────────────────────────────────────────────────────────────────
class MenuEditorScreen extends StatefulWidget {
  const MenuEditorScreen({super.key});
  @override
  State<MenuEditorScreen> createState() => _MenuEditorScreenState();
}

class _MenuEditorScreenState extends State<MenuEditorScreen> {
  String? _businessId;
  final List<_Category> _categories = [];
  bool _isLoading = true;
  bool _isSaving = false;
  int _selectedCategoryIndex = 0;
  String _searchQuery = '';
  String _sortBy = 'name';

  _Category? get _selectedCategory =>
      _categories.isNotEmpty ? _categories[_selectedCategoryIndex.clamp(0, _categories.length - 1)] : null;

  List<_MenuItem> get _filteredItems {
    if (_selectedCategory == null) return [];
    var items = _selectedCategory!.items.where((i) =>
        _searchQuery.isEmpty || i.name.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
    if (_sortBy == 'price') items.sort((a, b) => a.price.compareTo(b.price));
    if (_sortBy == 'name') items.sort((a, b) => a.name.compareTo(b.name));
    return items;
  }

  @override
  void initState() {
    super.initState();
    _loadBusiness();
  }

  // ─── API calls ──────────────────────────────────────────────────────────────
  Future<void> _loadBusiness() async {
    try {
      final res = await ApiClient.instance.get('/business/my');
      final data = res.data as Map<String, dynamic>?;
      if (data != null) {
        _businessId = data['id'] as String?;
        await ApiClient.setBusinessId(_businessId ?? '');
        final cats = data['categories'] as List? ?? [];
        setState(() {
          _categories.clear();
          for (final c in cats) {
            _categories.add(_Category(
              id: c['id'],
              name: c['name'],
              items: (c['items'] as List? ?? []).map((i) => _MenuItem.fromJson(i as Map<String, dynamic>)).toList(),
            ));
          }
        });
      }
    } catch (e) {
      debugPrint('Load business error: $e');
      _loadMockData();
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _loadMockData() {
    setState(() {
      _categories.addAll([
        _Category(id: 'mock-1', name: 'Холодные закуски', items: [
          _MenuItem(id: 'm1', name: 'Ассорти сыров', price: 450, description: 'Выбор из 5 видов', imageUrl: 'https://images.unsplash.com/photo-1481070555726-e2fe8357f0bf?w=400'),
          _MenuItem(id: 'm2', name: 'Карпаччо из говядины', price: 680, description: 'С рукколой и соусом', imageUrl: 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=400'),
        ]),
        _Category(id: 'mock-2', name: 'Горячие блюда', items: [
          _MenuItem(id: 'm3', name: 'Филе-миньон', price: 1250, description: 'Говяжья вырезка с трюфелем', imageUrl: 'https://images.unsplash.com/photo-1558030006-450675393462?w=400'),
        ]),
        _Category(id: 'mock-3', name: 'Напитки', items: []),
      ]);
    });
  }

  Future<void> _addCategory(String name, BuildContext ctx) async {
    if (name.trim().isEmpty) return;
    setState(() => _isSaving = true);
    try {
      if (_businessId != null) {
        final res = await ApiClient.instance.post('/business/$_businessId/category', data: {'name': name.trim()});
        final newCat = _Category(id: res.data['id'] ?? name, name: name.trim(), items: []);
        setState(() { _categories.add(newCat); _selectedCategoryIndex = _categories.length - 1; });
      } else {
        setState(() { _categories.add(_Category(id: 'local-${DateTime.now().millisecondsSinceEpoch}', name: name.trim(), items: [])); });
      }
      if (mounted) Navigator.pop(ctx);
    } catch (e) {
      setState(() { _categories.add(_Category(id: 'local-${DateTime.now().millisecondsSinceEpoch}', name: name.trim(), items: [])); });
      if (mounted) Navigator.pop(ctx);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _deleteCategory(int index) async {
    if (_categories.length <= 1) { _showSnack('Должна быть хотя бы одна категория', isError: true); return; }
    final cat = _categories[index];
    try {
      if (!cat.id.startsWith('local-') && !cat.id.startsWith('mock-')) {
        await ApiClient.instance.delete('/business/category/${cat.id}');
      }
      setState(() { _categories.removeAt(index); _selectedCategoryIndex = (_selectedCategoryIndex - 1).clamp(0, _categories.length - 1); });
      _showSnack('Категория удалена');
    } catch (e) { _showSnack('Ошибка удаления', isError: true); }
  }

  Future<void> _addItem({required String name, required double price, required String description}) async {
    if (_selectedCategory == null) return;
    setState(() => _isSaving = true);
    try {
      _MenuItem newItem;
      if (!_selectedCategory!.id.startsWith('local-') && !_selectedCategory!.id.startsWith('mock-')) {
        final res = await ApiClient.instance.post('/business/category/${_selectedCategory!.id}/item', data: {'name': name, 'price': price, 'description': description, 'image': 'https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=400'});
        newItem = _MenuItem.fromJson(res.data as Map<String, dynamic>);
      } else {
        newItem = _MenuItem(id: 'local-${DateTime.now().millisecondsSinceEpoch}', name: name, price: price, description: description, imageUrl: 'https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=400');
      }
      setState(() => _selectedCategory!.items.add(newItem));
      _showSnack('«$name» добавлено!');
    } catch (e) {
      final fi = _MenuItem(id: 'local-${DateTime.now().millisecondsSinceEpoch}', name: name, price: price, description: description);
      setState(() => _selectedCategory!.items.add(fi));
      _showSnack('Сохранено локально');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _editItem(_MenuItem item, {required String name, required double price, required String description}) async {
    try {
      if (!item.id.startsWith('local-') && !item.id.startsWith('mock-')) {
        await ApiClient.instance.patch('/business/item/${item.id}', data: {'name': name, 'price': price, 'description': description});
      }
      setState(() { item.name = name; item.price = price; item.description = description; });
      _showSnack('Изменения сохранены');
    } catch (e) { setState(() { item.name = name; item.price = price; item.description = description; }); }
  }

  Future<void> _deleteItem(_MenuItem item) async {
    try {
      if (!item.id.startsWith('local-') && !item.id.startsWith('mock-')) {
        await ApiClient.instance.delete('/business/item/${item.id}');
      }
      setState(() => _selectedCategory!.items.remove(item));
      _showSnack('Блюдо удалено');
    } catch (e) { setState(() => _selectedCategory!.items.remove(item)); }
  }

  void _showSnack(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Row(children: [Icon(isError ? Icons.error_rounded : Icons.check_circle, color: Colors.white, size: 16), const SizedBox(width: 8), Text(msg)]),
      backgroundColor: isError ? Colors.red : Colors.green,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  // ─── BUILD ───────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final isNarrow = MediaQuery.of(context).size.width < 700;
    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5),
      body: isNarrow ? _buildMobileLayout() : _buildDesktopLayout(),
      bottomNavigationBar: isNarrow ? _buildMobileBottomBar() : null,
      floatingActionButton: isNarrow
          ? FloatingActionButton.extended(
              onPressed: _showAddItemDialog,
              backgroundColor: const Color(0xFFE63E6D),
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text('Добавить блюдо', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            )
          : null,
    );
  }

  Widget _buildDesktopLayout() {
    return Row(
      children: [
        _buildSidebar(),
        Expanded(child: _buildMainContent()),
      ],
    );
  }

  Widget _buildMobileLayout() {
    return Column(
      children: [
        // Mobile top bar
        Container(
          padding: const EdgeInsets.fromLTRB(16, 50, 16, 12),
          color: const Color(0xFF1A1A2E),
          child: Column(
            children: [
              Row(children: [
                IconButton(onPressed: () => context.go('/dashboard'), icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 22)),
                const Expanded(child: Text('Редактор меню', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18))),
                IconButton(onPressed: _showAddCategoryDialog, icon: const Icon(Icons.create_new_folder_rounded, color: Color(0xFFE63E6D), size: 22)),
              ]),
              const SizedBox(height: 10),
              // Category scroll
              SizedBox(
                height: 38,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  itemBuilder: (ctx, i) {
                    final isSelected = _selectedCategoryIndex == i;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedCategoryIndex = i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          gradient: isSelected ? const LinearGradient(colors: [Color(0xFFE63E6D), Color(0xFFB02B52)]) : null,
                          color: isSelected ? null : Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(_categories[i].name, style: TextStyle(color: Colors.white, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal, fontSize: 13)),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        // Search bar
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
          child: TextField(
            onChanged: (v) => setState(() => _searchQuery = v),
            decoration: InputDecoration(
              hintText: 'Поиск блюд...',
              prefixIcon: const Icon(Icons.search_rounded, size: 18, color: Color(0xFF8899BB)),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              filled: true, fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            ),
          ),
        ),
        Expanded(child: _buildItemsGrid(crossAxisCount: 2, padding: const EdgeInsets.all(12))),
      ],
    );
  }

  Widget _buildMobileBottomBar() {
    return Container(
      height: 60,
      decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 10)]),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          IconButton(onPressed: () => context.go('/dashboard'), icon: const Icon(Icons.dashboard_rounded, color: Color(0xFF8899BB)), tooltip: 'Дашборд'),
          IconButton(onPressed: () => context.go('/dashboard/bookings'), icon: const Icon(Icons.book_online_rounded, color: Color(0xFF8899BB)), tooltip: 'Брони'),
          IconButton(onPressed: null, icon: const Icon(Icons.restaurant_menu_rounded, color: Color(0xFFE63E6D)), tooltip: 'Меню'),
          IconButton(onPressed: () => context.go('/dashboard/layout'), icon: const Icon(Icons.table_bar_rounded, color: Color(0xFF8899BB)), tooltip: 'Схема'),
          IconButton(onPressed: () => context.go('/dashboard/profile'), icon: const Icon(Icons.settings_rounded, color: Color(0xFF8899BB)), tooltip: 'Настройки'),
        ],
      ),
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: 260,
      decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF1A1A2E), Color(0xFF16213E)])),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 40, 24, 16),
            child: Row(children: [
              const Icon(Icons.restaurant_menu_rounded, color: Color(0xFFE63E6D), size: 22),
              const SizedBox(width: 12),
              const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Меню / Услуги', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                Text('Управление контентом', style: TextStyle(color: Color(0xFF8899BB), fontSize: 11)),
              ])),
              if (_isSaving) const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFFE63E6D))),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: InkWell(
              onTap: _showAddCategoryDialog,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.07), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white.withOpacity(0.1))),
                child: const Row(children: [Icon(Icons.add_circle_outline, color: Color(0xFFE63E6D), size: 18), SizedBox(width: 10), Text('Добавить категорию', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500))]),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Padding(padding: EdgeInsets.symmetric(horizontal: 24), child: Text('КАТЕГОРИИ', style: TextStyle(color: Color(0xFF8899BB), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.5))),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final cat = _categories[index];
                final isSelected = _selectedCategoryIndex == index;
                return GestureDetector(
                  onTap: () => setState(() => _selectedCategoryIndex = index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    margin: const EdgeInsets.only(bottom: 6),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      gradient: isSelected ? const LinearGradient(colors: [Color(0xFFE63E6D), Color(0xFFB02B52)]) : null,
                      color: isSelected ? null : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(children: [
                      Icon(Icons.folder_open_rounded, color: isSelected ? Colors.white : const Color(0xFF8899BB), size: 18),
                      const SizedBox(width: 12),
                      Expanded(child: Text(cat.name, style: TextStyle(color: isSelected ? Colors.white : const Color(0xFF8899BB), fontWeight: isSelected ? FontWeight.bold : FontWeight.w500, fontSize: 13))),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(color: isSelected ? Colors.white.withOpacity(0.2) : Colors.white.withOpacity(0.05), borderRadius: BorderRadius.circular(10)),
                        child: Text('${cat.items.length}', style: TextStyle(color: isSelected ? Colors.white : const Color(0xFF8899BB), fontSize: 11, fontWeight: FontWeight.bold)),
                      ),
                      if (isSelected) GestureDetector(
                        onTap: () => _confirmDeleteCategory(index),
                        child: const Padding(padding: EdgeInsets.only(left: 6), child: Icon(Icons.close, color: Colors.white60, size: 16)),
                      ),
                    ]),
                  ),
                );
              },
            ),
          ),
          // Stats
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), borderRadius: BorderRadius.circular(14)),
            child: Row(children: [
              _statChip(Icons.menu_book_rounded, '${_categories.fold(0, (s, c) => s + c.items.length)}', 'Блюд'),
              const SizedBox(width: 12),
              _statChip(Icons.folder_rounded, '${_categories.length}', 'Категорий'),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            child: InkWell(
              onTap: () => context.go('/dashboard'),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), borderRadius: BorderRadius.circular(12)),
                child: const Row(children: [Icon(Icons.arrow_back_rounded, color: Color(0xFF8899BB), size: 18), SizedBox(width: 10), Text('Назад', style: TextStyle(color: Color(0xFF8899BB), fontSize: 13))]),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent() {
    return Column(
      children: [
        // Top bar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          color: Colors.white,
          child: Row(children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(_selectedCategory?.name ?? 'Меню', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E))),
              Text('${_filteredItems.length} позиций', style: const TextStyle(color: Color(0xFF8899BB), fontSize: 13)),
            ]),
            const SizedBox(width: 20),
            Expanded(child: TextField(
              onChanged: (v) => setState(() => _searchQuery = v),
              decoration: InputDecoration(
                hintText: 'Поиск блюд...',
                prefixIcon: const Icon(Icons.search_rounded, size: 18, color: Color(0xFF8899BB)),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
                filled: true, fillColor: const Color(0xFFF0F2F5),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              ),
            )),
            const SizedBox(width: 12),
            DropdownButton<String>(
              value: _sortBy,
              underline: const SizedBox(),
              onChanged: (v) => setState(() => _sortBy = v!),
              borderRadius: BorderRadius.circular(12),
              items: const [
                DropdownMenuItem(value: 'name', child: Text('По названию')),
                DropdownMenuItem(value: 'price', child: Text('По цене')),
              ],
            ),
            const SizedBox(width: 12),
            ElevatedButton.icon(
              onPressed: _isLoading ? null : _showAddItemDialog,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Добавить блюдо', style: TextStyle(fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE63E6D), foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), elevation: 0,
              ),
            ),
          ]),
        ),
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator(color: Color(0xFFE63E6D)))
              : _filteredItems.isEmpty
                  ? _buildEmptyState()
                  : _buildItemsGrid(),
        ),
      ],
    );
  }

  Widget _buildItemsGrid({int crossAxisCount = 3, EdgeInsets padding = const EdgeInsets.all(24)}) {
    return GridView.builder(
      padding: padding,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 16, mainAxisSpacing: 16,
        childAspectRatio: crossAxisCount == 2 ? 0.85 : 0.90,
      ),
      itemCount: _filteredItems.length,
      itemBuilder: (ctx, i) => _buildMenuCard(_filteredItems[i]),
    );
  }

  Widget _buildEmptyState() {
    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(Icons.restaurant_menu_rounded, size: 60, color: Colors.grey.shade300),
      const SizedBox(height: 16),
      const Text('Пока пусто', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E))),
      const SizedBox(height: 8),
      const Text('Добавьте первое блюдо', style: TextStyle(color: Color(0xFF8899BB))),
      const SizedBox(height: 20),
      ElevatedButton.icon(
        onPressed: _showAddItemDialog,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Добавить блюдо', style: TextStyle(fontWeight: FontWeight.bold)),
        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE63E6D), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
      ),
    ]));
  }

  Widget _buildMenuCard(_MenuItem item) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 12, offset: const Offset(0, 4))]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(flex: 3, child: Stack(children: [
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.grey.shade100, borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              image: item.imageUrl != null ? DecorationImage(image: NetworkImage(item.imageUrl!), fit: BoxFit.cover) : null,
            ),
          ),
          // Availability toggle
          Positioned(top: 8, right: 8, child: GestureDetector(
            onTap: () => setState(() => item.isAvailable = !item.isAvailable),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: item.isAvailable ? Colors.green : Colors.red, borderRadius: BorderRadius.circular(16)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(item.isAvailable ? Icons.check_circle : Icons.cancel, color: Colors.white, size: 11),
                const SizedBox(width: 3),
                Text(item.isAvailable ? 'В наличии' : 'Нет', style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
              ]),
            ),
          )),
        ])),
        Expanded(flex: 2, child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Expanded(child: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF1A1A2E)), overflow: TextOverflow.ellipsis)),
              Text('${item.price.toInt()} ${Provider.of<AppConfigProvider>(context, listen: false).currencySymbol}', style: const TextStyle(color: Color(0xFFE63E6D), fontWeight: FontWeight.bold, fontSize: 12)),
            ]),
            const SizedBox(height: 3),
            Expanded(child: Text(item.description, style: TextStyle(color: Colors.grey.shade500, fontSize: 11, height: 1.3), maxLines: 2, overflow: TextOverflow.ellipsis)),
            Row(children: [
              const Spacer(),
              IconButton(
                onPressed: () => _showEditItemDialog(item),
                icon: const Icon(Icons.edit_rounded, size: 15, color: Color(0xFF8899BB)),
                style: IconButton.styleFrom(backgroundColor: const Color(0xFFF0F2F5), padding: const EdgeInsets.all(6)),
                tooltip: 'Редактировать',
              ),
              const SizedBox(width: 6),
              IconButton(
                onPressed: () => _deleteItem(item),
                icon: const Icon(Icons.delete_rounded, size: 15, color: Colors.red),
                style: IconButton.styleFrom(backgroundColor: Colors.red.shade50, padding: const EdgeInsets.all(6)),
                tooltip: 'Удалить',
              ),
            ]),
          ]),
        )),
      ]),
    );
  }

  Widget _statChip(IconData icon, String v, String label) {
    return Expanded(child: Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.07), borderRadius: BorderRadius.circular(10)),
      child: Column(children: [
        Icon(icon, color: const Color(0xFFE63E6D), size: 16),
        const SizedBox(height: 3),
        Text(v, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
        Text(label, style: const TextStyle(color: Color(0xFF8899BB), fontSize: 9)),
      ]),
    ));
  }

  // ─── Dialogs ─────────────────────────────────────────────────────────────────
  void _showAddCategoryDialog() {
    final ctrl = TextEditingController();
    showDialog(context: context, builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('Новая категория', style: TextStyle(fontWeight: FontWeight.bold)),
      content: TextField(controller: ctrl, autofocus: true, decoration: InputDecoration(labelText: 'Название', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), filled: true, fillColor: const Color(0xFFF8F9FA)), onSubmitted: (_) => _addCategory(ctrl.text, ctx)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена')),
        ElevatedButton(
          onPressed: () => _addCategory(ctrl.text, ctx),
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE63E6D), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
          child: const Text('Добавить'),
        ),
      ],
    ));
  }

  void _confirmDeleteCategory(int index) {
    showDialog(context: context, builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text('Удалить категорию?', style: TextStyle(fontWeight: FontWeight.bold)),
      content: const Text('Все блюда в этой категории будут удалены.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена')),
        ElevatedButton(
          onPressed: () { Navigator.pop(ctx); _deleteCategory(index); },
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
          child: const Text('Удалить'),
        ),
      ],
    ));
  }

  void _showAddItemDialog() {
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    showDialog(context: context, builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: const Row(children: [Icon(Icons.add_circle_rounded, color: Color(0xFFE63E6D)), SizedBox(width: 10), Text('Новое блюдо', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18))]),
      content: SizedBox(width: 480, child: Column(mainAxisSize: MainAxisSize.min, children: [
        // Photo area
        GestureDetector(
          child: Container(
            width: double.infinity, height: 110,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [const Color(0xFFE63E6D).withOpacity(0.06), const Color(0xFFB02B52).withOpacity(0.02)]),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE63E6D).withOpacity(0.3), width: 2),
            ),
            child: const Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.add_photo_alternate_rounded, size: 28, color: Color(0xFFE63E6D)),
              SizedBox(height: 8),
              Text('Загрузить фото / видео', style: TextStyle(fontWeight: FontWeight.w600, color: Color(0xFFE63E6D), fontSize: 13)),
              Text('PNG, JPG, MP4 • до 50 МБ', style: TextStyle(color: Color(0xFF8899BB), fontSize: 11)),
            ]),
          ),
        ),
        const SizedBox(height: 14),
        TextField(controller: nameCtrl, autofocus: true, decoration: InputDecoration(labelText: 'Название блюда', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), filled: true, fillColor: const Color(0xFFF8F9FA))),
        const SizedBox(height: 10),
        TextField(controller: priceCtrl, decoration: InputDecoration(labelText: 'Цена', prefixText: '${Provider.of<AppConfigProvider>(context, listen: false).currencySymbol} ', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), filled: true, fillColor: const Color(0xFFF8F9FA)), keyboardType: TextInputType.number),
        const SizedBox(height: 10),
        TextField(controller: descCtrl, decoration: InputDecoration(labelText: 'Описание', alignLabelWithHint: true, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), filled: true, fillColor: const Color(0xFFF8F9FA)), maxLines: 2),
      ])),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена')),
        ElevatedButton(
          onPressed: () {
            if (nameCtrl.text.trim().isEmpty || priceCtrl.text.isEmpty) return;
            Navigator.pop(ctx);
            _addItem(name: nameCtrl.text.trim(), price: double.tryParse(priceCtrl.text) ?? 0, description: descCtrl.text.trim());
          },
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE63E6D), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 13)),
          child: const Text('Добавить', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    ));
  }

  void _showEditItemDialog(_MenuItem item) {
    final nameCtrl = TextEditingController(text: item.name);
    final priceCtrl = TextEditingController(text: item.price.toStringAsFixed(0));
    final descCtrl = TextEditingController(text: item.description);
    showDialog(context: context, builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: const Row(children: [Icon(Icons.edit_rounded, color: Color(0xFFE63E6D)), SizedBox(width: 10), Text('Редактировать блюдо', style: TextStyle(fontWeight: FontWeight.bold))]),
      content: SizedBox(width: 440, child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: nameCtrl, decoration: InputDecoration(labelText: 'Название', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), filled: true, fillColor: const Color(0xFFF8F9FA))),
        const SizedBox(height: 10),
        TextField(controller: priceCtrl, decoration: InputDecoration(labelText: 'Цена', prefixText: '${Provider.of<AppConfigProvider>(context, listen: false).currencySymbol} ', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), filled: true, fillColor: const Color(0xFFF8F9FA)), keyboardType: TextInputType.number),
        const SizedBox(height: 10),
        TextField(controller: descCtrl, decoration: InputDecoration(labelText: 'Описание', alignLabelWithHint: true, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), filled: true, fillColor: const Color(0xFFF8F9FA)), maxLines: 2),
      ])),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена')),
        ElevatedButton(
          onPressed: () {
            if (nameCtrl.text.trim().isEmpty) return;
            Navigator.pop(ctx);
            _editItem(item, name: nameCtrl.text.trim(), price: double.tryParse(priceCtrl.text) ?? item.price, description: descCtrl.text.trim());
          },
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE63E6D), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
          child: const Text('Сохранить', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    ));
  }
}
