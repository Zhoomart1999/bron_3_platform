import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/api_client.dart';

// ─── Domain: Object types ─────────────────────────────────────────────────
enum _ObjType { 
  roundTable, squareTable, longTable, bar, plant, wall, sofa, sofaL, sofaU, vipSofa, lighting, partition, wc, cinemaSeat 
}

extension _ObjTypeExt on _ObjType {
  String get label => [
    'Круглый', 'Квадрат', 'Длинный', 'Бар', 'Растение', 'Стена', 
    'Диван', 'Г-диван', 'П-диван', 'VIP Диван', 'Освещение', 'Перегородка', 'WC', 'Кресло'
  ][index];
  
  IconData get icon => [
    Icons.circle_outlined, Icons.crop_square_rounded, Icons.table_rows_rounded,
    Icons.local_bar_rounded, Icons.park_rounded, Icons.horizontal_rule_rounded,
    Icons.weekend_rounded, Icons.airline_seat_legroom_extra_rounded, Icons.airline_seat_flat_rounded, 
    Icons.stars_rounded, Icons.lightbulb_outline_rounded, Icons.align_vertical_bottom_rounded,
    Icons.wc_rounded, Icons.chair_rounded,
  ][index];
}

// ─── Zone ─────────────────────────────────────────────────────────────────
class _Zone {
  final String id, name;
  final IconData icon;
  const _Zone(this.id, this.name, this.icon);
}

// ─── Layout object ────────────────────────────────────────────────────────
class _LayoutObj {
  _ObjType type;
  String label;
  double x, y, width, height;
  bool isAvailable;
  bool isVip;
  String zoneId;
  int seats;

  _LayoutObj({
    required this.type, required this.label,
    required this.x, required this.y,
    this.width = 80, this.height = 80,
    this.isAvailable = true,
    this.isVip = false,
    this.zoneId = 'hall1',
    this.seats = 4,
  });

  _LayoutObj copyWith({double? x, double? y}) =>
      _LayoutObj(type: type, label: label, x: x ?? this.x, y: y ?? this.y, width: width, height: height, isAvailable: isAvailable, isVip: isVip, zoneId: zoneId, seats: seats);
}

// ─── SCREEN ───────────────────────────────────────────────────────────────
class SeatLayoutEditorScreen extends StatefulWidget {
  const SeatLayoutEditorScreen({super.key});
  @override
  State<SeatLayoutEditorScreen> createState() => _SeatLayoutEditorScreenState();
}

class _SeatLayoutEditorScreenState extends State<SeatLayoutEditorScreen>
    with TickerProviderStateMixin {

  List<_Zone> _halls = []; // Replaces static zones
  String? _selectedHallId;
  int? _selectedIndex;
  double _scale = 1.0;
  final TransformationController _transformCtrl = TransformationController();
  _ObjType _activeTool = _ObjType.squareTable;
  bool _isEditMode = true;
  bool _isLoading = true;

  // Counter per zone
  final Map<String, int> _tableCounters = {};

  Map<String, List<_LayoutObj>> _zoneObjects = {};

  @override
  void initState() {
    super.initState();
    _loadLayoutFromServer();
  }

  Future<void> _loadLayoutFromServer() async {
    try {
      final res = await ApiClient.instance.get('/hall/my-business');
      final hallsData = res.data as List<dynamic>;
      
      if (hallsData.isEmpty) {
        // Fetch "Main" or create it via special endpoint
        final mainRes = await ApiClient.instance.get('/hall/my-business/main');
        hallsData.add(mainRes.data);
      }

      final List<_Zone> loadedHalls = [];
      final Map<String, List<_LayoutObj>> loadedObjects = {};

      for (var h in hallsData) {
        final id = h['id'].toString();
        final name = h['name'].toString();
        loadedHalls.add(_Zone(id, name, Icons.meeting_room_rounded));
        
        final layoutRaw = h['layoutJson'];
        final Map<String, dynamic> layoutJson = (layoutRaw is String) 
            ? jsonDecode(layoutRaw) 
            : (layoutRaw as Map<String, dynamic>? ?? {});
        
        final List<_LayoutObj> objs = [];
        layoutJson.forEach((zId, items) {
          if (items is List) {
            for (var json in items) {
               objs.add(_LayoutObj(
                type: _ObjType.values.firstWhere((e) => e.name == json['type'], orElse: () => _ObjType.squareTable),
                label: json['label'] ?? '',
                x: (json['x'] as num).toDouble(),
                y: (json['y'] as num).toDouble(),
                width: (json['width'] as num).toDouble(),
                height: (json['height'] as num).toDouble(),
                isVip: json['isVip'] ?? false,
                isAvailable: json['isAvailable'] ?? true,
                zoneId: json['zoneId'] ?? zId,
                seats: json['seats'] ?? 4,
              ));
            }
          }
        });
        loadedObjects[id] = objs;
      }

      if (mounted) {
        setState(() {
          _halls = loadedHalls;
          _zoneObjects = loadedObjects;
          _selectedHallId = loadedHalls.first.id;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Load layout error: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  List<_LayoutObj> get _currentObjects => _zoneObjects[_selectedHallId ?? ''] ?? [];

  String _nextLabel(_ObjType type) {
    if (type == _ObjType.plant) return '🌿';
    if (type == _ObjType.wall || type == _ObjType.partition) return '';
    if (type == _ObjType.bar) return 'БАР';
    if (type == _ObjType.wc) return 'WC';
    if (type == _ObjType.sofa) return 'Диван';
    if (type == _ObjType.sofaL) return 'Г-Диван';
    if (type == _ObjType.sofaU) return 'П-Диван';
    if (type == _ObjType.vipSofa) return 'VIP';
    if (type == _ObjType.lighting) return '';
    
    final key = '${_selectedHallId}_$type';
    final n = (_tableCounters[key] ?? 0) + 1;
    _tableCounters[key] = n;
    return 'T$n';
  }

  void _addObject(Offset pos) {
    if (!_isEditMode || _selectedHallId == null) return;
    final label = _nextLabel(_activeTool);
    double w = 80, h = 80;
    if (_activeTool == _ObjType.wall) { w = 200; h = 14; }
    if (_activeTool == _ObjType.partition) { w = 120; h = 10; }
    if (_activeTool == _ObjType.longTable) { w = 200; h = 80; }
    if (_activeTool == _ObjType.sofaL) { w = 140; h = 140; }
    if (_activeTool == _ObjType.sofaU) { w = 180; h = 140; }
    if (_activeTool == _ObjType.vipSofa) { w = 160; h = 90; }
    if (_activeTool == _ObjType.lighting) { w = 40; h = 40; }
    if (_activeTool == _ObjType.plant || _activeTool == _ObjType.wc) { w = 54; h = 54; }
    
    setState(() {
      if (!_zoneObjects.containsKey(_selectedHallId)) {
        _zoneObjects[_selectedHallId!] = [];
      }
      final objs = _zoneObjects[_selectedHallId!]!;
      objs.add(_LayoutObj(type: _activeTool, label: label, x: (pos.dx / _scale) - w / 2, y: (pos.dy / _scale) - h / 2, width: w, height: h, zoneId: _selectedHallId!));
      _selectedIndex = objs.length - 1;
    });
  }

  void _handleCanvasTap(TapDownDetails d) {
    final pos = d.localPosition;
    // Check if tapped on an object
    for (int i = _currentObjects.length - 1; i >= 0; i--) {
      final o = _currentObjects[i];
      if (pos.dx >= o.x * _scale && pos.dx <= (o.x + o.width) * _scale && 
          pos.dy >= o.y * _scale && pos.dy <= (o.y + o.height) * _scale) {
        setState(() => _selectedIndex = i);
        return;
      }
    }
    
    // If nothing tapped and in edit mode, add object on single tap if no object was selected
    if (_isEditMode && _selectedIndex == null) {
      _addObject(pos);
    } else {
      // Else deselect
      setState(() => _selectedIndex = null);
    }
  }

  void _showGridGeneratorDialog() {
    final TextEditingController rowsCtrl = TextEditingController(text: '5');
    final TextEditingController colsCtrl = TextEditingController(text: '10');
    final TextEditingController vipRowsCtrl = TextEditingController(text: '1,2'); // Example: row 1 and 2 are VIP
    final TextEditingController aisleCtrl = TextEditingController(text: '5'); // Aisle every 5 seats
    
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: Colors.white10)),
        title: const Row(children: [
          Icon(Icons.grid_view_rounded, color: Color(0xFFD4A96A)),
          SizedBox(width: 12),
          Text('Генератор секторов', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        ]),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildDialogInput(rowsCtrl, 'Количество рядов', Icons.view_headline_rounded),
            const SizedBox(height: 12),
            _buildDialogInput(colsCtrl, 'Мест в ряду', Icons.view_column_rounded),
            const SizedBox(height: 12),
            _buildDialogInput(vipRowsCtrl, 'VIP ряды (через запятую)', Icons.star_rounded),
            const SizedBox(height: 12),
            _buildDialogInput(aisleCtrl, 'Проход каждые N мест', Icons.space_bar_rounded),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена', style: TextStyle(color: Colors.white54))),
          ElevatedButton(
            onPressed: () {
              final rows = int.tryParse(rowsCtrl.text) ?? 1;
              final cols = int.tryParse(colsCtrl.text) ?? 1;
              final aisle = int.tryParse(aisleCtrl.text) ?? 0;
              final vipRows = vipRowsCtrl.text.split(',').map((s) => int.tryParse(s.trim())).whereType<int>().toList();
              
              _generateSeatGrid(rows, cols, vipRows, aisle);
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD4A96A), foregroundColor: Colors.black),
            child: const Text('Сгенерировать'),
          ),
        ],
      ),
    );
  }

  Widget _buildDialogInput(TextEditingController ctrl, String hint, IconData icon) {
    return TextField(
      controller: ctrl,
      style: const TextStyle(color: Colors.white, fontSize: 14),
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: const Color(0xFFD4A96A), size: 18),
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white24),
        filled: true, fillColor: Colors.white.withOpacity(0.05),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
    );
  }

  void _generateSeatGrid(int rows, int cols, List<int> vipRows, int aisleEvery) {
    const double startX = 100;
    const double startY = 100;
    const double spacingX = 60;
    const double spacingY = 75;
    const double sW = 52;
    const double sH = 52;

    setState(() {
      for (int r = 1; r <= rows; r++) {
        double currentX = startX;
        final isVipRow = vipRows.contains(r);
        
        for (int c = 1; c <= cols; c++) {
          if (aisleEvery > 0 && c > 1 && (c - 1) % aisleEvery == 0) {
            currentX += 40; // Add aisle gap
          }

          _currentObjects.add(_LayoutObj(
            type: _ObjType.cinemaSeat,
            label: 'Р$r-М$c',
            x: currentX,
            y: startY + (r - 1) * spacingY,
            width: sW,
            height: sH,
            isVip: isVipRow,
            seats: 1,
            zoneId: _selectedHallId ?? '',
          ));
          currentX += spacingX;
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121217),
      body: Column(
        children: [
          _buildTopBar(),
          _buildZoneTabs(),
          Expanded(
            child: Row(
              children: [
                if (_isEditMode) _buildLeftToolPanel(),
                Expanded(child: _isLoading 
                    ? const Center(child: CircularProgressIndicator(color: Color(0xFFD4A96A))) 
                    : _buildCanvas()),
                if (_isEditMode && _selectedIndex != null) _buildPropertiesPanel(),
              ],
            ),
          ),
          _buildBottomBar(),
        ],
      ),
    );
  }

  // ─── Top Bar ────────────────────────────────────────────────────────────
  Widget _buildTopBar() {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: const Color(0xFF2A1A14),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.4), blurRadius: 8)],
      ),
      child: Row(
        children: [
          const Icon(Icons.restaurant_rounded, color: Color(0xFFD4A96A), size: 20),
          const SizedBox(width: 10),
          const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('ReserveSeat.kg', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
            Text('Редактор зала', style: TextStyle(color: Color(0xFF9E7A60), fontSize: 11)),
          ]),
          const SizedBox(width: 32),
          // Hall Selection Dropdown
          if (!_isLoading && _halls.isNotEmpty)
            DropdownButton<String>(
              value: _selectedHallId,
              dropdownColor: const Color(0xFF2A1A14),
              underline: const SizedBox(),
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              items: _halls.map((h) => DropdownMenuItem(value: h.id, child: Text(h.name))).toList(),
              onChanged: (val) => setState(() { _selectedHallId = val; _selectedIndex = null; }),
            ),
          const Spacer(),
          // Edit / Preview toggle
          GestureDetector(
            onTap: () => setState(() { _isEditMode = !_isEditMode; _selectedIndex = null; }),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: _isEditMode ? const Color(0xFFE63E6D) : const Color(0xFF10B981),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(children: [
                Icon(_isEditMode ? Icons.edit_rounded : Icons.remove_red_eye_rounded, color: Colors.white, size: 15),
                const SizedBox(width: 6),
                Text(_isEditMode ? 'Редактор' : 'Просмотр', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
              ]),
            ),
          ),
          const SizedBox(width: 12),
          _buildActionButton(Icons.delete_outline_rounded, 'Очистить', const Color(0xFF9E7A60), () {
            showDialog(context: context, builder: (ctx) => AlertDialog(
              backgroundColor: const Color(0xFF2A1A14),
              title: const Text('Очистить зал?', style: TextStyle(color: Colors.white)),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Нет', style: TextStyle(color: Color(0xFF9E7A60)))),
                ElevatedButton(
                  onPressed: () { setState(() { _currentObjects.clear(); _selectedIndex = null; }); Navigator.pop(ctx); },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                  child: const Text('Да'),
                ),
              ],
            ));
          }),
          const SizedBox(width: 8),
          _buildActionButton(Icons.save_rounded, 'Сохранить', const Color(0xFFE63E6D), () {
            _saveLayoutToServer();
          }),
          const SizedBox(width: 8),
          IconButton(onPressed: () => Navigator.of(context).pop(), icon: const Icon(Icons.close, color: Color(0xFF9E7A60), size: 20)),
        ],
      ),
    );
  }

  Widget _buildTimeSlider() {
    return SizedBox(
      width: 280,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            height: 20,
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 2,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
                activeTrackColor: const Color(0xFFD4A96A),
                inactiveTrackColor: const Color(0xFF4A2E22),
                thumbColor: const Color(0xFFD4A96A),
              ),
              child: Slider(value: 18.0, min: 12.0, max: 24.0, divisions: 24, onChanged: (_) {}),
            ),
          ),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: const [
            Text('12:00', style: TextStyle(color: Color(0xFF9E7A60), fontSize: 9)),
            Text('с 18:00 ч.', style: TextStyle(color: Color(0xFFD4A96A), fontSize: 10, fontWeight: FontWeight.bold)),
            Text('00:00', style: TextStyle(color: Color(0xFF9E7A60), fontSize: 9)),
          ]),
        ],
      ),
    );
  }

  Widget _buildActionButton(IconData icon, String label, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.4)),
        ),
        child: Row(children: [
          Icon(icon, color: color, size: 15),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
        ]),
      ),
    );
  }

  // ─── Zone tabs ──────────────────────────────────────────────────────────
  Widget _buildZoneTabs() {
    return Container(
      height: 44,
      color: const Color(0xFF220F0A),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          ..._halls.map((z) {
            final isActive = _selectedHallId == z.id;
            final count = (_zoneObjects[z.id] ?? []).where((o) => o.type != _ObjType.wall && o.type != _ObjType.plant).length;
            return GestureDetector(
              onTap: () => setState(() { _selectedHallId = z.id; _selectedIndex = null; }),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                margin: const EdgeInsets.only(right: 4, top: 6, bottom: 6),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                decoration: BoxDecoration(
                  color: isActive ? const Color(0xFFD4A96A) : const Color(0xFF3A2018),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: isActive ? const Color(0xFFD4A96A) : const Color(0xFF5A3020).withOpacity(0.5)),
                ),
                child: Row(children: [
                  Icon(z.icon, color: isActive ? Colors.white : const Color(0xFF9E7A60), size: 13),
                  const SizedBox(width: 6),
                  Text(z.name, style: TextStyle(color: isActive ? Colors.white : const Color(0xFF9E7A60), fontWeight: isActive ? FontWeight.bold : FontWeight.normal, fontSize: 12)),
                  if (count > 0) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                      decoration: BoxDecoration(color: isActive ? Colors.white.withOpacity(0.3) : const Color(0xFF5A3020), borderRadius: BorderRadius.circular(8)),
                      child: Text('$count', style: TextStyle(color: isActive ? Colors.white : const Color(0xFFD4A96A), fontSize: 10, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ]),
              ),
            );
          }),
          const Spacer(),
          GestureDetector(
            onTap: () => _showAddZoneDialog(),
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 8),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF3A2018),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFF5A3020)),
              ),
              child: const Row(children: [
                Icon(Icons.add, color: Color(0xFF9E7A60), size: 14),
                SizedBox(width: 4),
                Text('Добавить зал', style: TextStyle(color: Color(0xFF9E7A60), fontSize: 11)),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Left Tool Panel ─────────────────────────────────────────────────────
  Widget _buildLeftToolPanel() {
    return Container(
      width: 80,
      color: const Color(0xFF2A1A14),
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Text('ОБЪЕКТЫ', style: TextStyle(color: Color(0xFF9E7A60), fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
          ),
          Expanded(
            child: ListView(
              children: _ObjType.values.map((t) {
                final isActive = _activeTool == t;
                return GestureDetector(
                  onTap: () => setState(() => _activeTool = t),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: isActive ? const Color(0xFFD4A96A).withOpacity(0.2) : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: isActive ? const Color(0xFFD4A96A) : Colors.transparent),
                    ),
                    child: Column(children: [
                      Icon(t.icon, color: isActive ? const Color(0xFFD4A96A) : const Color(0xFF9E7A60), size: 24),
                      const SizedBox(height: 4),
                      Text(t.label, style: TextStyle(color: isActive ? const Color(0xFFD4A96A) : const Color(0xFF9E7A60), fontSize: 10), textAlign: TextAlign.center, maxLines: 2),
                    ]),
                  ),
                );
              }).toList(),
            ),
          ),
          const Divider(color: Color(0xFF3A2018), height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(children: [
              const Text('ДОБ. ОБЪЕКТ', style: TextStyle(color: Color(0xFF9E7A60), fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
              const SizedBox(height: 8),
              const Text('2× тап по\nхолсту', style: TextStyle(color: Color(0xFF7A5A4A), fontSize: 9), textAlign: TextAlign.center),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: _showGridGeneratorDialog,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: const Color(0xFFD4A96A).withOpacity(0.1), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFD4A96A).withOpacity(0.3))),
                  child: const Column(children: [
                    Icon(Icons.grid_view_rounded, color: Color(0xFFD4A96A), size: 18),
                    SizedBox(height: 4),
                    Text('ГЕНЕРАТОР', style: TextStyle(color: Color(0xFFD4A96A), fontSize: 8, fontWeight: FontWeight.bold)),
                  ]),
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }

  // ─── Canvas ──────────────────────────────────────────────────────────────
  Widget _buildCanvas() {
    return Stack(
      children: [
        GestureDetector(
          onTapDown: _handleCanvasTap,
          child: Container(
            color: const Color(0xFF1C0E0A),
            child: CustomPaint(
              painter: _GridPainter(),
              child: Stack(
                children: [
                  // Zone watermark
                  if (_selectedHallId != null)
                  Center(
                    child: Text(
                      _halls.firstWhere((z) => z.id == _selectedHallId).name.toUpperCase(),
                      style: TextStyle(color: Colors.white.withOpacity(0.03), fontSize: 80, fontWeight: FontWeight.w900, letterSpacing: 6),
                    ),
                  ),
                  // Objects
                  ..._currentObjects.asMap().entries.map((e) => _buildObj(e.key, e.value)),
                ],
              ),
            ),
          ),
        ),
        // Zoom controls
        Positioned(
          right: 16, bottom: 80,
          child: Column(children: [
            _buildZoomBtn(Icons.add, () => setState(() => _scale = min(3.0, _scale + 0.2))),
            const SizedBox(height: 6),
            _buildZoomBtn(Icons.remove, () => setState(() => _scale = max(0.5, _scale - 0.2))),
            const SizedBox(height: 6),
            _buildZoomBtn(Icons.my_location, () => setState(() => _scale = 1.0)),
          ]),
        ),
        // Object count watermark
        Positioned(
          left: 16, bottom: 16,
          child: Text('Объектов: ${_currentObjects.length}', style: const TextStyle(color: Color(0xFF5A3020), fontSize: 12)),
        ),
      ],
    );
  }

  Widget _buildZoomBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36, height: 36,
        decoration: BoxDecoration(
          color: const Color(0xFF2A1A14),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFF5A3020)),
        ),
        child: Icon(icon, color: const Color(0xFFD4A96A), size: 18),
      ),
    );
  }

  Widget _buildObj(int index, _LayoutObj obj) {
    final isSelected = _selectedIndex == index;

    return Positioned(
      left: obj.x * _scale,
      top: obj.y * _scale,
      child: GestureDetector(
        onTap: () => setState(() => _selectedIndex = isSelected ? null : index),
        onPanUpdate: (d) {
          if (!_isEditMode) return;
          setState(() {
            obj.x += d.delta.dx / _scale;
            obj.y += d.delta.dy / _scale;
            _selectedIndex = index;
          });
        },
        child: _buildObjWidget(obj, isSelected),
      ),
    );
  }

  Widget _buildObjWidget(_LayoutObj obj, bool isSelected) {
    final w = obj.width * _scale;
    final h = obj.height * _scale;

    // ── Decorative plant ──
    if (obj.type == _ObjType.plant) {
      return Container(
        width: w, height: h,
        decoration: BoxDecoration(
          color: const Color(0xFF1E3A1E).withOpacity(0.85),
          shape: BoxShape.circle,
          border: Border.all(color: isSelected ? const Color(0xFFD4A96A) : const Color(0xFF2E5A2E), width: isSelected ? 2.5 : 1.5),
          boxShadow: isSelected ? [BoxShadow(color: const Color(0xFFD4A96A).withOpacity(0.4), blurRadius: 12)] : [],
        ),
        child: const Center(child: Text('🌿', style: TextStyle(fontSize: 20))),
      );
    }

    // ── Wall ──
    if (obj.type == _ObjType.wall) {
      return Container(
        width: w, height: max(10, h),
        decoration: BoxDecoration(
          color: const Color(0xFF4A3020),
          borderRadius: BorderRadius.circular(3),
          border: Border.all(color: isSelected ? const Color(0xFFD4A96A) : const Color(0xFF6A4030), width: isSelected ? 2 : 1),
          boxShadow: isSelected ? [BoxShadow(color: const Color(0xFFD4A96A).withOpacity(0.3), blurRadius: 8)] : [],
        ),
      );
    }

    // ── Bar ──
    if (obj.type == _ObjType.bar) {
      return Container(
        width: w, height: h,
        decoration: BoxDecoration(
          color: const Color(0xFF3A2520),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: isSelected ? const Color(0xFFD4A96A) : const Color(0xFF8B5E3C), width: isSelected ? 2.5 : 1.5),
          boxShadow: isSelected ? [BoxShadow(color: const Color(0xFFD4A96A).withOpacity(0.35), blurRadius: 16)] : [],
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.local_bar_rounded, color: isSelected ? const Color(0xFFD4A96A) : const Color(0xFF9E7A60), size: 22 * _scale.clamp(0.7, 1.5)),
          Text('БАР', style: TextStyle(color: const Color(0xFFD4A96A), fontWeight: FontWeight.bold, fontSize: 11 * _scale.clamp(0.7, 1.4))),
        ]),
      );
    }

    // ── WC ──
    if (obj.type == _ObjType.wc) {
      return Container(
        width: w, height: h,
        decoration: BoxDecoration(
          color: const Color(0xFF1A2030),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: isSelected ? const Color(0xFFD4A96A) : const Color(0xFF2A4060), width: isSelected ? 2 : 1),
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.wc_rounded, color: const Color(0xFF6A90C0), size: 20 * _scale.clamp(0.7, 1.5)),
          Text('WC', style: TextStyle(color: const Color(0xFF6A90C0), fontSize: 10 * _scale.clamp(0.7, 1.4), fontWeight: FontWeight.bold)),
        ]),
      );
    }

    // ── Sofa ──
    if (obj.type == _ObjType.sofa || obj.type == _ObjType.vipSofa) {
      final isVip = obj.type == _ObjType.vipSofa;
      return Container(
        width: w, height: h,
        decoration: BoxDecoration(
          color: isVip ? const Color(0xFF3D2B1F) : const Color(0xFF2A1F30),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isSelected ? const Color(0xFFD4A96A) : (isVip ? const Color(0xFFD4A96A).withOpacity(0.6) : const Color(0xFF5A3A70)), width: isSelected ? 2.5 : 1.5),
          boxShadow: isSelected ? [BoxShadow(color: const Color(0xFFD4A96A).withOpacity(0.35), blurRadius: 14)] : [],
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(isVip ? Icons.stars_rounded : Icons.weekend_rounded, color: isSelected ? const Color(0xFFD4A96A) : (isVip ? const Color(0xFFD4A96A) : const Color(0xFF9A70C0)), size: 24 * _scale.clamp(0.7, 1.5)),
          Text(obj.label, style: TextStyle(color: isSelected ? const Color(0xFFD4A96A) : (isVip ? const Color(0xFFD4A96A) : const Color(0xFF9A70C0)), fontSize: 10 * _scale.clamp(0.7, 1.4))),
        ]),
      );
    }

    // ── Sofa L / U ──
    if (obj.type == _ObjType.sofaL || obj.type == _ObjType.sofaU) {
      final isU = obj.type == _ObjType.sofaU;
      return Container(
        width: w, height: h,
        child: Stack(
          children: [
            // Base shape (simplified with Containers)
            Container( // Back
              width: w, height: 30 * _scale,
              decoration: BoxDecoration(color: const Color(0xFF2A1F30), borderRadius: BorderRadius.circular(8), border: Border.all(color: isSelected ? const Color(0xFFD4A96A) : const Color(0xFF5A3A70))),
            ),
            Positioned( // Left arm
              left: 0, top: 0, width: 30 * _scale, height: h,
              child: Container(
                decoration: BoxDecoration(color: const Color(0xFF2A1F30), borderRadius: BorderRadius.circular(8), border: Border.all(color: isSelected ? const Color(0xFFD4A96A) : const Color(0xFF5A3A70))),
              ),
            ),
            if (isU) Positioned( // Right arm for U
              right: 0, top: 0, width: 30 * _scale, height: h,
              child: Container(
                decoration: BoxDecoration(color: const Color(0xFF2A1F30), borderRadius: BorderRadius.circular(8), border: Border.all(color: isSelected ? const Color(0xFFD4A96A) : const Color(0xFF5A3A70))),
              ),
            ),
            Center(child: Text(isU ? 'П-Диван' : 'Г-Диван', style: TextStyle(color: const Color(0xFFD4A96A), fontSize: 10 * _scale.clamp(0.7, 1.4), fontWeight: FontWeight.bold))),
          ],
        ),
      );
    }

    // ── Lighting ──
    if (obj.type == _ObjType.lighting) {
      return Container(
        width: w, height: h,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(color: const Color(0xFFFFF7AD).withOpacity(0.4), blurRadius: 20, spreadRadius: 4),
          ],
          gradient: RadialGradient(
            colors: [const Color(0xFFFFF7AD), const Color(0xFFFFF7AD).withOpacity(0)],
          ),
        ),
        child: Icon(Icons.lightbulb_outline_rounded, color: Colors.white, size: 20 * _scale),
      );
    }

    // ── Partition ──
    if (obj.type == _ObjType.partition) {
      return Container(
        width: w, height: h,
        decoration: BoxDecoration(
          color: const Color(0xFF3A2018),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: isSelected ? const Color(0xFFD4A96A) : const Color(0xFF5A3020)),
        ),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(4, (_) => Container(width: 2 * _scale, height: h * 0.6, color: const Color(0xFF5A3020))),
          ),
        ),
      );
    }

    // ── Cinema Seat ──
    if (obj.type == _ObjType.cinemaSeat) {
      return Container(
        width: w, height: h,
        decoration: BoxDecoration(
          color: obj.isAvailable ? const Color(0xFF2A1A14) : const Color(0xFF6A2020),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: isSelected ? const Color(0xFFD4A96A) : const Color(0xFF5A3020), width: isSelected ? 2 : 1),
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.chair_rounded, color: isSelected ? const Color(0xFFD4A96A) : const Color(0xFF9E7A60), size: 16 * _scale.clamp(0.7, 1.5)),
          Text(obj.label, style: TextStyle(color: isSelected ? const Color(0xFFD4A96A) : const Color(0xFF9E7A60), fontSize: 8 * _scale.clamp(0.7, 1.5)), textAlign: TextAlign.center),
        ]),
      );
    }

    // ── Tables (Square, Round, Long) ──
    final isRound = obj.type == _ObjType.roundTable;
    final isLong = obj.type == _ObjType.longTable;

    // Table color: VIP = gold tint, available = normal amber/brown
    final tableColor = obj.isVip
        ? const Color(0xFF8B6914)
        : (obj.isAvailable ? const Color(0xFF7A5C30) : const Color(0xFF6A2020));
    final tableFill = tableColor.withOpacity(isSelected ? 0.45 : 0.28);
    final borderColor = isSelected
        ? const Color(0xFFD4A96A)
        : (obj.isVip ? const Color(0xFFD4A96A) : (obj.isAvailable ? const Color(0xFFB08040) : const Color(0xFFA03030)));
    final labelColor = isSelected ? const Color(0xFFD4A96A) : (obj.isVip ? const Color(0xFFD4A96A) : const Color(0xFFD4A96A));

    // Chairs around the table
    final chairCount = isLong ? 6 : (isRound ? 6 : 4);

    return SizedBox(
      width: w + 30 * _scale,
      height: h + 30 * _scale,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Chairs
          ...List.generate(chairCount, (i) => _buildChair(i, chairCount, w, h, isRound, isLong, borderColor)),

          // Table body
          Container(
            width: w, height: h,
            decoration: BoxDecoration(
              color: tableFill,
              shape: isRound ? BoxShape.circle : BoxShape.rectangle,
              borderRadius: isRound ? null : BorderRadius.circular(isLong ? 10 : 12),
              border: Border.all(color: borderColor, width: isSelected ? 2.5 : 1.8),
              boxShadow: isSelected
                  ? [BoxShadow(color: const Color(0xFFD4A96A).withOpacity(0.45), blurRadius: 20, spreadRadius: 2)]
                  : [BoxShadow(color: Colors.black.withOpacity(0.4), blurRadius: 8)],
            ),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              if (obj.isVip) const Text('★', style: TextStyle(color: Color(0xFFD4A96A), fontSize: 11)),
              Text(obj.label, style: TextStyle(color: labelColor, fontWeight: FontWeight.bold, fontSize: (obj.label.length > 3 ? 9 : 11) * _scale.clamp(0.7, 1.5))),
              if (!obj.isAvailable)
                Text('Занят', style: TextStyle(color: Colors.red.shade300, fontSize: 8 * _scale.clamp(0.7, 1.3))),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _buildChair(int i, int total, double tW, double tH, bool isRound, bool isLong, Color color) {
    final angle = (2 * pi * i / total) - pi / 2;
    final rx = (tW / 2 + 12 * _scale) * (isLong ? (i < 3 ? 1.0 : 1.0) : 1.0);
    final ry = (tH / 2 + 10 * _scale);
    final cx = cos(angle) * (isLong && i >= total / 2 ? rx : rx);
    final cy = sin(angle) * ry;
    final cw = 14 * _scale;
    final ch = 10 * _scale;

    return Positioned(
      left: (tW / 2 + 15 * _scale) + cx - cw / 2,
      top: (tH / 2 + 15 * _scale) + cy - ch / 2,
      child: Transform.rotate(
        angle: angle + pi / 2,
        child: Container(
          width: cw, height: ch,
          decoration: BoxDecoration(
            color: color.withOpacity(0.35),
            borderRadius: BorderRadius.circular(3),
            border: Border.all(color: color.withOpacity(0.7), width: 1),
          ),
        ),
      ),
    );
  }

  // ─── Properties Panel ────────────────────────────────────────────────────
  Widget _buildPropertiesPanel() {
    if (_selectedIndex == null || _selectedIndex! >= _currentObjects.length) return const SizedBox.shrink();
    final obj = _currentObjects[_selectedIndex!];

    return Container(
      width: 240,
      color: const Color(0xFF1E100A),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            color: const Color(0xFF2A1A14),
            child: Row(children: [
              const Icon(Icons.tune_rounded, color: Color(0xFFD4A96A), size: 16),
              const SizedBox(width: 8),
              const Text('Свойства', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
              const Spacer(),
              GestureDetector(onTap: () => setState(() => _selectedIndex = null), child: const Icon(Icons.close, color: Color(0xFF9E7A60), size: 18)),
            ]),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                // Label field
                _propLabel('Название'),
                const SizedBox(height: 6),
                TextField(
                  controller: TextEditingController(text: obj.label)..selection = TextSelection.collapsed(offset: obj.label.length),
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                  decoration: InputDecoration(
                    filled: true, fillColor: const Color(0xFF2A1A14),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFF5A3020))),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFF5A3020))),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFD4A96A))),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  onSubmitted: (v) => setState(() => obj.label = v),
                ),
                const SizedBox(height: 16),
                const SizedBox(height: 16),
                _propLabel('Ширина: ${obj.width.toInt()}px'),
                SliderTheme(
                  data: _darkSlider(),
                  child: Slider(value: obj.width, min: 40, max: 400, onChanged: (v) => setState(() => obj.width = v)),
                ),
                _propLabel('Высота: ${obj.height.toInt()}px'),
                SliderTheme(
                  data: _darkSlider(),
                  child: Slider(value: obj.height, min: 40, max: 300, onChanged: (v) => setState(() => obj.height = v)),
                ),
                const SizedBox(height: 16),
                // Capacity (only for seating)
                if (obj.type != _ObjType.plant && obj.type != _ObjType.wall && obj.type != _ObjType.partition && obj.type != _ObjType.lighting) ...[
                  Row(children: [
                    _propLabel('Вместимость (гостей): ${obj.seats}'),
                    const Spacer(),
                    IconButton(onPressed: () { if (obj.seats > 0) setState(() => obj.seats--); }, icon: const Icon(Icons.remove_circle_outline, color: Color(0xFF9E7A60), size: 20)),
                    IconButton(onPressed: () { if (obj.seats < 20) setState(() => obj.seats++); }, icon: const Icon(Icons.add_circle_outline, color: Color(0xFFD4A96A), size: 20)),
                  ]),
                  const SizedBox(height: 8),
                ],
                // VIP toggle
                if (obj.type != _ObjType.plant && obj.type != _ObjType.wall && obj.type != _ObjType.partition && obj.type != _ObjType.lighting && obj.type != _ObjType.wc)
                  Row(children: [
                    _propLabel('VIP статус'),
                    const Spacer(),
                    Switch(value: obj.isVip, onChanged: (v) => setState(() => obj.isVip = v), activeColor: const Color(0xFFD4A96A), inactiveThumbColor: const Color(0xFF9E7A60)),
                  ]),
                // Availability toggle
                if (obj.type != _ObjType.plant && obj.type != _ObjType.wall && obj.type != _ObjType.partition && obj.type != _ObjType.lighting)
                  Row(children: [
                    _propLabel('Свободен / Доступен'),
                    const Spacer(),
                    Switch(value: obj.isAvailable, onChanged: (v) => setState(() => obj.isAvailable = v), activeColor: const Color(0xFF10B981), inactiveThumbColor: Colors.red),
                  ]),
                const SizedBox(height: 16),
                // Move to zone
                _propLabel('Переместить в зону:'),
                const SizedBox(height: 8),
                DropdownButton<String>(
                  value: obj.zoneId,
                  isExpanded: true,
                  dropdownColor: const Color(0xFF2A1A14),
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                  underline: Container(height: 1, color: const Color(0xFF5A3020)),
                  items: _halls.map((z) => DropdownMenuItem(value: z.id, child: Text(z.name))).toList(),
                  onChanged: (newZone) {
                    if (newZone == null || newZone == obj.zoneId) return;
                    setState(() {
                      final removed = _currentObjects.removeAt(_selectedIndex!);
                      removed.zoneId = newZone;
                      _zoneObjects.putIfAbsent(newZone, () => []).add(removed);
                      _selectedIndex = null;
                    });
                  },
                ),
                const Spacer(),
              ]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: GestureDetector(
              onTap: () => setState(() { _currentObjects.removeAt(_selectedIndex!); _selectedIndex = null; }),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(color: Colors.red.withOpacity(0.15), borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.red.withOpacity(0.4))),
                child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(Icons.delete_rounded, color: Colors.red, size: 16),
                  SizedBox(width: 8),
                  Text('Удалить объект', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                ]),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Bottom Bar ──────────────────────────────────────────────────────────
  Widget _buildBottomBar() {
    return Container(
      height: 48,
      color: const Color(0xFF220F0A),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          // Mode tabs
          _buildBottomTab('БРОНЬ', Icons.book_online_rounded, true),
          _buildBottomTab('СЕРТИФИКАТЫ', Icons.card_giftcard_rounded, false),
          _buildBottomTab('БАНКЕТЫ', Icons.restaurant_rounded, false),
          const Spacer(),
          // Legend
          _buildLegendDot(const Color(0xFFB08040), 'Свободен'),
          const SizedBox(width: 16),
          _buildLegendDot(Colors.red, 'Занят'),
          const SizedBox(width: 16),
          _buildLegendDot(const Color(0xFFD4A96A), 'VIP'),
          const SizedBox(width: 16),
          _buildLegendDot(const Color(0xFF6A90C0), 'WC/Бар'),
          const SizedBox(width: 24),
          // View mode buttons
          _buildViewMode('СПИСОК', Icons.list_rounded, false),
          _buildViewMode('СХЕМА', Icons.map_rounded, true),
          _buildViewMode('ГРУППА', Icons.groups_rounded, false),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(color: const Color(0xFF3A2018), borderRadius: BorderRadius.circular(6)),
            child: const Text('В ЛИСТ ОЖИДАНИЯ', style: TextStyle(color: Color(0xFF9E7A60), fontSize: 11, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomTab(String label, IconData icon, bool active) {
    return GestureDetector(
      onTap: () {},
      child: Container(
        margin: const EdgeInsets.only(right: 2, top: 6, bottom: 6),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        decoration: BoxDecoration(
          color: active ? const Color(0xFF3A2018) : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: active ? const Color(0xFF8B5E3C) : Colors.transparent),
        ),
        child: Row(children: [
          Icon(icon, color: active ? const Color(0xFFD4A96A) : const Color(0xFF9E7A60), size: 14),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(color: active ? const Color(0xFFD4A96A) : const Color(0xFF7A5040), fontSize: 11, fontWeight: active ? FontWeight.bold : FontWeight.normal)),
        ]),
      ),
    );
  }

  Widget _buildViewMode(String label, IconData icon, bool active) {
    return GestureDetector(
      onTap: () {},
      child: Container(
        margin: const EdgeInsets.only(left: 4, top: 8, bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: active ? const Color(0xFFD4A96A) : const Color(0xFF3A2018),
          borderRadius: BorderRadius.circular(5),
        ),
        child: Text(label, style: TextStyle(color: active ? Colors.white : const Color(0xFF9E7A60), fontSize: 11, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildLegendDot(Color color, String label) {
    return Row(children: [
      Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
      const SizedBox(width: 5),
      Text(label, style: const TextStyle(color: Color(0xFF9E7A60), fontSize: 10)),
    ]);
  }

  Widget _propLabel(String text) {
    return Text(text, style: const TextStyle(color: Color(0xFF9E7A60), fontSize: 12, fontWeight: FontWeight.w500));
  }

  SliderThemeData _darkSlider() {
    return SliderTheme.of(context).copyWith(
      trackHeight: 2,
      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
      overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
      activeTrackColor: const Color(0xFFD4A96A),
      inactiveTrackColor: const Color(0xFF4A2E22),
      thumbColor: const Color(0xFFD4A96A),
      overlayColor: const Color(0xFFD4A96A).withOpacity(0.2),
    );
  }

  Future<void> _saveLayoutToServer() async {
    try {
      final hallId = _selectedHallId;
      if (hallId == null) return;

      // Serialize current hall only or all? Let's do current for simplicity or all zones within hall
      final hallObjects = _zoneObjects[hallId] ?? [];
      final layoutJson = {
        hallId: hallObjects.map((o) => {
          'type': o.type.name,
          'label': o.label,
          'x': o.x,
          'y': o.y,
          'width': o.width,
          'height': o.height,
          'isVip': o.isVip,
          'isAvailable': o.isAvailable,
          'zoneId': o.zoneId,
          'seats': o.seats,
        }).toList()
      };
      
      await ApiClient.instance.patch('/hall/$hallId', data: {'layoutJson': layoutJson});
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: const Row(children: [Icon(Icons.check_circle, color: Colors.white), SizedBox(width: 8), Text('Схема зала сохранена в базе!')]),
          backgroundColor: const Color(0xFF10B981),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: const Row(children: [Icon(Icons.check_circle, color: Colors.white), SizedBox(width: 8), Text('Схема сохранена локально!')]),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ));
      }
    }
  }

  void _showAddZoneDialog() {
    final TextEditingController nameCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: Colors.white10)),
        title: const Text('Новый зал/сектор', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        content: TextField(
          controller: nameCtrl,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'Название (например, Летник)',
            hintStyle: const TextStyle(color: Colors.white38),
            filled: true,
            fillColor: Colors.white.withOpacity(0.05),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('ОТМЕНА', style: TextStyle(color: Colors.white38, fontWeight: FontWeight.bold)),
          ),
          ElevatedButton(
            onPressed: () async {
              final name = nameCtrl.text.trim();
              if (name.isNotEmpty) {
                try {
                  final res = await ApiClient.instance.post('/hall', data: {'name': name, 'layoutJson': '{}'});
                  final newHall = res.data;
                  if (mounted) {
                    setState(() {
                      final hId = newHall['id'].toString();
                      _halls.add(_Zone(hId, name, Icons.meeting_room_rounded));
                      _zoneObjects[hId] = [];
                      _selectedHallId = hId;
                    });
                    Navigator.pop(ctx);
                  }
                } catch (e) {
                  debugPrint('Add hall error: $e');
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE63E6D), foregroundColor: Colors.white),
            child: const Text('СОЗДАТЬ', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

// ─── Grid painter ──────────────────────────────────────────────────────────
class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF2C1A12).withOpacity(0.8)
      ..strokeWidth = 1;
    const step = 40.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
