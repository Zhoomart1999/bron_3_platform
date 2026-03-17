import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme.dart';
import '../../core/api_client.dart';

enum LayoutObjectType { roundTable, squareTable, wall }

class LayoutObject {
  LayoutObjectType type;
  Offset position;
  String label;
  double width;
  double height;
  double rotation;

  LayoutObject({
    required this.type,
    required this.position,
    this.label = '',
    this.width = 60,
    this.height = 60,
    this.rotation = 0.0,
  });
}

class BookingScreen extends StatefulWidget {
  final String businessId;
  final dynamic layoutJson;

  const BookingScreen({super.key, required this.businessId, this.layoutJson});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final List<LayoutObject> _objects = [];
  String? _selectedTableName;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.layoutJson != null && widget.layoutJson is List) {
       for (var item in widget.layoutJson) {
           _objects.add(LayoutObject(
              type: LayoutObjectType.values.firstWhere((e) => e.name == item['type'], orElse: () => LayoutObjectType.roundTable),
              position: Offset((item['x'] as num).toDouble(), (item['y'] as num).toDouble()),
              width: (item['width'] as num).toDouble(),
              height: (item['height'] as num).toDouble(),
              label: item['label'] ?? '',
              rotation: (item['rotation'] as num?)?.toDouble() ?? 0.0,
           ));
       }
    }
  }

  Future<void> _submitBooking() async {
    if (_selectedTableName == null) return;
    setState(() => _isLoading = true);
    try {
      await ApiClient.instance.post('/bookings', data: {
         'businessId': widget.businessId,
         'tableName': _selectedTableName,
         'date': DateTime.now().toIso8601String(),
         'time': '19:00', // Hardcoded time for MVP
         'guests': 2,
      });
      if (mounted) {
         ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Успешно забронировано!')));
         Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
         ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Ошибка бронирования: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F3F5),
      appBar: AppBar(
        title: const Text('Выберите стол'),
        backgroundColor: Colors.white,
        elevation: 1,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SingleChildScrollView(
                scrollDirection: Axis.vertical,
                child: Container(
                  width: 1500,
                  height: 1500,
                  color: Colors.white,
                  child: Stack(
                    children: _objects.map((obj) => Positioned(
                      left: obj.position.dx,
                      top: obj.position.dy,
                      child: GestureDetector(
                        onTap: () {
                           if (obj.type != LayoutObjectType.wall) {
                              setState(() => _selectedTableName = obj.label.isEmpty ? 'Стол' : obj.label);
                           }
                        },
                        child: _buildObjectWidget(obj),
                      ),
                    )).toList(),
                  ),
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(24.0),
            color: Colors.white,
            child: Row(
               children: [
                  Expanded(
                    child: Text(
                       _selectedTableName != null ? 'Выбранный стол: $_selectedTableName' : 'Выберите стол на схеме',
                       style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                  _isLoading 
                    ? const CircularProgressIndicator()
                    : ElevatedButton(
                        onPressed: _selectedTableName == null ? null : _submitBooking,
                        child: const Text('Забронировать (19:00)'),
                      ),
               ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildObjectWidget(LayoutObject obj) {
    final isSelected = _selectedTableName == obj.label && obj.label.isNotEmpty;

                                                        
    if (obj.type == LayoutObjectType.wall) {
      return Transform.rotate(
        angle: obj.rotation,
        child: Container(
          width: obj.width,
          height: obj.height,
          color: Colors.grey.shade800,
        ),
      );
    }

    return Transform.rotate(
      angle: obj.rotation,
      child: Container(
        width: obj.width,
        height: obj.height,
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFB02B52) : Colors.white,
          borderRadius: BorderRadius.circular(obj.type == LayoutObjectType.roundTable ? obj.width / 2 : 8),
          border: Border.all(color: isSelected ? const Color(0xFFB02B52) : Colors.grey.shade400, width: 2),
        ),
        child: Center(
          child: Text(
            obj.label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: isSelected ? Colors.white : Colors.black87,
            ),
          ),
        ),
      ),
    );
  }
}

