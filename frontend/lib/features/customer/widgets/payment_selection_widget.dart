import 'package:flutter/material.dart';

class PaymentSelectionWidget extends StatefulWidget {
  final Function(String method) onSelected;
  const PaymentSelectionWidget({super.key, required this.onSelected});

  @override
  State<PaymentSelectionWidget> createState() => _PaymentSelectionWidgetState();
}

class _PaymentSelectionWidgetState extends State<PaymentSelectionWidget> {
  String _selectedMethod = 'mbank';
  bool _saveCard = false;

  final List<Map<String, dynamic>> _methods = [
    {
      'id': 'mbank',
      'name': 'MBANK',
      'icon': Icons.account_balance_rounded,
      'color': const Color(0xFF10B981),
      'desc': 'Быстрая оплата через приложение'
    },
    {
      'id': 'o_money',
      'name': 'O! Деньги',
      'icon': Icons.wallet_rounded,
      'color': const Color(0xFFE63E6D),
      'desc': 'Оплата кошельком О!'
    },
    {
      'id': 'card',
      'name': 'Карта (Visa/MC)',
      'icon': Icons.credit_card_rounded,
      'color': const Color(0xFF6366F1),
      'desc': 'Любые банковские карты'
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Выберите способ оплаты',
          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 20),
        ..._methods.map((m) {
          final isSelected = _selectedMethod == m['id'];
          return GestureDetector(
            onTap: () {
              setState(() => _selectedMethod = m['id']);
              widget.onSelected(m['id']);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isSelected ? (m['color'] as Color).withOpacity(0.1) : Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSelected ? m['color'] as Color : Colors.white.withOpacity(0.1),
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: (m['color'] as Color).withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(m['icon'] as IconData, color: m['color'] as Color, size: 20),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          m['name'] as String,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                        Text(
                          m['desc'] as String,
                          style: const TextStyle(color: Colors.white54, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  if (isSelected)
                    Icon(Icons.check_circle_rounded, color: m['color'] as Color, size: 22),
                ],
              ),
            ),
          );
        }).toList(),
        const SizedBox(height: 12),
        Row(
          children: [
            Checkbox(
              value: _saveCard,
              activeColor: const Color(0xFFE63E6D),
              onChanged: (v) => setState(() => _saveCard = v ?? false),
            ),
            const Text(
              'Сохранить для оплаты в 1 клик',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ],
        ),
      ],
    );
  }
}
